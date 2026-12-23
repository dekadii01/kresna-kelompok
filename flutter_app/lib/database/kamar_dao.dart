import 'package:sqflite/sqflite.dart';

import '../models/biaya_sewa.dart';
import '../models/kamar.dart';
import '../models/user.dart';
import '../utils/validators.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'availability.dart';
import 'kos_dao.dart';
import 'schema.dart';

/// Data form kamar. Validasi R7 diulang di DAO.
class KamarInput {
  const KamarInput({
    required this.nomor,
    required this.tipe,
    required this.harga,
    required this.fasilitas,
    this.biaya = const BiayaSewa(),
  });
  final String nomor;
  final String tipe;
  final int harga;
  final List<String> fasilitas;
  final BiayaSewa biaya;

  String? get error =>
      V.requiredText(nomor, 'Nomor kamar', max: 20) ??
      V.requiredText(tipe, 'Tipe kamar', max: 40) ??
      (V.validRupiah(harga)
          ? null
          : 'Isi harga bulat lebih dari Rp 0, maksimal Rp 1.000.000.000.') ??
      (V.validRupiahOrZero(biaya.deposit)
          ? null
          : 'Isi deposit 0 sampai Rp 1.000.000.000.') ??
      V.utility(biaya.listrik, label: 'aturan listrik') ??
      V.utility(biaya.air, label: 'aturan air') ??
      (fasilitas.every(Ref.roomFacilities.contains)
          ? null
          : 'Pilih fasilitas yang tersedia.');

  void validate() {
    final message = error;
    if (message != null) throw DataException(message);
  }

  Map<String, Object?> toMap() => {
    'nomor': nomor.trim(),
    'tipe': tipe.trim(),
    'harga': harga,
    'fasilitas': Kamar.encodeFacilities(
      Ref.roomFacilities.where(fasilitas.contains),
    ),
    ...biaya.toMap(),
  };
}

/// Penawaran kamar terkini (harga + biaya) yang disalin B1/B6 sebagai
/// snapshot pada pengajuan/perpanjangan. Bukan snapshot itu sendiri.
class PenawaranKamar {
  const PenawaranKamar({
    required this.kamarId,
    required this.kosId,
    required this.nomor,
    required this.harga,
    required this.biaya,
  });
  final int kamarId;
  final int kosId;
  final String nomor;
  final int harga;
  final BiayaSewa biaya;
}

/// Kamar dan aturan biaya (R3). Status kamar dihitung dari hunian/reservasi
/// lewat R5, tidak disimpan.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/kamar_dao.dart`.
class KamarDao {
  KamarDao(this.db);
  final Database db;

  static String get _select =>
      'SELECT km.*, k.nama AS kos_nama, ${Availability.statusColumns} '
      'FROM kamar km JOIN kos k ON k.id = km.kos_id';

  static const _uniqueMessage = 'Nomor kamar sudah digunakan di kos ini.';

