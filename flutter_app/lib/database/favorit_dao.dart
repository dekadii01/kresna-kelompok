import 'package:sqflite/sqflite.dart';

import '../app/search_services.dart';
import '../models/user.dart';
import 'social_access.dart';

/// Adaptasi DAO referensi: setiap pembacaan privat juga memeriksa aktor aktif.
class FavoritDao implements SearchFavorites {
  FavoritDao(this.db);
  final Database db;
  @override
  Future<Set<int>> kosIds(int actorId) => db.transaction((tx) async {
    await requireSocialActor(tx, actorId, Role.pencari);
    final rows = await tx.query(
      'favorit',
      columns: ['kos_id'],
      where: 'user_id = ?',
      whereArgs: [actorId],
    );
    return rows.map((r) => r['kos_id'] as int).toSet();
  });
  @override
  Future<void> toggle(int actorId, int kosId) => db.transaction((tx) async {
    await requireSocialActor(tx, actorId, Role.pencari);
    final removed = await tx.delete(
      'favorit',
      where: 'user_id = ? AND kos_id = ?',
      whereArgs: [actorId, kosId],
    );
    if (removed > 0) return;
    final kos = await tx.query(
      'kos',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [kosId],
    );
    if (kos.isEmpty) throw const SocialFailure('Kos ini sudah tidak tersedia.');
    await tx.insert('favorit', {'user_id': actorId, 'kos_id': kosId});
  });
}
