import 'package:sqflite/sqflite.dart';

import '../models/auth.dart';
import '../models/user.dart';
import '../utils/password.dart';

/// DAO autentikasi A1. Koneksi dan tanggal WITA dipasok R1/R7, tanpa database
/// atau seed kedua. Operasi admin A8/link penghuni R4 belum termasuk di sini.
class UserDao implements AuthRepository {
  UserDao(this.db, {required this.today});
  final Database db;
  final String Function() today;

  /// Pembacaan internal sesi; jangan dijadikan API publik profil sembarang ID.
  @override
  Future<AppUser?> findById(int id) async {
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  @override
  Future<AppUser> register({
    required String nama,
    required String email,
    required String password,
    required String role,
  }) async {
    final error =
        AuthRules.name(nama) ??
        AuthRules.email(email) ??
        AuthRules.password(password);
    if (error != null) throw AuthFailure(error);
    if (role != Role.pencari && role != Role.pemilik) {
      throw const AuthFailure(
        'Registrasi hanya untuk pencari atau pemilik kos.',
      );
    }
    final salt = PasswordHasher.newSalt();
    try {
      return await db.transaction((txn) async {
        final id = await txn.insert('users', {
          'nama': nama.trim(),
          'email': AuthRules.normalizeEmail(email),
          'password_hash': PasswordHasher.hash(password, salt),
          'salt': salt,
          'role': role,
          'status_aktif': 'aktif',
          'status_verifikasi': role == Role.pemilik
              ? Verification.pending
              : null,
          'dibuat_pada': today(),
        });
        final rows = await txn.query(
          'users',
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );
        return AppUser.fromMap(rows.single);
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AuthFailure(
          'Email sudah terdaftar. Gunakan email lain atau masuk.',
        );
      }
      rethrow;
    }
  }

  @override
  Future<AppUser> login(String email, String password) async {
    final error = AuthRules.email(email) ?? AuthRules.password(password);
    if (error != null) throw AuthFailure(error);
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [AuthRules.normalizeEmail(email)],
      limit: 1,
    );
    if (rows.isEmpty ||
        !PasswordHasher.verify(
          password,
          rows.first['salt'] as String,
          rows.first['password_hash'] as String,
        )) {
      throw const AuthFailure('Email atau password salah.');
    }
    final user = AppUser.fromMap(rows.first);
    if (!user.isActive) {
      throw const AuthFailure(
        'Akun ini sedang dinonaktifkan. Hubungi admin Koswata.',
      );
    }
    return user;
  }
}
