import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_state.dart';
import 'app/auth_services.dart';
import 'app/feature_pages.dart';
import 'app/search_services.dart';
import 'app/detail_services.dart';
import 'app/social_services.dart';
import 'pages/pencari/review_editor.dart';
import 'app/barang_services.dart';
import 'app/admin_user_services.dart';
import 'models/admin_user.dart';
import 'database/barang_dao.dart';
import 'app/root_gate.dart';
import 'app/theme.dart';
import 'models/auth.dart';
import 'pages/auth/splash_page.dart';
import 'widgets/sheet.dart';
import 'widgets/external_actions.dart';

void main() => runApp(const KoswataBootstrapApp());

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
      child: AdminUserScope(
        repository: widget.adminUsers,
        child: BarangScope(
          dao: widget.barangDao,
          child: SocialScope(
            services: widget.socialServices,
            child: ExternalLinks(
              launcher: widget.externalLauncher,
              child: DetailScope(
                services: DetailServices(
                  repository: widget.detailServices.repository,
                  reviews:
                      widget.detailServices.reviews ??
                      widget.socialServices?.reviews,
                  reviewEditorBuilder:
                      widget.detailServices.reviewEditorBuilder ??
                      (widget.socialServices == null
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
                        widget.searchServices.favorites ??
                        widget.socialServices?.favorites,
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
