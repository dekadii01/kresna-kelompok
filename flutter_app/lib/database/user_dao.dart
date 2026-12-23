import 'package:sqflite/sqflite.dart';

import '../models/auth.dart';
import '../models/admin_user.dart';
import '../models/user.dart';
import '../utils/password.dart';
import 'schema.dart';

/// DAO autentikasi A1 dan kelola user A8 pada koneksi R1 yang sama.
/// Clock WITA dipasok R7. Statistik/verifikasi R6 dan penautan R4 terpisah.
class UserDao implements AuthRepository, AdminUserRepository {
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

  // A8: semua query privat/mutasi dijaga dalam transaksi yang sama.
  // Hash/salt tidak dimuat ke ringkasan atau detail admin.
  static const _adminColumns =
      'u.id,u.nama,u.email,u.role,u.status_aktif,'
      'u.status_verifikasi,u.catatan_penolakan,u.diverifikasi_pada,u.dibuat_pada';
  static const _summary =
      'SELECT $_adminColumns, '
      '(SELECT COUNT(*) FROM kos k WHERE k.owner_id = u.id) AS kos_count, '
      'EXISTS(SELECT 1 FROM penghuni p WHERE p.user_id = u.id AND p.tanggal_keluar IS NULL) AS linked '
      'FROM users u';
  UserSummary _summaryRow(Map<String, Object?> r) => UserSummary(
    user: AppUser.fromMap(r),
    kosCount: r['kos_count'] as int,
    linkedActive: r['linked'] == 1,
  );
  Future<AppUser> _adminUserIn(DatabaseExecutor tx, int id) async {
    final rows = await tx.rawQuery(
      'SELECT $_adminColumns FROM users u WHERE u.id = ? LIMIT 1',
      [id],
    );
    if (rows.isEmpty) {
      throw const AdminUserFailure('Akun tidak ditemukan atau sudah dihapus.');
    }
    return AppUser.fromMap(rows.single);
  }

  Future<AppUser> _requireAdmin(DatabaseExecutor tx, int actorId) async {
    final actor = await _adminUserIn(tx, actorId);
    if (!actor.isAdmin || !actor.isActive) {
      throw const AdminUserFailure(
        'Halaman ini hanya tersedia untuk Super Admin aktif.',
      );
    }
    return actor;
  }

  @override
  Future<List<UserSummary>> listForAdmin(int actorId) => db.transaction((
    tx,
  ) async {
    await _requireAdmin(tx, actorId);
    return (await tx.rawQuery('$_summary ORDER BY u.nama COLLATE NOCASE,u.id'))
        .map(_summaryRow)
        .toList();
  });
  @override
  Future<UserSummary> summaryForAdmin(int actorId, int userId) =>
      db.transaction((tx) async {
        await _requireAdmin(tx, actorId);
        final rows = await tx.rawQuery('$_summary WHERE u.id = ? LIMIT 1', [
          userId,
        ]);
        if (rows.isEmpty) {
          throw const AdminUserFailure(
            'Akun tidak ditemukan atau sudah dihapus.',
          );
        }
        return _summaryRow(rows.single);
      });
  @override
  Future<void> setActive(
    int actorId,
    int userId,
    bool active, {
    bool? expectedActive,
  }) => db.transaction((tx) async {
    await _requireAdmin(tx, actorId);
    final target = await _adminUserIn(tx, userId);
    if (target.isAdmin) {
      throw const AdminUserFailure(
        'Akun Super Admin dilindungi dan tidak dapat diubah statusnya.',
      );
    }
    if (expectedActive != null && target.isActive != expectedActive) {
      throw const AdminUserFailure(
        'Status akun berubah. Muat ulang detail pengguna.',
      );
    }
    await tx.update(
      'users',
      {'status_aktif': active ? 'aktif' : 'nonaktif'},
      where: 'id = ?',
      whereArgs: [userId],
    );
  });

  /// Adaptasi deleteUser referensi: tidak checkout, menghapus penghuni, atau
  /// mengubah data uang/barang. FK SET NULL kelanjutan R1 menjaga snapshotnya.
  @override
  Future<void> deleteUser(int actorId, int userId) =>
      db.transaction((tx) async {
        final actor = await _requireAdmin(tx, actorId);
        final target = await _adminUserIn(tx, userId);
        if (target.isAdmin || actor.id == userId) {
          throw const AdminUserFailure(
            'Akun Super Admin dilindungi dan tidak dapat dihapus.',
          );
        }
        final count =
            Sqflite.firstIntValue(
              await tx.rawQuery('SELECT COUNT(*) FROM kos WHERE owner_id = ?', [
                userId,
              ]),
            ) ??
            0;
        if (count > 0) {
          throw AdminUserFailure(
            'Akun masih memiliki $count kos sehingga tidak dapat dihapus.',
          );
        }
        await tx.update(
          'penghuni',
          {'user_id': null},
          where: 'user_id = ?',
          whereArgs: [userId],
        );
        // Tabel domain yang belum diintegrasikan (mis. pengajuan B1) dilewati.
        for (final table in ['favorit', 'ulasan', 'pengajuan']) {
          if (DbTables.has(table)) {
            await tx.delete(table, where: 'user_id = ?', whereArgs: [userId]);
          }
        }
        await tx.delete('users', where: 'id = ?', whereArgs: [userId]);
      });
}
