import 'package:sqflite/sqflite.dart';

import '../models/jadwal_tagihan.dart';
import '../models/penghuni.dart';
import '../models/tagihan.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'app_database.dart';
import 'penghuni_dao.dart';
import 'schema.dart';
import 'tagihan_repository.dart';

/// Tagihan sewa (B4): harga dan periode yang sudah terkunci. Uang yang
/// diterima dicatat terpisah di `pembayaran` (B3).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/tagihan_dao.dart`
/// dengan aturan periode dari `JadwalTagihan`.
class TagihanDao implements TagihanRepository {
  TagihanDao(this.db);
  final Database db;

  static const _kalender = WitaCalendar();

  static const _select = '''
SELECT t.*, ph.nama, ph.tanggal_keluar, k.id AS kos_id, k.nama AS kos_nama,
  COALESCE(pb.jumlah, 0) AS dibayar, pb.id AS pembayaran_id
FROM tagihan t
JOIN penghuni ph ON ph.id = t.penghuni_id
JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id
LEFT JOIN pembayaran pb
  ON pb.penghuni_id = t.penghuni_id AND pb.bulan = t.bulan''';

  static const _belumDibayar =
      'NOT EXISTS (SELECT 1 FROM pembayaran pb '
      'WHERE pb.penghuni_id = tagihan.penghuni_id AND pb.bulan = tagihan.bulan)';

  /// Memasang penyelarasan tagihan pada check-out dan pindah kamar R4.
  /// Aman dipanggil berulang (buka ulang database): tidak mendaftar ganda.
  static void registerHooks() {
    if (!PenghuniDao.checkoutHooks.contains(_onCheckout)) {
      PenghuniDao.checkoutHooks.add(_onCheckout);
    }
    if (!PenghuniDao.roomMoveHooks.contains(_onRoomMove)) {
      PenghuniDao.roomMoveHooks.add(_onRoomMove);
    }
  }

  static Future<void> _onCheckout(
    DatabaseExecutor txn,
    Penghuni penghuni,
    String tanggalKeluar,
  ) => syncIn(txn, penghuniId: penghuni.id);

  static Future<void> _onRoomMove(DatabaseExecutor txn, Penghuni penghuni) =>
      syncIn(txn, penghuniId: penghuni.id);

