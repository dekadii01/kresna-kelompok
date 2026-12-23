import 'package:sqflite/sqflite.dart';

class SocialFailure implements Exception {
  const SocialFailure(this.message);
  final String message;
}

/// Guard A5 pada koneksi/transaksi caller. Dapat disatukan dengan guard R1
/// ketika kontrak R1 tersedia; tidak membuka koneksi atau sesi baru.
Future<void> requireSocialActor(
  DatabaseExecutor db,
  int id,
  String role,
) async {
  final rows = await db.query(
    'users',
    columns: ['role', 'status_aktif'],
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  );
  if (rows.isEmpty ||
      rows.single['role'] != role ||
      rows.single['status_aktif'] != 'aktif') {
    throw const SocialFailure('Akun ini tidak memiliki akses.');
  }
}
