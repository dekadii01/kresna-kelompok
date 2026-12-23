import 'jadwal_tagihan.dart';
import 'kalender_sewa.dart';
import 'sewa_lanjutan.dart';

/// Penawaran perpanjangan yang ditampilkan kepada penghuni (paket B6).
///
/// Periode tambahan dimulai tepat pada akhir kontrak. Hunian bulanan lama
/// tanpa akhir kontrak dijadikan kontrak mulai tanggal 1 bulan depan.
/// Harga mengikuti harga kamar terbaru dan dikunci saat pengajuan dikirim.
///
/// Diadaptasi dari `SewaLanjutanDao.renewalStart/requestRenewal/decide` pada
/// `referensi/koswata/flutter_app/lib/database/sewa_lanjutan_dao.dart`.
class PenawaranPerpanjangan {
  const PenawaranPerpanjangan({required this.mulai, required this.harga});

  final String mulai;
  final int harga;

  factory PenawaranPerpanjangan.dari(
    KalenderSewa kalender, {
    required String? akhirSewa,
    required int hargaKamar,
  }) => PenawaranPerpanjangan(
    mulai:
        akhirSewa ??
        kalender.addMonths('${kalender.today().substring(0, 7)}-01', 1),
    harga: hargaKamar,
  );

  String selesai(KalenderSewa kalender, int durasi) =>
      kalender.addMonths(mulai, durasi);

  @override
  bool operator ==(Object other) =>
      other is PenawaranPerpanjangan &&
      other.mulai == mulai &&
      other.harga == harga;

  @override
  int get hashCode => Object.hash(mulai, harga);
}

/// Kolom form perpanjangan untuk pesan validasi inline.
enum PerpanjanganField { durasi, catatan, periode }

/// Form perpanjangan dari penghuni aktif.
class PerpanjanganInput {
  const PerpanjanganInput({
    required this.durasi,
    required this.penawaranDilihat,
    this.catatan = '',
  });

  static const durasiMin = 1;
  static const durasiMax = 12;

  final int durasi;
  final String catatan;

  /// Periode dan harga yang dilihat penghuni sebelum mengirim.
  final PenawaranPerpanjangan penawaranDilihat;

  static String? validateDurasi(int? value) =>
      value == null || value < durasiMin || value > durasiMax
      ? 'Durasi perpanjangan harus $durasiMin–$durasiMax bulan.'
      : null;

  /// Semua pesan validasi. [penawaranTerkini] dihitung DAO dari hunian dan
  /// kamar saat pengajuan disimpan; konflik jadwal diperiksa R5.
  Map<PerpanjanganField, String> errors(
    KalenderSewa kalender, {
    PenawaranPerpanjangan? penawaranTerkini,
  }) {
    final result = <PerpanjanganField, String>{};
    final durasiError = validateDurasi(durasi);
    if (durasiError != null) result[PerpanjanganField.durasi] = durasiError;
    final catatanError = SewaLanjutan.validateCatatan(catatan);
    if (catatanError != null) result[PerpanjanganField.catatan] = catatanError;
    if (penawaranDilihat.mulai.compareTo(kalender.today()) <= 0) {
      result[PerpanjanganField.periode] =
          'Masa kontrak sudah berakhir. Hubungi pemilik untuk menyelesaikan '
          'hunian dan membuat sewa baru.';
    } else if (penawaranTerkini != null &&
        penawaranTerkini != penawaranDilihat) {
      result[PerpanjanganField.periode] =
          'Periode atau harga berubah. Buka ulang form untuk melihat '
          'penawaran terbaru.';
    }
    return result;
  }

  String? firstError(
    KalenderSewa kalender, {
    PenawaranPerpanjangan? penawaranTerkini,
  }) {
    final all = errors(kalender, penawaranTerkini: penawaranTerkini);
    for (final field in PerpanjanganField.values) {
      if (all[field] != null) return all[field];
    }
    return null;
  }

  /// Baris `sewa_lanjutan` berstatus menunggu dengan harga terkunci.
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
      'jenis': SewaLanjutan.perpanjangan,
      'status': SewaLanjutan.menunggu,
      'mulai': penawaranDilihat.mulai,
      'selesai': penawaranDilihat.selesai(kalender, durasi),
      'durasi': durasi,
      'harga': penawaranDilihat.harga,
      'catatan': note.isEmpty ? null : note,
      'dibuat_pada': kalender.today(),
    };
  }
}

/// Keputusan pemilik atas pengajuan kelanjutan sewa.
class KeputusanPerpanjangan {
  KeputusanPerpanjangan._();

  /// Pemeriksaan sebelum keputusan disimpan. Persetujuan perpanjangan
  /// mensyaratkan periode tambahan masih tepat pada akhir kontrak terkini
  /// ([mulaiTerkini]) dan belum dimulai. Konflik jadwal diperiksa ulang R5.
  static String? cek(
    SewaLanjutan item, {
    required bool approve,
    required String alasan,
    required String today,
    required String mulaiTerkini,
    bool penghuniKeluar = false,
  }) {
    final alasanError = SewaLanjutan.validateAlasan(alasan, approve: approve);
    if (alasanError != null) return alasanError;
    if (!item.isPending) return 'Pengajuan sudah diputuskan.';
    if (penghuniKeluar) return 'Penghuni sudah keluar.';
    if (approve &&
        item.isRenewal &&
        (mulaiTerkini != item.mulai || item.mulai.compareTo(today) <= 0)) {
      return 'Periode kontrak berubah atau telah berakhir. Tolak pengajuan ini '
          'dan minta pengajuan baru.';
    }
    return null;
  }

  /// Tagihan tambahan dengan harga terkunci, dibuat atomik bersama
  /// perubahan akhir kontrak. Ditolak bila menimpa bulan yang sudah punya
  /// tagihan sehingga tagihan lama tidak berubah; deposit tidak ditagih lagi.
  /// Bentrok dilempar sebagai [StateError] berpesan Indonesia; DAO
  /// menerjemahkannya menjadi `DataException` dan membatalkan transaksi.
  static List<PeriodeTagihan> tagihanTambahan(
    SewaLanjutan item,
    KalenderSewa kalender, {
    required String kamarNomor,
    required Iterable<String> bulanTercatat,
  }) {
    if (!item.isRenewal) {
      throw ArgumentError.value(item.jenis, 'jenis', 'bukan perpanjangan');
    }
    final baru = JadwalTagihan.kontrak(
      kalender,
      mulai: item.mulai,
      durasi: item.durasi,
      harga: item.harga,
      kamarNomor: kamarNomor,
    );
    final bentrok = JadwalTagihan.cekBentrok(bulanTercatat, baru);
    if (bentrok != null) throw StateError(bentrok);
    return baru;
  }
}
