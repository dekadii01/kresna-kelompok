import 'package:flutter/widgets.dart';

import '../models/auth.dart';
import '../models/user.dart';
import '../utils/session.dart';
import 'app_state.dart';

/// Callback R1 membuka satu AppDatabase, lalu mengembalikan users DAO A1.
/// R1 belum tersedia: tidak ada fallback database/akun demo permanen di A1.
class AuthServices implements SessionGateway {
  AuthServices({required this.openAuth, SessionStore? store})
    : store = store ?? SessionStore();
  final Future<AuthRepository> Function() openAuth;
  final SessionStore store;
  AuthRepository? _repository;
  Future<void>? _opening;

  AuthRepository get users =>
      _repository ?? (throw StateError('Database belum siap.'));
  Future<void> initialize() async {
    if (_repository != null) return;
    final pending = _opening ??= Future<AuthRepository>.sync(openAuth)
        .then<void>((repo) {
          _repository = repo;
        });
    try {
      await pending;
    } catch (_) {
      if (identical(_opening, pending)) _opening = null;
      rethrow;
    }
  }

  @override
  Future<int?> read() => store.read();
  @override
  Future<void> write(int id) => store.write(id);
  @override
  Future<void> clear() => store.clear();
  @override
  Future<AppUser?> findById(int id) => users.findById(id);
}

class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.services, required super.child});
  final AuthServices services;
  static AuthServices read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AuthScope>()!.services;
  @override
  bool updateShouldNotify(AuthScope oldWidget) =>
      !identical(services, oldWidget.services);
}
