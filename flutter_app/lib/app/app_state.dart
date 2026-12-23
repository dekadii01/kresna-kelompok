import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/clock.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// A1 mengimplementasikan penyimpanan ID sesi dan pembacaan user SQLite R1.
/// A2 tidak menyimpan akun bisnis atau menganggap user dari UI telah sah.
abstract interface class SessionGateway {
  Future<int?> read();
  Future<void> write(int userId);
  Future<void> clear();
  Future<AppUser?> findById(int userId);
}

/// State UI bersama. Database tetap sumber data bisnis dan otorisasi DAO.
class AppState extends ChangeNotifier {
  AppState({this.sessions});

  final SessionGateway? sessions;
  AppUser? _user;
  bool _guest = false;
  int _version = 0;
  String? _day;
  String? _notice;
  bool _disposed = false;
  int _sessionGeneration = 0;
  Future<void> _writes = Future<void>.value();
  int _pendingWrites = 0;
  final ValueNotifier<int> tab = ValueNotifier<int>(0);

  AppUser? get user => _user;
  bool get isGuest => _user == null && _guest;
  bool get signedIn => _user != null;
  int get version => _version;
  SessionGateway get _gateway =>
      sessions ?? (throw StateError('SessionGateway A1 belum dipasang.'));

  String? takeNotice() {
    final value = _notice;
    _notice = null;
    return value;
  }

  /// A1 memanggil sebelum membuka UI; kegagalan storage diteruskan ke caller.
  Future<void> restoreSession() async {
    final gateway = _gateway;
    final generation = ++_sessionGeneration;
    final id = await gateway.read();
    if (_disposed || generation != _sessionGeneration) return;
    final fresh = id == null ? null : await gateway.findById(id);
    if (_disposed || generation != _sessionGeneration) return;
    if (id != null && (fresh == null || !fresh.isActive)) {
      await signOut(
        notice: 'Sesi tidak tersedia atau akun dinonaktifkan. Silakan masuk kembali.',
      );
      return;
    }
    _user = fresh;
    _guest = false;
    tab.value = 0;
    bump();
  }

  Future<void> signIn(AppUser user) async {
    final gateway = _gateway;
    final generation = ++_sessionGeneration;
    final fresh = await gateway.findById(user.id);
    if (_disposed || generation != _sessionGeneration) return;
    if (fresh == null || !fresh.isActive) {
      throw StateError('Akun tidak tersedia atau sedang dinonaktifkan.');
    }
    await _persist(generation, () => gateway.write(fresh.id));
    if (_disposed || generation != _sessionGeneration) return;
    _popToRoot();
    _user = fresh;
    _guest = false;
    _notice = null;
    tab.value = 0;
    bump();
  }

  /// Tamu hanya dapat dimasuki dari keadaan tanpa akun; akun harus logout dulu.
  void continueAsGuest() {
    if (_user != null || _pendingWrites > 0) {
      throw StateError('Selesaikan sesi akun sebelum memakai mode tamu.');
    }
    _sessionGeneration++;
    _popToRoot();
    _guest = true;
    tab.value = 0;
    bump();
  }

  Future<void> signOut({String? notice}) async {
    final gateway = _gateway;
    final generation = ++_sessionGeneration;
    _popToRoot();
    _user = null;
    _guest = false;
    _notice = notice;
    tab.value = 0;
    bump();
    await _persist(generation, gateway.clear);
  }

  Future<void> refreshSession() async {
    final current = _user;
    if (current == null) return;
    final generation = _sessionGeneration;
    final fresh = await _gateway.findById(current.id);
    if (_disposed || generation != _sessionGeneration) return;
    if (fresh == null || !fresh.isActive || fresh.role != current.role) {
      await signOut(notice: 'Sesi akun berubah. Silakan masuk kembali.');
      return;
    }
    // Kembali dari Maps/WhatsApp memanggil ini. Tanpa perubahan akun atau hari,
    // halaman tidak dimuat ulang supaya posisi gulir dan isian tidak hilang.
    if (_sameAccount(fresh, current) && Clock.today() == _day) return;
    _user = fresh;
    bump();
  }

  static bool _sameAccount(AppUser a, AppUser b) =>
      a.nama == b.nama &&
      a.email == b.email &&
      a.statusVerifikasi == b.statusVerifikasi &&
      a.catatanPenolakan == b.catatanPenolakan &&
      a.diverifikasiPada == b.diverifikasiPada;

  void _popToRoot() =>
      rootNavigatorKey.currentState?.popUntil((r) => r.isFirst);

  /// Urutkan write/clear agar sign-in yang lambat tidak menyimpan ID sesudah logout.
  Future<void> _persist(int generation, Future<void> Function() operation) {
    _pendingWrites++;
    final pending = _writes
        .then((_) async {
          if (!_disposed && generation == _sessionGeneration) await operation();
        })
        .whenComplete(() => _pendingWrites--);
    _writes = pending.catchError((Object _) {});
    return pending;
  }

  void bump() {
    if (_disposed) return;
    _version++;
    _day = Clock.today();
    notifyListeners();
  }

  void goTab(int index) {
    RangeError.checkValueInInterval(index, 0, 4, 'index');
    _popToRoot();
    tab.value = index;
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionGeneration++;
    tab.dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope harus dipasang di atas halaman.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope harus dipasang di atas halaman.');
    return scope!.notifier!;
  }
}
