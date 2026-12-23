import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_state.dart';
import 'app/auth_services.dart';
import 'app/feature_pages.dart';
import 'app/search_services.dart';
import 'app/connected_services.dart';
import 'app/detail_services.dart';
import 'app/social_services.dart';
import 'pages/pencari/review_editor.dart';
import 'app/barang_services.dart';
import 'app/admin_user_services.dart';
import 'models/admin_user.dart';
import 'database/barang_dao.dart';
import 'app/root_gate.dart';
import 'app/theme.dart';
import 'database/app_database.dart';
import 'database/kos_search_repository.dart';
import 'database/kos_detail_repository.dart';
import 'models/auth.dart';
import 'pages/admin/admin_dashboard_page.dart';
import 'pages/admin/kelola_kos_page.dart';
import 'pages/admin/review_moderation.dart' show showReviewModeration;
import 'pages/pencari/ringkasan_profil.dart';
import 'pages/admin/verifikasi_page.dart';
import 'pages/auth/splash_page.dart';
import 'pages/pemilik/dashboard_pemilik_page.dart';
import 'pages/pemilik/kamar_list_page.dart';
import 'pages/pemilik/pembayaran_list_page.dart';
import 'pages/pencari/pengajuan_sheet.dart';
import 'pages/penghuni/kos_saya_page.dart';
import 'pages/pemilik/penghuni_list_page.dart';
import 'utils/clock.dart';
import 'widgets/sheet.dart';
import 'widgets/external_actions.dart';

/// Produksi: database bersama R1 untuk auth/sesi, kalender WITA R7,
/// pencarian A3 dan detail A4 dari KosDao R2/R5, favorit/ulasan A5, barang A6
/// dan tab User A8 lewat [ConnectedServices], tab Kamar R3 (Daftar Kos R2 di
/// dalamnya), tab Penghuni R4, tab admin R6, dan alur sewa B1–B8 (form
/// pengajuan, Kos Saya, Dashboard serta Pembayaran pemilik).
void main() => runApp(koswataApp());

/// Rangkaian produksi, dipisah dari [main] agar dapat diuji utuh.
/// [mapBuilder] hanya diganti pada tes supaya tidak meminta tile jaringan.
Widget koswataApp({DetailMapBuilder? mapBuilder}) => KoswataBootstrapApp(
  openAuth: () async => (await AppDatabase.open()).users,
  searchServices: SearchServices(
    calendar: const WitaCalendar(),
    repository: KosSearchRepository(() => AppDatabase.instance.kos),
  ),
  detailServices: DetailServices(
    repository: KosDetailRepository(() => AppDatabase.instance.kos),
    mapBuilder: mapBuilder,
    rentalFormBuilder: (_, selection) => PengajuanSheet(selection: selection),
  ),
  connect: () => ConnectedServices.fromDatabase(AppDatabase.instance),
  pencariSummary: (_) => const RingkasanProfilPencari(),
  featureBuilders: {
    AppPage.kosSaya: (_) => const KosSayaPage(),
    AppPage.dashboardPemilik: (_) => const DashboardPemilikPage(),
    AppPage.pembayaran: (_) => const PembayaranListPage(asTab: true),
    AppPage.kamar: (_) => const KamarListPage(asTab: true),
    AppPage.penghuni: (_) => const PenghuniListPage(asTab: true),
    AppPage.dashboardAdmin: (_) => const AdminDashboardPage(),
    AppPage.verifikasi: (_) => const VerifikasiPage(),
    AppPage.kos: (_) => KelolaKosPage(
      moderateReviews: (context, item) =>
          showReviewModeration(context, item.kos.id, item.kos.nama),
    ),
  },
);

