import 'package:sqflite/sqflite.dart';

import '../models/pembayaran.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'pembayaran_repository.dart';
import 'penghuni_dao.dart';
import 'tagihan_dao.dart';

/// Catatan pembayaran pemilik (B3): satu total kumulatif per penghuni/bulan.
/// Tidak memproses transfer uang.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/pembayaran_dao.dart`.
class PembayaranDao implements PembayaranRepository {
  PembayaranDao(this.db);
  final Database db;

  static const _kalender = WitaCalendar();

  static const _select = '''
SELECT pb.*, ph.nama AS penghuni_nama, ph.tanggal_keluar AS penghuni_keluar,
  k.id AS kos_id, k.nama AS kos_nama
FROM pembayaran pb
JOIN penghuni ph ON ph.id = pb.penghuni_id
JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id''';

  static Future<Pembayaran> _ownedIn(
    DatabaseExecutor txn,
    int ownerId,
    int id,
  ) async {
    final rows = await txn.rawQuery(
      '$_select WHERE pb.id = ? AND k.owner_id = ?',
      [id, ownerId],
    );
    if (rows.isEmpty) {
      throw const AccessDenied(
        'Catatan pembayaran tidak tersedia untuk akunmu.',
      );
    }
    return Pembayaran.fromMap(rows.first);
  }

  @override
  Future<List<Pembayaran>> listForOwner(
    int actorId, {
    int? kosId,
    String? bulan,
  }) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    final rows = await db.rawQuery(
      '$_select WHERE k.owner_id = ?'
      '${kosId == null ? '' : ' AND k.id = ?'}'
      '${bulan == null ? '' : ' AND pb.bulan = ?'} '
      'ORDER BY pb.tanggal_bayar DESC, ph.nama COLLATE NOCASE, pb.id',
      [actor.id, ?kosId, ?bulan],
    );
    return rows.map(Pembayaran.fromMap).toList();
  }

  @override
  Future<Pembayaran> getOwned(int actorId, int id) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    return _ownedIn(db, actor.id, id);
  }

  @override
  Future<int> create(int actorId, PembayaranInput input) =>
      db.transaction((txn) async {
        final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
        final row = await _validated(txn, actor.id, input);
        try {
          return await txn.insert('pembayaran', row);
        } catch (e) {
          throw friendlyDbError(e, unique: PembayaranInput.pesanDuplikat);
        }
      });

  @override
  Future<void> update(int actorId, int id, PembayaranInput input) =>
      db.transaction((txn) async {
        final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
        final current = await _ownedIn(txn, actor.id, id);
        final row = await _validated(txn, actor.id, input, current: current);
        try {
          await txn.update('pembayaran', row, where: 'id = ?', whereArgs: [id]);
        } catch (e) {
          throw friendlyDbError(e, unique: PembayaranInput.pesanDuplikat);
        }
      });

  /// Kepemilikan penghuni, duplikat dan batas nominal terhadap tagihan B4.
  static Future<Map<String, Object?>> _validated(
    DatabaseExecutor txn,
    int ownerId,
    PembayaranInput input, {
    Pembayaran? current,
  }) async {
    await PenghuniDao.ownedIn(txn, ownerId, input.penghuniId);
    if (await _exists(txn, input.penghuniId, input.bulan, current?.id)) {
      throw const DataException(PembayaranInput.pesanDuplikat);
    }
    final tagihan = await TagihanDao.findIn(txn, input.penghuniId, input.bulan);
    final error = input.firstError(_kalender, tagihan: tagihan);
    if (error != null) throw DataException(error);
    return input.toRow(
      nomorKamarSnapshot: input.snapshotKamar(tagihan!, sebelumnya: current),
    );
  }

  @override
  Future<void> delete(int actorId, int id) => db.transaction((txn) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
    final item = await _ownedIn(txn, actor.id, id);
    await txn.delete('pembayaran', where: 'id = ?', whereArgs: [id]);
    // Periode setelah check-out tidak kembali menjadi tunggakan.
    await TagihanDao.syncIn(txn, penghuniId: item.penghuniId);
  });

  @override
  Future<bool> exists(
    int actorId,
    int penghuniId,
    String bulan, {
    int? exceptId,
  }) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    await PenghuniDao.ownedIn(db, actor.id, penghuniId);
    return _exists(db, penghuniId, bulan, exceptId);
  }

  static Future<bool> _exists(
    DatabaseExecutor txn,
    int penghuniId,
    String bulan,
    int? exceptId,
  ) async => (await txn.query(
    'pembayaran',
    columns: ['id'],
    where: 'penghuni_id = ? AND bulan = ? AND id <> ?',
    whereArgs: [penghuniId, bulan, exceptId ?? -1],
    limit: 1,
  )).isNotEmpty;
}
