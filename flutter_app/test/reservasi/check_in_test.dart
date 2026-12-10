import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/check_in.dart';
import 'package:temu_kos/models/pengajuan.dart';

import 'kalender_uji.dart';

Map<String, Object?> row({
  String status = PengajuanStatus.diterima,
  int? penghuniId,
  int kamarTerisi = 0,
}) => {
  'id': 1,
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
  'status': status,
  'penghuni_id': penghuniId,
  'tidak_datang': 0,
  'dibuat_pada': '2026-12-10',
  'kamar_nomor': 'A1',
  // Harga kamar sudah naik setelah pengajuan; snapshot tetap 1.500.000.
  'harga': 1750000,
  'kamar_terisi': kamarTerisi,
};

void main() {
  final reservasi = Pengajuan.fromMap(row());

  group('syarat check-in', () {
    String? cek(Pengajuan p, String today, {bool aktif = false}) =>
        CheckIn.cek(p, today: today, akunPunyaHunianAktif: aktif);

    test('mulai tanggal masuk sampai sebelum akhir sewa', () {
      expect(cek(reservasi, '2026-12-15'), isNull);
      expect(cek(reservasi, '2027-01-10'), isNull);
      expect(cek(reservasi, '2026-12-14'), contains('tanggal mulai'));
      expect(cek(reservasi, '2027-03-15'), contains('sudah berakhir'));
    });

    test(
      'persetujuan belum membuat penghuni: hanya reservasi yang check-in',
      () {
        final menunggu = Pengajuan.fromMap(
          row(status: PengajuanStatus.menunggu),
        );
        expect(cek(menunggu, '2026-12-15'), contains('tidak tersedia'));
      },
    );

    test('check-in tidak ganda', () {
      final sudah = Pengajuan.fromMap(row(penghuniId: 9));
      expect(sudah.status, PengajuanStatus.checkIn);
      expect(cek(sudah, '2026-12-15'), contains('tidak tersedia'));
    });

    test('menunggu kamar benar-benar kosong', () {
      final terisi = Pengajuan.fromMap(row(kamarTerisi: 1));
      expect(cek(terisi, '2026-12-15'), 'Kamar sudah ditempati.');
    });

    test('akun yang masih menjadi penghuni aktif ditolak', () {
      expect(
        cek(reservasi, '2026-12-15', aktif: true),
        'Akun sudah terhubung ke hunian aktif.',
      );
    });
  });

  group('hasil check-in dalam satu transaksi', () {
    test('penghuni tertaut memakai snapshot dan tanggal masuk aktual', () {
      expect(CheckIn.barisPenghuni(reservasi, today: '2026-12-20'), {
        'kamar_id': 3,
        'user_id': 7,
        'nama': 'Bima',
        'no_hp': '081234567890',
        'asal': 'Denpasar',
        'tanggal_masuk': '2026-12-20',
        'akhir_sewa': '2027-03-15',
        'harga_sewa': 1500000,
        'kontrak_mulai': '2026-12-15',
        'deposit_wajib': 500000,
        'deposit_diterima': 0,
        'deposit_dikembalikan': 0,
      });
    });

    test('tagihan mengikuti kontrak dan harga snapshot, deposit terpisah', () {
      final tagihan = CheckIn.tagihanAwal(reservasi, KalenderUji('2026-12-20'));
      expect(tagihan.map((t) => [t.bulan, t.mulai, t.jumlah, t.kamarNomor]), [
        ['2026-12', '2026-12-15', 1500000, 'A1'],
        ['2027-01', '2027-01-15', 1500000, 'A1'],
        ['2027-02', '2027-02-15', 1500000, 'A1'],
      ]);
      expect(tagihan.last.selesai, reservasi.akhirSewa);
    });
  });

  group('pembatalan oleh pemilik dan tidak datang', () {
    String? cek(
      Pengajuan p, {
      String alasan = 'Calon penghuni membatalkan via telepon',
      bool tidakDatang = false,
      String today = '2026-12-10',
    }) => Pembatalan.cekOlehPemilik(
      p,
      alasan: alasan,
      tidakDatang: tidakDatang,
      today: today,
    );

    test('reservasi sebelum check-in dapat dibatalkan dengan alasan', () {
      expect(cek(reservasi), isNull);
      expect(cek(reservasi, alasan: ' '), isNotNull);
      expect(cek(reservasi, alasan: 'x' * 241), isNotNull);
    });

    test('hanya reservasi sebelum check-in', () {
      expect(
        cek(Pengajuan.fromMap(row(status: PengajuanStatus.menunggu))),
        contains('Hanya reservasi'),
      );
      expect(
        cek(Pengajuan.fromMap(row(penghuniId: 9))),
        contains('Hanya reservasi'),
      );
    });

    test('tidak datang baru dapat dicatat mulai tanggal masuk', () {
      expect(cek(reservasi, tidakDatang: true), contains('mulai tanggal'));
      expect(cek(reservasi, tidakDatang: true, today: '2026-12-15'), isNull);
      expect(cek(reservasi, tidakDatang: true, today: '2027-01-02'), isNull);
    });

    test('pembatalan menyimpan alasan dan melepas periode', () {
      final perubahan = Pembatalan.baris(
        alasan: '  Batal pindah  ',
        today: '2026-12-11',
      );
      expect(perubahan, {
        'status': 'dibatalkan',
        'diputuskan_pada': '2026-12-11',
        'alasan_batal': 'Batal pindah',
        'tidak_datang': 0,
      });
      final setelah = Pengajuan.fromMap({...row(), ...perubahan});
      expect(setelah.status, PengajuanStatus.dibatalkan);
      expect(setelah.isReserved, isFalse);
      expect(setelah.alasanBatal, 'Batal pindah');
    });

    test('tidak datang tercatat terpisah dari pembatalan biasa', () {
      final perubahan = Pembatalan.baris(
        alasan: 'Tidak hadir sampai sore',
        today: '2026-12-15',
        tidakDatang: true,
      );
      final setelah = Pengajuan.fromMap({...row(), ...perubahan});
      expect(setelah.status, PengajuanStatus.tidakDatang);
      expect(setelah.isOpen, isFalse);
    });
  });
}
