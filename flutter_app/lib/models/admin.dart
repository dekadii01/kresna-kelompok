import 'kos.dart';

/// Ringkasan Super Admin (R6). Dihitung dari SQLite saat dibuka.
class AdminStats {
  const AdminStats({
    required this.total,
    required this.pencari,
    required this.pemilik,
    required this.admin,
    required this.active,
    required this.kos,
    required this.approvedOwners,
    required this.pendingOwners,
  });
  final int total;
  final int pencari;
  final int pemilik;
  final int admin;
  final int active;
  final int kos;
  final int approvedOwners;
  final int pendingOwners;
}

/// Kos untuk Super Admin dengan status tampil di pencarian.
class AdminKos {
  const AdminKos({
    required this.kos,
    required this.owner,
    required this.ownerActive,
    required this.ownerVerification,
    required this.totalRooms,
    required this.emptyRooms,
    required this.reviewCount,
    this.ratingAvg,
  });
  final Kos kos;
  final String owner;
  final bool ownerActive;
  final String? ownerVerification;
  final int totalRooms;

  /// Kamar kosong dan tidak direservasi saat ini (R5).
  final int emptyRooms;
  final int reviewCount;
  final double? ratingAvg;

  /// Sama dengan aturan `KosListing.isSearchable` tanpa periode.
  bool get visible =>
      ownerActive && ownerVerification == 'approved' && emptyRooms > 0;

  String get visibilityReason {
    if (visible) return 'Tampil di pencarian';
    if (!ownerActive) return 'Akun pemilik nonaktif';
    if (ownerVerification != 'approved') {
      return 'Verifikasi pemilik belum disetujui';
    }
    return 'Belum ada kamar kosong';
  }
}
