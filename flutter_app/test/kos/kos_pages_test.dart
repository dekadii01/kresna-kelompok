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
import 'package:temu_kos/pages/pemilik/kos_form_page.dart';
import 'package:temu_kos/pages/pemilik/kos_list_page.dart';
import 'package:temu_kos/utils/clock.dart';

import '../database/fixture.dart';
import '../support/settle.dart';

/// Alur UI R2 pada SQLite sungguhan dengan konfigurasi yang sama seperti
/// `main()`: sesi dari preferences, AppDatabase R1, adapter pencarian R2.
void main() {
  late DbFixture fx;
  late Map<String, int> users;
  // Folder cache tile terpisah: flutter_map dapat menahan file-nya terbuka.
  final mapCache = Directory.systemTemp.createTempSync('koswata-map-');
  tearDownAll(() {
    try {
      mapCache.deleteSync(recursive: true);
    } catch (_) {}
  });

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async {
    // flutter_map menyimpan cache tile lewat path_provider (plugin native).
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

  Future<void> settle(WidgetTester tester) => settleDb(tester);

  Future<void> start(WidgetTester tester, String email) async {
    SharedPreferences.setMockInitialValues({
      'temukos.session.user_id': users[email]!,
    });
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () async => AppDatabase.instance.users,
        searchServices: SearchServices(
          calendar: const WitaCalendar(),
          repository: KosSearchRepository(() => AppDatabase.instance.kos),
        ),
        featureBuilders: {AppPage.kamar: (_) => const KosListPage(asTab: true)},
      ),
    );
    await settle(tester);
  }

  testWidgets('pemilik membuka Daftar Kos miliknya dan form kos', (
    tester,
  ) async {
    await start(tester, 'rani@temukos.id');
    await tester.tap(find.text('Kamar').last);
    await settle(tester);
    expect(find.text('Daftar Kos'), findsOneWidget);
    expect(find.text('3 kos milikmu'), findsOneWidget);
    expect(find.text('Kos Teduh'), findsWidgets);
    expect(find.text('Kos Ruang'), findsNothing); // milik Arif

    // Pencarian di daftar.
    await tester.enterText(find.byType(TextField).first, 'lumbung');
    await tester.pump();
    expect(find.text('1 kos ditemukan'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pump();
    expect(find.text('Kosnya belum ketemu.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();

    // Form tambah: validasi inline tanpa menyimpan.
    await tester.tap(find.text('Tambah Kos'));
    await settle(tester);
    expect(find.byType(KosFormPage), findsOneWidget);
    await tester.tap(find.text('Simpan Kos'));
    await tester.pump();
    expect(find.text('Isi nama kos, maksimal 80 karakter.'), findsOneWidget);
    expect(find.text('Pilih tipe kos.'), findsOneWidget);
    // Koordinat manual: kolom harus angka, lalu titiknya harus di Bali.
    final lat = find.widgetWithText(TextFormField, '-8.685400');
    await tester.scrollUntilVisible(
      lat,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pilih titik lokasi kos di wilayah Bali.'), findsOne);
    await tester.enterText(lat, '-8.6.8');
    await tester.pump();
    expect(find.text('Pilih titik lokasi kos di wilayah Bali.'), findsNothing);
    expect(find.text('Isi angka yang valid.'), findsOne);
    await tester.runAsync(() async {
      expect(await count(AppDatabase.instance.db, 'kos'), 6);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pencari melihat kos publik dari SQLite di Beranda', (
    tester,
  ) async {
    await start(tester, 'alya@temukos.id');
    expect(find.textContaining('Kos Teduh'), findsWidgets);
    expect(find.textContaining('Kos Pesisir'), findsNothing);
    expect(find.text('Data belum dapat dimuat. Coba lagi.'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
