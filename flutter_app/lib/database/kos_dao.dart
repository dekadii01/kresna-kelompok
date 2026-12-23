import 'package:sqflite/sqflite.dart';

import '../models/kamar.dart';
import '../models/kos.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import '../utils/validators.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'availability.dart';
import 'schema.dart';

/// Data form kos. Validasi yang sama dengan form dijalankan ulang di DAO.
class KosInput {
  const KosInput({
    required this.nama,
    required this.alamat,
    required this.kota,
    required this.jenis,
    required this.noWa,
    required this.latitude,
    required this.longitude,
    this.fotoPath,
    this.deskripsi,
    this.luasKamar,
  });
  final String nama;
  final String alamat;
  final String kota;
  final String jenis;
  final String noWa;
  final double latitude;
  final double longitude;
  final String? fotoPath;
  final String? deskripsi;
  final int? luasKamar;

  /// Pesan error pertama atau null.
  String? get error =>
      V.requiredText(nama, 'Nama kos', max: 80) ??
      V.requiredText(alamat, 'Alamat', max: 240) ??
      V.region(kota) ??
      V.kosType(jenis) ??
      V.phone(noWa, label: 'nomor WhatsApp') ??
      V.point(latitude, longitude) ??
      V.optionalText(deskripsi, 'Deskripsi', max: 600) ??
      (luasKamar != null && (luasKamar! < 1 || luasKamar! > 500)
          ? 'Luas kamar harus antara 1 dan 500 m².'
          : null);

  void validate() {
    final message = error;
    if (message != null) throw DataException(message);
  }

  Map<String, Object?> toMap() => {
    'nama': nama.trim(),
    'alamat': alamat.trim(),
    'kota': kota,
    'jenis': jenis,
    'no_wa': V.normalizePhone(noWa),
    'foto_path': fotoPath,
    'latitude': latitude,
    'longitude': longitude,
    'deskripsi': (deskripsi == null || deskripsi!.trim().isEmpty)
        ? null
        : deskripsi!.trim(),
    'luas_kamar': luasKamar,
  };
}

/// Data kos untuk publik (pencarian/detail) dan pengelolaan milik pemilik (R2).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/kos_dao.dart`.
/// Operasi admin (daftar/hapus kos) adalah R6.
class KosDao {
  KosDao(this.db);
  final Database db;

  static const _publicOwner =
      "u.status_aktif = 'aktif' AND u.status_verifikasi = 'approved'";

  static String get _ratingColumns => DbTables.has('ulasan')
      ? '(SELECT AVG(rating) FROM ulasan ul WHERE ul.kos_id = k.id) AS rating_avg, '
            '(SELECT COUNT(*) FROM ulasan ul WHERE ul.kos_id = k.id) AS review_count'
      : 'NULL AS rating_avg, 0 AS review_count';

  // --------------------------------------------------------------- Publik

  /// Kos beserta kamar tersedia. Tanpa periode: kamar kosong dan tidak
  /// direservasi sekarang. Dengan periode: kamar bebas menurut R5.
  Future<List<KosListing>> listListings({
    bool onlyPublic = true,
    Iterable<int>? ids,
    String? start,
    String? end,
  }) async {
    final period = start != null && end != null;
    if (period) Availability.validate(start, end);
    final where = <String>[];
    final args = <Object?>[];
    if (onlyPublic) where.add(_publicOwner);
    if (ids != null) {
      final list = ids.toList();
      if (list.isEmpty) return [];
      where.add('k.id IN (${List.filled(list.length, '?').join(',')})');
      args.addAll(list);
    }
    final kosRows = await db.rawQuery('''
SELECT k.*, u.nama AS owner_nama, ($_publicOwner) AS is_public,
  (SELECT COUNT(*) FROM kamar km WHERE km.kos_id = k.id) AS total_rooms,
  $_ratingColumns
FROM kos k JOIN users u ON u.id = k.owner_id
${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
ORDER BY k.nama COLLATE NOCASE, k.id''', args);
    if (kosRows.isEmpty) return [];
    final kosIds = kosRows.map((r) => r['id'] as int).toList();
    final roomRows = await db.rawQuery(
      '''
SELECT km.* FROM kamar km
WHERE km.kos_id IN (${List.filled(kosIds.length, '?').join(',')})
  AND ${period ? Availability.predicate : Availability.sqlRoomIsEmpty}
ORDER BY km.harga, km.nomor COLLATE NOCASE''',
      [...kosIds, if (period) ...Availability.args(start, end)],
    );
    final roomsByKos = <int, List<Kamar>>{};
    for (final r in roomRows) {
      final room = Kamar.fromMap(r);
      roomsByKos.putIfAbsent(room.kosId, () => []).add(room);
    }
    return [
      for (final r in kosRows)
        KosListing(
          kos: Kos.fromMap(r),
          ownerNama: r['owner_nama'] as String,
          emptyRooms: roomsByKos[r['id'] as int] ?? const [],
          totalRooms: (r['total_rooms'] as int?) ?? 0,
          ratingAvg: (r['rating_avg'] as num?)?.toDouble(),
          reviewCount: (r['review_count'] as int?) ?? 0,
          isPublic: ((r['is_public'] as int?) ?? 0) == 1,
        ),
    ];
  }

  /// Kos yang tampil di Beranda/Cari: publik dan punya kamar tersedia.
  Future<List<KosListing>> searchable({String? start, String? end}) async =>
      (await listListings(
        start: start,
        end: end,
      )).where((l) => l.isSearchable).toList();

