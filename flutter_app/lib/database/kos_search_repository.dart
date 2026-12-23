import '../app/search_services.dart';
import '../models/kos.dart';
import '../models/search.dart';
import 'kos_dao.dart';

/// Adapter produksi `SearchRepository` A3 ke `KosDao.searchable` (R2/R5).
///
/// Memetakan `KosListing` ke proyeksi baca A3 sesuai `docs/HANDOFF_A3.md`
/// tanpa tabel/model persisten kedua. Periode start/end diteruskan apa adanya
/// sehingga kamar yang tampil adalah kamar bebas menurut R5.
class KosSearchRepository implements SearchRepository {
  /// [kos] dibaca saat query agar adapter dapat dibuat sebelum database
  /// dibuka di Splash.
  const KosSearchRepository(this.kos);
  final KosDao Function() kos;

  @override
  Future<List<SearchListing>> searchable({String? start, String? end}) async =>
      (await kos().searchable(start: start, end: end)).map(toSearch).toList();

  static SearchListing toSearch(KosListing l) => SearchListing(
    kos: SearchKos(
      id: l.kos.id,
      nama: l.kos.nama,
      alamat: l.kos.alamat,
      kota: l.kos.kota,
      jenis: l.kos.jenis,
      fotoPath: l.kos.fotoPath,
      luasKamar: l.kos.luasKamar,
    ),
    emptyRooms: [
      for (final r in l.emptyRooms)
        SearchRoom(id: r.id, harga: r.harga, fasilitas: r.fasilitas),
    ],
    isPublic: l.isPublic,
    ratingAvg: l.ratingAvg,
    reviewCount: l.reviewCount,
  );
}
