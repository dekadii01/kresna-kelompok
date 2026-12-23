import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/pengajuan.dart';
import 'package:temu_kos/models/pengajuan_input.dart';

Map<String, Object?> row({
  String status = PengajuanStatus.menunggu,
  int? penghuniId,
  int tidakDatang = 0,
  String rencanaMasuk = '2026-12-15',
}) => {
  'id': 1,
  'user_id': 7,
  'kamar_id': 3,
  'nama': 'Bima',
  'no_hp': '081234567890',
  'asal': 'Denpasar',
  'rencana_masuk': rencanaMasuk,
  'durasi_bulan': 3,
  'akhir_sewa': '2027-03-15',
  'harga_sewa': 1500000,
  'deposit': 500000,
  'listrik': 'terpisah',
  'air': 'termasuk',
  'status': status,
  'penghuni_id': penghuniId,
  'tidak_datang': tidakDatang,
  'dibuat_pada': '2026-12-10',
  'kos_id': 2,
  'kos_nama': 'Kos Teduh',
  'kamar_nomor': 'A1',
  'harga': 1750000,
  'kamar_terisi': 0,
};

void main() {
  group('status turunan tanpa sumber status kedua', () {
    test('diterima tanpa penghuni adalah reservasi terbuka', () {
      final p = Pengajuan.fromMap(row(status: PengajuanStatus.diterima));
      expect(p.status, PengajuanStatus.diterima);
      expect(p.isReserved, isTrue);
      expect(p.isOpen, isTrue);
    });

    test('diterima dengan penghuni berarti sudah check-in', () {
      final p = Pengajuan.fromMap(
        row(status: PengajuanStatus.diterima, penghuniId: 9),
      );
      expect(p.status, PengajuanStatus.checkIn);
      expect(p.isOpen, isFalse);
    });

    test('tidak datang diturunkan dari kolom tidak_datang', () {
      final p = Pengajuan.fromMap(
        row(status: PengajuanStatus.dibatalkan, tidakDatang: 1),
      );
      expect(p.status, PengajuanStatus.tidakDatang);
      expect(PengajuanStatus.label(p.status), 'Tidak datang');
    });

    test('hanya empat status yang tersimpan di database', () {
      expect(PengajuanStatus.stored, isNot(contains(PengajuanStatus.checkIn)));
      expect(
        PengajuanStatus.stored,
        isNot(contains(PengajuanStatus.tidakDatang)),
      );
    });
  });

  group('snapshot harga dan biaya', () {
    test('harga diambil dari snapshot pengajuan, bukan harga kamar kini', () {
      final p = Pengajuan.fromMap(row());
      expect(p.harga, 1500000);
      expect(
        p.snapshot,
        const SnapshotSewa(
          hargaBulanan: 1500000,
          deposit: 500000,
          listrik: Utilitas.terpisah,
          air: Utilitas.termasuk,
        ),
      );
    });

    test('total dasar memisahkan deposit sekali dan utilitas', () {
      final p = Pengajuan.fromMap(row());
      expect(p.snapshot.sewaDasar(p.durasiBulan), 4500000);
      expect(p.snapshot.totalAwal(p.durasiBulan), 5000000);
    });

    test('aturan utilitas di luar kontrak ditolak', () {
      expect(
        const SnapshotSewa(hargaBulanan: 1, listrik: 'gratis').validate(),
        isNotNull,
      );
      expect(
        const SnapshotSewa(hargaBulanan: 1, deposit: -1).validate(),
        isNotNull,
      );
    });
  });

  group('persetujuan hanya reservasi', () {
    const today = '2026-12-10';

    test('pengajuan menunggu pada periode yang sama dapat dikonfirmasi', () {
      final p = Pengajuan.fromMap(row());
      expect(
        p.cekBolehDiterima(tanggalMasuk: '2026-12-15', today: today),
        isNull,
      );
    });

    test('periode berbeda dari pengajuan ditolak', () {
      final p = Pengajuan.fromMap(row());
      expect(
        p.cekBolehDiterima(tanggalMasuk: '2026-12-16', today: today),
        'Periode harus sesuai pengajuan pencari.',
      );
    });

    test('tanggal mulai yang sudah lewat tidak dapat dikonfirmasi', () {
      final p = Pengajuan.fromMap(row(rencanaMasuk: '2026-12-09'));
      expect(
        p.cekBolehDiterima(tanggalMasuk: '2026-12-09', today: today),
        contains('sudah lewat'),
      );
    });

    test('pengajuan yang sudah diputuskan tidak bisa diputuskan ulang', () {
      for (final status in [
        PengajuanStatus.diterima,
        PengajuanStatus.ditolak,
        PengajuanStatus.dibatalkan,
      ]) {
        final p = Pengajuan.fromMap(row(status: status));
        expect(
          p.cekBolehDiterima(tanggalMasuk: '2026-12-15', today: today),
          'Pengajuan ini sudah diputuskan.',
        );
        expect(p.cekBolehDitolak(), 'Pengajuan ini sudah diputuskan.');
      }
    });

    test('alasan penolakan opsional maksimal 240 karakter', () {
      final p = Pengajuan.fromMap(row());
      expect(p.cekBolehDitolak(), isNull);
      expect(p.cekBolehDitolak(alasan: 'x' * 241), isNotNull);
    });
  });

  group('pembatalan oleh pencari', () {
    test('pengajuan dan reservasi sebelum check-in dapat dibatalkan', () {
      for (final status in [
        PengajuanStatus.menunggu,
        PengajuanStatus.diterima,
      ]) {
        final p = Pengajuan.fromMap(row(status: status));
        expect(p.cekBolehDibatalkanPencari(alasan: 'Berubah rencana'), isNull);
      }
    });

    test('alasan wajib diisi', () {
      final p = Pengajuan.fromMap(row());
      expect(p.cekBolehDibatalkanPencari(alasan: '  '), isNotNull);
    });

    test('setelah check-in tidak bisa dibatalkan', () {
      final p = Pengajuan.fromMap(
        row(status: PengajuanStatus.diterima, penghuniId: 9),
      );
      expect(
        p.cekBolehDibatalkanPencari(alasan: 'Berubah rencana'),
        'Pengajuan ini sudah tidak dapat dibatalkan.',
      );
    });
  });

  group('satu pengajuan terbuka per akun', () {
    test('pengajuan menunggu atau reservasi menghalangi pengajuan baru', () {
      final menunggu = Pengajuan.fromMap(row());
      final reservasi = Pengajuan.fromMap(
        row(status: PengajuanStatus.diterima),
      );
      expect(PengajuanInput.cekPengajuanTerbuka([menunggu]), isNotNull);
      expect(PengajuanInput.cekPengajuanTerbuka([reservasi]), isNotNull);
    });

    test('riwayat yang sudah selesai tidak menghalangi', () {
      final riwayat = [
        Pengajuan.fromMap(row(status: PengajuanStatus.ditolak)),
        Pengajuan.fromMap(row(status: PengajuanStatus.dibatalkan)),
        Pengajuan.fromMap(row(status: PengajuanStatus.diterima, penghuniId: 9)),
      ];
      expect(PengajuanInput.cekPengajuanTerbuka(riwayat), isNull);
      expect(PengajuanInput.cekPengajuanTerbuka(const []), isNull);
    });
  });
}
