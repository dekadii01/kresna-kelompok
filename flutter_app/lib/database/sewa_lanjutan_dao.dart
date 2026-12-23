import 'package:sqflite/sqflite.dart';

import '../models/pengajuan_keluar.dart';
import '../models/perpanjangan.dart';
import '../models/sewa_lanjutan.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'availability.dart';
import 'pengajuan_dao.dart';
import 'penghuni_dao.dart';
import 'sewa_lanjutan_repository.dart';
import 'tagihan_dao.dart';

/// Perpanjangan (B6) dan pengajuan keluar (B7).
///
/// Harga dan periode tambahan dikunci saat diajukan. Persetujuan keluar
/// tidak melepas kamar; hanya check-out aktual lewat `checkoutIn` R4.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/sewa_lanjutan_dao.dart`.
class SewaLanjutanDao implements SewaLanjutanRepository {
  SewaLanjutanDao(this.db);
  final Database db;

  static const _kalender = WitaCalendar();

  static const _select = '''
SELECT sl.*, ph.tanggal_masuk AS check_in
FROM sewa_lanjutan sl
JOIN penghuni ph ON ph.id = sl.penghuni_id
JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id''';

  static const _open =
      "(sl.status = 'menunggu' OR (sl.jenis = 'keluar' "
      "AND sl.status = 'disetujui'))";

  static void _check(String? error) {
    if (error != null) throw DataException(error);
  }

  static Future<Map<String, Object?>> _resident(
    DatabaseExecutor txn,
    int id,
  ) async {
    final rows = await txn.rawQuery(
      '''
SELECT ph.*, km.harga AS harga_terbaru, km.nomor, k.nama AS kos_nama
FROM penghuni ph JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id WHERE ph.id = ?''',
      [id],
    );
    if (rows.isEmpty) throw const AccessDenied('Hunian tidak tersedia.');
    return rows.first;
  }

  static PenawaranPerpanjangan _offer(Map<String, Object?> resident) =>
      PenawaranPerpanjangan.dari(
        _kalender,
        akhirSewa: resident['akhir_sewa'] as String?,
        hargaKamar: resident['harga_terbaru'] as int,
      );

