import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/detail_services.dart';
import 'package:temu_kos/app/search_services.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/models/detail.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/pages/pencari/detail_kos_page.dart';
import 'package:temu_kos/pages/pencari/cari_kos_page.dart';
import 'package:temu_kos/utils/clock.dart';
import 'package:temu_kos/widgets/kos_cards.dart';
import 'package:temu_kos/widgets/bottom_nav.dart';
import 'package:temu_kos/widgets/common.dart';
import 'package:temu_kos/widgets/external_actions.dart';

import '../search/fixture.dart' show CalendarFixture, SearchFixture;
import 'fixture.dart';

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      400,
      scrollable: find
          .byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                w.axisDirection == AxisDirection.down &&
                w.physics is! NeverScrollableScrollPhysics,
          )
          .last,
      maxScrolls: 40,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder roomAction(String label) =>
    find.byWidgetPredicate((w) => w is PillButton && w.semanticLabel == label);
void main() {
  late AppState state;
  late DetailSessions sessions;
  late DetailFixture source;
  late CalendarFixture clock;
  setUp(() {
    sessions = DetailSessions();
    state = AppState(sessions: sessions);
    source = DetailFixture();
    clock = CalendarFixture();
  });
  tearDown(() => state.dispose());
  Future<void> login(WidgetTester tester, [String role = Role.pencari]) async {
    sessions.current = sessions.account(role);
    await tester.runAsync(() => state.signIn(sessions.current!));
  }

  Future<void> show(
    WidgetTester tester, {
    DetailServices? services,
    ExternalLauncher? launcher,
    String start = '2027-01-31',
    int months = 2,
    Widget? home,
    SearchServices? search,
  }) {
    return tester.pumpWidget(
      AppScope(
        state: state,
        child: SearchScope(
          services: search ?? SearchServices(calendar: clock),
          child: DetailScope(
            services:
                services ??
                DetailServices(
                  repository: source,
                  reviews: ReviewsFixture(),
                  mapBuilder: (_, lat, lng) => Text('Map $lat,$lng'),
                ),
            child: ExternalLinks(
              launcher: launcher,
              child: MaterialApp(
                theme: buildTheme(),
                navigatorKey: rootNavigatorKey,
                scaffoldMessengerKey: rootMessengerKey,
                locale: const Locale('id', 'ID'),
                supportedLocales: const [Locale('id', 'ID')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                home: home == null
                    ? DetailKosPage(kosId: 1, startDate: start, months: months)
                    : Scaffold(body: SafeArea(child: home)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('pencarian A3 membuka detail A4 dengan periode yang sama', (
    tester,
  ) async {
    addTearDown(Clock.useSystemTime);
    Clock.nowProvider = () => DateTime.utc(2026, 12, 14, 4);
    final searchRepo = SearchFixture();
    await show(
      tester,
      home: const CariKosPage(),
      search: SearchServices(repository: searchRepo, calendar: clock),
    );
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Filter kos',
      ),
    );
    await tap(tester, find.text('Pilih tanggal'));
    await tap(tester, find.text('Pilih'));
    await tap(tester, find.text('Tampilkan kos'));
    await tap(tester, find.byType(KosCard).first);
    expect(find.byType(DetailKosPage), findsOneWidget);
    final start = clock.today();
    expect(source.calls.last, (1, start, clock.addMonths(start, 1)));
    expect(find.text('Hubungi WhatsApp'), findsOneWidget);
  });
  testWidgets(
    'detail publik memakai periode, footer kontak dan tanpa bottom nav',
    (tester) async {
      await show(tester);
      await tester.pumpAndSettle();
      expect(source.calls.last, (1, '2027-01-31', '2027-03-31'));
      expect(find.text('Detail kos'), findsOneWidget);
      expect(find.text('Hubungi WhatsApp'), findsOneWidget);
      expect(find.byType(RoleBottomNav), findsNothing);
      await tap(tester, roomAction('Tanyakan kamar A1 lewat WhatsApp'));
      expect(find.text('PESAN AWAL'), findsOneWidget);
      expect(find.textContaining('Rencana masuk 31 Jan 2027'), findsOneWidget);
    },
  );
  testWidgets('pemilihan kamar meneruskan periode dan biaya ke form Bima', (
    tester,
  ) async {
    await login(tester);
    RentalSelection? selected;
    await show(
      tester,
      services: DetailServices(
        repository: source,
        rentalFormBuilder: (_, selection) {
          selected = selection;
          return const Text('Form B1 fixture');
        },
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, roomAction('Ajukan sewa kamar A1'));
    expect(find.text('Form B1 fixture'), findsOneWidget);
    expect(selected!.room.id, 10);
    expect(selected!.kos.id, 1);
    expect(selected!.room.harga, 1000000);
    expect(selected!.room.biaya.deposit, 500000);
    expect(selected!.room.biaya.listrik, 'terpisah');
    expect(selected!.start, '2027-01-31');
    expect(selected!.end, '2027-03-31');
    expect(selected!.months, 2);
  });
  testWidgets('tamu dan pemilik tidak memanggil form pengajuan pencari', (
    tester,
  ) async {
    var count = 0;
    final services = DetailServices(
      repository: source,
      rentalFormBuilder: (_, selection) {
        count++;
        return const Text('Form B1 fixture');
      },
    );
    await show(tester, services: services);
    await tester.pumpAndSettle();
    await tap(tester, roomAction('Ajukan sewa kamar A1'));
    expect(find.text('Masuk dulu, yuk'), findsOneWidget);
    expect(count, 0);
    rootNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await login(tester, Role.pemilik);
    await tester.pumpAndSettle();
    await tap(tester, roomAction('Ajukan sewa kamar A1'));
    expect(count, 0);
  });
  testWidgets(
    'WhatsApp dan Maps memakai tautan tepat tanpa membuka aplikasi nyata',
    (tester) async {
      final launched = <Uri>[];
      await show(
        tester,
        launcher: (uri) async {
          launched.add(uri);
          return true;
        },
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Hubungi WhatsApp'));
      await tap(tester, find.text('Buka WhatsApp'));
      expect(launched.single.host, 'wa.me');
      expect(launched.single.path, '/6281234567890');
      expect(launched.single.queryParameters['text'], contains('Kos Teduh'));
      await tap(tester, find.text('Buka di Google Maps'));
      expect(launched.last.queryParameters['query'], '-8.65,115.21');
      expect(find.text('Map -8.65,115.21'), findsOneWidget);
    },
  );
  testWidgets('galeri referensi dapat dibuka dan berpindah foto', (
    tester,
  ) async {
    await show(tester);
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Buka foto: Kamar utama',
      ),
    );
    expect(find.text('01 / 03'), findsOneWidget);
    await tap(
      tester,
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Foto berikutnya',
      ),
    );
    expect(find.text('02 / 03'), findsOneWidget);
  });
  testWidgets('detail nonpublik tidak mengekspos nama, kamar dan kontak', (
    tester,
  ) async {
    source.result = detail(public: false);
    await show(tester);
    await tester.pumpAndSettle();
    expect(find.text('Kos tidak tersedia.'), findsOneWidget);
    expect(find.text('Hubungi WhatsApp'), findsNothing);
    expect(find.textContaining('Kos Teduh'), findsNothing);
    expect(find.textContaining('Rp 1.000.000'), findsNothing);
  });
  testWidgets(
    'respons periode lama tidak menimpa detail terbaru dan retry bekerja',
    (tester) async {
      final old = Completer<DetailListing?>();
      source.loader = (_, start, end) => start == '2027-01-31'
          ? old.future
          : Future.value(detail(name: 'Kos Baru'));
      final services = DetailServices(repository: source);
      await show(tester, services: services);
      await tester.pump();
      await show(tester, services: services, start: '2027-02-01', months: 1);
      await tester.pumpAndSettle();
      old.complete(detail(name: 'Kos Lama'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Kos Lama'), findsNothing);
      expect(source.calls.last, (1, '2027-02-01', '2027-03-01'));
      source.loader = null;
      source.fail = true;
      state.bump();
      await tester.pumpAndSettle();
      expect(
        find.text('Detail kos belum dapat dimuat. Coba lagi.'),
        findsOneWidget,
      );
      source.fail = false;
      await tap(tester, find.text('Coba lagi'));
      expect(find.text('Hubungi WhatsApp'), findsOneWidget);
    },
  );
  testWidgets('launcher gagal tidak dianggap berhasil', (tester) async {
    await show(tester, launcher: (_) async => false);
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(DetailKosPage));
    final result = await openExternal(
      context,
      () => mapsUrl(-8.65, 115.21),
      failMessage: 'Maps gagal dibuka.',
    );
    await tester.pumpAndSettle();
    expect(result, false);
  });
  testWidgets('detail teks besar, keyboard dan layar sempit dapat digulir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester);
    await tester.pumpAndSettle();
    await tap(tester, roomAction('Tanyakan kamar A1 lewat WhatsApp'));
    expect(tester.takeException(), isNull);
  });
}
