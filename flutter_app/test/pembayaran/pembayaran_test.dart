import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/pembayaran.dart';
import 'package:temu_kos/models/tagihan.dart';

import '../reservasi/kalender_uji.dart';

void main() {
  final kalender = KalenderUji('2026-12-10');

  Tagihan tagihan({
    int penghuniId = 9,
    String bulan = '2026-12',
    int dibayar = 0,
    String kamarNomor = 'A1',
  }) => Tagihan(
    id: 1,
    penghuniId: penghuniId,
    bulan: bulan,
    mulai: '2026-12-01',
    selesai: '2027-01-01',
    jatuhTempo: '2026-12-01',
    jumlah: 1500000,
    kamarNomor: kamarNomor,
    dibayar: dibayar,
    pembayaranId: dibayar > 0 ? 4 : null,
  );

  PembayaranInput input({
    int penghuniId = 9,
    String bulan = '2026-12',
    int jumlah = 750000,
    String tanggalBayar = '2026-12-05',
  }) => PembayaranInput(
    penghuniId: penghuniId,
    bulan: bulan,
    jumlah: jumlah,
    tanggalBayar: tanggalBayar,
  );

  Pembayaran tercatat({
    int id = 4,
    int penghuniId = 9,
    String bulan = '2026-12',
    int jumlah = 750000,
    String tanggalBayar = '2026-12-05',
    String nama = 'Bima',
    int kosId = 2,
    String kamar = 'A1',
  }) => Pembayaran(
    id: id,
    penghuniId: penghuniId,
    bulan: bulan,
    jumlah: jumlah,
    tanggalBayar: tanggalBayar,
    nomorKamarSnapshot: kamar,
    penghuniNama: nama,
    kosId: kosId,
  );

  group('validasi input', () {
    test('cicilan pertama yang valid', () {
      expect(input().errors(kalender, tagihan: tagihan()), isEmpty);
    });

    test('bulan, nominal dan tanggal bayar', () {
      expect(PembayaranInput.validateBulan('2026-13'), isNotNull);
      expect(PembayaranInput.validateBulan('1999-12'), contains('2000'));
      expect(PembayaranInput.validateJumlah(0), isNotNull);
      expect(PembayaranInput.validateJumlah(1000000001), isNotNull);
      expect(
        PembayaranInput.validateTanggalBayar('2026-12-11', kalender),
        'Tanggal bayar tidak boleh di masa depan.',
      );
      expect(
        PembayaranInput.validateTanggalBayar('2026-12-10', kalender),
        isNull,
      );
      expect(
        PembayaranInput.validateTanggalBayar('2026-02-30', kalender),
        isNotNull,
      );
    });

    test('pesan pertama mengikuti urutan form', () {
      final bad = input(bulan: 'x', jumlah: 0, tanggalBayar: '2027-01-01');
      expect(bad.errors(kalender, tagihan: tagihan()).keys, {
        PembayaranField.bulan,
        PembayaranField.jumlah,
        PembayaranField.tanggalBayar,
      });
      expect(
        bad.firstError(kalender, tagihan: tagihan()),
        'Pilih bulan sewa yang valid.',
      );
    });
  });

  group('terikat pada tagihan B4', () {
    test('periode tanpa tagihan ditolak', () {
      expect(
        input().errors(kalender, tagihan: null)[PembayaranField.tagihan],
        contains('Tidak ada tagihan'),
      );
    });

    test('tagihan penghuni atau bulan lain ditolak', () {
      expect(input().validateTagihan(tagihan(penghuniId: 10)), isNotNull);
      expect(input().validateTagihan(tagihan(bulan: '2027-01')), isNotNull);
    });

    test('total melebihi nominal tagihan ditolak', () {
      expect(
        input(jumlah: 1500001).validateTagihan(tagihan()),
        contains('melebihi'),
      );
      expect(input(jumlah: 1500000).validateTagihan(tagihan()), isNull);
    });
  });

  group('satu catatan total per penghuni/periode', () {
    final ada = [tercatat()];

    test('catatan kedua untuk periode yang sama ditolak', () {
      expect(input().cekDuplikat(ada), PembayaranInput.pesanDuplikat);
    });

    test('mengubah catatan yang sama bukan duplikat', () {
      expect(input(jumlah: 1500000).cekDuplikat(ada, exceptId: 4), isNull);
    });

    test('periode atau penghuni lain bukan duplikat', () {
      expect(input(bulan: '2027-01').cekDuplikat(ada), isNull);
      expect(input(penghuniId: 10).cekDuplikat(ada), isNull);
    });
  });

  test('cicilan: sebagian belum lunas, ubah total menjadi lunas, hapus '
      'mengembalikan sisa', () {
    const bayar = 750000;
    expect(input(jumlah: bayar).validateTagihan(tagihan()), isNull);
    final sebagian = tagihan(dibayar: bayar);
    expect(sebagian.isLunas, isFalse);
    expect(sebagian.statusPada('2026-12-01'), TagihanStatus.sebagian);

    expect(input(jumlah: 1500000).validateTagihan(sebagian), isNull);
    final lunas = tagihan(dibayar: 1500000);
    expect(lunas.statusPada('2026-12-01'), TagihanStatus.lunas);

    final dihapus = tagihan();
    expect(dihapus.sisa, 1500000);
  });

  group('snapshot nomor kamar', () {
    test('catatan baru memakai kamar pada tagihan', () {
      expect(input().snapshotKamar(tagihan(kamarNomor: 'B7')), 'B7');
    });

    test('ubah total untuk penghuni sama mempertahankan snapshot lama', () {
      final lama = tercatat(kamar: 'A1');
      expect(
        input(jumlah: 1500000)
            .snapshotKamar(tagihan(kamarNomor: 'B7'), sebelumnya: lama),
        'A1',
      );
    });

    test('pindah ke penghuni lain memakai kamar tagihan baru', () {
      final lama = tercatat(kamar: 'A1');
      expect(
        input(penghuniId: 10)
            .snapshotKamar(tagihan(kamarNomor: 'B7'), sebelumnya: lama),
        'B7',
      );
    });

    test('baris insert memakai kolom tabel pembayaran', () {
      expect(input().toRow(nomorKamarSnapshot: 'A1'), {
        'penghuni_id': 9,
        'bulan': '2026-12',
        'jumlah': 750000,
        'tanggal_bayar': '2026-12-05',
        'nomor_kamar_snapshot': 'A1',
      });
    });
  });

  group('daftar pembayaran pemilik', () {
    final items = [
      tercatat(id: 1, nama: 'dewi', tanggalBayar: '2026-12-03'),
      tercatat(id: 2, nama: 'Bima', tanggalBayar: '2026-12-03'),
      tercatat(id: 3, nama: 'Citra', tanggalBayar: '2026-12-08', kosId: 5),
      tercatat(id: 4, nama: 'Adi', bulan: '2026-11', jumlah: 1500000),
    ];

    test('filter bulan, urut tanggal terbaru lalu nama', () {
      expect(
        DaftarPembayaran.filter(items, bulan: '2026-12').map((p) => p.id),
        [3, 2, 1],
      );
    });

    test('filter kos dan nama tanpa beda kapital', () {
      expect(
        DaftarPembayaran.filter(
          items,
          bulan: '2026-12',
          kosId: 2,
        ).map((p) => p.id),
        [2, 1],
      );
      expect(
        DaftarPembayaran.filter(
          items,
          bulan: '2026-12',
          query: ' DEW ',
        ).map((p) => p.id),
        [1],
      );
    });

    test('total mengikuti filter aktif', () {
      final rows = DaftarPembayaran.filter(items, bulan: '2026-12', kosId: 2);
      expect(DaftarPembayaran.total(rows), 1500000);
      expect(DaftarPembayaran.total(const []), 0);
    });
  });

  test('fromMap menandai penghuni yang sudah keluar', () {
    final p = Pembayaran.fromMap({
      'id': 4,
      'penghuni_id': 9,
      'bulan': '2026-12',
      'jumlah': 750000,
      'tanggal_bayar': '2026-12-05',
      'nomor_kamar_snapshot': 'A1',
      'penghuni_nama': 'Bima',
      'penghuni_keluar': '2027-01-20',
      'kos_id': 2,
      'kos_nama': 'Kos Teduh',
    });
    expect(p.penghuniKeluar, isTrue);
    expect(p.kosNama, 'Kos Teduh');
  });
}
