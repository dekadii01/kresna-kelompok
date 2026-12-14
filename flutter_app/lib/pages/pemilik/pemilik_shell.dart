import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/feature_pages.dart';
import '../../models/user.dart';
import '../../widgets/bottom_nav.dart';
import '../shared/role_shell.dart';

class PemilikShell extends StatelessWidget {
  const PemilikShell({super.key});
  @override
  Widget build(BuildContext context) => const RoleShell(
    role: Role.pemilik,
    pages: [
      AppPage.dashboardPemilik,
      AppPage.kamar,
      AppPage.penghuni,
      AppPage.pembayaran,
    ],
    items: pemilikNav,
  );
}

/// Hanya halaman pushed yang pada referensi memang memiliki bottom navigation.
/// Form/detail berfooter aksi tidak memakai wrapper ini.
class OwnerPushedScaffold extends StatelessWidget {
  const OwnerPushedScaffold({
    super.key,
    required this.current,
    required this.child,
  });
  final int current;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    if (user == null || !user.isActive || !user.isPemilik) {
      return const Scaffold(body: Center(child: Text('Akses tidak tersedia.')));
    }
    return Scaffold(
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: RoleBottomNav(
        items: pemilikNav,
        current: current,
        horizontalPadding: true,
      ),
    );
  }
}
