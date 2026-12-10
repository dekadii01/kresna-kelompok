import 'kalender_sewa.dart';
import 'pengajuan.dart';

/// Kolom form pengajuan untuk pesan validasi inline.
enum PengajuanField { nama, noHp, asal, rencanaMasuk, durasi, catatan, biaya }

/// Data form pengajuan sewa dari pencari (paket B1).
///
/// Diadaptasi dari `PengajuanInput` pada
/// `referensi/koswata/flutter_app/lib/database/pengajuan_dao.dart`.
/// Perbedaannya: snapshot biaya yang dilihat pencari wajib dibawa sehingga
/// pengajuan ditolak bila harga/biaya kamar berubah ketika form terbuka.
///
/// Batas teks/nomor mengikuti constraint tabel `pengajuan`. Setelah
/// validator bersama R7 (`V.requiredText`, `V.phone`) tersedia, pesan dan
/// normalisasi di sini diarahkan ke validator tersebut.
class PengajuanInput {
  const PengajuanInput({
    required this.nama,
    required this.noHp,
    required this.asal,
    required this.rencanaMasuk,
    required this.biayaDilihat,
    this.durasiBulan = 1,
    this.catatan,
  });

  static const durasiMin = 1;
  static const durasiMax = 12;
  static const batasHariMasuk = 90;
  static const maxNama = 80;
  static const maxAsal = 80;
  static const maxCatatan = 300;

  final String nama;
  final String noHp;
  final String asal;
  final String rencanaMasuk;
  final int durasiBulan;
  final String? catatan;

  /// Harga dan biaya yang ditampilkan kepada pencari sebelum mengirim.
  final SnapshotSewa biayaDilihat;

  /// Akhir sewa otomatis (eksklusif) dari tanggal masuk + durasi.
  String akhirSewa(KalenderSewa kalender) =>
      kalender.addMonths(rencanaMasuk, durasiBulan);

  /// Tanggal terakhir yang boleh dipilih sebagai rencana masuk.
  static String tanggalTerakhir(KalenderSewa kalender) =>
      kalender.addDays(kalender.today(), batasHariMasuk);

  static String? validateNama(String? value) =>
      _requiredText(value, 'Nama lengkap', maxNama);

  static String? validateAsal(String? value) =>
      _requiredText(value, 'Asal', maxAsal);

  /// Nomor HP: angka dan pemisah umum, 10–14 digit setelah dinormalisasi.
  static String? validateNoHp(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return 'Nomor HP wajib diisi.';
    if (!RegExp(r'^\+?[\d\s().-]+$').hasMatch(raw) ||
        !RegExp(r'^\d{10,14}$').hasMatch(normalizePhone(raw))) {
      return 'Isi Nomor HP yang valid, 10–14 digit.';
    }
    return null;
  }

  /// Rencana masuk: hari ini sampai 90 hari ke depan (WITA).
  static String? validateTanggal(String? value, KalenderSewa kalender) {
    if (!kalender.isDate(value)) return 'Pilih rencana tanggal masuk.';
    if (value!.compareTo(kalender.today()) < 0) {
      return 'Rencana masuk tidak boleh sebelum hari ini.';
    }
    if (value.compareTo(tanggalTerakhir(kalender)) > 0) {
      return 'Rencana masuk maksimal $batasHariMasuk hari dari hari ini.';
    }
    return null;
  }

  static String? validateDurasi(int? value) =>
      value == null || value < durasiMin || value > durasiMax
      ? 'Durasi sewa harus $durasiMin–$durasiMax bulan.'
      : null;

  static String? validateCatatan(String? value) =>
      (value ?? '').trim().length > maxCatatan
      ? 'Catatan maksimal $maxCatatan karakter.'
      : null;

  /// Biaya yang dilihat harus sama dengan biaya kamar terkini.
  static String? validateBiaya(SnapshotSewa dilihat, SnapshotSewa terkini) {
    final invalid = terkini.validate();
    if (invalid != null) return invalid;
    if (dilihat != terkini) {
      return 'Harga atau rincian biaya berubah. Tutup form dan muat ulang '
          'detail kamar sebelum mengajukan.';
    }
    return null;
  }

  /// Menghapus spasi, tanda hubung, titik, kurung, dan `+`.
  static String normalizePhone(String value) =>
      value.replaceAll(RegExp(r'[\s().+-]'), '');

  /// Semua pesan validasi per kolom; kosong bila input valid.
  /// [biayaTerkini] diisi DAO dari data kamar saat pengajuan disimpan.
  Map<PengajuanField, String> errors(
    KalenderSewa kalender, {
    SnapshotSewa? biayaTerkini,
  }) {
    final result = <PengajuanField, String>{};
    void put(PengajuanField field, String? error) {
      if (error != null) result[field] = error;
    }

    put(PengajuanField.nama, validateNama(nama));
    put(PengajuanField.noHp, validateNoHp(noHp));
    put(PengajuanField.asal, validateAsal(asal));
    put(PengajuanField.rencanaMasuk, validateTanggal(rencanaMasuk, kalender));
    put(PengajuanField.durasi, validateDurasi(durasiBulan));
    put(PengajuanField.catatan, validateCatatan(catatan));
    put(
      PengajuanField.biaya,
      biayaTerkini == null
          ? biayaDilihat.validate()
          : validateBiaya(biayaDilihat, biayaTerkini),
    );
    return result;
  }

  /// Pesan pertama sesuai urutan form, atau null bila valid.
  String? firstError(KalenderSewa kalender, {SnapshotSewa? biayaTerkini}) {
    final all = errors(kalender, biayaTerkini: biayaTerkini);
    for (final field in PengajuanField.values) {
      if (all[field] != null) return all[field];
    }
    return null;
  }

  /// Baris `pengajuan` baru berstatus menunggu dengan snapshot biaya.
  /// Hanya dipanggil setelah [errors] kosong dan aturan aktor/ketersediaan
  /// diperiksa di DAO.
  Map<String, Object?> toRow({
    required int userId,
    required int kamarId,
    required KalenderSewa kalender,
  }) {
    final note = (catatan ?? '').trim();
    return {
      'user_id': userId,
      'kamar_id': kamarId,
      'nama': nama.trim(),
      'no_hp': normalizePhone(noHp.trim()),
      'asal': asal.trim(),
      'rencana_masuk': rencanaMasuk,
      'durasi_bulan': durasiBulan,
      'akhir_sewa': akhirSewa(kalender),
      ...biayaDilihat.toMap(),
      'catatan': note.isEmpty ? null : note,
      'status': PengajuanStatus.menunggu,
      'dibuat_pada': kalender.today(),
    };
  }

  /// Satu pengajuan/reservasi terbuka per akun.
  static String? cekPengajuanTerbuka(Iterable<Pengajuan> milikAkun) =>
      milikAkun.any((p) => p.isOpen)
      ? 'Kamu masih punya pengajuan atau reservasi aktif. '
            'Batalkan dulu dari Kos Saya.'
      : null;

  static String? _requiredText(String? value, String label, int max) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return '$label wajib diisi.';
    if (text.length > max) return '$label maksimal $max karakter.';
    return null;
  }
}
