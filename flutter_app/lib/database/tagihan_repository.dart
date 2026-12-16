import '../models/tagihan.dart';

/// Kontrak operasi B4 yang akan diimplementasikan `TagihanDao` (SQLite)
/// setelah R1 (database/`requireActor`), R4 (penghuni) dan R7 (`Clock`)
/// tersedia. Pembuatan tagihan kontrak terjadi di dalam transaksi check-in
/// (B2) dan persetujuan perpanjangan (B6) memakai `JadwalTagihan.kontrak`.
///
/// Akses diperiksa di DAO: pencari hanya melihat tagihan huniannya sendiri,
/// pemilik hanya tagihan pada kos miliknya, termasuk riwayat setelah keluar.
abstract interface class TagihanRepository {
  /// Tagihan sesuai aktor, terbaru dulu. [owner] memilih scope pemilik;
  /// [bulan] (`YYYY-MM`) membatasi satu periode. Status dihitung dengan
  /// `Tagihan.statusPada(Clock.today())`.
  Future<List<Tagihan>> list(int actorId, {bool owner = false, String? bulan});

  /// Belum Bayar pemilik: tagihan bulan berjalan milik penghuni aktif dengan
  /// sisa > 0, termasuk pembayaran sebagian (`RingkasanTagihan.belumBayar`).
  Future<List<Tagihan>> belumBayar(int actorId, {int? kosId});
}