/// R1 memasok openAuth: buka AppDatabase bersama dan kembalikan UserDao.
/// Tanpa R1, Splash menampilkan error/retry; tidak membuat database kedua.
class KoswataBootstrapApp extends StatefulWidget {
  const KoswataBootstrapApp({
    super.key,
    this.openAuth,
    this.destinations = const {},
    this.featureBuilders = const {},
    this.pencariSummary,
    this.searchServices = const SearchServices(),
    this.detailServices = const DetailServices(),
    this.externalLauncher,
    this.socialServices,
    this.barangDao,
    this.adminUsers,
    this.connect,
  });
  final Future<AuthRepository> Function()? openAuth;
  final Map<String, WidgetBuilder> destinations;
  final Map<AppPage, WidgetBuilder> featureBuilders;
  final WidgetBuilder? pencariSummary;
  final SearchServices searchServices;
  final DetailServices detailServices;
  final ExternalLauncher? externalLauncher;
  final SocialServices? socialServices;
  final BarangDao? barangDao;
  final AdminUserRepository? adminUsers;

  /// Dipanggil sekali setelah [openAuth] berhasil. Nilai yang diberikan
  /// langsung ([socialServices], [barangDao], [adminUsers]) diprioritaskan.
  final ConnectedServices Function()? connect;
  @override
  State<KoswataBootstrapApp> createState() => _KoswataBootstrapAppState();
}

class _KoswataBootstrapAppState extends State<KoswataBootstrapApp>
    with WidgetsBindingObserver {
  late final AuthServices _services = AuthServices(openAuth: _open);
  late final AppState _state = AppState(sessions: _services);
  bool _refreshing = false;

  ConnectedServices? _connected;
  SocialServices? get _social => widget.socialServices ?? _connected?.social;

  Future<AuthRepository> _open() async {
    final repository = await (widget.openAuth ?? _missingDatabase)();
    final connect = widget.connect;
    if (connect != null && mounted) {
      final connected = connect();
      setState(() => _connected = connected);
    }
    return repository;
  }

  Future<AuthRepository> _missingDatabase() =>
      Future.error(StateError('R1 AppDatabase belum tersedia.'));
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (_refreshing || !_state.signedIn) return;
    _refreshing = true;
    try {
      await _state.refreshSession();
    } catch (_) {
      if (!mounted) return;
      // Gagal memvalidasi sesi: tutup akses akun sampai DB dapat dibaca ulang.
      try {
        await _state.signOut(
          notice: 'Sesi belum dapat diperiksa. Silakan masuk kembali.',
        );
      } catch (_) {
        showToast('Sesi perangkat belum dapat dihapus. Coba lagi.');
      }
    } finally {
      _refreshing = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScope(
    services: _services,
    child: AppScope(
      state: _state,
      child: AdminUserScope(
        repository: widget.adminUsers ?? _connected?.adminUsers,
        child: BarangScope(
          dao: widget.barangDao ?? _connected?.barang,
          child: SocialScope(
            services: _social,
            child: ExternalLinks(
              launcher: widget.externalLauncher,
              child: DetailScope(
                services: DetailServices(
                  repository: widget.detailServices.repository,
                  reviews: widget.detailServices.reviews ?? _social?.reviews,
                  reviewEditorBuilder:
                      widget.detailServices.reviewEditorBuilder ??
                      (_social == null
                          ? null
                          : (ctx, kos, own, id) =>
                                ReviewEditor(kos: kos, own: own, userId: id)),
                  rentalFormBuilder: widget.detailServices.rentalFormBuilder,
                  mapBuilder: widget.detailServices.mapBuilder,
                ),
                child: SearchScope(
                  services: SearchServices(
                    repository: widget.searchServices.repository,
                    calendar: widget.searchServices.calendar,
                    favorites:
                        widget.searchServices.favorites ?? _social?.favorites,
                    detailBuilder: widget.searchServices.detailBuilder,
                  ),
                  child: FeaturePages(
                    builders: widget.featureBuilders,
                    pencariSummary: widget.pencariSummary,
                    child: AuthDestinations(
                      builders: widget.destinations,
                      child: MaterialApp(
                        title: 'Koswata',
                        debugShowCheckedModeBanner: false,
                        navigatorKey: rootNavigatorKey,
                        scaffoldMessengerKey: rootMessengerKey,
                        theme: buildTheme(),
                        locale: const Locale('id', 'ID'),
                        supportedLocales: const [Locale('id', 'ID')],
                        localizationsDelegates:
                            GlobalMaterialLocalizations.delegates,
                        home: const SplashPage(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
