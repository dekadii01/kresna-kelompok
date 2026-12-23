import '../database/app_database.dart';
import '../database/barang_dao.dart';
import '../database/kos_search_repository.dart';
import '../models/admin_user.dart';
import '../utils/clock.dart';
import 'social_services.dart';

/// Layanan A5/A6/A8 yang memerlukan koneksi database yang sudah terbuka.
///
/// Root membuatnya setelah `openAuth` berhasil di Splash, sehingga semua
/// layanan memakai satu `AppDatabase` R1 dan `main()` tidak membuka database
/// sebelum Splash dapat menampilkan error/retry.
class ConnectedServices {
  const ConnectedServices({this.social, this.barang, this.adminUsers});
  final SocialServices? social;
  final BarangDao? barang;
  final AdminUserRepository? adminUsers;

  factory ConnectedServices.fromDatabase(AppDatabase app) => ConnectedServices(
    social: SocialServices(
      favorites: app.favorit,
      reviews: app.ulasan,
      // Kos penuh/tersembunyi tetap tampil di Favorit dengan keterangan.
      listings: (ids) async => [
        for (final l in await app.kos.listListings(onlyPublic: false, ids: ids))
          KosSearchRepository.toSearch(l),
      ],
    ),
    barang: BarangDao(app.db, calendar: const WitaCalendar()),
    adminUsers: app.users,
  );
}