  /// Hunian aktif milik aktor tanpa pengajuan terbuka.
  static Future<(AppUser, Map<String, Object?>)> _mine(
    DatabaseExecutor txn,
    int actorId,
    int penghuniId,
  ) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pencari});
    final resident = await _resident(txn, penghuniId);
    if (resident['user_id'] != actor.id || resident['tanggal_keluar'] != null) {
      throw const AccessDenied('Pengajuan hanya untuk hunian aktifmu.');
    }
    final rows = await txn.rawQuery('$_select WHERE sl.penghuni_id = ?', [
      penghuniId,
    ]);
    _check(SewaLanjutan.cekPengajuanTerbuka(rows.map(SewaLanjutan.fromMap)));
    return (actor, resident);
  }

  static Future<int> _insert(
    DatabaseExecutor txn,
    Map<String, Object?> row,
  ) async {
    try {
      return await txn.insert('sewa_lanjutan', row);
    } catch (e) {
      throw friendlyDbError(
        e,
        unique:
            'Masih ada pengajuan aktif. Batalkan atau tunggu keputusan '
            'sebelum mengajukan lagi.',
      );
    }
  }

  @override
  Future<int> requestRenewal(
    int actorId,
    int penghuniId,
    PerpanjanganInput input,
  ) => db.transaction((txn) async {
    final (actor, resident) = await _mine(txn, actorId, penghuniId);
    final offer = _offer(resident);
    _check(input.firstError(_kalender, penawaranTerkini: offer));
    await Availability.ensureIn(
      txn,
      resident['kamar_id'] as int,
      offer.mulai,
      offer.selesai(_kalender, input.durasi),
      exceptResident: penghuniId,
    );
    return _insert(
      txn,
      input.toRow(
        penghuniId: penghuniId,
        userId: actor.id,
        pemohonNama: actor.nama,
        kosNama: resident['kos_nama'] as String,
        kamarNomor: resident['nomor'] as String,
        kalender: _kalender,
      ),
    );
  });

  @override
  Future<int> requestExit(
    int actorId,
    int penghuniId,
    PengajuanKeluarInput input,
  ) => db.transaction((txn) async {
    final (actor, resident) = await _mine(txn, actorId, penghuniId);
    _check(
      input.firstError(
        _kalender,
        akhirKontrak: resident['akhir_sewa'] as String?,
      ),
    );
    return _insert(
      txn,
      input.toRow(
        penghuniId: penghuniId,
        userId: actor.id,
        pemohonNama: actor.nama,
        kosNama: resident['kos_nama'] as String,
        kamarNomor: resident['nomor'] as String,
        kalender: _kalender,
      ),
    );
  });

  @override
  Future<List<SewaLanjutan>> list(
    int actorId, {
    bool owner = false,
    int? kosId,
  }) async {
    final actor = await requireActor(
      db,
      actorId,
      roles: {owner ? Role.pemilik : Role.pencari},
    );
    final byKos = owner && kosId != null;
    final rows = await db.rawQuery(
      '$_select WHERE ${owner ? 'k.owner_id' : 'sl.user_id'} = ?'
      '${byKos ? ' AND k.id = ?' : ''} ORDER BY $_open DESC, sl.id DESC',
      [actor.id, if (byKos) kosId],
    );
    return rows.map(SewaLanjutan.fromMap).toList();
  }

  @override
  Future<void> cancel(int actorId, int id) => db.transaction((txn) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pencari});
    final rows = await txn.rawQuery(
      '$_select WHERE sl.id = ? AND sl.user_id = ?',
      [id, actor.id],
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Pengajuan ini tidak tersedia untuk akunmu.');
    }
    final item = SewaLanjutan.fromMap(rows.first);
    final resident = await _resident(txn, item.penghuniId);
    final kamarId = resident['kamar_id'] as int;
    _check(
      RencanaKeluar.cekBolehDitarik(
        item,
        kamarId: kamarId,
        userId: actor.id,
        reservasi: await PengajuanDao.reservedIn(
          txn,
          kamarId: kamarId,
          userId: actor.id,
        ),
      ),
    );
    await txn.update(
      'sewa_lanjutan',
      {'status': SewaLanjutan.dibatalkan, 'diputuskan_pada': Clock.today()},
      where: 'id = ?',
      whereArgs: [id],
    );
  });

  static Future<(SewaLanjutan, int?)> _owned(
    DatabaseExecutor txn,
    int actorId,
    int id,
  ) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
    final rows = await txn.rawQuery(
      '$_select WHERE sl.id = ? AND k.owner_id = ?',
      [id, actor.id],
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Pengajuan ini tidak tersedia untuk akunmu.');
    }
    return (SewaLanjutan.fromMap(rows.first), rows.first['user_id'] as int?);
  }

  @override
  Future<void> decide(
    int actorId,
    int id, {
    required bool approve,
    String reason = '',
  }) => db.transaction((txn) async {
    final (item, userId) = await _owned(txn, actorId, id);
    final resident = await _resident(txn, item.penghuniId);
    final today = Clock.today();
    _check(
      KeputusanPerpanjangan.cek(
        item,
        approve: approve,
        alasan: reason,
        today: today,
        mulaiTerkini: _offer(resident).mulai,
        penghuniKeluar: resident['tanggal_keluar'] != null,
      ),
    );
    if (approve && item.isRenewal) {
      if (userId == null || resident['user_id'] != userId) {
        throw const DataException(
          'Akun pemohon tidak lagi tertaut pada hunian ini.',
        );
      }
      await Availability.ensureIn(
        txn,
        resident['kamar_id'] as int,
        item.mulai,
        item.selesai!,
        exceptResident: item.penghuniId,
      );
      // Bulan berjalan hunian bulanan terbit dulu sebelum menjadi kontrak.
      await TagihanDao.syncIn(txn, penghuniId: item.penghuniId);
      final tercatat = await txn.query(
        'tagihan',
        columns: ['bulan'],
        where: 'penghuni_id = ?',
        whereArgs: [item.penghuniId],
      );
      try {
        for (final t in KeputusanPerpanjangan.tagihanTambahan(
          item,
          _kalender,
          kamarNomor: resident['nomor'] as String,
          bulanTercatat: tercatat.map((r) => r['bulan'] as String),
        )) {
          await txn.insert('tagihan', t.toRow(item.penghuniId));
        }
      } on StateError catch (e) {
        throw DataException(e.message);
      }
      await txn.update(
        'penghuni',
        {'akhir_sewa': item.selesai},
        where: 'id = ?',
        whereArgs: [item.penghuniId],
      );
    }
    await txn.update(
      'sewa_lanjutan',
      RencanaKeluar.barisKeputusan(
        approve: approve,
        alasan: reason,
        today: today,
      ),
      where: 'id = ?',
      whereArgs: [id],
    );
  });

  @override
  Future<void> confirmCheckout(int actorId, int id, String tanggalAktual) =>
      db.transaction((txn) async {
        final (item, _) = await _owned(txn, actorId, id);
        _check(
          RencanaKeluar.cekKonfirmasiCheckout(
            item,
            tanggalAktual: tanggalAktual,
            tanggalMasuk: item.tanggalMasuk!,
            kalender: _kalender,
          ),
        );
        await PenghuniDao.checkoutIn(
          txn,
          actorId,
          item.penghuniId,
          tanggalAktual,
        );
      });
}
