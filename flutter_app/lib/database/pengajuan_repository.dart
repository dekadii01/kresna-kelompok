import '../models/pengajuan.dart';
import '../models/pengajuan_input.dart';

/// Kontrak operasi B1 yang akan diimplementasikan `PengajuanDao` (SQLite)
/// setelah R1 (database/`requireActor`), R5 (`Availability.ensureIn`) dan
/// R7 (`Clock`, exception domain) tersedia. Mencakup B1 dan B2 (check-in,
/// pembatalan pemilik, tidak datang). UI Detail Kos (A4), Kos Saya
/// (B8) dan halaman pengajuan pemilik dapat ditulis terhadap antarmuka ini.
///
/// Semua metode memeriksa aktor, role dan kepemilikan di DAO, termasuk
/// akses langsung melalui ID. Kegagalan dilempar sebagai `DataException`
/// / `AccessDenied` milik R7.
abstract interface class PengajuanRepository {
  /// Pencari mengajukan [kamarId]. Menolak bila input tidak valid, biaya
  /// berubah dari [PengajuanInput.biayaDilihat], akun masih punya pengajuan
  /// terbuka atau hunian aktif tanpa jadwal keluar disetujui, kamar tidak
  /// publik, atau periode tidak tersedia (R5). Mengembalikan ID pengajuan.
  Future<int> create(int actorId, int kamarId, PengajuanInput input);

  /// Riwayat pengajuan milik pencari, terbaru dulu.
  Future<List<Pengajuan>> mine(int actorId);

  /// Pencari membatalkan pengajuan/reservasi sebelum check-in dengan alasan.
  Future<void> cancel(int actorId, int id, {required String reason});

  /// Pengajuan pada kos milik pemilik; yang menunggu lebih dulu.
  Future<List<Pengajuan>> listForOwner(int actorId);

  /// Jumlah pengajuan menunggu untuk badge pemilik.
  Future<int> pendingCount(int actorId);

  /// Konfirmasi reservasi: hanya menahan periode, belum membuat penghuni
  /// atau tagihan. Pengajuan menunggu lain yang beririsan ditolak otomatis.
  Future<int> accept(int actorId, int id, String tanggalMasuk);

  /// Pemilik menolak pengajuan menunggu dengan alasan opsional.
  Future<void> reject(int actorId, int id, {String? alasan});

  /// B2: check-in reservasi milik kos pemilik. Divalidasi dengan
  /// `CheckIn.cek`, memeriksa ulang periode lewat R5, lalu dalam satu
  /// transaksi membuat penghuni (`CheckIn.barisPenghuni`), mengisi
  /// `pengajuan.penghuni_id` dan membuat `CheckIn.tagihanAwal`.
  /// Mengembalikan ID penghuni baru.
  Future<int> checkIn(int actorId, int id);

  /// B2: pemilik membatalkan reservasi sebelum check-in atau mencatat tidak
  /// datang ([noShow]) dengan alasan wajib (`Pembatalan.cekOlehPemilik`).
  Future<void> cancelByOwner(
    int actorId,
    int id, {
    required String reason,
    bool noShow = false,
  });
}
