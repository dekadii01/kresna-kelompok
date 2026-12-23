import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/feature_pages.dart';
import 'package:temu_kos/app/root_gate.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/pages/pemilik/pemilik_shell.dart';
import 'package:temu_kos/widgets/app_icon.dart';
import 'package:temu_kos/widgets/bottom_nav.dart';

AppUser user(
  int id,
  String role, {
  String verification = Verification.pending,
}) => AppUser(
  id: id,
  nama: 'Anggota $id',
  email: 'anggota$id@example.test',
  role: role,
  statusAktif: 'aktif',
  dibuatPada: '2026-12-14',
  statusVerifikasi: role == Role.pemilik ? verification : null,
  catatanPenolakan: verification == Verification.rejected
      ? 'Dokumen perlu diperbaiki.'
      : null,
  diverifikasiPada: verification == Verification.approved ? '2026-12-14' : null,
);

class TestSessions implements SessionGateway {
  final users = <int, AppUser>{};
  int? stored;
  @override
  Future<int?> read() async => stored;
  @override
  Future<void> write(int id) async {
    stored = id;
  }

  @override
  Future<void> clear() async {
    stored = null;
  }

  @override
  Future<AppUser?> findById(int id) async => users[id];
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});
  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int count = 0;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => count++),
    child: Text('Hitung $count'),
  );
}

