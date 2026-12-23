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
