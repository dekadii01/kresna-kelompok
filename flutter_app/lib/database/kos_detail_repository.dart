import '../app/detail_services.dart';
import '../models/detail.dart';
import '../models/kamar.dart';
import '../models/kos.dart';
import 'app_exception.dart';
import 'kos_dao.dart';

/// Adapter produksi `DetailRepository` A4 ke `KosDao.publicDetail` (R2/R5).
///
/// Kos yang tidak ada atau pemiliknya belum disetujui/nonaktif menjadi null
/// sehingga A4 menampilkan "Kos tidak tersedia", termasuk akses ID langsung.
class KosDetailRepository implements DetailRepository {
  /// [kos] dibaca saat query agar adapter dapat dibuat sebelum database
  /// dibuka di Splash.
  const KosDetailRepository(this.kos);
  final KosDao Function() kos;

  @override
  Future<DetailListing?> publicDetail(
    int kosId, {
    required String start,
    required String end,
  }) async {
    try {
      return toDetail(await kos().publicDetail(kosId, start: start, end: end));
    } on NotFound {
      return null;
    } on AccessDenied {
      return null;
    }
  }

  static DetailKos kosOf(Kos k) => DetailKos(
    id: k.id,
    nama: k.nama,
    alamat: k.alamat,
    kota: k.kota,
    jenis: k.jenis,
    fotoPath: k.fotoPath,
    luasKamar: k.luasKamar,
    ownerId: k.ownerId,
    noWa: k.noWa,
    latitude: k.latitude,
    longitude: k.longitude,
    deskripsi: k.deskripsi,
  );

  static DetailRoom roomOf(Kamar r) => DetailRoom(
    id: r.id,
    kosId: r.kosId,
    nomor: r.nomor,
    tipe: r.tipe,
    harga: r.harga,
    fasilitas: r.fasilitas,
    biaya: DetailCosts(
      deposit: r.biaya.deposit,
      listrik: r.biaya.listrik,
      air: r.biaya.air,
    ),
  );

  static DetailListing toDetail(KosListing l) => DetailListing(
    kos: kosOf(l.kos),
    emptyRooms: l.emptyRooms.map(roomOf).toList(),
    isPublic: l.isPublic,
    ownerNama: l.ownerNama,
    totalRooms: l.totalRooms,
    ratingAvg: l.ratingAvg,
    reviewCount: l.reviewCount,
  );
}
