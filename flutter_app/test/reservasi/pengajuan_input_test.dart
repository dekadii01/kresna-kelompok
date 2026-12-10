import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/pengajuan.dart';
import 'package:temu_kos/models/pengajuan_input.dart';

import 'kalender_uji.dart';

void main() {
  final kalender = KalenderUji('2026-12-10');
  const biaya = SnapshotSewa(
    hargaBulanan: 1500000,
    deposit: 500000,
    listrik: Utilitas.terpisah,
    air: Utilitas.termasuk,
  );

  PengajuanInput input({
    String nama = 'Bima',
    String noHp = '0812-3456-7890',
    String asal = 'Denpasar',
    String rencanaMasuk = '2026-12-15',
    int durasiBulan = 3,
    String? catatan,
    SnapshotSewa biayaDilihat = biaya,
  }) => PengajuanInput(
    nama: nama,
    noHp: noHp,
    asal: asal,
    rencanaMasuk: rencanaMasuk,
    durasiBulan: durasiBulan,
    catatan: catatan,
    biayaDilihat: biayaDilihat,
  );

  group('periode sewa', () {
    test('akhir sewa otomatis dari tanggal masuk + durasi (eksklusif)', () {
      expect(input().akhirSewa(kalender), '2027-03-15');
      expect(input(durasiBulan: 12).akhirSewa(kalender), '2027-12-15');
    });

    test('akhir bulan memakai ulang bulan kalender bersama', () {
      final k = KalenderUji('2027-01-01');
      expect(
        input(rencanaMasuk: '2027-01-31', durasiBulan: 1).akhirSewa(k),
        '2027-02-28',
      );
    });

    test('tanggal masuk hari ini sampai 90 hari ke depan', () {
      expect(PengajuanInput.tanggalTerakhir(kalender), '2027-03-10');
      expect(PengajuanInput.validateTanggal('2026-12-10', kalender), isNull);
      expect(PengajuanInput.validateTanggal('2027-03-10', kalender), isNull);
      expect(
        PengajuanInput.validateTanggal('2026-12-09', kalender),
        contains('sebelum hari ini'),
      );
      expect(
        PengajuanInput.validateTanggal('2027-03-11', kalender),
        contains('maksimal 90 hari'),
      );
      expect(
        PengajuanInput.validateTanggal('2027-02-30', kalender),
        'Pilih rencana tanggal masuk.',
      );
      expect(
        PengajuanInput.validateTanggal(null, kalender),
        'Pilih rencana tanggal masuk.',
      );
    });

    test('durasi hanya 1–12 bulan', () {
      expect(PengajuanInput.validateDurasi(1), isNull);
      expect(PengajuanInput.validateDurasi(12), isNull);
      expect(PengajuanInput.validateDurasi(0), isNotNull);
      expect(PengajuanInput.validateDurasi(13), isNotNull);
      expect(PengajuanInput.validateDurasi(null), isNotNull);
    });
  });

  group('validasi form', () {
    test('input lengkap valid', () {
      expect(input().errors(kalender), isEmpty);
      expect(input().firstError(kalender), isNull);
    });

    test('pesan inline per kolom dan pesan pertama mengikuti urutan form', () {
      final bad = input(
        nama: '  ',
        noHp: '0812',
        asal: '',
        durasiBulan: 0,
        catatan: 'x' * 301,
      );
      final errors = bad.errors(kalender);
      expect(errors.keys, {
        PengajuanField.nama,
        PengajuanField.noHp,
        PengajuanField.asal,
        PengajuanField.durasi,
        PengajuanField.catatan,
      });
      expect(bad.firstError(kalender), 'Nama lengkap wajib diisi.');
    });

    test('nomor HP 10–14 digit dengan pemisah umum', () {
      expect(PengajuanInput.validateNoHp('+62 812-3456-789'), isNull);
      expect(PengajuanInput.validateNoHp('081234567'), isNotNull);
      expect(PengajuanInput.validateNoHp('081234567890123'), isNotNull);
      expect(PengajuanInput.validateNoHp('0812abc45678'), isNotNull);
    });

    test('batas panjang nama, asal, dan catatan', () {
      expect(PengajuanInput.validateNama('a' * 80), isNull);
      expect(PengajuanInput.validateNama('a' * 81), isNotNull);
      expect(PengajuanInput.validateAsal('a' * 81), isNotNull);
      expect(PengajuanInput.validateCatatan('a' * 300), isNull);
      expect(PengajuanInput.validateCatatan(null), isNull);
    });
  });

  group('snapshot biaya sebelum kirim', () {
    test('biaya yang dilihat sama dengan kamar terkini diterima', () {
      expect(input().errors(kalender, biayaTerkini: biaya), isEmpty);
    });

    test('harga atau biaya berubah saat form terbuka ditolak', () {
      const naik = SnapshotSewa(
        hargaBulanan: 1600000,
        deposit: 500000,
        listrik: Utilitas.terpisah,
        air: Utilitas.termasuk,
      );
      const airBerubah = SnapshotSewa(
        hargaBulanan: 1500000,
        deposit: 500000,
        listrik: Utilitas.terpisah,
        air: Utilitas.terpisah,
      );
      for (final terkini in [naik, airBerubah]) {
        expect(
          input().errors(kalender, biayaTerkini: terkini)[PengajuanField.biaya],
          contains('berubah'),
        );
      }
    });

    test('snapshot biaya tidak valid ditolak', () {
      const nol = SnapshotSewa(hargaBulanan: 0);
      expect(input(biayaDilihat: nol).errors(kalender), {
        PengajuanField.biaya: 'Harga sewa kamar tidak valid.',
      });
    });

    test('baris baru menyimpan snapshot, normalisasi, dan status menunggu', () {
      final row = input(
        nama: '  Bima  ',
        catatan: '   ',
      ).toRow(userId: 7, kamarId: 3, kalender: kalender);
      expect(row, {
        'user_id': 7,
        'kamar_id': 3,
        'nama': 'Bima',
        'no_hp': '081234567890',
        'asal': 'Denpasar',
        'rencana_masuk': '2026-12-15',
        'durasi_bulan': 3,
        'akhir_sewa': '2027-03-15',
        'harga_sewa': 1500000,
        'deposit': 500000,
        'listrik': 'terpisah',
        'air': 'termasuk',
        'catatan': null,
        'status': PengajuanStatus.menunggu,
        'dibuat_pada': '2026-12-10',
      });
    });
  });
}
