import 'package:flutter/material.dart';

import '../../app/feature_pages.dart';
import '../../models/user.dart';
import '../../widgets/bottom_nav.dart';
import '../shared/role_shell.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});
  @override
  Widget build(BuildContext context) => const RoleShell(
    role: Role.admin,
    pages: [
      AppPage.dashboardAdmin,
      AppPage.verifikasi,
      AppPage.user,
      AppPage.kos,
    ],
    items: adminNav,
  );
}
