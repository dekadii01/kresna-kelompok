import 'package:flutter/material.dart';

import '../../app/feature_pages.dart';
import '../../models/user.dart';
import '../../widgets/bottom_nav.dart';
import '../shared/role_shell.dart';

class PencariShell extends StatelessWidget {
  const PencariShell({super.key});
  @override
  Widget build(BuildContext context) => const RoleShell(
    role: Role.pencari,
    pages: [AppPage.beranda, AppPage.cari, AppPage.kosSaya, AppPage.favorit],
    items: pencariNav,
  );
}
