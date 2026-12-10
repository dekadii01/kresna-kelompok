import '../models/pengajuan_keluar.dart';
import '../models/perpanjangan.dart';
import '../models/sewa_lanjutan.dart';

/// Kontrak operasi kelanjutan sewa yang akan diimplementasikan
/// `SewaLanjutanDao` setelah R1, R4 (hunian/`checkoutIn`), R5
/// (`Availability.ensureIn` dengan `exceptResident`) dan R7 tersedia.
///
/// Mencakup perpanjangan (B6) dan pengajuan keluar (B7).
abstract interface class SewaLanjutanRepository {
  /// Penghuni aktif mengajukan perpanjangan atas huniannya sendiri.
  /// Menolak bila periode/harga berubah dari `penawaranDilihat`, masih ada
  /// pengajuan terbuka, atau periode tambahan bentrok (R5).
  Future<int> requestRenewal(
    int actorId,
    int penghuniId,
    PerpanjanganInput input,
  );

  /// Pencari: pengajuan akunnya. Pemilik: pengajuan pada kos miliknya
  /// (filter [kosId] opsional); yang terbuka lebih dulu.
  Future<List<SewaLanjutan>> list(
    int actorId, {
    bool owner = false,
    int? kosId,
  });

  /// Penghuni aktif mengajukan rencana keluar atas huniannya sendiri.
  /// Divalidasi dengan `PengajuanKeluarInput.errors(akhirKontrak:)`; menolak
  /// bila masih ada pengajuan terbuka.
  Future<int> requestExit(
    int actorId,
    int penghuniId,
    PengajuanKeluarInput input,
  );

  /// Pencari membatalkan pengajuan terbuka miliknya. Rencana keluar yang
  /// sudah disetujui hanya dapat ditarik bila tidak ada reservasi yang
  /// bergantung padanya (`RencanaKeluar.cekBolehDitarik`).
  Future<void> cancel(int actorId, int id);

  /// Pemilik memutuskan dengan alasan (wajib saat menolak). Persetujuan
  /// perpanjangan memeriksa konflik ulang lalu, dalam satu transaksi,
  /// memperbarui `penghuni.akhir_sewa` dan membuat tagihan tambahan.
  Future<void> decide(
    int actorId,
    int id, {
    required bool approve,
    String reason = '',
  });

  /// Pemilik mengonfirmasi check-out aktual dari rencana keluar yang
  /// disetujui. Memanggil `checkoutIn` R4 di transaksi yang sama (tanpa
  /// transaksi bersarang); `checkoutIn` menerapkan
  /// `RencanaKeluar.penutupanSaatCheckout` dan
  /// `JadwalTagihan.dihapusSaatCheckout`.
  Future<void> confirmCheckout(int actorId, int id, String tanggalAktual);
}
