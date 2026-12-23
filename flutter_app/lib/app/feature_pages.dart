import 'package:flutter/material.dart';

import '../models/user.dart';
import '../pages/admin/kelola_user_page.dart';
import '../pages/pencari/beranda_page.dart';
import '../pages/pencari/favorit_page.dart';
import '../pages/pencari/cari_kos_page.dart';
import '../widgets/common.dart';
import 'app_state.dart';

/// Tujuan tab yang dimiliki paket anggota lain, tanpa mengambil implementasinya.
enum AppPage {
  beranda,
  cari,
  kosSaya,
  favorit,
  dashboardPemilik,
  kamar,
  penghuni,
  pembayaran,
  dashboardAdmin,
  verifikasi,
  user,
  kos,
}

extension AppPageAccess on AppPage {
  String get role => switch (this) {
    AppPage.beranda ||
    AppPage.cari ||
    AppPage.kosSaya ||
    AppPage.favorit => Role.pencari,
    AppPage.dashboardPemilik ||
    AppPage.kamar ||
    AppPage.penghuni ||
    AppPage.pembayaran => Role.pemilik,
    _ => Role.admin,
  };
  String get label => switch (this) {
    AppPage.beranda => 'Beranda',
    AppPage.cari => 'Cari',
    AppPage.kosSaya => 'Kos Saya',
    AppPage.favorit => 'Favorit',
    AppPage.dashboardPemilik || AppPage.dashboardAdmin => 'Dashboard',
    AppPage.kamar => 'Kamar',
    AppPage.penghuni => 'Penghuni',
    AppPage.pembayaran => 'Pembayaran',
    AppPage.verifikasi => 'Verifikasi',
    AppPage.user => 'User',
    AppPage.kos => 'Kos',
  };
}

/// A3/A5, R2–R6 dan Bima memasok body tab (tanpa Scaffold/nav ganda).
/// Ringkasan profil adalah widget data milik A5/R4, wajib memakai SQLite dan
/// DataLoader dengan actorId; tidak ada hitungan nol atau hunian palsu di A7.
class FeaturePages extends InheritedWidget {
  const FeaturePages({
    super.key,
    this.builders = const {},
    this.pencariSummary,
    required super.child,
  });
  final Map<AppPage, WidgetBuilder> builders;
  final WidgetBuilder? pencariSummary;
  static FeaturePages of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FeaturePages>()!;
  @override
  bool updateShouldNotify(FeaturePages oldWidget) =>
      builders != oldWidget.builders ||
      pencariSummary != oldWidget.pencariSummary;
}

/// Guard UI berlaku juga jika tujuan dipush langsung; DAO tetap wajib otorisasi.
class FeaturePage extends StatelessWidget {
  const FeaturePage(this.page, {super.key});
  final AppPage page;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final role = user?.role ?? (state.isGuest ? Role.pencari : null);
    if (role != page.role || (user != null && !user.isActive)) {
      return const Center(
        child: Text('Halaman ini tidak tersedia untuk akunmu.'),
      );
    }
    final builder = FeaturePages.of(context).builders[page];
    if (builder != null) return Builder(builder: builder);
    if (page == AppPage.beranda) return const BerandaPage();
    if (page == AppPage.cari) return const CariKosPage();
    if (page == AppPage.favorit) return const FavoritPage();
    if (page == AppPage.user) return const KelolaUserPage();
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        PageHeader(title: page.label),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: EmptyState(
            icon: 'house',
            title: 'Halaman belum tersedia',
            message: 'Silakan kembali lagi nanti.',
          ),
        ),
      ],
    );
  }
}
