import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/models/user.dart';
import 'package:temu_kos/utils/clock.dart';

AppUser account({String role = Role.pencari, String status = 'aktif'}) =>
    AppUser(
      id: 1,
      nama: 'Uji',
      email: 'uji@example.test',
      role: role,
      statusAktif: status,
      dibuatPada: '2026-12-14',
    );

class FakeSessions implements SessionGateway {
  AppUser? accountValue = account();
  int? stored;
  Completer<void>? slowWrite;
  Completer<AppUser?>? slowRead;
  @override
  Future<int?> read() async => stored;
  @override
  Future<void> write(int id) async {
    await slowWrite?.future;
    stored = id;
  }

  @override
  Future<void> clear() async {
    stored = null;
  }

  @override
  Future<AppUser?> findById(int id) =>
      slowRead?.future ?? Future.value(accountValue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bump memberi sinyal versi dan tab hanya 0-4', () {
    final state = AppState();
    addTearDown(state.dispose);
    var calls = 0;
    state.addListener(() => calls++);
    state.bump();
    state.goTab(2);
    expect(state.version, 1);
    expect(calls, 1);
    expect(state.tab.value, 2);
    expect(() => state.goTab(5), throwsRangeError);
  });
  test('gateway wajib; tidak ada login atau persistensi palsu', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await expectLater(state.signIn(account()), throwsStateError);
    expect(state.signedIn, false);
    state.continueAsGuest();
    expect(state.isGuest, true);
  });
  test('akun nonaktif ditolak dan ID tidak ditulis', () async {
    final gateway = FakeSessions()..accountValue = account(status: 'nonaktif');
    final state = AppState(sessions: gateway);
    addTearDown(state.dispose);
    await expectLater(state.signIn(account()), throwsStateError);
    expect(gateway.stored, isNull);
    expect(state.user, isNull);
  });
  test('sesi invalid dibersihkan dan notice hanya sekali', () async {
    final gateway = FakeSessions()
      ..stored = 1
      ..accountValue = null;
    final state = AppState(sessions: gateway);
    addTearDown(state.dispose);
    await state.restoreSession();
    expect(gateway.stored, isNull);
    expect(state.user, isNull);
    expect(state.takeNotice(), isNotNull);
    expect(state.takeNotice(), isNull);
  });
  test('perubahan role memutus sesi saat refresh', () async {
    final gateway = FakeSessions();
    final state = AppState(sessions: gateway);
    addTearDown(state.dispose);
    await state.signIn(account());
    gateway.accountValue = account(role: Role.pemilik);
    await state.refreshSession();
    expect(state.signedIn, false);
    expect(gateway.stored, isNull);
  });
  test('refresh tanpa perubahan akun tidak memuat ulang halaman', () async {
    addTearDown(Clock.useSystemTime);
    Clock.nowProvider = () => DateTime.utc(2026, 12, 23, 4);
    final gateway = FakeSessions();
    final state = AppState(sessions: gateway);
    addTearDown(state.dispose);
    await state.signIn(account());
    final version = state.version;

    await state.refreshSession();
    expect(state.version, version);

    Clock.nowProvider = () => DateTime.utc(2026, 12, 24, 4);
    await state.refreshSession();
    expect(state.version, version + 1);
  });
  test('refresh terlambat tidak memulihkan user setelah logout', () async {
    final gateway = FakeSessions();
    final state = AppState(sessions: gateway);
    addTearDown(state.dispose);
    await state.signIn(account());
    gateway.slowRead = Completer<AppUser?>();
    final refresh = state.refreshSession();
    await state.signOut();
    gateway.slowRead!.complete(account());
    await refresh;
    expect(state.user, isNull);
  });
  test(
    'logout menunggu write lambat lalu benar-benar membersihkan ID',
    () async {
      final gateway = FakeSessions()..slowWrite = Completer<void>();
      final state = AppState(sessions: gateway);
      addTearDown(state.dispose);
      final login = state.signIn(account());
      await Future<void>.delayed(Duration.zero);
      final logout = state.signOut();
      gateway.slowWrite!.complete();
      await Future.wait([login, logout]);
      expect(gateway.stored, isNull);
      expect(state.signedIn, false);
    },
  );
}
