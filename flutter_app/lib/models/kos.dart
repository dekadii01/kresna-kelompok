import 'kamar.dart';

/// Baris tabel `kos` (model dasar R1).
///
/// Proyeksi gabungan untuk pencarian/pemilik/admin (`KosListing`,
/// `OwnedKos`, `AdminKos`) ditambahkan R2/R6 di atas model ini.
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/kos.dart`.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.nama,
    required this.alamat,
    required this.kota,
    required this.jenis,
    required this.noWa,
    required this.latitude,
    required this.longitude,
    required this.dibuatPada,
    this.fotoPath,
    this.deskripsi,
    this.luasKamar,
  });

  final int id;
  final int ownerId;
  final String nama;
  final String alamat;

  /// Kabupaten/kota Bali (`Ref.baliRegions`).
  final String kota;

  /// Putra / Putri / Campur
  final String jenis;
  final String noWa;

  /// `asset:<kunci>` untuk foto seed, path absolut untuk foto unggahan,
  /// null untuk placeholder.
  final String? fotoPath;
  final double latitude;
  final double longitude;
  final String? deskripsi;
  final int? luasKamar;
  final String dibuatPada;

  /// Nama area dari alamat (`Jl. X, Renon, Denpasar` → `Renon`).
  String? get areaLabel {
    final parts = alamat
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2 && parts.last.toLowerCase() == kota.toLowerCase()) {
      final area = parts[parts.length - 2];
      if (!area.toLowerCase().startsWith('jl')) return area;
    }
    return null;
  }

  /// `Renon, Denpasar` atau `Denpasar, Bali`.
  String get locationLabel =>
      areaLabel != null ? '$areaLabel, $kota' : '$kota, Bali';

  String get description => (deskripsi == null || deskripsi!.trim().isEmpty)
      ? 'Informasi kamar akan ditambahkan oleh pengelola.'
      : deskripsi!.trim();

  factory Kos.fromMap(Map<String, Object?> m) => Kos(
    id: m['id'] as int,
    ownerId: m['owner_id'] as int,
    nama: m['nama'] as String,
    alamat: m['alamat'] as String,
    kota: m['kota'] as String,
    jenis: m['jenis'] as String,
    noWa: m['no_wa'] as String,
    fotoPath: m['foto_path'] as String?,
    latitude: (m['latitude'] as num).toDouble(),
    longitude: (m['longitude'] as num).toDouble(),
    deskripsi: m['deskripsi'] as String?,
    luasKamar: m['luas_kamar'] as int?,
    dibuatPada: m['dibuat_pada'] as String,
  );
}

/// Kos untuk publik/pencari (R2): kamar tersedia pada periode query dan
/// rating terhitung. Dipetakan A3 ke `SearchListing` tanpa model kedua.
class KosListing {
  const KosListing({
    required this.kos,
    required this.ownerNama,
    required this.emptyRooms,
    required this.totalRooms,
    required this.isPublic,
    this.ratingAvg,
    this.reviewCount = 0,
  });

  final Kos kos;
  final String ownerNama;

  /// Kamar tersedia (kosong sekarang, atau bebas pada periode bila diminta).
  final List<Kamar> emptyRooms;
  final int totalRooms;
  final double? ratingAvg;
  final int reviewCount;

  /// Pemilik aktif dan terverifikasi.
  final bool isPublic;

  bool get hasEmptyRoom => emptyRooms.isNotEmpty;

  /// Tampil di pencarian: pemilik aktif + terverifikasi + ada kamar tersedia.
  bool get isSearchable => isPublic && hasEmptyRoom;

  int? get minPrice => emptyRooms.isEmpty
      ? null
      : emptyRooms.map((r) => r.harga).reduce((a, b) => a < b ? a : b);
}

/// Kos milik pemilik dengan hitungan kamar tanpa duplikasi (R5).
class OwnedKos {
  const OwnedKos({
    required this.kos,
    required this.totalRooms,
    required this.occupiedRooms,
    this.reservedRooms = 0,
  });
  final Kos kos;
  final int totalRooms;
  final int occupiedRooms;
  final int reservedRooms;
  int get emptyRooms => totalRooms - occupiedRooms - reservedRooms;
}
