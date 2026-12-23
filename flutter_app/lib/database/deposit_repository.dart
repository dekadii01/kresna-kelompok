import '../models/deposit.dart';

/// Kontrak operasi B5 yang akan diimplementasikan `DepositDao` (SQLite)
/// setelah R1 (database/`requireActor`), R4 (tabel `penghuni` dengan kolom
/// `DepositSchema.columns`) dan R7 (exception domain) tersedia.
abstract interface class DepositRepository {
  /// Deposit hunian dengan kesepakatan > 0, termasuk yang sudah keluar.
  /// Pencari hanya melihat hunian akunnya (baca saja); pemilik hanya hunian
  /// pada kos miliknya.
  Future<List<DepositRecord>> list(int actorId, {bool owner = false});

  /// Pemilik mencatat total kumulatif diterima/dikembalikan dan catatan.
  /// Divalidasi dengan `DepositInput.errors(wajib)` di dalam transaksi;
  /// `AccessDenied` bila hunian bukan pada kos milik pemilik.
  Future<void> update(int actorId, int penghuniId, DepositInput input);
}
