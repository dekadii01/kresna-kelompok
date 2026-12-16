import 'package:flutter/material.dart';

import '../models/user.dart';
import '../pages/auth/login_page.dart';
import '../pages/admin/admin_shell.dart';
import '../pages/pemilik/pemilik_shell.dart';
import '../pages/pencari/pencari_shell.dart';
import 'app_state.dart';

/// API tujuan A1 dipertahankan; A7 menyediakan shell tiap role secara default.
class AuthDestinations extends InheritedWidget {
  const AuthDestinations({
    super.key,
    required this.builders,
    required super.child,
  });
  final Map<String, WidgetBuilder> builders;
  @override
  bool updateShouldNotify(AuthDestinations oldWidget) =>
      builders != oldWidget.builders;
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.signedIn && !state.isGuest) return const LoginPage();
    final user = state.user;
    final role = user?.role ?? Role.pencari;
    if ((user != null && !user.isActive) ||
        !{Role.pencari, Role.pemilik, Role.admin}.contains(role)) {
      return const Scaffold(body: Center(child: Text('Akses tidak tersedia.')));
    }
    final builder = context
        .dependOnInheritedWidgetOfExactType<AuthDestinations>()!
        .builders[role];
    return KeyedSubtree(
      key: ValueKey('$role-${user?.id ?? 'guest'}'),
      child: builder != null
          ? Builder(builder: builder)
          : switch (role) {
              Role.pemilik => const PemilikShell(),
              Role.admin => const AdminShell(),
              _ => const PencariShell(),
            },
    );
  }
}
