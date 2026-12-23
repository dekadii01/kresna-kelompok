import 'pengajuan.dart';

/// Deposit manual per hunian (paket B5).
///
/// Deposit terpisah dari tagihan dan pembayaran sewa: tidak masuk total
/// pembayaran, tidak dihitung sebagai pendapatan sewa, dan tidak ada
/// transfer, potongan atau refund otomatis. Pemilik mencatat total kumulatif
/// uang yang benar-benar diterima dan dikembalikan.
///
/// Diadaptasi dari `DepositRecord`/`DepositDao` pada
/// `referensi/koswata/flutter_app/lib/database/deposit_dao.dart`. Nilai
/// disimpan pada kolom `deposit_*` tabel `penghuni` (R4); lihat
/// `DepositSchema`.
class DepositStatus {
  DepositStatus._();

  static const belumDiterima = 'Belum diterima';
  static const diterimaSebagian = 'Diterima sebagian';
  static const dipegang = 'Dipegang pemilik';
  static const dikembalikanSebagian = 'Dikembalikan sebagian';
  static const dikembalikan = 'Sudah dikembalikan';
}

class DepositRecord {
  const DepositRecord({
    required this.penghuniId,
    required this.wajib,
    required this.diterima,
    required this.dikembalikan,
    this.catatan = '',
    this.nama = '',
    this.kosNama = '',
    this.kamarNomor = '',
    this.tanggalKeluar,
  });

  final int penghuniId;

  /// Deposit yang disepakati, dibekukan saat check-in.
  final int wajib;

  /// Total kumulatif yang sudah diterima pemilik.
  final int diterima;

  /// Total kumulatif yang sudah dikembalikan ke penghuni.
  final int dikembalikan;
  final String catatan;

  // Kolom gabungan untuk tampilan.
  final String nama;
  final String kosNama;
  final String kamarNomor;

  /// Riwayat deposit tetap tampil setelah penghuni keluar.
  final String? tanggalKeluar;

  bool get huniAktif => tanggalKeluar == null;

  /// Uang deposit yang masih dipegang pemilik.
  int get dipegang => diterima - dikembalikan;

  /// Kekurangan terhadap deposit yang disepakati.
  int get belumDiterima => wajib - diterima;

  String get status {
    if (diterima == 0) return DepositStatus.belumDiterima;
    if (dikembalikan == 0) {
      return diterima < wajib
          ? DepositStatus.diterimaSebagian
          : DepositStatus.dipegang;
    }
    return dikembalikan < diterima
        ? DepositStatus.dikembalikanSebagian
        : DepositStatus.dikembalikan;
  }

  factory DepositRecord.fromMap(Map<String, Object?> m) => DepositRecord(
    penghuniId: (m['penghuni_id'] as int?) ?? m['id'] as int,
    wajib: m['deposit_wajib'] as int,
    diterima: m['deposit_diterima'] as int,
    dikembalikan: m['deposit_dikembalikan'] as int,
    catatan: (m['deposit_catatan'] as String?) ?? '',
    nama: (m['nama'] as String?) ?? '',
    kosNama: (m['kos_nama'] as String?) ?? '',
    kamarNomor: (m['kamar_nomor'] as String?) ?? (m['nomor'] as String?) ?? '',
    tanggalKeluar: m['tanggal_keluar'] as String?,
  );

  /// Kolom deposit hunian baru saat check-in (B2): kesepakatan diambil dari
  /// snapshot pengajuan, belum ada uang yang tercatat diterima.
  static Map<String, Object?> kolomCheckIn(SnapshotSewa snapshot) => {
    'deposit_wajib': snapshot.deposit,
    'deposit_diterima': 0,
    'deposit_dikembalikan': 0,
  };
}

/// Kolom form catatan deposit untuk pesan validasi inline.
enum DepositField { diterima, dikembalikan, catatan }

/// Form pemilik: total kumulatif diterima/dikembalikan dan catatan.
class DepositInput {
  const DepositInput({
    required this.diterima,
    required this.dikembalikan,
    this.catatan = '',
  });

  static const maxCatatan = 300;

  final int diterima;
  final int dikembalikan;
  final String catatan;

  /// Semua pesan validasi terhadap deposit yang disepakati [wajib].
  Map<DepositField, String> errors(int wajib) {
    final result = <DepositField, String>{};
    if (diterima < 0 || diterima > wajib) {
      result[DepositField.diterima] = diterima > wajib
          ? 'Deposit diterima melebihi deposit yang disepakati.'
          : 'Isi total deposit diterima mulai Rp 0.';
    }
    if (dikembalikan < 0 || dikembalikan > diterima) {
      result[DepositField.dikembalikan] = dikembalikan > diterima
          ? 'Pengembalian tidak boleh melebihi deposit diterima.'
          : 'Isi total pengembalian mulai Rp 0.';
    }
    if (catatan.trim().length > maxCatatan) {
      result[DepositField.catatan] = 'Catatan maksimal $maxCatatan karakter.';
    }
    return result;
  }

  String? firstError(int wajib) {
    final all = errors(wajib);
    for (final field in DepositField.values) {
      if (all[field] != null) return all[field];
    }
    return null;
  }

  /// Nilai kolom `penghuni` yang diperbarui; deposit yang disepakati tidak
  /// ikut diubah.
  Map<String, Object?> toUpdate() {
    final note = catatan.trim();
    return {
      'deposit_diterima': diterima,
      'deposit_dikembalikan': dikembalikan,
      'deposit_catatan': note.isEmpty ? null : note,
    };
  }
}

/// Daftar deposit pemilik/penghuni.
class RingkasanDeposit {
  RingkasanDeposit._();

  /// Hanya hunian yang menyepakati deposit, terbaru dulu.
  static List<DepositRecord> daftar(Iterable<DepositRecord> items) =>
      items.where((d) => d.wajib > 0).toList()
        ..sort((a, b) => b.penghuniId.compareTo(a.penghuniId));

  /// Total deposit yang masih dipegang pemilik; terpisah dari pendapatan
  /// sewa (`DaftarPembayaran.total`).
  static int totalDipegang(Iterable<DepositRecord> items) =>
      items.fold(0, (sum, d) => sum + d.dipegang);
}
