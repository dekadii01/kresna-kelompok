import 'search.dart';
import '../utils/formatters.dart';

/// Proyeksi detail publik R2/R3/R5, tanpa model/tabel bisnis baru.
class DetailKos extends SearchKos {
  const DetailKos({
    required super.id,
    required super.nama,
    required super.alamat,
    required super.kota,
    required super.jenis,
    super.fotoPath,
    super.luasKamar,
    required this.ownerId,
    required this.noWa,
    required this.latitude,
    required this.longitude,
    this.deskripsi,
  });
  final int ownerId;
  final String noWa;
  final double latitude, longitude;
  final String? deskripsi;
  String get description => (deskripsi == null || deskripsi!.trim().isEmpty)
      ? 'Informasi kamar akan ditambahkan oleh pengelola.'
      : deskripsi!.trim();
}

/// Snapshot tampilan biaya dari R3; tidak mencatat tagihan/deposit/pembayaran.
class DetailCosts {
  DetailCosts({
    required this.deposit,
    required this.listrik,
    required this.air,
  }) {
    if (deposit < 0 ||
        deposit > 1000000000 ||
        !options.contains(listrik) ||
        !options.contains(air)) {
      throw ArgumentError('Snapshot biaya tidak valid.');
    }
  }
  final int deposit;
  final String listrik, air;
  static const options = ['termasuk', 'terpisah', 'konfirmasi'];
  static String label(String value) => switch (value) {
    'termasuk' => 'Termasuk sewa',
    'terpisah' => 'Ditagih terpisah',
    _ => 'Konfirmasi ke pemilik',
  };
  String summary(int monthly, int months) =>
      'Sewa $months bulan: ${Fmt.rupiah(monthly * months)}\n'
      'Deposit sekali: ${Fmt.rupiah(deposit)}\n'
      'Total dasar + deposit: ${Fmt.rupiah(monthly * months + deposit)}\n'
      'Listrik: ${label(listrik)}\nAir: ${label(air)}\n'
      'Utilitas terpisah mengikuti pemakaian/kesepakatan dan belum masuk total. '
      'Deposit dicatat dan dikembalikan manual oleh pemilik.';
}

class DetailRoom extends SearchRoom {
  DetailRoom({
    required super.id,
    required super.harga,
    required super.fasilitas,
    required this.kosId,
    required this.nomor,
    required this.tipe,
    required this.biaya,
  }) {
    if (harga < 1 || harga > 1000000000) {
      throw ArgumentError('Harga kamar tidak valid.');
    }
  }
  final int kosId;
  final String nomor, tipe;
  final DetailCosts biaya;
}

class DetailListing extends SearchListing {
  DetailListing({
    required DetailKos kos,
    required List<DetailRoom> emptyRooms,
    required super.isPublic,
    required this.ownerNama,
    required this.totalRooms,
    super.ratingAvg,
    super.reviewCount,
  }) : super(kos: kos, emptyRooms: emptyRooms);
  @override
  DetailKos get kos => super.kos as DetailKos;
  @override
  List<DetailRoom> get emptyRooms => super.emptyRooms.cast<DetailRoom>();
  final String ownerNama;
  final int totalRooms;
  Set<String> get allFacilities => {
    for (final room in emptyRooms) ...room.fasilitas,
  };
}

class DetailReview {
  const DetailReview({
    required this.id,
    required this.userId,
    required this.kosId,
    required this.rating,
    required this.komentar,
    required this.dibuatPada,
    required this.userNama,
  });
  final int id, userId, kosId, rating;
  final String komentar, dibuatPada, userNama;
}

/// Nilai yang dilihat pengguna diteruskan utuh ke form B1. B1 wajib memuat
/// ulang penawaran dan memvalidasi snapshot/transaksi ketika form dikirim.
class RentalSelection {
  const RentalSelection({
    required this.kos,
    required this.room,
    required this.start,
    required this.end,
    required this.months,
  });
  final DetailKos kos;
  final DetailRoom room;
  final String start, end;
  final int months;
}

class DetailUnavailable implements Exception {
  const DetailUnavailable([
    this.message = 'Kos ini tidak tersedia untuk dilihat.',
  ]);
  final String message;
}
