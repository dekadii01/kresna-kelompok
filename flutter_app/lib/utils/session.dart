import 'package:shared_preferences/shared_preferences.dart';

/// Hanya ID user di preferences. Role/status/hash selalu dari SQLite.
class SessionStore {
  static const key = 'temukos.session.user_id';
  Future<int?> read() async =>
      (await SharedPreferences.getInstance()).getInt(key);
  Future<void> write(int id) async {
    final ok = await (await SharedPreferences.getInstance()).setInt(key, id);
    if (!ok) throw StateError('Sesi belum dapat disimpan.');
  }

  Future<void> clear() async {
    final ok = await (await SharedPreferences.getInstance()).remove(key);
    if (!ok) throw StateError('Sesi belum dapat dihapus.');
  }
}