  /// Kamar milik pemilik (opsional per kos), urut kos lalu nomor alami.
  Future<List<Kamar>> listForOwner(int actorId, {int? kosId}) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    if (kosId != null) await KosDao.ownedIn(db, actor.id, kosId);
    final rows = await db.rawQuery(
      '$_select WHERE k.owner_id = ?${kosId != null ? ' AND k.id = ?' : ''}',
      [actor.id, ?kosId],
    );
    return rows.map(Kamar.fromMap).toList()..sort(compareRooms);
  }

  /// Kamar berdasarkan ID dengan scope pemilik; ID orang lain ditolak.
  Future<Kamar> getOwned(int actorId, int kamarId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    final rows = await db.rawQuery(
      '$_select WHERE km.id = ? AND k.owner_id = ?',
      [kamarId, actor.id],
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Kamar tidak tersedia untuk akunmu.');
    }
    return Kamar.fromMap(rows.first);
  }

  Future<int> create(int actorId, int kosId, KamarInput input) async {
    input.validate();
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      await KosDao.ownedIn(txn, actor.id, kosId);
      await _ensureUniqueNumber(txn, kosId, input.nomor);
      try {
        return await txn.insert('kamar', {...input.toMap(), 'kos_id': kosId});
      } catch (e) {
        throw friendlyDbError(e, unique: _uniqueMessage);
      }
    });
  }

  /// Ubah kamar; kos tetap dan ID kamar stabil. Harga/biaya baru hanya
  /// berlaku untuk pengajuan berikutnya: snapshot lama tidak ikut berubah.
  Future<void> update(int actorId, int kamarId, KamarInput input) async {
    input.validate();
    await db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      final kosId = await ownedKosOfRoom(txn, actor.id, kamarId);
      await _ensureUniqueNumber(txn, kosId, input.nomor, exceptId: kamarId);
      try {
        await txn.update(
          'kamar',
          input.toMap(),
          where: 'id = ?',
          whereArgs: [kamarId],
        );
      } catch (e) {
        throw friendlyDbError(e, unique: _uniqueMessage);
      }
    });
  }

  /// Hapus kamar; ditolak bila pernah dihuni (riwayat dijaga) atau masih
  /// ditahan reservasi.
  Future<void> delete(int actorId, int kamarId) async {
    await db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      await ownedKosOfRoom(txn, actor.id, kamarId);
      final count =
          Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COUNT(*) FROM penghuni WHERE kamar_id = ?',
              [kamarId],
            ),
          ) ??
          0;
      if (count > 0) {
        throw const DataException(
          'Kamar ini pernah memiliki penghuni sehingga tidak dapat dihapus. '
          'Riwayatnya tetap disimpan.',
        );
      }
      await Availability.ensureRoomUnreserved(txn, kamarId);
      // FK pengajuan memakai CASCADE: tanpa guard ini pengajuan pencari yang
      // masih menunggu ikut terhapus diam-diam.
      if (DbTables.has('pengajuan')) {
        final waiting = await txn.query(
          'pengajuan',
          columns: ['id'],
          where: "kamar_id = ? AND status = 'menunggu'",
          whereArgs: [kamarId],
          limit: 1,
        );
        if (waiting.isNotEmpty) {
          throw const DataException(
            'Masih ada pengajuan sewa yang menunggu untuk kamar ini. '
            'Putuskan dahulu di Pengajuan Sewa.',
          );
        }
      }
      try {
        await txn.delete('kamar', where: 'id = ?', whereArgs: [kamarId]);
      } catch (e) {
        throw friendlyDbError(
          e,
          foreignKey:
              'Kamar masih dipakai data lain sehingga tidak dapat dihapus.',
        );
      }
    });
  }

  /// Kamar kosong (tanpa hunian aktif dan tanpa reservasi) pada kos milik
  /// sendiri; [includeKamarId] tetap disertakan (kamar penghuni yang diubah, R4).
  Future<List<Kamar>> emptyRooms(
    int actorId,
    int kosId, {
    int? includeKamarId,
  }) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    await KosDao.ownedIn(db, actor.id, kosId);
    final rows = await db.rawQuery(
      '$_select WHERE k.id = ? AND (${Availability.sqlRoomIsEmpty} OR km.id = ?)',
      [kosId, includeKamarId ?? -1],
    );
    return rows.map(Kamar.fromMap).toList()..sort(compareRooms);
  }

  /// Jadwal yang menahan kamar milik sendiri (penjelasan status R5).
  Future<List<RoomHold>> holdsOwned(int actorId, int kamarId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    await ownedKosOfRoom(db, actor.id, kamarId);
    return Availability.holds(db, kamarId);
  }

  /// Penawaran terkini kamar untuk dibekukan B1/B6 di transaksi mereka.
  /// Tidak memeriksa aktor: pemanggil (DAO pengajuan) yang memeriksa.
  static Future<PenawaranKamar> offerIn(
    DatabaseExecutor txn,
    int kamarId,
  ) async {
    final rows = await txn.query(
      'kamar',
      where: 'id = ?',
      whereArgs: [kamarId],
      limit: 1,
    );
    if (rows.isEmpty) throw const NotFound('Kamar tidak ditemukan.');
    final r = rows.first;
    return PenawaranKamar(
      kamarId: kamarId,
      kosId: r['kos_id'] as int,
      nomor: r['nomor'] as String,
      harga: r['harga'] as int,
      biaya: BiayaSewa.fromMap(r),
    );
  }

  /// ID kos dari kamar milik pemilik; dipakai juga R4 di dalam transaksi.
  static Future<int> ownedKosOfRoom(
    DatabaseExecutor txn,
    int ownerId,
    int kamarId,
  ) async {
    final rows = await txn.rawQuery(
      'SELECT km.kos_id FROM kamar km JOIN kos k ON k.id = km.kos_id '
      'WHERE km.id = ? AND k.owner_id = ?',
      [kamarId, ownerId],
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Kamar tidak tersedia untuk akunmu.');
    }
    return rows.first['kos_id'] as int;
  }

  static Future<void> _ensureUniqueNumber(
    DatabaseExecutor txn,
    int kosId,
    String nomor, {
    int? exceptId,
  }) async {
    final rows = await txn.rawQuery(
      'SELECT 1 FROM kamar WHERE kos_id = ? AND lower(trim(nomor)) = ? '
      'AND id <> ? LIMIT 1',
      [kosId, V.normalizeRoomNumber(nomor), exceptId ?? -1],
    );
    if (rows.isNotEmpty) throw const DataException(_uniqueMessage);
  }

  /// Urut nama kos lalu nomor alami (A2 sebelum A10).
  static int compareRooms(Kamar a, Kamar b) {
    final byKos = a.kosNama.toLowerCase().compareTo(b.kosNama.toLowerCase());
    return byKos != 0 ? byKos : naturalCompare(a.nomor, b.nomor);
  }

  static int naturalCompare(String a, String b) {
    final re = RegExp(r'(\d+)|(\D+)');
    final pa = re.allMatches(a.toLowerCase()).map((m) => m.group(0)!).toList();
    final pb = re.allMatches(b.toLowerCase()).map((m) => m.group(0)!).toList();
    for (var i = 0; i < pa.length && i < pb.length; i++) {
      final na = int.tryParse(pa[i]);
      final nb = int.tryParse(pb[i]);
      final c = (na != null && nb != null)
          ? na.compareTo(nb)
          : pa[i].compareTo(pb[i]);
      if (c != 0) return c;
    }
    return pa.length.compareTo(pb.length);
  }
}
