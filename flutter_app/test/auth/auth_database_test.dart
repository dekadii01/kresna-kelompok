import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/auth_services.dart';
import 'package:temu_kos/database/user_dao.dart';
import 'package:temu_kos/models/auth.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/utils/password.dart';
import 'package:temu_kos/utils/session.dart';

import 'fixture.dart';

class FailingClearStore extends SessionStore {
  @override
  Future<void> clear() async => throw StateError('Storage tidak tersedia');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthFixture fixture;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    fixture = await AuthFixture.create();
  });
  tearDown(() async => fixture.dispose());

  test(
    'pencabutan sesi tetap menutup akses meski preferences gagal dihapus',
    () async {
      final user = await fixture.users.register(
        nama: 'Made',
        email: 'made@example.com',
        password: 'rahasia123',
        role: Role.pencari,
      );
      final services = AuthServices(
        openAuth: () async => fixture.users,
        store: FailingClearStore(),
      );
      await services.initialize();
      final state = AppState(sessions: services);
      addTearDown(state.dispose);
      await state.signIn(user);
      await fixture.db.update('users', {'status_aktif': 'nonaktif'});
      await expectLater(state.refreshSession(), throwsStateError);
      expect(state.signedIn, false);
      expect(state.user, isNull);
    },
  );

  test(
    'registrasi normalisasi, salt unik dan hash tanpa password plaintext',
    () async {
      final one = await fixture.users.register(
        nama: '  Made  ',
        email: ' MADE@Example.COM ',
        password: 'rahasia123',
        role: Role.pencari,
      );
      final two = await fixture.users.register(
        nama: 'Dua',
        email: 'dua@example.com',
        password: 'rahasia123',
        role: Role.pemilik,
      );
      expect(one.nama, 'Made');
      expect(one.email, 'made@example.com');
      expect(one.statusVerifikasi, isNull);
      expect(two.statusVerifikasi, Verification.pending);
      final rows = await fixture.db.query('users');
      expect(rows[0]['salt'], isNot(rows[1]['salt']));
      expect(rows[0]['password_hash'], isNot(rows[1]['password_hash']));
      expect(rows[0]['password_hash'], isNot('rahasia123'));
      expect(
        PasswordHasher.verify(
          'rahasia123',
          rows[0]['salt'] as String,
          rows[0]['password_hash'] as String,
        ),
        true,
      );
      expect(one.dibuatPada, '2026-12-14');
    },
  );

  test(
    'email duplikat termasuk registrasi bersamaan ditolak oleh SQLite',
    () async {
      Future<Object> attempt(String email) async {
        try {
          return await fixture.users.register(
            nama: 'Made',
            email: email,
            password: 'rahasia123',
            role: Role.pencari,
          );
        } catch (e) {
          return e;
        }
      }

      final result = await Future.wait([
        attempt('made@example.com'),
        attempt(' MADE@example.com '),
      ]);
      expect(result.whereType<AppUser>(), hasLength(1));
      expect(
        result.whereType<AuthFailure>().single.message,
        contains('Email sudah terdaftar'),
      );
      expect(await fixture.db.query('users'), hasLength(1));
    },
  );

  test(
    'registrasi menolak admin/role liar dan input invalid lewat DAO langsung',
    () async {
      for (final role in [Role.admin, 'superadmin']) {
        await expectLater(
          fixture.users.register(
            nama: 'Made',
            email: 'made@example.com',
            password: 'rahasia123',
            role: role,
          ),
          throwsA(isA<AuthFailure>()),
        );
      }
      await expectLater(
        fixture.users.register(
          nama: '',
          email: 'bad',
          password: '123',
          role: Role.pencari,
        ),
        throwsA(isA<AuthFailure>()),
      );
      expect(await fixture.db.query('users'), isEmpty);
    },
  );

  test(
    'login ternormalisasi, error generik, parameter SQL dan akun nonaktif',
    () async {
      final user = await fixture.users.register(
        nama: 'Made',
        email: 'made@example.com',
        password: 'rahasia123',
        role: Role.pencari,
      );
      expect(
        (await fixture.users.login(' MADE@example.com ', 'rahasia123')).id,
        user.id,
      );
      for (final email in [
        'made@example.com',
        'none@example.com',
        "x'OR'1'='1@example.com",
      ]) {
        await expectLater(
          fixture.users.login(email, 'salah123'),
          throwsA(
            isA<AuthFailure>().having(
              (e) => e.message,
              'message',
              'Email atau password salah.',
            ),
          ),
        );
      }
      await fixture.db.update(
        'users',
        {'status_aktif': 'nonaktif'},
        where: 'id = ?',
        whereArgs: [user.id],
      );
      await expectLater(
        fixture.users.login('made@example.com', 'rahasia123'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('dinonaktifkan'),
          ),
        ),
      );
    },
  );

  test(
    'pemilik pending dan rejected dapat login dengan status jelas',
    () async {
      final user = await fixture.users.register(
        nama: 'Pemilik',
        email: 'owner@example.com',
        password: 'rahasia123',
        role: Role.pemilik,
      );
      expect(
        (await fixture.users.login(user.email, 'rahasia123')).statusVerifikasi,
        Verification.pending,
      );
      await fixture.db.update(
        'users',
        {'status_verifikasi': Verification.rejected},
        where: 'id = ?',
        whereArgs: [user.id],
      );
      expect(
        (await fixture.users.login(user.email, 'rahasia123')).statusVerifikasi,
        Verification.rejected,
      );
    },
  );

  test(
    'sesi pulih setelah reopen database dan hanya ID disimpan di preferences',
    () async {
      final user = await fixture.users.register(
        nama: 'Made',
        email: 'made@example.com',
        password: 'rahasia123',
        role: Role.pencari,
      );
      final services = AuthServices(openAuth: () async => fixture.users);
      await services.initialize();
      final state = AppState(sessions: services);
      await state.signIn(user);
      state.dispose();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {SessionStore.key});
      expect(prefs.getInt(SessionStore.key), user.id);
      await fixture.db.close();
      final reopened = await databaseFactoryFfi.openDatabase(fixture.path);
      try {
        final restoredServices = AuthServices(
          openAuth: () async => UserDao(reopened, today: () => '2026-12-14'),
        );
        await restoredServices.initialize();
        final restored = AppState(sessions: restoredServices);
        addTearDown(restored.dispose);
        await restored.restoreSession();
        expect(restored.user?.id, user.id);
        await restored.signOut();
        final next = AppState(sessions: restoredServices);
        addTearDown(next.dispose);
        await next.restoreSession();
        expect(next.signedIn, false);
      } finally {
        await reopened.close();
      }
    },
  );

  test('akun hilang/nonaktif saat startup menghapus sesi', () async {
    final user = await fixture.users.register(
      nama: 'Made',
      email: 'made@example.com',
      password: 'rahasia123',
      role: Role.pencari,
    );
    final services = AuthServices(openAuth: () async => fixture.users);
    await services.initialize();
    for (final remove in [false, true]) {
      await services.write(user.id);
      if (remove) {
        await fixture.db.delete('users');
      } else {
        await fixture.db.update('users', {'status_aktif': 'nonaktif'});
      }
      final state = AppState(sessions: services);
      await state.restoreSession();
      expect(state.user, isNull);
      expect(await services.read(), isNull);
      state.dispose();
    }
  });

  test(
    'bootstrap gagal sinkron dapat retry dan open bersamaan hanya sekali',
    () async {
      var count = 0;
      final services = AuthServices(
        openAuth: () {
          if (++count == 1) throw StateError('storage');
          return Future.value(fixture.users);
        },
      );
      await expectLater(services.initialize(), throwsStateError);
      await Future.wait([services.initialize(), services.initialize()]);
      expect(count, 2);
      expect(services.users, isA<UserDao>());
    },
  );
}