Finder nav(String label) =>
    find.descendant(of: find.byType(RoleBottomNav), matching: find.text(label));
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
  late TestSessions sessions;
  late AppState state;
  setUp(() {
    sessions = TestSessions();
    state = AppState(sessions: sessions);
  });
  tearDown(() => state.dispose());
  Future<void> signIn(
    int id,
    String role, {
    String verification = Verification.pending,
  }) async {
    final account = user(id, role, verification: verification);
    sessions.users[id] = account;
    await state.signIn(account);
  }

  Future<void> show(
    WidgetTester tester, {
    Map<AppPage, WidgetBuilder> builders = const {},
  }) => tester.pumpWidget(
    AppScope(
      state: state,
      child: FeaturePages(
        builders: builders,
        child: AuthDestinations(
          builders: const {},
          child: MaterialApp(
            theme: buildTheme(),
            navigatorKey: rootNavigatorKey,
            scaffoldMessengerKey: rootMessengerKey,
            locale: const Locale('id', 'ID'),
            supportedLocales: const [Locale('id', 'ID')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const RootGate(),
          ),
        ),
      ),
    ),
  );

  testWidgets('menu lima role, ikon tengah dan jarak pusat seragam', (
    tester,
  ) async {
    for (final (role, labels) in [
      (Role.pencari, ['Beranda', 'Cari', 'Kos Saya', 'Favorit', 'Profil']),
      (
        Role.pemilik,
        ['Dashboard', 'Kamar', 'Penghuni', 'Pembayaran', 'Profil'],
      ),
      (Role.admin, ['Dashboard', 'Verifikasi', 'User', 'Kos', 'Profil']),
    ]) {
      await tester.runAsync(() => signIn(1, role));
      await show(tester);
      await tester.pumpAndSettle();
      for (final label in labels) {
        expect(nav(label), findsOneWidget);
      }
      final icons = find.descendant(
        of: find.byType(RoleBottomNav),
        matching: find.byType(AppIcon),
      );
      expect(icons, findsNWidgets(5));
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.getSize(find.byType(RoleBottomNav)).height, 73);
      final centers = [
        for (var i = 0; i < 5; i++) tester.getCenter(icons.at(i)).dx,
      ];
      expect(centers[2], closeTo(400, .1));
      for (var i = 2; i < 5; i++) {
        expect(
          centers[i] - centers[i - 1],
          closeTo(centers[1] - centers[0], .1),
        );
      }
      expect(tester.widget<AppIcon>(icons.first).name, 'house');
      expect(
        tester
            .widget<RoleBottomNav>(find.byType(RoleBottomNav))
            .horizontalPadding,
        role != Role.pencari,
      );
    }
  });

  testWidgets(
    'lazy tab, state bertahan, goTab dari route dan back ke tab awal',
    (tester) async {
      await tester.runAsync(() => signIn(1, Role.pencari));
      var kosBuilds = 0;
      await show(
        tester,
        builders: {
          AppPage.beranda: (_) => const CounterPage(),
          AppPage.kosSaya: (_) {
            kosBuilds++;
            return const Text('Kos Saya fixture');
          },
        },
      );
      await tester.pumpAndSettle();
      expect(kosBuilds, 0);
      await tap(tester, find.text('Hitung 0'));
      await tap(tester, nav('Kos Saya'));
      expect(find.text('Kos Saya fixture'), findsOneWidget);
      await tap(tester, nav('Beranda'));
      expect(find.text('Hitung 1'), findsOneWidget);
      rootNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: TextButton(
              onPressed: () => state.goTab(2),
              child: const Text('Buka Kos Saya'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Buka Kos Saya'));
      expect(rootNavigatorKey.currentState!.canPop(), false);
      expect(state.tab.value, 2);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(state.tab.value, 0);
      expect(find.text('Hitung 1'), findsOneWidget);
    },
  );

  testWidgets('akun berganti membuang state tab dan data akun sebelumnya', (
    tester,
  ) async {
    await tester.runAsync(() => signIn(1, Role.pencari));
    await show(tester, builders: {AppPage.beranda: (_) => const CounterPage()});
    await tester.pumpAndSettle();
    await tap(tester, find.text('Hitung 0'));
    await tester.runAsync(() => signIn(2, Role.pencari));
    await tester.pumpAndSettle();
    expect(find.text('Hitung 0'), findsOneWidget);
    expect(find.text('Hitung 1'), findsNothing);
  });

  testWidgets('guard role pada tujuan langsung dan scaffold pemilik', (
    tester,
  ) async {
    state.continueAsGuest();
    var opened = false;
    await show(
      tester,
      builders: {
        AppPage.pembayaran: (_) {
          opened = true;
          return const Text('Rahasia');
        },
      },
    );
    await tester.pumpAndSettle();
    rootNavigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const FeaturePage(AppPage.pembayaran),
      ),
    );
    await tester.pumpAndSettle();
    expect(opened, false);
    expect(
      find.text('Halaman ini tidak tersedia untuk akunmu.'),
      findsOneWidget,
    );
    rootNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    rootNavigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OwnerPushedScaffold(current: 0, child: Text('Data pemilik')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Data pemilik'), findsNothing);
    expect(find.text('Akses tidak tersedia.'), findsOneWidget);
  });

  testWidgets('guest tetap punya Kos Saya, profil, bantuan dan tentang', (
    tester,
  ) async {
    state.continueAsGuest();
    await show(tester);
    await tester.pumpAndSettle();
    await tap(tester, nav('Kos Saya'));
    expect(state.tab.value, 2);
    await tap(tester, nav('Profil'));
    expect(find.text('Halo, penjelajah.'), findsOneWidget);
    await tap(tester, find.text('Bantuan singkat'));
    expect(find.text('Sedikit bantuan'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Tutup'));
    await tap(tester, find.text('Tentang Koswata'));
    expect(find.text('Tempat pulang, awal cerita.'), findsOneWidget);
  });

  testWidgets('profil menautkan Kos Saya dan logout konfirmasi batal/sukses', (
    tester,
  ) async {
    await tester.runAsync(() => signIn(1, Role.pencari));
    await show(tester);
    await tester.pumpAndSettle();
    await tap(tester, nav('Profil'));
    expect(find.text('anggota1@example.test'), findsOneWidget);
    await tap(tester, find.text('Kos Saya dan riwayat'));
    expect(state.tab.value, 2);
    await tap(tester, nav('Profil'));
    await tap(tester, find.text('Keluar dari akun'));
    await tap(tester, find.text('Batal'));
    expect(state.signedIn, true);
    await tap(tester, find.text('Keluar dari akun'));
    await tap(tester, find.text('Ya, keluar'));
    // Antrean storage fixture dibuat pada zona async nyata saat signIn.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(state.signedIn, false);
    expect(sessions.stored, isNull);
    expect(find.byType(RoleBottomNav), findsNothing);
  });

  testWidgets('status pemilik pending rejected approved terbaca dari sesi', (
    tester,
  ) async {
    for (final (status, label) in [
      (Verification.pending, 'Menunggu verifikasi admin'),
      (Verification.rejected, 'Pengajuan pemilik ditolak'),
      (Verification.approved, 'Akun pemilik terverifikasi'),
    ]) {
      await tester.runAsync(
        () => signIn(1, Role.pemilik, verification: status),
      );
      await show(tester);
      await tester.pumpAndSettle();
      state.goTab(4);
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
      if (status == Verification.rejected) {
        expect(find.text('Dokumen perlu diperbaiki.'), findsOneWidget);
      }
      if (status == Verification.approved) {
        expect(find.textContaining('14 Des 2026'), findsOneWidget);
      }
    }
  });

  testWidgets(
    'navigasi/profil sempit, teks besar dan keyboard tanpa overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final role in [Role.pencari, Role.pemilik, Role.admin]) {
        await tester.runAsync(() => signIn(1, role));
        await show(tester);
        await tester.pumpAndSettle();
        await tap(tester, nav('Profil'));
        expect(tester.takeException(), isNull);
      }
    },
  );
}
