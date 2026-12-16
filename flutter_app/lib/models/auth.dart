import 'user.dart';

/// Pesan domain autentikasi yang aman ditampilkan; error SQL tidak diteruskan.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

abstract interface class AuthRepository {
  Future<AppUser?> findById(int id);
  Future<AppUser> login(String email, String password);
  Future<AppUser> register({
    required String nama,
    required String email,
    required String password,
    required String role,
  });
}

/// Aturan input auth milik A1, dipakai bersama oleh form dan DAO.
/// Tidak menyediakan validator tanggal/nominal/wilayah milik R7.
class AuthRules {
  AuthRules._();
  static String normalizeEmail(String value) => value.trim().toLowerCase();
  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Nama wajib diisi.';
    return text.length > 80 ? 'Nama maksimal 80 karakter.' : null;
  }

  static String? email(String? value) {
    final text = normalizeEmail(value ?? '');
    if (text.isEmpty) return 'Email wajib diisi.';
    if (text.length > 120 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(text)) {
      return 'Masukkan email yang valid.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi.';
    if (value.length < 6) return 'Password minimal 6 karakter.';
    return value.length > 64 ? 'Password maksimal 64 karakter.' : null;
  }
}