  /// Menyelaraskan tagihan hunian; dibatasi [penghuniId], [ownerId] atau
  /// [userId] bila diberikan.
  ///
  /// - Hunian bulanan tanpa akhir kontrak: menerbitkan bulan yang belum ada
  ///   sejak `tagihan_mulai` sampai bulan berjalan. Tagihan yang sudah terbit
  ///   tidak berubah harga. Koreksi tanggal masuk hanya menggeser awal
  ///   periode yang belum dibayar.
  /// - Hunian berkontrak: tagihan sudah dibuat saat check-in/perpanjangan.
  /// - Sudah keluar: periode yang mulai pada/sesudah tanggal keluar dan
  ///   belum dibayar dihapus; periode terpakai dan pembayaran tetap.
  static Future<void> syncIn(
    DatabaseExecutor txn, {
    int? penghuniId,
    int? ownerId,
    int? userId,
  }) async {
    if (!DbTables.has('tagihan')) return;
    final where = [
      if (penghuniId != null) 'ph.id = ?',
      if (ownerId != null) 'k.owner_id = ?',
      if (userId != null) 'ph.user_id = ?',
    ];
    final people = await txn.rawQuery(
      '''
SELECT ph.id, ph.tanggal_masuk, ph.tanggal_keluar, ph.akhir_sewa,
  ph.tagihan_mulai, COALESCE(ph.harga_sewa, km.harga) AS harga, km.nomor
FROM penghuni ph
JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id
${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}''',
      [?penghuniId, ?ownerId, ?userId],
    );
    if (people.isEmpty) return;

    final terbit = <int, Map<String, String>>{};
    for (final r in await txn.query(
      'tagihan',
      columns: ['penghuni_id', 'bulan', 'mulai'],
      where: 'penghuni_id IN (${people.map((p) => p['id']).join(',')})',
    )) {
      (terbit[r['penghuni_id'] as int] ??= {})[r['bulan'] as String] =
          r['mulai'] as String;
    }

    for (final p in people) {
      final id = p['id'] as int;
      final masuk = p['tanggal_masuk'] as String;
      final keluar = p['tanggal_keluar'] as String?;
      final ada = terbit[id] ?? const <String, String>{};
      if (p['akhir_sewa'] == null) {
        final periode = JadwalTagihan.bulanan(
          _kalender,
          kontrakMulai: masuk,
          tagihanMulai: (p['tagihan_mulai'] as String?) ?? Clock.currentMonth(),
          harga: p['harga'] as int,
          kamarNomor: p['nomor'] as String,
          tanggalKeluar: keluar,
        );
        for (final t in periode) {
          // Bulan sebelum tanggal masuk (setelah dikoreksi) tidak ditagih.
          if (t.mulai.compareTo(t.selesai) >= 0) {
            if (ada.containsKey(t.bulan)) {
              await txn.delete(
                'tagihan',
                where: 'penghuni_id = ? AND bulan = ? AND $_belumDibayar',
                whereArgs: [id, t.bulan],
              );
            }
            continue;
          }
          if (keluar != null && t.mulai.compareTo(keluar) >= 0) continue;
          final mulai = ada[t.bulan];
          if (mulai == null) {
            await txn.insert('tagihan', t.toRow(id));
          } else if (mulai != t.mulai) {
            await txn.update(
              'tagihan',
              {'mulai': t.mulai, 'jatuh_tempo': t.jatuhTempo},
              where: 'penghuni_id = ? AND bulan = ? AND $_belumDibayar',
              whereArgs: [id, t.bulan],
            );
          }
        }
      }
      if (keluar != null) {
        await txn.delete(
          'tagihan',
          where: 'penghuni_id = ? AND mulai >= ? AND $_belumDibayar',
          whereArgs: [id, keluar],
        );
      }
    }
  }

  @override
  Future<List<Tagihan>> list(
    int actorId, {
    bool owner = false,
    String? bulan,
  }) => db.transaction((txn) async {
    final actor = await requireActor(
      txn,
      actorId,
      roles: {owner ? Role.pemilik : Role.pencari},
    );
    await syncIn(
      txn,
      ownerId: owner ? actor.id : null,
      userId: owner ? null : actor.id,
    );
    final rows = await txn.rawQuery(
      '$_select WHERE ${owner ? 'k.owner_id' : 'ph.user_id'} = ?'
      '${bulan == null ? '' : ' AND t.bulan = ?'} '
      'ORDER BY t.mulai DESC, ph.nama COLLATE NOCASE, t.id',
      [actor.id, ?bulan],
    );
    return rows.map(Tagihan.fromMap).toList();
  });

  @override
  Future<List<Tagihan>> belumBayar(int actorId, {int? kosId}) async {
    final bulan = Clock.currentMonth();
    final rows = RingkasanTagihan.belumBayar(
      RingkasanTagihan.untukKos(
        await list(actorId, owner: true, bulan: bulan),
        kosId,
      ),
      bulan,
    );
    return rows
      ..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
  }

  /// Tagihan penghuni/bulan untuk validasi pembayaran B3; null bila tidak ada.
  static Future<Tagihan?> findIn(
    DatabaseExecutor txn,
    int penghuniId,
    String bulan,
  ) async {
    await syncIn(txn, penghuniId: penghuniId);
    final rows = await txn.rawQuery(
      '$_select WHERE t.penghuni_id = ? AND t.bulan = ?',
      [penghuniId, bulan],
    );
    return rows.isEmpty ? null : Tagihan.fromMap(rows.first);
  }
}
