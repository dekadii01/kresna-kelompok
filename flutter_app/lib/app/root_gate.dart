import 'package:flutter/material.dart';

import '../models/user.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/auth_layout.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';
import 'app_state.dart';

/// A7 memasang shell pencari/pemilik/admin tanpa mengubah alur auth A1.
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
    final role = state.user?.role ?? Role.pencari;
    final builders = context
        .dependOnInheritedWidgetOfExactType<AuthDestinations>()!
        .builders;
    final builder = builders[role];
    return KeyedSubtree(
      key: ValueKey('$role-${state.user?.id ?? 'guest'}'),
      child: builder == null
          ? const AuthLandingPage()
          : Builder(builder: builder),
    );
  }
}

/// Halaman sesi minimal sampai shell A7 tersedia; tidak meniru fitur bisnis.
class AuthLandingPage extends StatefulWidget {
  const AuthLandingPage({super.key});
  @override
  State<AuthLandingPage> createState() => _AuthLandingPageState();
}

class _AuthLandingPageState extends State<AuthLandingPage> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    return AuthLayout(
      title: user == null ? 'Selamat datang.' : 'Halo, ${user.nama}.',
      subtitle: user == null ? 'Jelajahi sebagai tamu.' : Role.label(user.role),
      showPhoto: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (user?.isPemilik ?? false) ...[
            AuthNotice(
              icon: 'shield',
              message:
                  'Verifikasi pemilik: ${Verification.label(user!.statusVerifikasi)}.'
                  '${user.catatanPenolakan == null ? '' : ' ${user.catatanPenolakan}'}',
            ),
            const SizedBox(height: 20),
          ],
          PillButton(
            label: user == null ? 'Masuk ke akun' : 'Keluar',
            loading: _busy,
            onPressed: _busy
                ? null
                : () async {
                    if (user == null) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginPage(pushed: true),
                        ),
                      );
                      return;
                    }
                    setState(() => _busy = true);
                    try {
                      await state.signOut();
                    } catch (_) {
                      showToast(
                        'Sesi perangkat belum dapat dihapus. Coba lagi.',
                      );
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
          ),
        ],
      ),
    );
  }
}
