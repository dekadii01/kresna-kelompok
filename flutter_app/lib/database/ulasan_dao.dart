import 'package:sqflite/sqflite.dart';

import '../app/detail_services.dart';
import '../models/detail.dart';
import '../models/user.dart';
import 'social_access.dart';

class ReviewRules {
  static String? validate(int rating, String comment) {
    if (rating < 1 || rating > 5) return 'Pilih 1–5 bintang.';
    if (comment.trim().length < 5) return 'Tulis komentar minimal 5 karakter.';
    if (comment.trim().length > 600) return 'Komentar maksimal 600 karakter.';
    return null;
  }
}

/// Rata-rata tidak disimpan ulang: query kos R2 menghitung AVG/COUNT tabel ini.
class UlasanDao implements DetailReviews {
  UlasanDao(this.db, {required this.today});
  final Database db;
  final String Function() today;
  static const _select =
      'SELECT ul.*, u.nama AS user_nama FROM ulasan ul JOIN users u ON u.id = ul.user_id';
  DetailReview _map(Map<String, Object?> r) => DetailReview(
    id: r['id'] as int,
    userId: r['user_id'] as int,
    kosId: r['kos_id'] as int,
    rating: r['rating'] as int,
    komentar: r['komentar'] as String,
    dibuatPada: r['dibuat_pada'] as String,
    userNama: r['user_nama'] as String,
  );
  @override
  Future<List<DetailReview>> forKos(int id) async => (await db.rawQuery(
    '$_select WHERE ul.kos_id = ? ORDER BY ul.dibuat_pada DESC, ul.id DESC',
    [id],
  )).map(_map).toList();
  Future<List<DetailReview>> mine(int actorId) => db.transaction((tx) async {
    await requireSocialActor(tx, actorId, Role.pencari);
    return (await tx.rawQuery(
      '$_select WHERE ul.user_id = ? ORDER BY ul.dibuat_pada DESC, ul.id DESC',
      [actorId],
    )).map(_map).toList();
  });
  Future<List<DetailReview>> forAdmin(int actorId, int kosId) =>
      db.transaction((tx) async {
        await requireSocialActor(tx, actorId, Role.admin);
        return (await tx.rawQuery(
          '$_select WHERE ul.kos_id = ? ORDER BY ul.id DESC',
          [kosId],
        )).map(_map).toList();
      });
  Future<bool> save(int actorId, int kosId, int rating, String comment) async {
    final error = ReviewRules.validate(rating, comment);
    if (error != null) throw SocialFailure(error);
    return db.transaction((tx) async {
      await requireSocialActor(tx, actorId, Role.pencari);
      final kos = await tx.query(
        'kos',
        columns: ['owner_id'],
        where: 'id = ?',
        whereArgs: [kosId],
      );
      if (kos.isEmpty) {
        throw const SocialFailure('Kos ini sudah tidak tersedia.');
      }
      if (kos.single['owner_id'] == actorId) {
        throw const SocialFailure(
          'Pemilik tidak dapat mengulas kosnya sendiri.',
        );
      }
      final rows = await tx.query(
        'ulasan',
        columns: ['id'],
        where: 'user_id = ? AND kos_id = ?',
        whereArgs: [actorId, kosId],
      );
      final values = {
        'rating': rating,
        'komentar': comment.trim(),
        'dibuat_pada': today(),
      };
      if (rows.isNotEmpty) {
        await tx.update(
          'ulasan',
          values,
          where: 'id = ?',
          whereArgs: [rows.single['id']],
        );
        return false;
      }
      await tx.insert('ulasan', {
        ...values,
        'user_id': actorId,
        'kos_id': kosId,
      });
      return true;
    });
  }

  @override
  Future<void> deleteOwn(int actorId, int kosId) => db.transaction((tx) async {
    await requireSocialActor(tx, actorId, Role.pencari);
    await tx.delete(
      'ulasan',
      where: 'user_id = ? AND kos_id = ?',
      whereArgs: [actorId, kosId],
    );
  });
  Future<void> adminDelete(int actorId, int reviewId) => db.transaction((
    tx,
  ) async {
    await requireSocialActor(tx, actorId, Role.admin);
    final count = await tx.delete(
      'ulasan',
      where: 'id = ?',
      whereArgs: [reviewId],
    );
    if (count == 0) throw const SocialFailure('Ulasan tidak lagi tersedia.');
  });
}
