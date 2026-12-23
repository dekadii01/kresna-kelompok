import 'kamar.dart';
import 'kos.dart';

/// Baris tabel `penghuni` (model R1/R4). Penghuni adalah relasi hunian,
/// bukan role akun; `userId` menautkan akun pencari bila ada.
///
/// Kolom deposit dibaca model B5 (`DepositRecord`). Diadaptasi dari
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
    this.harga = 0,
    this.userNama,
    this.userEmail,
    this.paymentCount = 0,
    this.itemCount = 0,
    this.billCount = 0,
    this.requestCount = 0,
    this.depositRecorded = false,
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

  /// Akhir kontrak eksklusif; null untuk hunian bulanan lama/manual.
  final String? akhirSewa;
  final String? kontrakMulai;

  /// Periode `YYYY-MM` tagihan pertama.
  final String? tagihanMulai;

  /// Snapshot harga bulanan saat check-in/penambahan.
  final int? hargaSewa;

  // Kolom gabungan (join) opsional.
  final String kamarNomor;
  final int kosId;
  final String kosNama;

  /// Harga yang berlaku sekarang (tagihan terakhir yang sudah mulai,
  /// lalu snapshot, lalu harga kamar).
  final int harga;
  final String? userNama;
  final String? userEmail;
  final int paymentCount;
  final int itemCount;
  final int billCount;
  final int requestCount;
  final bool depositRecorded;

  bool get isActive => tanggalKeluar == null;
  bool get hasFixedContract => akhirSewa != null;

  /// Riwayat yang membuat data penghuni tidak boleh dihapus.
  bool get hasHistory =>
      paymentCount > 0 ||
      itemCount > 0 ||
      billCount > 0 ||
      requestCount > 0 ||
      depositRecorded;

  /// Ringkasan riwayat untuk pesan "tidak dapat dihapus".
  List<String> get historyParts => [
    if (paymentCount > 0) '$paymentCount catatan pembayaran',
    if (itemCount > 0) '$itemCount barang',
    if (billCount > 0) 'riwayat tagihan',
    if (requestCount > 0) 'riwayat pengajuan sewa',
    if (depositRecorded) 'catatan deposit',
  ];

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
    harga: (m['harga'] as int?) ?? (m['harga_sewa'] as int?) ?? 0,
    userNama: m['user_nama'] as String?,
    userEmail: m['user_email'] as String?,
    paymentCount: (m['payment_count'] as int?) ?? 0,
    itemCount: (m['item_count'] as int?) ?? 0,
    billCount: (m['bill_count'] as int?) ?? 0,
    requestCount: (m['request_count'] as int?) ?? 0,
    depositRecorded:
        ((m['deposit_diterima'] as int?) ?? 0) > 0 ||
        ((m['deposit_dikembalikan'] as int?) ?? 0) > 0,
  );
}

/// Relasi aktif akun pencari untuk Kos Saya (B8), Barang (A6) dan profil.
class TenancyDetail {
  const TenancyDetail({
    required this.penghuni,
    required this.kos,
    required this.ownerNama,
    required this.kamar,
    required this.itemCount,
    required this.unitCount,
  });
  final Penghuni penghuni;
  final Kos kos;
  final String ownerNama;
  final Kamar kamar;
  final int itemCount;
  final int unitCount;
}
