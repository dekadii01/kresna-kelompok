import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/feature_pages.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/admin/admin_dashboard_page.dart';
import 'package:temu_kos/pages/admin/kelola_kos_page.dart';
import 'package:temu_kos/pages/admin/verifikasi_page.dart';
import 'package:temu_kos/widgets/common.dart';

import '../database/fixture.dart';

/// Alur UI R6 pada SQLite sungguhan dengan konfigurasi `main()`.
void main() {
  late DbFixture fx;
  late Map<String, int> users;

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async {
    fx = await DbFixture.create();
    final app = await fx.open();
    users = {
      for (final r in await app.db.query('users', columns: ['id', 'email']))
        r['email'] as String: r['id'] as int,
    };
  });
  tearDown(() => fx.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 25; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('dashboard → setujui pemilik → kos tampil publik', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'temukos.session.user_id': users['admin@temukos.id']!,
    });
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () async => AppDatabase.instance.users,
        featureBuilders: {
          AppPage.dashboardAdmin: (_) => const AdminDashboardPage(),
          AppPage.verifikasi: (_) => const VerifikasiPage(),
          AppPage.kos: (_) => const KelolaKosPage(),
        },
      ),
    );
    await settle(tester);
    expect(find.text('Pantau Koswata.'), findsOneWidget);
    expect(find.text('1 pemilik menunggu verifikasi'), findsOneWidget);
    expect(find.textContaining('13', findRichText: true), findsWidgets);

    await tap(tester, find.text('Verifikasi').last);
    expect(find.text('Verifikasi Pemilik'), findsOneWidget);
    expect(find.text('Kadek Putra'), findsOneWidget);
    await tap(tester, find.widgetWithText(PillButton, 'Tinjau pengajuan'));
    await tap(tester, find.widgetWithText(PillButton, 'Setujui'));
    await tap(tester, find.widgetWithText(PillButton, 'Ya, Setujui'));
    expect(find.text('Antrean sudah kosong.'), findsOneWidget);

    await tap(tester, find.text('Kos').last);
    expect(find.text('Kelola Kos'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'pesisir');
    await tester.pump();
    expect(find.text('1 kos ditemukan'), findsOneWidget);
    expect(find.text('Tampil di pencarian'), findsOneWidget);
    // Tanpa modul A5, tombol moderasi ulasan tidak ditampilkan.
    await tap(tester, find.widgetWithText(PillButton, 'Lihat detail'));
    expect(find.textContaining('Kelola ulasan'), findsNothing);
    expect(find.text('Hapus Kos'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
