import 'package:sqflite/sqflite.dart';

import '../models/check_in.dart';
import '../models/pengajuan.dart';
import '../models/pengajuan_input.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import '../utils/validators.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'availability.dart';
import 'kamar_dao.dart';
import 'pengajuan_repository.dart';

/// Pengajuan sewa lokal dan reservasi (B1), check-in/pembatalan (B2).
///
/// Konfirmasi hanya menahan periode kamar. Check-in eksplisit membuat
/// penghuni dan tagihan kontrak dalam satu transaksi. Irisan periode selalu
/// diperiksa lewat `Availability` R5.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/pengajuan_dao.dart`.
class PengajuanDao implements PengajuanRepository {
  PengajuanDao(this.db);
  final Database db;

  static const _kalender = WitaCalendar();

  static const _select = '''
SELECT pj.*, k.id AS kos_id, k.nama AS kos_nama, km.nomor AS kamar_nomor,
  u.email AS user_email,
  EXISTS (SELECT 1 FROM penghuni ph WHERE ph.kamar_id = km.id
    AND ph.tanggal_keluar IS NULL) AS kamar_terisi
FROM pengajuan pj
JOIN kamar km ON km.id = pj.kamar_id
JOIN kos k ON k.id = km.kos_id
JOIN users u ON u.id = pj.user_id''';

  static void _check(String? error) {
    if (error != null) throw DataException(error);
  }

  static DataException _dbError(Object e) =>
      e.toString().contains('Periode reservasi bertabrakan')
      ? const DataException('Kamar sudah direservasi pada periode ini.')
      : friendlyDbError(
          e,
          unique:
              'Kamu masih punya pengajuan atau reservasi aktif. '
              'Batalkan dulu dari Kos Saya.',
        );

  /// Reservasi terbuka pada kamar/akun, dipakai B7 sebelum menarik rencana
  /// keluar yang sudah disetujui.
  static Future<List<Pengajuan>> reservedIn(
    DatabaseExecutor txn, {
    required int kamarId,
    required int userId,
  }) async => [
    for (final r in await txn.rawQuery(
      "$_select WHERE (pj.kamar_id = ? OR pj.user_id = ?) "
      "AND pj.status = 'diterima' AND pj.penghuni_id IS NULL",
      [kamarId, userId],
    ))
      Pengajuan.fromMap(r),
  ];

  /// Akun masih menghuni kamar lain dan belum punya rencana keluar
  /// disetujui sebelum [mulai].
  static Future<bool> _stillResident(
    DatabaseExecutor txn,
    int userId,
    String mulai,
  ) async => (await txn.rawQuery(
    '''
SELECT 1 FROM penghuni ph
WHERE ph.user_id = ? AND ph.tanggal_keluar IS NULL
  AND NOT EXISTS (SELECT 1 FROM sewa_lanjutan sl WHERE sl.penghuni_id = ph.id
    AND sl.jenis = 'keluar' AND sl.status = 'disetujui' AND sl.mulai <= ?)
LIMIT 1''',
    [userId, mulai],
  )).isNotEmpty;

  // ------------------------------------------------------------- Pencari

  @override
  Future<int> create(int actorId, int kamarId, PengajuanInput input) =>
      db.transaction((txn) async {
        final actor = await requireActor(txn, actorId, roles: {Role.pencari});
        _check(V.phone(input.noHp));
        _check(input.firstError(_kalender));
        if (await _stillResident(txn, actor.id, input.rencanaMasuk)) {
          throw const DataException(
            'Akunmu sudah terhubung sebagai penghuni aktif, sehingga belum '
            'bisa mengajukan kamar lain.',
          );
        }
        _check(PengajuanInput.cekPengajuanTerbuka(await _mine(txn, actor.id)));
        final public = await txn.rawQuery(
          "SELECT 1 FROM kamar km JOIN kos k ON k.id = km.kos_id "
          "JOIN users u ON u.id = k.owner_id WHERE km.id = ? "
          "AND u.status_aktif = 'aktif' AND u.status_verifikasi = 'approved'",
          [kamarId],
        );
        if (public.isEmpty) {
          throw const DataException('Kamar ini sudah tidak tersedia.');
        }
        final offer = await KamarDao.offerIn(txn, kamarId);
        _check(
          input.firstError(
            _kalender,
            biayaTerkini: SnapshotSewa(
              hargaBulanan: offer.harga,
              deposit: offer.biaya.deposit,
              listrik: offer.biaya.listrik,
              air: offer.biaya.air,
            ),
          ),
        );
        await Availability.ensureIn(
          txn,
          kamarId,
          input.rencanaMasuk,
          input.akhirSewa(_kalender),
        );
        try {
          return await txn.insert('pengajuan', {
            ...input.toRow(
              userId: actor.id,
              kamarId: kamarId,
              kalender: _kalender,
            ),
            'no_hp': V.normalizePhone(input.noHp),
          });
        } catch (e) {
          throw _dbError(e);
        }
      });

  static Future<List<Pengajuan>> _mine(DatabaseExecutor txn, int userId) async {
    final rows = await txn.rawQuery(
      '$_select WHERE pj.user_id = ? ORDER BY pj.id DESC',
      [userId],
    );
    return rows.map(Pengajuan.fromMap).toList();
  }

