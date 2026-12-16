import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/feature_pages.dart';
import '../../models/user.dart';
import '../../widgets/bottom_nav.dart';
import 'profil_page.dart';

/// Tab dibuat saat pertama dikunjungi; state/scroll tetap ada ketika berpindah.
/// RootGate memberikan key per akun, sehingga state akun sebelumnya dibuang.
class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.role,
    required this.pages,
    required this.items,
  });
  final String role;
  final List<AppPage> pages;
  final List<NavItem> items;
  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  final List<Widget?> _visited = List.filled(5, null);
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final role = state.user?.role ?? (state.isGuest ? Role.pencari : null);
    if (role != widget.role || (state.user != null && !state.user!.isActive)) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('Akses tidak tersedia.'))),
      );
    }
    return ValueListenableBuilder<int>(
      valueListenable: state.tab,
      builder: (context, selected, _) {
        final index = selected.clamp(0, 4);
        _visited[index] ??= index == 4
            ? const ProfilPage()
            : FeaturePage(widget.pages[index]);
        return PopScope(
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && index != 0) state.goTab(0);
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: index,
                children: [
                  for (var i = 0; i < 5; i++)
                    TickerMode(
                      enabled: i == index,
                      child: ExcludeFocus(
                        excluding: i != index,
                        child: _visited[i] ?? const SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
            ),
            bottomNavigationBar: RoleBottomNav(
              items: widget.items,
              current: index,
              horizontalPadding: widget.role != Role.pencari,
              onSelect: state.goTab,
            ),
          ),
        );
      },
    );
  }
}
