import 'kalender_sewa.dart';
import 'pengajuan.dart';
import 'sewa_lanjutan.dart';

/// Kolom form pengajuan keluar untuk pesan validasi inline.
enum PengajuanKeluarField { rencanaKeluar, catatan }

/// Pengajuan keluar dari penghuni aktif (paket B7).
///
/// Rencana keluar terpisah dari check-out aktual: persetujuan rencana hanya
/// membuka jadwal berikutnya (R5), kamar tetap terisi sampai pemilik
/// mengonfirmasi tanggal keluar aktual lewat `checkoutIn` R4.
///
/// Diadaptasi dari `SewaLanjutanDao.validateExitDate/requestExit/cancel/
/// confirmCheckout` dan `PenghuniDao.checkoutIn` pada
/// `referensi/koswata/flutter_app/lib/database/`.
class PengajuanKeluarInput {
  const PengajuanKeluarInput({required this.rencanaKeluar, this.catatan = ''});

  static const batasHari = 365;

  final String rencanaKeluar;
  final String catatan;

  /// Rencana keluar: hari ini sampai 365 hari ke depan (WITA).
  static String? validateTanggal(String? value, KalenderSewa kalender) {
    if (!kalender.isDate(value)) return 'Pilih rencana tanggal keluar.';
    final today = kalender.today();
    if (value!.compareTo(today) < 0) {
      return 'Rencana keluar tidak boleh sebelum hari ini.';
    }
    if (value.compareTo(kalender.addDays(today, batasHari)) > 0) {
      return 'Rencana keluar maksimal $batasHari hari dari hari ini.';
    }
    return null;
  }

  /// Semua pesan validasi. Selama kontrak masih berjalan, rencana keluar
  /// tidak boleh melewati [akhirKontrak]; perpanjang sewa dahulu.
  Map<PengajuanKeluarField, String> errors(
    KalenderSewa kalender, {
    String? akhirKontrak,
  }) {
    final result = <PengajuanKeluarField, String>{};
    final dateError = validateTanggal(rencanaKeluar, kalender);
    if (dateError != null) {
      result[PengajuanKeluarField.rencanaKeluar] = dateError;
    } else if (akhirKontrak != null &&
        akhirKontrak.compareTo(kalender.today()) >= 0 &&
        rencanaKeluar.compareTo(akhirKontrak) > 0) {
      result[PengajuanKeluarField.rencanaKeluar] =
          'Tanggal keluar melewati akhir kontrak. Perpanjang sewa dahulu atau '
          'pilih tanggal dalam kontrak.';
    }
    final noteError = SewaLanjutan.validateCatatan(catatan);
    if (noteError != null) result[PengajuanKeluarField.catatan] = noteError;
    return result;
  }

  String? firstError(KalenderSewa kalender, {String? akhirKontrak}) {
    final all = errors(kalender, akhirKontrak: akhirKontrak);
    for (final field in PengajuanKeluarField.values) {
      if (all[field] != null) return all[field];
    }
    return null;
  }

  /// Baris `sewa_lanjutan` jenis keluar berstatus menunggu.
  Map<String, Object?> toRow({
    required int penghuniId,
    required int userId,
    required String pemohonNama,
    required String kosNama,
    required String kamarNomor,
    required KalenderSewa kalender,
  }) {
    final note = catatan.trim();
    return {
      'penghuni_id': penghuniId,
      'user_id': userId,
      'pemohon_nama': pemohonNama,
      'kos_nama_snapshot': kosNama,
      'kamar_nomor_snapshot': kamarNomor,
      'jenis': SewaLanjutan.keluar,
      'status': SewaLanjutan.menunggu,
      'mulai': rencanaKeluar,
      'selesai': null,
      'durasi': 0,
      'harga': 0,
      'catatan': note.isEmpty ? null : note,
      'dibuat_pada': kalender.today(),
    };
  }
}

/// Aturan rencana keluar setelah diputuskan dan proses check-out aktual.
class RencanaKeluar {
  RencanaKeluar._();

  /// Penghuni tidak boleh menarik rencana keluar yang sudah disetujui bila
  /// kamar itu (atau akunnya sendiri) sudah memiliki reservasi sebelum
  /// check-in yang berakhir setelah rencana keluar.
  static String? cekBolehDitarik(
    SewaLanjutan item, {
    required int kamarId,
    required int userId,
    required Iterable<Pengajuan> reservasi,
  }) {
    if (!item.isRenewal && item.status == SewaLanjutan.disetujui) {
      final bergantung = reservasi.any(
        (p) =>
            p.isReserved &&
            (p.kamarId == kamarId || p.userId == userId) &&
            p.akhirSewa.compareTo(item.mulai) > 0,
      );
      if (bergantung) {
        return 'Kamar sudah dipesan setelah rencana keluar. Hubungi pemilik '
            'untuk menyelesaikan reservasi berikutnya sebelum menarik rencana.';
      }
    }
    return item.cekBolehDibatalkan();
  }

  /// Nilai yang disimpan saat pemilik memutuskan. Persetujuan rencana keluar
  /// hanya mengubah status pengajuan; `penghuni.tanggal_keluar` tidak
  /// disentuh sehingga kamar belum kosong.
  static Map<String, Object?> barisKeputusan({
    required bool approve,
    required String alasan,
    required String today,
  }) {
    final text = alasan.trim();
    return {
      'status': approve ? SewaLanjutan.disetujui : SewaLanjutan.ditolak,
      'alasan': text.isEmpty ? null : text,
      'diputuskan_pada': today,
    };
  }

  /// Pemeriksaan form konfirmasi check-out aktual dari pengajuan keluar.
  /// `checkoutIn` R4 memeriksa ulang tanggal di DAO sebagai pengaman kedua.
  static String? cekKonfirmasiCheckout(
    SewaLanjutan item, {
    required String? tanggalAktual,
    required String tanggalMasuk,
    required KalenderSewa kalender,
  }) {
    if (item.isRenewal || item.status != SewaLanjutan.disetujui) {
      return 'Setujui pengajuan keluar sebelum mengonfirmasi check-out.';
    }
    if (!kalender.isDate(tanggalAktual)) {
      return 'Masukkan Tanggal keluar aktual yang valid.';
    }
    if (tanggalAktual!.compareTo(kalender.today()) > 0) {
      return 'Tanggal keluar aktual tidak boleh di masa depan.';
    }
    if (tanggalAktual.compareTo(tanggalMasuk) < 0) {
      return 'Pilih tanggal antara tanggal masuk dan hari ini.';
    }
    return null;
  }

  /// Perubahan baris `sewa_lanjutan` milik hunian saat check-out aktual,
  /// dipakai di dalam transaksi `checkoutIn`: pengajuan keluar terbuka
  /// menjadi selesai dengan tanggal aktual, perpanjangan yang masih
  /// menunggu dibatalkan. Riwayat lain tidak berubah.
  static Map<int, Map<String, Object?>> penutupanSaatCheckout(
    Iterable<SewaLanjutan> milikHunian, {
    required String tanggalAktual,
    required String today,
  }) => {
    for (final s in milikHunian)
      if (!s.isRenewal &&
          (s.status == SewaLanjutan.menunggu ||
              s.status == SewaLanjutan.disetujui))
        s.id: {
          'status': SewaLanjutan.tuntas,
          'keluar_aktual': tanggalAktual,
          'diputuskan_pada': today,
        }
      else if (s.isRenewal && s.isPending)
        s.id: {
          'status': SewaLanjutan.dibatalkan,
          'alasan': 'Hunian telah diakhiri oleh pemilik.',
          'diputuskan_pada': today,
        },
  };
}
