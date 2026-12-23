import 'package:sqflite/sqflite.dart';

import '../models/admin.dart';
import '../models/kos.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'availability.dart';
import 'kos_dao.dart';
import 'schema.dart';

/// Operasi Super Admin R6: statistik, verifikasi pemilik, kelola kos.
///
/// Dipisah dari `UserDao` (A1/A8) sesuai pembagian tugas agar tidak
/// mengedit blok yang sama; kelola user (aktif/hapus) tetap A8.
/// Diadaptasi dari `referensi/.../database/user_dao.dart` (adminStats,
/// decideOwner) dan `kos_dao.dart` (listForAdmin, adminDelete).
class AdminDao {
  AdminDao(this.db);
  final Database db;

  Future<AdminStats> stats(int actorId) async {
    await requireActor(db, actorId, roles: {Role.admin});
    final row = (await db.rawQuery('''
SELECT COUNT(*) AS total,
  COALESCE(SUM(role = 'pencari'), 0) AS pencari,
  COALESCE(SUM(role = 'pemilik'), 0) AS pemilik,
  COALESCE(SUM(role = 'admin'), 0) AS admin,
  COALESCE(SUM(status_aktif = 'aktif'), 0) AS active,
  COALESCE(SUM(role = 'pemilik' AND status_verifikasi = 'approved'), 0) AS approved,
  COALESCE(SUM(role = 'pemilik' AND status_verifikasi = 'pending'), 0) AS pending,
  (SELECT COUNT(*) FROM kos) AS kos
FROM users''')).first;
    int v(String k) => (row[k] as int?) ?? 0;
    return AdminStats(
      total: v('total'),
      pencari: v('pencari'),
      pemilik: v('pemilik'),
      admin: v('admin'),
      active: v('active'),
      kos: v('kos'),
      approvedOwners: v('approved'),
      pendingOwners: v('pending'),
    );
  }

  /// Semua akun pemilik beserta jumlah kos (antrean dan riwayat verifikasi).
  Future<List<UserSummary>> owners(int actorId) async {
    await requireActor(db, actorId, roles: {Role.admin});
    final rows = await db.rawQuery('''
SELECT u.*, (SELECT COUNT(*) FROM kos k WHERE k.owner_id = u.id) AS kos_count
FROM users u WHERE u.role = 'pemilik'
ORDER BY u.dibuat_pada DESC, u.id DESC''');
    return [
      for (final r in rows)
        UserSummary(
          user: AppUser.fromMap(r),
          kosCount: (r['kos_count'] as int?) ?? 0,
          linkedActive: false,
        ),
    ];
  }

  /// Keputusan verifikasi pemilik **pending**. Tidak mengubah status aktif.
  /// Persetujuan membuat kos pemilik (yang berkamar kosong) tampil publik.
  Future<void> decideOwner(
    int actorId,
    int ownerId, {
    required bool approve,
    String? note,
  }) async {
    final cleanNote = (note ?? '').trim();
    if (cleanNote.length > 240) {
      throw const DataException('Catatan penolakan maksimal 240 karakter.');
    }
    await db.transaction((txn) async {
      await requireActor(txn, actorId, roles: {Role.admin});
      final rows = await txn.query(
        'users',
        where: 'id = ?',
        whereArgs: [ownerId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw const NotFound('Akun tidak ditemukan atau sudah dihapus.');
      }
      final target = AppUser.fromMap(rows.first);
      if (!target.isPemilik) {
        throw const DataException('Akun ini bukan pemilik kos.');
      }
      if (target.statusVerifikasi != Verification.pending) {
        throw const DataException('Pengajuan ini sudah ditinjau.');
      }
      await txn.update(
        'users',
        {
          'status_verifikasi': approve
              ? Verification.approved
              : Verification.rejected,
          'catatan_penolakan': approve || cleanNote.isEmpty ? null : cleanNote,
          'diverifikasi_pada': Clock.today(),
        },
        where: 'id = ? AND status_verifikasi = ?',
        whereArgs: [ownerId, Verification.pending],
      );
    });
  }

  /// Seluruh kos dengan pemilik, hitungan kamar dan status tampil.
  Future<List<AdminKos>> listKos(int actorId) async {
    await requireActor(db, actorId, roles: {Role.admin});
    final rating = DbTables.has('ulasan')
        ? '(SELECT AVG(rating) FROM ulasan ul WHERE ul.kos_id = k.id) AS rating_avg, '
              '(SELECT COUNT(*) FROM ulasan ul WHERE ul.kos_id = k.id) AS review_count'
        : 'NULL AS rating_avg, 0 AS review_count';
    final rows = await db.rawQuery('''
SELECT k.*, u.nama AS owner_nama, u.status_aktif AS owner_aktif,
  u.status_verifikasi AS owner_verifikasi,
  (SELECT COUNT(*) FROM kamar km WHERE km.kos_id = k.id) AS total_rooms,
  (SELECT COUNT(*) FROM kamar km WHERE km.kos_id = k.id
    AND ${Availability.sqlRoomIsEmpty}) AS empty_rooms,
  $rating
FROM kos k JOIN users u ON u.id = k.owner_id
ORDER BY k.nama COLLATE NOCASE, k.id''');
    return [
      for (final r in rows)
        AdminKos(
          kos: Kos.fromMap(r),
          owner: r['owner_nama'] as String,
          ownerActive: r['owner_aktif'] == 'aktif',
          ownerVerification: r['owner_verifikasi'] as String?,
          totalRooms: (r['total_rooms'] as int?) ?? 0,
          emptyRooms: (r['empty_rooms'] as int?) ?? 0,
          ratingAvg: (r['rating_avg'] as num?)?.toDouble(),
          reviewCount: (r['review_count'] as int?) ?? 0,
        ),
    ];
  }

  /// Hapus kos oleh admin dengan guard kamar yang sama dengan pemilik (R2).
  /// Mengembalikan path foto untuk dibersihkan pemanggil.
  Future<String?> deleteKos(int actorId, int kosId) async {
    return db.transaction((txn) async {
      await requireActor(txn, actorId, roles: {Role.admin});
      final rows = await txn.query(
        'kos',
        where: 'id = ?',
        whereArgs: [kosId],
        limit: 1,
      );
      if (rows.isEmpty) throw const NotFound('Kos sudah tidak tersedia.');
      final kos = Kos.fromMap(rows.first);
      await KosDao.deleteGuarded(txn, kos);
      return kos.fotoPath;
    });
  }
}
