import 'deposit.dart';
import 'pembayaran.dart';
import 'pengajuan.dart';
import 'sewa_lanjutan.dart';
import 'tagihan.dart';

/// Ringkasan dashboard pemilik (paket B8) untuk bulan berjalan.
///
/// Diadaptasi dari `OwnerDashboard` dan `PembayaranDao.dashboard` pada
/// `referensi/koswata/flutter_app/lib/`. Angka keuangan dihitung dari model
/// B3/B4/B5 yang sama dengan halaman Pembayaran, Tagihan dan Deposit, bukan
/// salinan data kedua. Jumlah kos/kamar/reservasi dibaca dari query R2/R3/R5.
class DashboardPemilik {
  const DashboardPemilik({
    required this.bulan,
    required this.kosCount,
    required this.totalRooms,
    required this.activeResidents,
    required this.reservedRooms,
    required this.paidTotal,
    required this.unpaidCount,
    required this.unpaidTotal,
    this.pendingRequests = 0,
    this.openChanges = 0,
    this.depositDipegang = 0,
  });

  /// Bulan berjalan `YYYY-MM` (WITA).
  final String bulan;
  final int kosCount;
  final int totalRooms;
  final int activeResidents;

  /// Kamar kosong aktual yang sudah direservasi (dihitung R5 tanpa duplikasi).
  final int reservedRooms;

  /// Pembayaran sewa diterima untuk periode bulan berjalan.
  final int paidTotal;

  /// Penghuni aktif dengan sisa tagihan bulan berjalan.
  final int unpaidCount;
  final int unpaidTotal;

  /// Pengajuan sewa yang menunggu keputusan.
  final int pendingRequests;

  /// Pengajuan kelanjutan sewa yang perlu ditindaklanjuti.
  final int openChanges;

  /// Deposit yang masih dipegang; bukan pendapatan sewa.
  final int depositDipegang;

  /// Satu kamar maksimal satu penghuni aktif.
  int get occupiedRooms => activeResidents;

  /// Tidak pernah negatif walau data hitungan sementara tidak konsisten.
  int get emptyRooms {
    final value = totalRooms - occupiedRooms - reservedRooms;
    return value < 0 ? 0 : value;
  }

  /// Persentase kamar terisi, dibulatkan.
  int get occupancyRate =>
      totalRooms == 0 ? 0 : (occupiedRooms * 100 / totalRooms).round();

  String get unpaidLabel => unpaidCount > 0
      ? '$unpaidCount penghuni belum bayar'
      : 'Semua pembayaran tercatat';

  factory DashboardPemilik.hitung({
    required String bulan,
    required int kosCount,
    required int totalRooms,
    required int activeResidents,
    required int reservedRooms,
    required Iterable<Pembayaran> pembayaran,
    required Iterable<Tagihan> tagihan,
    Iterable<Pengajuan> pengajuan = const [],
    Iterable<SewaLanjutan> kelanjutan = const [],
    Iterable<DepositRecord> deposit = const [],
  }) {
    final belumBayar = RingkasanTagihan.belumBayar(tagihan, bulan);
    return DashboardPemilik(
      bulan: bulan,
      kosCount: kosCount,
      totalRooms: totalRooms,
      activeResidents: activeResidents,
      reservedRooms: reservedRooms,
      paidTotal: DaftarPembayaran.total(
        pembayaran.where((p) => p.bulan == bulan),
      ),
      unpaidCount: belumBayar.map((t) => t.penghuniId).toSet().length,
      unpaidTotal: RingkasanTagihan.totalSisa(belumBayar),
      pendingRequests: pengajuan.where((p) => p.isPending).length,
      openChanges: kelanjutan.where((s) => s.isOpen).length,
      depositDipegang: RingkasanDeposit.totalDipegang(deposit),
    );
  }
}
