import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/search_services.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/models/search.dart';
import 'package:temu_kos/pages/pencari/beranda_page.dart';
import 'package:temu_kos/pages/pencari/cari_kos_page.dart';
import 'package:temu_kos/pages/pencari/card_deck.dart';
import 'package:temu_kos/utils/clock.dart';
import 'package:temu_kos/widgets/kos_cards.dart';

import 'fixture.dart';

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late AppState state;
  late SearchFixture repo;
  late CalendarFixture clock;
  setUp(() {
    state = AppState();
    repo = SearchFixture();
    clock = CalendarFixture();
  });
  tearDown(() => state.dispose());
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    SearchServices? services,
  }) => tester.pumpWidget(
    AppScope(
      state: state,
      child: SearchScope(
        services: services ?? SearchServices(repository: repo, calendar: clock),
        child: MaterialApp(
          theme: buildTheme(),
          locale: const Locale('id', 'ID'),
          supportedLocales: const [Locale('id', 'ID')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(body: SafeArea(child: child)),
        ),
      ),
    ),
  );
  testWidgets('cari nama, hasil kosong dan reset mengembalikan daftar', (
    tester,
  ) async {
    await show(tester, const CariKosPage());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Tidak ada');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Reset pencarian'));
    expect(find.byType(KosCard), findsNWidgets(2));
  });
  testWidgets('beranda dan cari pada layar sempit, keyboard dan teks besar', (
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
    await show(tester, const CariKosPage());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await show(tester, const BerandaPage());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('filter tanggal dan durasi diteruskan ke repository dan detail', (
    tester,
  ) async {
    addTearDown(Clock.useSystemTime);
    Clock.nowProvider = () => DateTime.utc(2026, 12, 14, 4);
    String? sentStart;
    int? sentMonths;
    await show(
      tester,
      const CariKosPage(),
      services: SearchServices(
        repository: repo,
        calendar: clock,
        detailBuilder: (_, id, start, months) {
          sentStart = start;
          sentMonths = months;
          return const Scaffold(body: Text('Detail fixture'));
        },
      ),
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
    final start = clock.today();
    expect(repo.calls.last, (start, clock.addMonths(start, 1)));
    await tap(tester, find.byType(KosCard).first);
    expect(find.text('Detail fixture'), findsOneWidget);
    expect(sentStart, start);
    expect(sentMonths, 1);
  });
  testWidgets(
    'error repository bisa retry; tanpa adapter bukan data kosong palsu',
    (tester) async {
      repo.fail = true;
      await show(tester, const CariKosPage());
      await tester.pumpAndSettle();
      expect(find.text('Data belum dapat dimuat. Coba lagi.'), findsOneWidget);
      repo.fail = false;
      await tap(tester, find.text('Coba lagi'));
      expect(find.byType(KosCard), findsNWidgets(2));
    },
  );
  testWidgets(
    'data pencarian lama tidak muncul saat sumber berubah atau respons terlambat',
    (tester) async {
      final old = Completer<List<SearchListing>>();
      repo.pending = old;
      await show(tester, const CariKosPage());
      await tester.pump();
      final fresh = SearchFixture()..rows = [listing(3, 'Terbaru')];
      await show(
        tester,
        const CariKosPage(),
        services: SearchServices(repository: fresh, calendar: clock),
      );
      await tester.pumpAndSettle();
      old.complete([listing(4, 'Lama')]);
      await tester.pumpAndSettle();
      expect(find.text('Terbaru'), findsOneWidget);
      expect(find.text('Lama'), findsNothing);
    },
  );
  testWidgets('stack kartu dapat dibawa ke depan tanpa membuka detail', (
    tester,
  ) async {
    final key = GlobalKey<CardDeckState>();
    var opens = 0;
    await show(
      tester,
      SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: CardDeck(
            key: key,
            listings: repo.rows,
            favorites: const {},
            onOpen: (_) => opens++,
            onFavorite: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final move = key.currentState!.bringToFront(2);
    await tester.pumpAndSettle();
    await move;
    expect(opens, 0);
    expect(
      find.bySemanticsLabel(RegExp('Kos Dua,.*per bulan.*')),
      findsOneWidget,
    );
  });
  testWidgets(
    'beranda lokasi memilih kartu kota dan tetap memakai UI referensi',
    (tester) async {
      await show(tester, const BerandaPage());
      await tester.pumpAndSettle();
      expect(find.byType(CardDeck), findsOneWidget);
      await tap(tester, find.text('Mau ngekos di mana?'));
      expect(find.text('Mau tinggal di kota mana?'), findsOneWidget);
      await tap(tester, find.text('Badung'));
      await tester.ensureVisible(find.byType(CardDeck, skipOffstage: false));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('Kos Dua,.*per bulan.*')),
        findsOneWidget,
      );
    },
  );
}
