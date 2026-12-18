import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/admin_user_services.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/models/admin_user.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/admin/kelola_user_page.dart';
import 'package:temu_kos/widgets/bottom_nav.dart';
import 'package:temu_kos/widgets/common.dart';
import 'package:temu_kos/utils/session.dart';

import '../navigation/navigation_test.dart' show TestSessions;
import 'fixture.dart';

class ControlledUsers implements AdminUserRepository {
  ControlledUsers(this.source);
  final AdminUserRepository source;
  final gate = Completer<void>();
  bool delay = false, fail = false;
  int toggles = 0, loads = 0;
  @override
  Future<List<UserSummary>> listForAdmin(int id) async {
    loads++;
    if (fail) throw StateError('fixture');
    return source.listForAdmin(id);
  }

  @override
  Future<UserSummary> summaryForAdmin(int actor, int target) =>
      source.summaryForAdmin(actor, target);
  @override
  Future<void> setActive(
    int actor,
    int target,
    bool active, {
    bool? expectedActive,
  }) async {
    toggles++;
    if (delay) await gate.future;
    return source.setActive(
      actor,
      target,
      active,
      expectedActive: expectedActive,
    );
  }

  @override
  Future<void> deleteUser(int actor, int target) =>
      source.deleteUser(actor, target);
}

