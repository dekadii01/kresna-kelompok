import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/feature_pages.dart';
import 'package:temu_kos/app/search_services.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/kos_search_repository.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/pemilik/kamar_form_page.dart';
import 'package:temu_kos/pages/pemilik/kamar_list_page.dart';
import 'package:temu_kos/pages/pemilik/kos_list_page.dart';
import 'package:temu_kos/utils/clock.dart';
import 'package:temu_kos/widgets/common.dart';

import '../database/fixture.dart';

/// Alur UI R3 dengan konfigurasi `main()` pada SQLite sungguhan.
void main() {
  late DbFixture fx;
  late Map<String, int> users;
  final mapCache = Directory.systemTemp.createTempSync('koswata-map-');
  tearDownAll(() {
    try {
      mapCache.deleteSync(recursive: true);
    } catch (_) {}
  });

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => mapCache.path,
        );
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

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, int index, String value) async {
    final field = find.byType(TextField).at(index);
    await tester.ensureVisible(field);
    await tester.pump();
    await tester.enterText(field, value);
    await tester.pump();
  }

  testWidgets('tab Kamar: filter, Lihat kamar per kos, tambah kamar unik', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'temukos.session.user_id': users['rani@temukos.id']!,
    });
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () async => AppDatabase.instance.users,
        searchServices: SearchServices(
          calendar: const WitaCalendar(),
          repository: KosSearchRepository(() => AppDatabase.instance.kos),
        ),
        featureBuilders: {
          AppPage.kamar: (_) => const KamarListPage(asTab: true),
        },
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Kamar').last);
    await settle(tester);
    expect(find.text('Daftar Kamar'), findsOneWidget);
    expect(find.text('9 kamar di semua kos'), findsOneWidget);

    // Filter status terhitung.
    final terisi = find.widgetWithText(ChoicePill, 'Terisi');
    await tester.ensureVisible(terisi);
    await tester.pump();
    await tester.tap(terisi);
    await settle(tester);
    expect(find.text('5 kamar ditemukan'), findsOneWidget);
    await tapText(tester, 'Reset filter');
    expect(find.text('9 kamar di semua kos'), findsOneWidget);

    // Daftar Kos → Lihat kamar Kos Teduh.
    await tapText(tester, 'Daftar Kos');
    expect(find.byType(KosListPage), findsOneWidget);
    // Urutan A–Z: Bukit Asri, Lumbung, Teduh.
    final lihat = find.widgetWithText(PillButton, 'Lihat kamar').last;
    await tester.ensureVisible(lihat);
    await tester.pump();
    await tester.tap(lihat);
    await settle(tester);
    expect(find.text('5 kamar di Kos Teduh'), findsOneWidget);

    // Tambah kamar dengan nomor duplikat: ditolak di field nomor.
    await tapText(tester, 'Tambah Kamar');
    expect(find.byType(KamarFormPage), findsOneWidget);
    await type(tester, 0, 'a1');
    await type(tester, 1, 'AC');
    await type(tester, 2, '1000000');
    await tester.tap(find.text('Simpan Kamar'));
    await settle(tester);
    expect(
      find.text('Nomor kamar sudah digunakan di kos ini.'),
      findsOneWidget,
    );

    // Nomor baru tersimpan dan daftar diperbarui.
    await type(tester, 0, 'A6');
    await tester.tap(find.text('Simpan Kamar'));
    await settle(tester);
    expect(find.byType(KamarFormPage), findsNothing);
    expect(find.text('6 kamar di Kos Teduh'), findsOneWidget);
    expect(find.text('Kamar A6'), findsOneWidget);
    await tester.runAsync(() async {
      expect(await count(AppDatabase.instance.db, 'kamar', "nomor = 'A6'"), 1);
    });
    await tester.pumpWidget(const SizedBox());
  });
}
