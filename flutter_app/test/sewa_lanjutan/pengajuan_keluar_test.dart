import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/pengajuan.dart';
import 'package:temu_kos/models/pengajuan_keluar.dart';
import 'package:temu_kos/models/sewa_lanjutan.dart';

import '../reservasi/kalender_uji.dart';

void main() {
  final kalender = KalenderUji('2026-12-10');

  SewaLanjutan keluar({
    int id = 1,
    String status = SewaLanjutan.disetujui,
    String mulai = '2027-03-15',
  }) => SewaLanjutan(
    id: id,
    penghuniId: 9,
    jenis: SewaLanjutan.keluar,
    status: status,
    mulai: mulai,
    dibuatPada: '2026-12-10',
  );

  SewaLanjutan perpanjangan({
    int id = 3,
    String status = SewaLanjutan.menunggu,
  }) => SewaLanjutan(
    id: id,
    penghuniId: 9,
    jenis: SewaLanjutan.perpanjangan,
    status: status,
    mulai: '2027-03-15',
    selesai: '2027-04-15',
    durasi: 1,
    harga: 1500000,
    dibuatPada: '2026-12-10',
  );

  Pengajuan reservasi({
    int kamarId = 3,
    int userId = 8,
    String akhirSewa = '2027-06-15',
    int? penghuniId,
  }) => Pengajuan(
    id: 20,
    userId: userId,
    kamarId: kamarId,
    nama: 'Calon',
    noHp: '081234567890',
    asal: 'Badung',
    rencanaMasuk: '2027-03-15',
    durasiBulan: 3,
    akhirSewa: akhirSewa,
    snapshot: const SnapshotSewa(hargaBulanan: 1500000),
    status: PengajuanStatus.derive(
      stored: PengajuanStatus.diterima,
      penghuniId: penghuniId,
    ),
    dibuatPada: '2026-12-10',
    penghuniId: penghuniId,
  );

  group('rencana tanggal keluar', () {
    test('hari ini sampai 365 hari ke depan', () {
      String? v(String? d) => PengajuanKeluarInput.validateTanggal(d, kalender);
      expect(v('2026-12-10'), isNull);
      expect(v('2027-12-10'), isNull);
      expect(v('2026-12-09'), contains('sebelum hari ini'));
      expect(v('2027-12-11'), contains('365 hari'));
      expect(v('2027-02-30'), 'Pilih rencana tanggal keluar.');
    });

    test('selama kontrak berjalan tidak boleh melewati akhir kontrak', () {
      String? e(String date, String? akhir) =>
          PengajuanKeluarInput(rencanaKeluar: date)
              .firstError(kalender, akhirKontrak: akhir);
      expect(e('2027-03-15', '2027-03-15'), isNull);
      expect(e('2027-03-16', '2027-03-15'), contains('akhir kontrak'));
      expect(e('2027-05-01', '2026-12-01'), isNull);
      expect(e('2027-05-01', null), isNull);
    });

    test('catatan maksimal 300 karakter', () {
      expect(
        PengajuanKeluarInput(
          rencanaKeluar: '2027-01-10',
          catatan: 'x' * 301,
        ).errors(kalender).keys,
        {PengajuanKeluarField.catatan},
      );
    });

    test('baris baru berjenis keluar tanpa periode atau harga', () {
      final row =
          const PengajuanKeluarInput(
            rencanaKeluar: '2027-03-15',
            catatan: ' Pindah kerja ',
          ).toRow(
            penghuniId: 9,
            userId: 7,
            pemohonNama: 'Bima',
            kosNama: 'Kos Teduh',
            kamarNomor: 'A1',
            kalender: kalender,
          );
      expect(row, {
        'penghuni_id': 9,
        'user_id': 7,
        'pemohon_nama': 'Bima',
        'kos_nama_snapshot': 'Kos Teduh',
        'kamar_nomor_snapshot': 'A1',
        'jenis': 'keluar',
        'status': 'menunggu',
        'mulai': '2027-03-15',
        'selesai': null,
        'durasi': 0,
        'harga': 0,
        'catatan': 'Pindah kerja',
        'dibuat_pada': '2026-12-10',
      });
    });
  });

  group('rencana berbeda dari check-out aktual', () {
    test('persetujuan rencana tidak mengisi tanggal keluar penghuni', () {
      final row = RencanaKeluar.barisKeputusan(
        approve: true,
        alasan: '',
        today: '2026-12-10',
      );
      expect(row, {
        'status': 'disetujui',
        'alasan': null,
        'diputuskan_pada': '2026-12-10',
      });
      expect(row.containsKey('tanggal_keluar'), isFalse);
      expect(keluar().isOpen, isTrue);
    });

    test('penolakan menyimpan alasan', () {
      expect(
        RencanaKeluar.barisKeputusan(
          approve: false,
          alasan: ' Kontrak belum selesai ',
          today: '2026-12-10',
        ),
        containsPair('alasan', 'Kontrak belum selesai'),
      );
    });
  });

  group('menarik rencana keluar', () {
    String? tarik(SewaLanjutan item, List<Pengajuan> r) =>
        RencanaKeluar.cekBolehDitarik(
          item,
          kamarId: 3,
          userId: 7,
          reservasi: r,
        );

    test('ditolak bila kamar sudah direservasi setelah rencana keluar', () {
      expect(tarik(keluar(), [reservasi()]), contains('sudah dipesan'));
    });

    test('ditolak bila akun penghuni sendiri punya reservasi berikutnya', () {
      expect(
        tarik(keluar(), [reservasi(kamarId: 5, userId: 7)]),
        contains('sudah dipesan'),
      );
    });

    test('reservasi yang tidak bergantung pada rencana tidak menghalangi', () {
      expect(
        tarik(keluar(), [
          reservasi(kamarId: 5),
          reservasi(akhirSewa: '2027-03-15'),
          reservasi(penghuniId: 30),
        ]),
        isNull,
      );
    });

    test('rencana yang masih menunggu dapat dibatalkan', () {
      expect(
        tarik(keluar(status: SewaLanjutan.menunggu), [reservasi()]),
        isNull,
      );
    });

    test('pengajuan yang sudah selesai tidak dapat dibatalkan', () {
      expect(tarik(keluar(status: SewaLanjutan.tuntas), const []), isNotNull);
    });
  });

  group('konfirmasi check-out aktual', () {
    String? cek(SewaLanjutan item, String? aktual) =>
        RencanaKeluar.cekKonfirmasiCheckout(
          item,
          tanggalAktual: aktual,
          tanggalMasuk: '2026-09-15',
          kalender: kalender,
        );

    test('hanya untuk rencana keluar yang disetujui', () {
      expect(
        cek(keluar(status: SewaLanjutan.menunggu), '2026-12-10'),
        isNotNull,
      );
      expect(cek(perpanjangan(), '2026-12-10'), isNotNull);
      expect(cek(keluar(), '2026-12-10'), isNull);
    });

    test('tanggal aktual antara tanggal masuk dan hari ini', () {
      expect(cek(keluar(), '2026-12-11'), contains('masa depan'));
      expect(cek(keluar(), '2026-09-14'), contains('tanggal masuk'));
      expect(cek(keluar(), '2026-09-15'), isNull);
      expect(cek(keluar(), null), isNotNull);
    });

    test('check-out menutup pengajuan terbuka, riwayat lain tetap', () {
      final changes = RencanaKeluar.penutupanSaatCheckout(
        [
          keluar(id: 1, status: SewaLanjutan.menunggu),
          keluar(id: 2),
          perpanjangan(id: 3),
          perpanjangan(id: 4, status: SewaLanjutan.disetujui),
          keluar(id: 5, status: SewaLanjutan.dibatalkan),
        ],
        tanggalAktual: '2026-12-09',
        today: '2026-12-10',
      );
      expect(changes.keys, {1, 2, 3});
      expect(changes[2], {
        'status': 'selesai',
        'keluar_aktual': '2026-12-09',
        'diputuskan_pada': '2026-12-10',
      });
      expect(changes[3], containsPair('status', 'dibatalkan'));
    });
  });
}