Future<void> settleAdmin(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (i >= 10 &&
        !tester.binding.hasScheduledFrame &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

Future<void> tapAdmin(WidgetTester tester, Finder f) async {
  final scroll = find.byWidgetPredicate(
    (w) =>
        w is Scrollable &&
        w.axisDirection == AxisDirection.down &&
        w.physics is! NeverScrollableScrollPhysics,
  );
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      250,
      scrollable: scroll.last,
      maxScrolls: 40,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  for (var i = 0; i < 5 && f.hitTestable().evaluate().isEmpty; i++) {
    await tester.drag(scroll.last, const Offset(0, -140));
    await tester.pumpAndSettle();
  }
  await tester.tap(f);
  await settleAdmin(tester);
}

void main() {
  late AdminFixture f;
  late AppState state;
  late TestSessions sessions;
  late ControlledUsers repository;
  setUp(() async {
    f = await AdminFixture.create();
    repository = ControlledUsers(f.users);
    sessions = TestSessions();
    for (final id in [1, 2, 3, 4, 5, 11]) {
      sessions.users[id] = (await f.users.findById(id))!;
    }
    state = AppState(sessions: sessions);
  });
  tearDown(() async {
    state.dispose();
    await f.dispose();
  });
  Future<void> show(
    WidgetTester tester, {
    int? actor = 1,
    bool missing = false,
  }) async {
    if (actor != null) {
      await tester.runAsync(() => state.signIn(sessions.users[actor]!));
    }
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: AdminUserScope(
          repository: missing ? null : repository,
          child: MaterialApp(
            theme: buildTheme(),
            navigatorKey: rootNavigatorKey,
            scaffoldMessengerKey: rootMessengerKey,
            locale: const Locale('id', 'ID'),
            supportedLocales: const [Locale('id', 'ID')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Scaffold(body: SafeArea(child: KelolaUserPage())),
          ),
        ),
      ),
    );
    await settleAdmin(tester);
  }

  Future<void> detail(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField).first, name);
    await tester.pumpAndSettle();
    await tapAdmin(tester, find.text('Lihat detail'));
  }

  testWidgets(
    'akses langsung tamu pencari dan pemilik ditolak tanpa query privat',
    (tester) async {
      for (final actor in [null, 2, 4]) {
        await show(tester, actor: actor);
        expect(
          find.text('Halaman ini tidak tersedia untuk akunmu.'),
          findsOneWidget,
        );
        expect(repository.loads, 0);
        expect(find.text('Alya'), findsNothing);
      }
    },
  );
  testWidgets('pencarian nama email dan kombinasi role status serta reset', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('6 akun terdaftar'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'USER3@TEST.ID');
    await tester.pumpAndSettle();
    expect(find.text('1 akun ditemukan'), findsOneWidget);
    expect(find.text('Nadia'), findsOneWidget);
    await tapAdmin(tester, find.text('Reset filter'));
    await tester.tap(find.byType(DropdownButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pemilik kos').last);
    await tester.pumpAndSettle();
    expect(find.text('2 akun ditemukan'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nonaktif').last);
    await tester.pumpAndSettle();
    expect(find.text('Akunnya belum ketemu.'), findsOneWidget);
    await tapAdmin(tester, find.text('Reset filter'));
    expect(find.text('6 akun terdaftar'), findsOneWidget);
  });
  testWidgets(
    'detail Super Admin terlindungi dan pemilik berkos tidak bisa dihapus',
    (tester) async {
      await show(tester);
      await detail(tester, 'Admin Dua');
      expect(
        find.text(
          'Akun Super Admin dilindungi dan tidak dapat dinonaktifkan atau dihapus.',
        ),
        findsOneWidget,
      );
      expect(find.text('Hapus User'), findsNothing);
      expect(find.text('Nonaktifkan'), findsNothing);
      Navigator.of(tester.element(find.text('Detail pengguna'))).pop();
      await tester.pumpAndSettle();
      await detail(tester, 'Pemilik Kos');
      expect(
        find.text('Akun masih memiliki 1 kos sehingga tidak dapat dihapus.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<PillButton>(find.widgetWithText(PillButton, 'Hapus User'))
            .onPressed,
        isNull,
      );
    },
  );
  testWidgets(
    'nonaktifkan dengan konfirmasi batal lalu berhasil dan dapat diaktifkan kembali',
    (tester) async {
      await show(tester);
      await detail(tester, 'Alya');
      await tapAdmin(tester, find.text('Nonaktifkan'));
      await tapAdmin(tester, find.text('Batal'));
      expect(
        (await tester.runAsync(() => f.users.findById(2)))!.isActive,
        true,
      );
      await detail(tester, 'Alya');
      await tapAdmin(tester, find.text('Nonaktifkan'));
      await tapAdmin(tester, find.text('Nonaktifkan'));
      expect(
        (await tester.runAsync(() => f.users.findById(2)))!.isActive,
        false,
      );
      await detail(tester, 'Alya');
      await tapAdmin(tester, find.text('Aktifkan'));
      await tapAdmin(tester, find.text('Aktifkan'));
      expect(
        (await tester.runAsync(() => f.users.findById(2)))!.isActive,
        true,
      );
    },
  );
  testWidgets(
    'hapus pencari lewat UI menyegarkan daftar dan tetap menjaga riwayat',
    (tester) async {
      await show(tester);
      await detail(tester, 'Alya');
      await tapAdmin(tester, find.text('Hapus User'));
      await tapAdmin(tester, find.text('Ya, Hapus'));
      expect(await tester.runAsync(() => f.users.findById(2)), isNull);
      expect(find.text('Akunnya belum ketemu.'), findsOneWidget);
      final resident = await tester.runAsync(
        () => f.auth.db.query('penghuni', where: 'id = 10'),
      );
      expect(resident!.single['user_id'], isNull);
      expect(resident.single['tanggal_keluar'], isNull);
      expect(
        await tester.runAsync(() => f.auth.db.query('barang')),
        hasLength(1),
      );
      expect(
        await tester.runAsync(() => f.auth.db.query('pembayaran')),
        hasLength(1),
      );
    },
  );
  testWidgets(
    'detail memuat data terbaru dan DAO menolak status stale saat konfirmasi',
    (tester) async {
      await show(tester);
      await tester.runAsync(
        () => f.users.setActive(1, 2, false),
      ); // daftar masih menampilkan snapshot lama
      await detail(tester, 'Alya');
      expect(find.text('Aktifkan'), findsOneWidget);
      await tapAdmin(tester, find.text('Aktifkan'));
      await tester.runAsync(
        () => f.users.setActive(1, 2, true),
      ); // berubah selama konfirmasi terbuka
      await tapAdmin(tester, find.text('Aktifkan'));
      expect(
        find.text('Status akun berubah. Muat ulang detail pengguna.'),
        findsOneWidget,
      );
      expect(
        (await tester.runAsync(() => f.users.findById(2)))!.isActive,
        true,
      );
    },
  );
  testWidgets(
    'error muat memiliki retry dan repository tidak dipalsukan menjadi kosong',
    (tester) async {
      repository.fail = true;
      await show(tester);
      expect(find.text('Data belum dapat dimuat. Coba lagi.'), findsOneWidget);
      repository.fail = false;
      await tapAdmin(tester, find.text('Coba lagi'));
      expect(find.text('6 akun terdaftar'), findsOneWidget);
    },
  );
  testWidgets(
    'default tab User pada root memakai DAO admin yang sama dengan auth',
    (tester) async {
      SharedPreferences.setMockInitialValues({SessionStore.key: 1});
      await tester.pumpWidget(
        KoswataBootstrapApp(openAuth: () async => f.users, adminUsers: f.users),
      );
      await settleAdmin(tester);
      await tester.tap(find.text('User'));
      await settleAdmin(tester);
      expect(find.byType(KelolaUserPage), findsOneWidget);
      expect(find.byType(RoleBottomNav), findsOneWidget);
      expect(find.text('6 akun terdaftar'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('callback berulang tidak membuat dua konfirmasi atau mutasi', (
    tester,
  ) async {
    repository.delay = true;
    await show(tester);
    await detail(tester, 'Alya');
    final action = tester
        .widget<PillButton>(find.widgetWithText(PillButton, 'Nonaktifkan'))
        .onPressed!;
    action();
    action();
    await tester.pumpAndSettle();
    expect(find.text('Nonaktifkan akun?'), findsOneWidget);
    final confirm = tester
        .widget<PillButton>(find.widgetWithText(PillButton, 'Nonaktifkan'))
        .onPressed!;
    confirm();
    await tester.pumpAndSettle();
    expect(repository.toggles, 1);
    repository.gate.complete();
    await settleAdmin(tester);
    expect((await tester.runAsync(() => f.users.findById(2)))!.isActive, false);
  });
  testWidgets(
    'layar sempit teks besar keyboard serta detail nama email panjang aman',
    (tester) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(
        () => f.auth.db.update('users', {
          'nama': 'Nama penghuni yang panjang untuk memastikan tata letak tetap terbaca',
          'email': 'alamat.surel.penghuni.yang.panjang.sekali@contoh.test',
        }, where: 'id = 2'),
      );
      await show(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await detail(tester, 'alamat.surel.penghuni');
      expect(find.text('Detail pengguna'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
