import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/detail_services.dart';
import 'package:temu_kos/app/feature_pages.dart';
import 'package:temu_kos/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/utils/session.dart';

import '../search/fixture.dart' show CalendarFixture;
import '../detail/detail_widgets_test.dart' show tap;

import 'package:temu_kos/app/search_services.dart';
import 'package:temu_kos/app/social_services.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/database/favorit_dao.dart';
import 'package:temu_kos/database/social_schema.dart';
import 'package:temu_kos/database/ulasan_dao.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/pages/pencari/favorit_page.dart';
import 'package:temu_kos/pages/pencari/review_editor.dart';
import 'package:temu_kos/pages/admin/review_moderation.dart';
import 'package:temu_kos/widgets/common.dart';
import 'package:temu_kos/widgets/kos_cards.dart';
import 'package:temu_kos/widgets/sheet.dart';

import '../auth/fixture.dart';
import '../detail/fixture.dart';

void main() {
  late AuthFixture f;
  late SocialServices social;
  late AppState state;
  late DetailSessions sessions;
  setUp(() async {
    f = await AuthFixture.create();
    for (final entry in [(2, 'pencari'), (9, 'pemilik'), (4, 'admin')]) {
      await f.db.insert('users', {
        'id': entry.$1,
        'nama': 'User ${entry.$1}',
        'email': '${entry.$1}@test.id',
        'password_hash': 'unused',
        'salt': 'unused',
        'role': entry.$2,
        'status_verifikasi': entry.$2 == 'pemilik' ? 'approved' : null,
        'status_aktif': 'aktif',
        'dibuat_pada': '2026-12-15',
      });
    }
    await f.db.execute(
      'CREATE TABLE kos(id INTEGER PRIMARY KEY, owner_id INTEGER)',
    );
    await f.db.insert('kos', {'id': 1, 'owner_id': 9});
    await f.db.execute(SocialSchema.favorit);
    await f.db.execute(SocialSchema.ulasan);
    social = SocialServices(
      favorites: FavoritDao(f.db),
      reviews: UlasanDao(f.db, today: () => '2026-12-15'),
      listings: (ids) async => [detail(public: false, rooms: [])],
    );
    sessions = DetailSessions();
    state = AppState(sessions: sessions);
  });
  tearDown(() async {
    state.dispose();
    await f.dispose();
  });
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 250));
      if (i >= 10 &&
          !tester.binding.hasScheduledFrame &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    bool login = true,
  }) async {
    if (login) {
      sessions.current = sessions.account(Role.pencari);
      await tester.runAsync(() => state.signIn(sessions.current!));
    }
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: SocialScope(
          services: social,
          child: SearchScope(
            services: SearchServices(favorites: social.favorites),
            child: MaterialApp(
              locale: const Locale('id', 'ID'),
              supportedLocales: const [Locale('id', 'ID')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: buildTheme(),
              scaffoldMessengerKey: rootMessengerKey,
              home: Scaffold(body: SafeArea(child: home)),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('tamu mendapat ajakan login dan navigasi pencarian', (
    tester,
  ) async {
    await show(tester, const FavoritPage(), login: false);
    expect(find.text('Masuk ke akun'), findsOneWidget);
    await tester.tap(find.text('Jelajahi kos dulu'));
    expect(state.tab.value, 1);
  });
  testWidgets(
    'favorit tersembunyi/penuh tetap tampak dan dapat dihapus dari SQLite',
    (tester) async {
      await tester.runAsync(() => social.favorites.toggle(2, 1));
      await show(tester, const FavoritPage());
      expect(find.byType(KosCard), findsOneWidget);
      expect(
        find.text(
          'Kos sedang tidak tampil di pencarian. Kamu tetap bisa menyimpannya.',
        ),
        findsOneWidget,
      );
      final card = tester.widget<KosCard>(find.byType(KosCard));
      await tester.runAsync(() async {
        card.onFavorite();
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await settle(tester);
      expect(await tester.runAsync(() => social.favorites.kosIds(2)), isEmpty);
      expect(find.byType(KosCard), findsNothing);
      expect(find.text('Belum ada kos tersimpan'), findsOneWidget);
    },
  );
  testWidgets(
    'editor validasi lalu menyimpan dan membuka ulang ulasan untuk edit',
    (tester) async {
      await show(
        tester,
        Builder(
          builder: (context) => PillButton(
            label: 'Buka editor',
            onPressed: () => showAppSheet<void>(
              context,
              title: 'Bagaimana pengalamanmu?',
              builder: (_) =>
                  ReviewEditor(kos: detail().kos, own: null, userId: 2),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka editor'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Simpan ulasan'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(find.text('Pilih 1–5 bintang.'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('4 bintang'));
      await tester.enterText(find.byType(TextField), 'Kamar bersih dan nyaman');
      await tester.ensureVisible(find.text('Simpan ulasan'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Simpan ulasan'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await settle(tester);
      final own = (await tester.runAsync(() => social.reviews.mine(2)))!.single;
      expect(own.rating, 4);
      expect(own.komentar, 'Kamar bersih dan nyaman');
      await show(tester, ReviewEditor(kos: detail().kos, own: own, userId: 2));
      expect(find.text('Kamar bersih dan nyaman'), findsOneWidget);
      expect(find.text('Simpan perubahan'), findsOneWidget);
    },
  );
  testWidgets('moderasi menolak pencari pada akses langsung', (tester) async {
    await show(tester, const ReviewModeration(kosId: 1, kosName: 'Kos Teduh'));
    expect(
      find.text('Halaman ini tidak tersedia untuk akunmu.'),
      findsOneWidget,
    );
    expect(find.text('Hapus ulasan'), findsNothing);
  });
  testWidgets(
    'admin membatalkan lalu mengonfirmasi hapus ulasan dan memperbarui daftar',
    (tester) async {
      await tester.runAsync(
        () => social.reviews.save(2, 1, 5, 'Kos sangat nyaman'),
      );
      sessions.current = const AppUser(
        id: 4,
        nama: 'Admin',
        email: '4@test.id',
        role: Role.admin,
        statusAktif: 'aktif',
        dibuatPada: '2026-12-15',
      );
      await tester.runAsync(() => state.signIn(sessions.current!));
      await show(
        tester,
        const ReviewModeration(kosId: 1, kosName: 'Kos Teduh'),
        login: false,
      );
      expect(find.text('Kos sangat nyaman'), findsOneWidget);
      await tester.tap(find.text('Hapus ulasan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(() => social.reviews.forKos(1)))!.length,
        1,
      );
      await tester.tap(find.text('Hapus ulasan'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Hapus Ulasan'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await settle(tester);
      expect(await tester.runAsync(() => social.reviews.forKos(1)), isEmpty);
      expect(find.text('Belum ada ulasan.'), findsOneWidget);
    },
  );
  testWidgets(
    'root memasang tab favorit A7 dan editor A4 ke SQLite A5 tanpa override',
    (tester) async {
      SharedPreferences.setMockInitialValues({SessionStore.key: 2});
      await tester.runAsync(() => social.favorites.toggle(2, 1));
      await tester.pumpWidget(
        KoswataBootstrapApp(
          openAuth: () async => f.users,
          socialServices: social,
          featureBuilders: {
            AppPage.beranda: (_) => const Text('Beranda fixture'),
          },
          searchServices: SearchServices(calendar: CalendarFixture()),
          detailServices: DetailServices(
            repository: DetailFixture(),
            mapBuilder: (_, lat, lng) => const Text('Peta fixture'),
          ),
        ),
      );
      await settle(tester);
      await tester.tap(find.text('Favorit'));
      await settle(tester);
      expect(find.byType(FavoritPage), findsOneWidget);
      expect(find.byType(KosCard), findsOneWidget);
      tester.widget<KosCard>(find.byType(KosCard)).onOpen();
      await settle(tester);
      await tap(tester, find.text('Tulis ulasan'));
      expect(find.byType(ReviewEditor), findsOneWidget);
      await tester.ensureVisible(find.bySemanticsLabel('5 bintang'));
      await tester.tap(find.bySemanticsLabel('5 bintang'));
      await tester.enterText(
        find.byType(TextField),
        'Sambungan detail berhasil',
      );
      await tester.ensureVisible(find.text('Simpan ulasan'));
      await tester.tap(find.text('Simpan ulasan'));
      await settle(tester);
      expect(
        (await tester.runAsync(() => social.reviews.mine(2)))!.single.komentar,
        'Sambungan detail berhasil',
      );
      expect(find.byType(ReviewEditor), findsNothing);
      // Hapus ulasan sendiri memakai aksi A4 pada DAO yang sama.
      await tap(tester, find.text('Hapus'));
      await tap(tester, find.text('Hapus ulasan'));
      await settle(tester);
      expect(await tester.runAsync(() => social.reviews.mine(2)), isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'editor pada layar sempit mendukung teks besar keyboard dan error simpan',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await show(
        tester,
        Builder(
          builder: (ctx) => PillButton(
            label: 'Buka',
            onPressed: () => showAppSheet<void>(
              ctx,
              title: 'Bagaimana pengalamanmu?',
              builder: (_) =>
                  ReviewEditor(kos: detail().kos, own: null, userId: 2),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.bySemanticsLabel('5 bintang'));
      await tester.tap(find.bySemanticsLabel('5 bintang'));
      await tester.enterText(find.byType(TextField), 'Komentar pengujian');
      await tester.runAsync(() => f.db.execute('DROP TABLE ulasan'));
      await tester.ensureVisible(find.text('Simpan ulasan'));
      await tester.tap(find.text('Simpan ulasan'));
      await settle(tester);
      expect(
        find.text('Ulasan belum dapat disimpan. Coba lagi.'),
        findsOneWidget,
      );
      expect(find.byType(ReviewEditor), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