  /// Detail kos untuk tamu/pencari. Kos pemilik belum disetujui/nonaktif
  /// ditolak, termasuk akses langsung lewat ID.
  Future<KosListing> publicDetail(
    int kosId, {
    String? start,
    String? end,
  }) async {
    final rows = await listListings(
      onlyPublic: false,
      ids: [kosId],
      start: start,
      end: end,
    );
    if (rows.isEmpty) throw const NotFound('Kos ini sudah tidak tersedia.');
    if (!rows.first.isPublic) {
      throw const AccessDenied('Kos ini belum tersedia untuk publik.');
    }
    return rows.first;
  }

  // -------------------------------------------------------------- Pemilik

  /// Kos milik aktor dengan hitungan kamar terisi/direservasi/kosong.
  Future<List<OwnedKos>> listOwned(int actorId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    final rows = await db.rawQuery(
      '''
SELECT k.*,
  (SELECT COUNT(*) FROM kamar km WHERE km.kos_id = k.id) AS total_rooms,
  (SELECT COUNT(*) FROM kamar km WHERE km.kos_id = k.id
    AND NOT ${Availability.sqlVacantNow}) AS occupied_rooms,
  (SELECT COUNT(*) FROM kamar km WHERE km.kos_id = k.id
    AND ${Availability.sqlVacantNow} AND ${Availability.sqlReserved}) AS reserved_rooms
FROM kos k WHERE k.owner_id = ?
ORDER BY k.nama COLLATE NOCASE, k.id''',
      [actor.id],
    );
    return [
      for (final r in rows)
        OwnedKos(
          kos: Kos.fromMap(r),
          totalRooms: (r['total_rooms'] as int?) ?? 0,
          occupiedRooms: (r['occupied_rooms'] as int?) ?? 0,
          reservedRooms: (r['reserved_rooms'] as int?) ?? 0,
        ),
    ];
  }

  /// Kos berdasarkan ID dengan scope pemilik; ID kos orang lain ditolak.
  Future<Kos> getOwned(int actorId, int kosId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    return ownedIn(db, actor.id, kosId);
  }

  /// Dipakai juga oleh KamarDao/PenghuniDao di dalam transaksi.
  static Future<Kos> ownedIn(
    DatabaseExecutor txn,
    int ownerId,
    int kosId,
  ) async {
    final rows = await txn.query(
      'kos',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [kosId, ownerId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Kos tidak tersedia untuk akunmu.');
    }
    return Kos.fromMap(rows.first);
  }

  /// Kamar pada kos milik aktor beserta status terhitung (ringkasan kos).
  Future<List<Kamar>> roomsOwned(int actorId, int kosId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    await ownedIn(db, actor.id, kosId);
    final rows = await db.rawQuery(
      'SELECT km.*, ${Availability.statusColumns} FROM kamar km '
      'WHERE km.kos_id = ? ORDER BY km.nomor COLLATE NOCASE, km.id',
      [kosId],
    );
    return rows.map(Kamar.fromMap).toList();
  }

  Future<int> create(int actorId, KosInput input) async {
    input.validate();
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      try {
        return await txn.insert('kos', {
          ...input.toMap(),
          'owner_id': actor.id,
          'dibuat_pada': Clock.today(),
        });
      } catch (e) {
        throw friendlyDbError(e);
      }
    });
  }

  /// Mengubah kos milik sendiri. Mengembalikan path foto lama bila diganti
  /// agar pemanggil dapat membersihkan file milik aplikasi.
  Future<String?> update(int actorId, int kosId, KosInput input) async {
    input.validate();
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      final current = await ownedIn(txn, actor.id, kosId);
      try {
        await txn.update(
          'kos',
          input.toMap(),
          where: 'id = ? AND owner_id = ?',
          whereArgs: [kosId, actor.id],
        );
      } catch (e) {
        throw friendlyDbError(e);
      }
      return current.fotoPath != input.fotoPath ? current.fotoPath : null;
    });
  }

  /// Hapus kos milik sendiri; ditolak bila masih memiliki kamar. Favorit dan
  /// ulasan kos ikut dihapus dalam transaksi yang sama. Mengembalikan path foto.
  Future<String?> delete(int actorId, int kosId) async {
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      final kos = await ownedIn(txn, actor.id, kosId);
      await deleteGuarded(txn, kos);
      return kos.fotoPath;
    });
  }

  /// Guard bersama hapus kos (pemilik R2 dan admin R6).
  static Future<void> deleteGuarded(DatabaseExecutor txn, Kos kos) async {
    final rooms =
        Sqflite.firstIntValue(
          await txn.rawQuery('SELECT COUNT(*) FROM kamar WHERE kos_id = ?', [
            kos.id,
          ]),
        ) ??
        0;
    if (rooms > 0) {
      throw DataException(
        'Kos masih memiliki $rooms kamar sehingga tidak dapat dihapus. '
        'Hapus kamarnya terlebih dahulu.',
      );
    }
    for (final table in ['favorit', 'ulasan']) {
      if (DbTables.has(table)) {
        await txn.delete(table, where: 'kos_id = ?', whereArgs: [kos.id]);
      }
    }
    try {
      await txn.delete('kos', where: 'id = ?', whereArgs: [kos.id]);
    } catch (e) {
      throw friendlyDbError(
        e,
        foreignKey:
            'Kos masih memiliki data terkait sehingga tidak dapat dihapus.',
      );
    }
  }

  /// Jumlah kos yang memakai path foto yang sama (pembersihan file).
  Future<int> photoUsage(String path) async =>
      Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM kos WHERE foto_path = ?', [
          path,
        ]),
      ) ??
      0;
}
