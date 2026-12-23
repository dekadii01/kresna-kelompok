import '../models/pembayaran.dart';

/// Kontrak operasi B3 yang akan diimplementasikan `PembayaranDao` (SQLite)
/// setelah R1 (database/`requireActor`), R4 (penghuni) dan R7 (`Clock`,
/// exception domain) tersedia.
///
/// Semua operasi hanya untuk pemilik dan dibatasi kos miliknya, termasuk
/// akses langsung melalui ID. Mutasi memvalidasi `PembayaranInput` terhadap
/// tagihan B4 di dalam transaksi yang sama, lalu memicu pembaruan daftar
/// Tagihan, Belum Bayar dan dashboard.
abstract interface class PembayaranRepository {
  /// Pembayaran pada kos milik pemilik, filter kos dan bulan opsional.
  Future<List<Pembayaran>> listForOwner(
    int actorId, {
    int? kosId,
    String? bulan,
  });

  /// Satu catatan milik pemilik; `AccessDenied` bila bukan miliknya.
  Future<Pembayaran> getOwned(int actorId, int id);

  /// Catat total pembayaran pertama untuk penghuni/periode.
  Future<int> create(int actorId, PembayaranInput input);

  /// Ubah total (cicilan) atau koreksi catatan; snapshot kamar dipertahankan
  /// bila penghuninya sama.
  Future<void> update(int actorId, int id, PembayaranInput input);

  /// Hapus catatan setelah konfirmasi; tagihan periode itu kembali bersisa.
  Future<void> delete(int actorId, int id);

  /// Pemeriksaan dini duplikat untuk form.
  Future<bool> exists(
    int actorId,
    int penghuniId,
    String bulan, {
    int? exceptId,
  });
}
