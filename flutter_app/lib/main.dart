import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_state.dart';
import 'app/auth_services.dart';
import 'app/feature_pages.dart';
import 'app/search_services.dart';
import 'app/root_gate.dart';
import 'app/theme.dart';
import 'database/app_database.dart';
import 'database/kos_search_repository.dart';
import 'models/auth.dart';
import 'pages/admin/admin_dashboard_page.dart';
import 'pages/admin/kelola_kos_page.dart';
import 'pages/admin/verifikasi_page.dart';
import 'pages/auth/splash_page.dart';
import 'pages/pemilik/kamar_list_page.dart';
import 'pages/pemilik/penghuni_list_page.dart';
import 'utils/clock.dart';
import 'widgets/sheet.dart';

/// Produksi: database bersama R1 untuk auth/sesi, kalender WITA R7,
/// pencarian A3 dari KosDao R2/R5, tab Kamar R3 (Daftar Kos R2 di dalamnya), tab Penghuni R4, tab admin R6.
void main() => runApp(
  KoswataBootstrapApp(
    openAuth: () async => (await AppDatabase.open()).users,
    searchServices: SearchServices(
      calendar: const WitaCalendar(),
      repository: KosSearchRepository(() => AppDatabase.instance.kos),
    ),
    featureBuilders: {
      AppPage.kamar: (_) => const KamarListPage(asTab: true),
      AppPage.penghuni: (_) => const PenghuniListPage(asTab: true),
      AppPage.dashboardAdmin: (_) => const AdminDashboardPage(),
      AppPage.verifikasi: (_) => const VerifikasiPage(),
      // Moderasi ulasan A5 dipasang lewat `moderateReviews` saat A5 digabung.
      AppPage.kos: (_) => const KelolaKosPage(),
    },
  ),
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
  });
  final Future<AuthRepository> Function()? openAuth;
  final Map<String, WidgetBuilder> destinations;
  final Map<AppPage, WidgetBuilder> featureBuilders;
  final WidgetBuilder? pencariSummary;
  final SearchServices searchServices;
  @override
  State<KoswataBootstrapApp> createState() => _KoswataBootstrapAppState();
}

class _KoswataBootstrapAppState extends State<KoswataBootstrapApp>
    with WidgetsBindingObserver {
  late final AuthServices _services = AuthServices(
    openAuth: widget.openAuth ?? _missingDatabase,
  );
  late final AppState _state = AppState(sessions: _services);
  bool _refreshing = false;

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
      child: SearchScope(
        services: widget.searchServices,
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
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: const SplashPage(),
            ),
          ),
        ),
      ),
    ),
  );
}
