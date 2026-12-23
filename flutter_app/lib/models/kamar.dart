import 'biaya_sewa.dart';

/// Baris tabel `kamar` (model dasar R1) dengan kolom status terhitung
/// opsional dari query R3/R5. Status **tidak disimpan** di tabel.
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/kamar.dart`.
class Kamar {
  const Kamar({
    required this.id,
    required this.kosId,
    required this.nomor,
    required this.tipe,
    required this.harga,
    required this.fasilitas,
    this.biaya = const BiayaSewa(),
    this.kosNama = '',
    this.activePenghuniId,
    this.activePenghuniNama,
    this.everOccupied = false,
    this.reserved = false,
  });

  /// ID stabil; tidak berubah ketika nomor kamar diedit.
  final int id;
  final int kosId;
  final String nomor;
  final String tipe;
  final int harga;
  final List<String> fasilitas;
  final BiayaSewa biaya;

  // Kolom gabungan (join) opsional.
  final String kosNama;
  final int? activePenghuniId;
  final String? activePenghuniNama;
  final bool everOccupied;
  final bool reserved;

  bool get occupied => activePenghuniId != null;
  bool get available => !occupied && !reserved;
  String get statusLabel => occupied
      ? 'Terisi'
      : reserved
      ? 'Direservasi'
      : 'Kosong';

  /// Fasilitas disimpan sebagai teks dipisah `|`.
  static List<String> decodeFacilities(String? raw) =>
      (raw == null || raw.isEmpty)
      ? <String>[]
      : raw.split('|').where((f) => f.isNotEmpty).toList();

  static String encodeFacilities(Iterable<String> values) =>
      values.where((f) => f.isNotEmpty).toSet().join('|');

  factory Kamar.fromMap(Map<String, Object?> m) => Kamar(
    id: m['id'] as int,
    kosId: m['kos_id'] as int,
    nomor: m['nomor'] as String,
    tipe: m['tipe'] as String,
    harga: m['harga'] as int,
    fasilitas: decodeFacilities(m['fasilitas'] as String?),
    biaya: BiayaSewa.fromMap(m),
    kosNama: (m['kos_nama'] as String?) ?? '',
    activePenghuniId: m['active_penghuni_id'] as int?,
    activePenghuniNama: m['active_penghuni_nama'] as String?,
    everOccupied: ((m['ever_occupied'] as int?) ?? 0) > 0,
    reserved: ((m['reserved'] as int?) ?? 0) == 1,
  );
}