  @override
  Future<List<Pengajuan>> mine(int actorId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pencari});
    return _mine(db, actor.id);
  }

  @override
  Future<void> cancel(int actorId, int id, {required String reason}) =>
      db.transaction((txn) async {
        final actor = await requireActor(txn, actorId, roles: {Role.pencari});
        final rows = await txn.rawQuery(
          '$_select WHERE pj.id = ? AND pj.user_id = ?',
          [id, actor.id],
        );
        if (rows.isEmpty) {
          throw const AccessDenied('Pengajuan tidak tersedia untuk akunmu.');
        }
        _check(
          Pengajuan.fromMap(rows.first)
              .cekBolehDibatalkanPencari(alasan: reason),
        );
        await _save(
          txn,
          id,
          Pembatalan.baris(alasan: reason, today: Clock.today()),
        );
      });

  // ------------------------------------------------------------- Pemilik

  @override
  Future<List<Pengajuan>> listForOwner(int actorId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    final rows = await db.rawQuery(
      "$_select WHERE k.owner_id = ? "
      "ORDER BY (pj.status = 'menunggu') DESC, pj.id DESC",
      [actor.id],
    );
    return rows.map(Pengajuan.fromMap).toList();
  }

  @override
  Future<int> pendingCount(int actorId) async =>
      (await listForOwner(actorId)).where((p) => p.isPending).length;

  static Future<Pengajuan> _ownedIn(
    DatabaseExecutor txn,
    int actorId,
    int id,
  ) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
    final rows = await txn.rawQuery(
      '$_select WHERE pj.id = ? AND k.owner_id = ?',
      [id, actor.id],
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Pengajuan tidak tersedia untuk akunmu.');
    }
    return Pengajuan.fromMap(rows.first);
  }

  static Future<void> _save(
    DatabaseExecutor txn,
    int id,
    Map<String, Object?> values,
  ) async {
    try {
      await txn.update('pengajuan', values, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw _dbError(e);
    }
  }

  @override
  Future<int> accept(int actorId, int id, String tanggalMasuk) =>
      db.transaction((txn) async {
        final item = await _ownedIn(txn, actorId, id);
        final today = Clock.today();
        _check(item.cekBolehDiterima(tanggalMasuk: tanggalMasuk, today: today));
        final owner = await requireActor(txn, actorId);
        if (owner.statusVerifikasi != Verification.approved) {
          throw const DataException(
            'Verifikasi pemilik harus disetujui dahulu.',
          );
        }
        await _ensureApplicantActive(txn, item.userId);
        await Availability.ensureIn(
          txn,
          item.kamarId,
          item.rencanaMasuk,
          item.akhirSewa,
          exceptRequest: id,
        );
        if (await _stillResident(txn, item.userId, item.rencanaMasuk)) {
          throw const DataException(
            'Pencari belum memiliki jadwal keluar yang disetujui dari hunian '
            'aktifnya.',
          );
        }
        await _save(txn, id, {
          'status': PengajuanStatus.diterima,
          'diputuskan_pada': today,
        });
        await txn.update(
          'pengajuan',
          {
            'status': PengajuanStatus.ditolak,
            'alasan_tolak': 'Kamar sudah direservasi calon penghuni lain.',
            'diputuskan_pada': today,
          },
          where:
              "kamar_id = ? AND status = 'menunggu' AND id <> ? "
              'AND rencana_masuk < ? AND akhir_sewa > ?',
          whereArgs: [item.kamarId, id, item.akhirSewa, item.rencanaMasuk],
        );
        return id;
      });

  /// Sesi pemilik tidak boleh ikut berakhir karena akun pemohon nonaktif.
  static Future<void> _ensureApplicantActive(
    DatabaseExecutor txn,
    int userId,
  ) async {
    try {
      await requireActor(txn, userId, roles: {Role.pencari});
    } on DataException {
      throw const DataException('Akun pemohon sudah tidak aktif.');
    }
  }

  @override
  Future<void> reject(int actorId, int id, {String? alasan}) =>
      db.transaction((txn) async {
        final item = await _ownedIn(txn, actorId, id);
        _check(item.cekBolehDitolak(alasan: alasan));
        final reason = (alasan ?? '').trim();
        await _save(txn, id, {
          'status': PengajuanStatus.ditolak,
          'alasan_tolak': reason.isEmpty ? null : reason,
          'diputuskan_pada': Clock.today(),
        });
      });

  @override
  Future<int> checkIn(int actorId, int id) => db.transaction((txn) async {
    final item = await _ownedIn(txn, actorId, id);
    final today = Clock.today();
    final active = await txn.query(
      'penghuni',
      columns: ['id'],
      where: 'user_id = ? AND tanggal_keluar IS NULL',
      whereArgs: [item.userId],
      limit: 1,
    );
    _check(
      CheckIn.cek(item, today: today, akunPunyaHunianAktif: active.isNotEmpty),
    );
    await _ensureApplicantActive(txn, item.userId);
    await Availability.ensureVacantNow(txn, item.kamarId);
    await Availability.ensureIn(
      txn,
      item.kamarId,
      item.rencanaMasuk,
      item.akhirSewa,
      exceptRequest: id,
    );
    try {
      final penghuniId = await txn.insert(
        'penghuni',
        CheckIn.barisPenghuni(item, today: today),
      );
      await txn.update(
        'pengajuan',
        {'penghuni_id': penghuniId},
        where: 'id = ?',
        whereArgs: [id],
      );
      for (final t in CheckIn.tagihanAwal(item, _kalender)) {
        await txn.insert('tagihan', t.toRow(penghuniId));
      }
      return penghuniId;
    } catch (e) {
      throw friendlyDbError(e);
    }
  });

  @override
  Future<void> cancelByOwner(
    int actorId,
    int id, {
    required String reason,
    bool noShow = false,
  }) => db.transaction((txn) async {
    final item = await _ownedIn(txn, actorId, id);
    final today = Clock.today();
    _check(
      Pembatalan.cekOlehPemilik(
        item,
        alasan: reason,
        tidakDatang: noShow,
        today: today,
      ),
    );
    await _save(
      txn,
      id,
      Pembatalan.baris(alasan: reason, today: today, tidakDatang: noShow),
    );
  });
}
