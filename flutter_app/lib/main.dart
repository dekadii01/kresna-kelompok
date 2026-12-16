import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_state.dart';
import 'app/theme.dart';
import 'widgets/common.dart';
import 'widgets/sheet.dart';

void main() => runApp(const KoswataBootstrapApp());

/// A2 memasang fondasi nyata; routing dan sesi produksi menyusul di A1/A7.
class KoswataBootstrapApp extends StatefulWidget {
  const KoswataBootstrapApp({super.key});
  @override
  State<KoswataBootstrapApp> createState() => _KoswataBootstrapAppState();
}

class _KoswataBootstrapAppState extends State<KoswataBootstrapApp> {
  final _state = AppState();
  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    state: _state,
    child: MaterialApp(
      title: 'Koswata',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      scaffoldMessengerKey: rootMessengerKey,
      theme: buildTheme(),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const _FoundationHome(),
    ),
  );
}

class _FoundationHome extends StatelessWidget {
  const _FoundationHome();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          const PageHeader(
            title: 'Koswata',
            subtitle: 'Cari tempat, temukan nyaman.',
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter(context)),
            child: EmptyState(
              icon: 'house',
              title: 'Sampai jumpa di Koswata',
              message: 'Persiapan aplikasi sedang berlangsung.',
              action: PillButton(
                label: 'Tentang Koswata',
                onPressed: () => showAppSheet<void>(
                  context,
                  title: 'Nyaman dimulai dari sini',
                  builder: (_) => Text(
                    'Temukan kos di Bali dan kelola kebutuhan tinggalmu bersama Koswata.',
                    style: T.body(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
