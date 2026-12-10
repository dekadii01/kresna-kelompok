import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/jadwal_tagihan.dart';
import 'package:temu_kos/models/tagihan.dart';

import '../reservasi/kalender_uji.dart';

void main() {
  final kalender = KalenderUji('2026-12-10');

  PeriodeTagihan periode(
    String bulan,
    String mulai,
    String selesai, {
    int jumlah = 1500000,
  }) => PeriodeTagihan(
    bulan: bulan,
    mulai: mulai,
    selesai: selesai,
    jatuhTempo: mulai,
    jumlah: jumlah,
    kamarNomor: 'A1',
  );

  group('tagihan kontrak (check-in/perpanjangan)', () {
    test('satu periode per bulan dengan harga snapshot', () {
      final jadwal = JadwalTagihan.kontrak(
        kalender,
        mulai: '2026-12-15',
        durasi: 3,
        harga: 1500000,
        kamarNomor: 'A1',
      );
      expect(jadwal, [
        periode('2026-12', '2026-12-15', '2027-01-15'),
        periode('2027-01', '2027-01-15', '2027-02-15'),
        periode('2027-02', '2027-02-15', '2027-03-15'),
      ]);
    });

    test('mulai akhir bulan tidak bergeser dan berakhir tepat di kontrak', () {
      final jadwal = JadwalTagihan.kontrak(
        kalender,
        mulai: '2027-01-31',
        durasi: 3,
        harga: 1500000,
        kamarNomor: 'A1',
      );
      expect(jadwal.map((p) => [p.bulan, p.mulai, p.selesai]), [
        ['2027-01', '2027-01-31', '2027-02-28'],
        ['2027-02', '2027-02-28', '2027-03-31'],
        ['2027-03', '2027-03-31', '2027-04-30'],
      ]);
      expect(jadwal.last.selesai, kalender.addMonths('2027-01-31', 3));
    });

    test('periode bersambung tanpa celah atau irisan', () {
      final jadwal = JadwalTagihan.kontrak(
        kalender,
        mulai: '2027-02-28',
        durasi: 12,
        harga: 1000000,
        kamarNomor: 'B2',
      );
      for (var i = 1; i < jadwal.length; i++) {
        expect(jadwal[i].mulai, jadwal[i - 1].selesai);
      }
      expect(jadwal.map((p) => p.bulan).toSet(), hasLength(12));
    });

    test('durasi, harga dan tanggal tidak valid ditolak', () {
      expect(
        () => JadwalTagihan.kontrak(
          kalender,
          mulai: '2026-12-15',
          durasi: 13,
          harga: 1,
          kamarNomor: 'A1',
        ),
        throwsRangeError,
      );
      expect(
        () => JadwalTagihan.kontrak(
          kalender,
          mulai: '2026-12-15',
          durasi: 1,
          harga: 0,
          kamarNomor: 'A1',
        ),
        throwsRangeError,
      );
      expect(
        () => JadwalTagihan.kontrak(
          kalender,
          mulai: '2026-02-30',
          durasi: 1,
          harga: 1,
          kamarNomor: 'A1',
        ),
        throwsArgumentError,
      );
    });

    test('baris insert memakai kolom tabel tagihan', () {
      final row = periode('2026-12', '2026-12-15', '2027-01-15').toRow(9);
      expect(row, {
        'penghuni_id': 9,
        'bulan': '2026-12',
        'mulai': '2026-12-15',
        'selesai': '2027-01-15',
        'jatuh_tempo': '2026-12-15',
        'jumlah': 1500000,
        'kamar_nomor': 'A1',
      });
    });
  });

  group('perpanjangan tidak mengubah tagihan lama', () {
    const lama = ['2026-12', '2027-01', '2027-02'];

    test('periode tambahan setelah kontrak lama diterima', () {
      final tambahan = JadwalTagihan.kontrak(
        kalender,
        mulai: '2027-03-15',
        durasi: 2,
        harga: 1750000,
        kamarNomor: 'A1',
      );
      expect(JadwalTagihan.cekBentrok(lama, tambahan), isNull);
      expect(tambahan.every((p) => p.jumlah == 1750000), isTrue);
    });

    test('periode tambahan yang menimpa bulan tercatat ditolak', () {
      final tambahan = JadwalTagihan.kontrak(
        kalender,
        mulai: '2027-02-15',
        durasi: 2,
        harga: 1750000,
        kamarNomor: 'A1',
      );
      expect(JadwalTagihan.cekBentrok(lama, tambahan), contains('sudah'));
    });
  });

  group('hunian bulanan lama tanpa akhir kontrak', () {
    test('dimulai dari bulan pencatatan sampai bulan berjalan', () {
      final jadwal = JadwalTagihan.bulanan(
        kalender,
        kontrakMulai: '2026-10-20',
        tagihanMulai: '2026-11',
        harga: 1200000,
        kamarNomor: 'C3',
      );
      expect(jadwal.map((p) => [p.bulan, p.mulai, p.selesai, p.jatuhTempo]), [
        ['2026-11', '2026-11-01', '2026-12-01', '2026-11-01'],
        ['2026-12', '2026-12-01', '2027-01-01', '2026-12-01'],
      ]);
    });

    test('bulan pertama tidak dimulai sebelum kontrak', () {
      final jadwal = JadwalTagihan.bulanan(
        kalender,
        kontrakMulai: '2026-11-15',
        tagihanMulai: '2026-11',
        harga: 1200000,
        kamarNomor: 'C3',
      );
      expect(jadwal.first.mulai, '2026-11-15');
      expect(jadwal.first.jatuhTempo, '2026-11-15');
      expect(jadwal.first.bulan, '2026-11');
    });

    test('berhenti pada tanggal keluar', () {
      List<String> bulan(String keluar) => JadwalTagihan.bulanan(
        kalender,
        kontrakMulai: '2026-10-20',
        tagihanMulai: '2026-11',
        harga: 1200000,
        kamarNomor: 'C3',
        tanggalKeluar: keluar,
      ).map((p) => p.bulan).toList();
      expect(bulan('2026-12-01'), ['2026-11']);
      expect(bulan('2026-11-01'), isEmpty);
    });
  });

  group('check-out aktual', () {
    Tagihan t(int id, String bulan, String mulai, {int dibayar = 0}) => Tagihan(
      id: id,
      penghuniId: 9,
      bulan: bulan,
      mulai: mulai,
      selesai: kalender.addMonths(mulai, 1),
      jatuhTempo: mulai,
      jumlah: 1500000,
      kamarNomor: 'A1',
      dibayar: dibayar,
      pembayaranId: dibayar > 0 ? id : null,
    );

    test('hanya periode mendatang yang belum dibayar dihapus', () {
      final bills = [
        t(1, '2026-12', '2026-12-15', dibayar: 1500000),
        t(2, '2027-01', '2027-01-15'),
        t(3, '2027-02', '2027-02-15', dibayar: 1500000),
        t(4, '2027-03', '2027-03-15'),
      ];
      expect(
        JadwalTagihan.dihapusSaatCheckout(bills, '2027-01-20').map((b) => b.id),
        [4],
      );
    });

    test('periode yang dimulai pada tanggal keluar ikut dihapus', () {
      final bills = [t(1, '2027-01', '2027-01-15')];
      expect(JadwalTagihan.dihapusSaatCheckout(bills, '2027-01-15'), bills);
    });
  });
}
