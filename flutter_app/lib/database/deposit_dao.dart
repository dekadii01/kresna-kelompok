import 'package:sqflite/sqflite.dart';

import '../models/deposit.dart';
import '../models/user.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'deposit_repository.dart';

/// Catatan deposit manual (B5) pada kolom `deposit_*` tabel `penghuni`.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/deposit_dao.dart`.
class DepositDao implements DepositRepository {
  DepositDao(this.db);
  final Database db;

  static const _from = '''
FROM penghuni ph
JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id''';

  @override
  Future<List<DepositRecord>> list(int actorId, {bool owner = false}) async {
    final actor = await requireActor(
      db,
      actorId,
      roles: {owner ? Role.pemilik : Role.pencari},
    );
    final rows = await db.rawQuery(
      'SELECT ph.*, k.nama AS kos_nama, km.nomor AS kamar_nomor $_from '
      'WHERE ${owner ? 'k.owner_id' : 'ph.user_id'} = ? '
      'AND ph.deposit_wajib > 0 ORDER BY ph.id DESC',
      [actor.id],
    );
    return rows.map(DepositRecord.fromMap).toList();
  }

  @override
  Future<void> update(int actorId, int penghuniId, DepositInput input) =>
      db.transaction((txn) async {
        final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
        final rows = await txn.rawQuery(
          'SELECT ph.deposit_wajib $_from WHERE ph.id = ? AND k.owner_id = ?',
          [penghuniId, actor.id],
        );
        if (rows.isEmpty) {
          throw const AccessDenied('Deposit tidak tersedia untuk akunmu.');
        }
        final error = input.firstError(rows.first['deposit_wajib'] as int);
        if (error != null) throw DataException(error);
        await txn.update(
          'penghuni',
          input.toUpdate(),
          where: 'id = ?',
          whereArgs: [penghuniId],
        );
      });
}
