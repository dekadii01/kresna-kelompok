/// Baris tabel `penghuni` (model dasar R1). Penghuni adalah relasi hunian,
/// bukan role akun; `userId` menautkan akun pencari bila ada.
///
/// Kolom deposit dibaca model B5 (`DepositRecord`); `Tenancy`/
/// `TenancyDetail` ditambahkan R4. Diadaptasi dari
/// `referensi/koswata/flutter_app/lib/models/penghuni.dart`.
class Penghuni {
  const Penghuni({
    required this.id,
    required this.kamarId,
    required this.nama,
    required this.noHp,
    required this.asal,
    required this.tanggalMasuk,
    this.userId,
    this.tanggalKeluar,
    this.akhirSewa,
    this.kontrakMulai,
    this.tagihanMulai,
    this.hargaSewa,
    this.kamarNomor = '',
    this.kosId = 0,
    this.kosNama = '',
    this.userNama,
    this.userEmail,
  });

  final int id;
  final int kamarId;
  final int? userId;
  final String nama;
  final String noHp;
  final String asal;
  final String tanggalMasuk;

  /// Tanggal check-out aktual; null selama hunian aktif.
  final String? tanggalKeluar;

  /// Akhir kontrak eksklusif; null untuk hunian bulanan lama.
  final String? akhirSewa;
  final String? kontrakMulai;

  /// Periode `YYYY-MM` tagihan pertama.
  final String? tagihanMulai;

  /// Snapshot harga bulanan saat check-in.
  final int? hargaSewa;

  // Kolom gabungan (join) opsional.
  final String kamarNomor;
  final int kosId;
  final String kosNama;
  final String? userNama;
  final String? userEmail;

  bool get isActive => tanggalKeluar == null;

  factory Penghuni.fromMap(Map<String, Object?> m) => Penghuni(
    id: m['id'] as int,
    kamarId: m['kamar_id'] as int,
    userId: m['user_id'] as int?,
    nama: m['nama'] as String,
    noHp: m['no_hp'] as String,
    asal: m['asal'] as String,
    tanggalMasuk: m['tanggal_masuk'] as String,
    tanggalKeluar: m['tanggal_keluar'] as String?,
    akhirSewa: m['akhir_sewa'] as String?,
    kontrakMulai: m['kontrak_mulai'] as String?,
    tagihanMulai: m['tagihan_mulai'] as String?,
    hargaSewa: m['harga_sewa'] as int?,
    kamarNomor: (m['kamar_nomor'] as String?) ?? '',
    kosId: (m['kos_id'] as int?) ?? 0,
    kosNama: (m['kos_nama'] as String?) ?? '',
    userNama: m['user_nama'] as String?,
    userEmail: m['user_email'] as String?,
  );
}
