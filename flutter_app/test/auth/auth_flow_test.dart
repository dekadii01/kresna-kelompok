import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/utils/password.dart';
import 'package:temu_kos/utils/session.dart';
import 'package:temu_kos/pages/auth/login_page.dart';
import 'package:temu_kos/pages/auth/register_page.dart';

import 'fixture.dart';

Future<void> settleAuth(WidgetTester tester) async {
  // FFI melakukan IO di isolate nyata, di luar jam virtual widget test.
  // Pada mesin sibuk IO bisa lebih lama dari 10 putaran; selama spinner masih
  // berjalan beri waktu nyata lagi, sebab pumpAndSettle hanya memajukan jam virtual.
  for (
    var i = 0;
    i < 10 || (i < 200 && tester.binding.hasScheduledFrame);
    i++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 250));
  }
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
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
  await settleAuth(tester);
}

void main() {
  late AuthFixture fixture;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    fixture = await AuthFixture.create();
  });
  tearDown(() async => fixture.dispose());

  testWidgets(
    'auth layar sempit dengan teks besar, keyboard dan reduced motion',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        KoswataBootstrapApp(openAuth: () async => fixture.users),
      );
      await settleAuth(tester);
      expect(find.byType(LoginPage), findsOneWidget);
      await tapVisible(tester, find.text('Daftar'));
      expect(find.byType(RegisterPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('login error, tampil password, sukses, lalu logout persisten', (
    tester,
  ) async {
    await tester.runAsync(
      () => fixture.users.register(
        nama: 'Made',
        email: 'made@example.com',
        password: 'rahasia123',
        role: Role.pencari,
      ),
    );
    await tester.pumpWidget(
      KoswataBootstrapApp(openAuth: () async => fixture.users),
    );
    await settleAuth(tester);
    expect(find.byType(LoginPage), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' MADE@example.com ');
    await tester.enterText(fields.at(1), 'salah123');
    await tapVisible(tester, find.byTooltip('Tampilkan password'));
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: fields.at(1), matching: find.byType(TextField)),
          )
          .obscureText,
      false,
    );
    await tapVisible(tester, find.text('Masuk'));
    expect(find.text('Email atau password salah.'), findsOneWidget);
    await tester.enterText(fields.at(1), 'rahasia123');
    await tapVisible(tester, find.text('Masuk'));
    await tapVisible(tester, find.text('Profil'));
    expect(find.text('Made'), findsOneWidget);
    await tapVisible(tester, find.text('Keluar dari akun'));
    await tapVisible(tester, find.text('Ya, keluar'));
    expect(find.byType(LoginPage), findsOneWidget);
    expect(await SessionStore().read(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'registrasi pemilik sesuai referensi, satu akun lalu status pending',
    (tester) async {
      await tester.pumpWidget(
        KoswataBootstrapApp(openAuth: () async => fixture.users),
      );
      await settleAuth(tester);
      await tapVisible(tester, find.text('Daftar'));
      expect(find.byType(RegisterPage), findsOneWidget);
      await tapVisible(tester, find.text('Pemilik kos'));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Pemilik Baru');
      await tester.enterText(fields.at(1), 'OWNER@example.com');
      await tester.enterText(fields.at(2), 'rahasia123');
      await tester.enterText(fields.at(3), 'beda123');
      await tapVisible(tester, find.text('Daftar'));
      expect(find.text('Password belum sama.'), findsOneWidget);
      await tester.enterText(fields.at(3), 'rahasia123');
      await tapVisible(tester, find.text('Daftar'));
      expect(find.byType(RegisterPage), findsNothing);
      await tapVisible(tester, find.text('Profil'));
      expect(find.textContaining('Verifikasi: Menunggu'), findsOneWidget);
      final rows = await tester.runAsync(() => fixture.db.query('users'));
      expect(rows, hasLength(1));
      expect(rows!.single['role'], Role.pemilik);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('tamu lalu login dari route pushed membersihkan stack', (
    tester,
  ) async {
    await tester.runAsync(
      () => fixture.users.register(
        nama: 'Made',
        email: 'made@example.com',
        password: 'rahasia123',
        role: Role.pencari,
      ),
    );
    await tester.pumpWidget(
      KoswataBootstrapApp(openAuth: () async => fixture.users),
    );
    await settleAuth(tester);
    await tapVisible(tester, find.text('Jelajahi kos dulu'));
    await tapVisible(tester, find.text('Profil'));
    expect(find.text('Halo, penjelajah.'), findsOneWidget);
    expect(await SessionStore().read(), isNull);
    await tapVisible(tester, find.text('Masuk ke akun'));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'made@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
    await tapVisible(tester, find.text('Masuk'));
    expect(find.byType(LoginPage), findsNothing);
    expect(rootNavigatorKey.currentState!.canPop(), false);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'restart routing semua role; resume akun nonaktif mengeluarkan sesi',
    (tester) async {
      for (final role in [Role.pencari, Role.pemilik, Role.admin]) {
        final salt = PasswordHasher.newSalt();
        final id = await tester.runAsync(
          () => fixture.db.insert('users', {
            'nama': role,
            'email': '$role@example.com',
            'password_hash': PasswordHasher.hash('rahasia123', salt),
            'salt': salt,
            'role': role,
            'status_aktif': 'aktif',
            'status_verifikasi': role == Role.pemilik
                ? Verification.rejected
                : null,
            'dibuat_pada': '2026-12-14',
          }),
        );
        await SessionStore().write(id!);
        await tester.pumpWidget(
          KoswataBootstrapApp(
            openAuth: () async => fixture.users,
            destinations: {
              for (final r in [Role.pencari, Role.pemilik, Role.admin])
                r: (_) => Scaffold(body: Text('Tujuan $r')),
            },
          ),
        );
        await settleAuth(tester);
        expect(find.text('Tujuan $role'), findsOneWidget);
        if (role == Role.pencari) {
          await tester.runAsync(
            () => fixture.db.update(
              'users',
              {'status_aktif': 'nonaktif'},
              where: 'id = ?',
              whereArgs: [id],
            ),
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await settleAuth(tester);
          expect(find.byType(LoginPage), findsOneWidget);
          expect(await SessionStore().read(), isNull);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      }
    },
  );

  testWidgets('splash gagal membuka DB dapat retry hingga login', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () {
          if (++attempts == 1) throw StateError('disk gagal');
          return Future.value(fixture.users);
        },
      ),
    );
    await settleAuth(tester);
    expect(find.text('Coba lagi'), findsOneWidget);
    await tapVisible(tester, find.text('Coba lagi'));
    expect(attempts, 2);
    expect(find.byType(LoginPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
