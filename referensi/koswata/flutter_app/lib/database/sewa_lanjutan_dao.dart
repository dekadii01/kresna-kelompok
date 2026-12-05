import 'package:sqflite/sqflite.dart';
import '../models/sewa_lanjutan.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'app_exception.dart';
import 'db_helper.dart';
import 'penghuni_dao.dart';
import 'tagihan_dao.dart';
import 'availability.dart';

class SewaLanjutanDao {
  SewaLanjutanDao(this.db);
  final Database db;

  static const _select = '''SELECT sl.*, sl.kos_nama_snapshot AS kos_nama,
      sl.kamar_nomor_snapshot AS kamar_nomor, ph.tanggal_masuk AS check_in
    FROM sewa_lanjutan sl JOIN penghuni ph ON ph.id = sl.penghuni_id
    JOIN kamar km ON km.id = ph.kamar_id JOIN kos k ON k.id = km.kos_id''';

  static Future<Map<String, Object?>> _resident(DatabaseExecutor txn, int id) async {
    final rows = await txn.rawQuery('''SELECT ph.*, km.harga AS harga_terbaru,
      km.nomor, k.owner_id, k.nama AS kos_nama FROM penghuni ph JOIN kamar km ON km.id = ph.kamar_id
      JOIN kos k ON k.id = km.kos_id WHERE ph.id = ?''', [id]);
    if (rows.isEmpty) throw const AccessDenied('Hunian tidak tersedia.');
    return rows.first;
  }

  static String renewalStart(Map<String, Object?> resident) =>
    (resident['akhir_sewa'] as String?) ?? '${Clock.monthOffset(Clock.currentMonth(), 1)}-01';

  static Future<void> _ensureFree(DatabaseExecutor txn, int residentId) async {
    final rows = await txn.query('sewa_lanjutan', columns: ['id'],
      where: "penghuni_id = ? AND (status = 'menunggu' OR (jenis = 'keluar' AND status = 'disetujui'))",
      whereArgs: [residentId], limit: 1);
    if (rows.isNotEmpty) throw const DataException('Masih ada pengajuan aktif. Batalkan atau tunggu keputusan sebelum mengajukan lagi.');
  }

  static void _note(String note) {
    if (note.trim().length > 300) throw const DataException('Catatan maksimal 300 karakter.');
  }

  Future<int> requestRenewal(int actorId, int residentId, int months,
      {required int expectedPrice, required String expectedStart, String note = ''}) async {
    if (months < 1 || months > 12) throw const DataException('Durasi perpanjangan harus 1–12 bulan.');
    _note(note);
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pencari});
      final resident = await _resident(txn, residentId);
      if (resident['user_id'] != actor.id || resident['tanggal_keluar'] != null) throw const AccessDenied('Perpanjangan hanya untuk hunian aktifmu.');
      final start = renewalStart(resident);
      if (start.compareTo(Clock.today()) <= 0) throw const DataException('Masa kontrak sudah berakhir. Hubungi pemilik untuk menyelesaikan hunian dan membuat sewa baru.');
      if (start != expectedStart || resident['harga_terbaru'] != expectedPrice) {
        throw const DataException('Periode atau harga berubah. Buka ulang form untuk melihat penawaran terbaru.');
      }
      await _ensureFree(txn, residentId);
      await Availability.ensureIn(txn, resident['kamar_id'] as int, start, Clock.addMonths(start, months), exceptResident: residentId);
      return txn.insert('sewa_lanjutan', {
        'penghuni_id': residentId, 'user_id': actor.id, 'pemohon_nama': actor.nama,
        'kos_nama_snapshot': resident['kos_nama'], 'kamar_nomor_snapshot': resident['nomor'],
        'jenis': SewaLanjutan.perpanjangan, 'status': SewaLanjutan.menunggu,
        'mulai': start, 'selesai': Clock.addMonths(start, months), 'durasi': months,
        'harga': expectedPrice, 'catatan': note.trim(), 'dibuat_pada': Clock.today(),
      });
    });
  }

  static String? validateExitDate(String? value) {
    if (value == null || Clock.parseDate(value) == null) return 'Pilih rencana tanggal keluar.';
    if (value.compareTo(Clock.today()) < 0) return 'Rencana keluar tidak boleh sebelum hari ini.';
    if (value.compareTo(Clock.dayOffset(Clock.today(), 365)) > 0) return 'Rencana keluar maksimal 365 hari dari hari ini.';
    return null;
  }

  Future<int> requestExit(int actorId, int residentId, String date, {String note = ''}) async {
    final error = validateExitDate(date);
    if (error != null) throw DataException(error);
    _note(note);
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pencari});
      final resident = await _resident(txn, residentId);
      if (resident['user_id'] != actor.id || resident['tanggal_keluar'] != null) throw const AccessDenied('Pengajuan keluar hanya untuk hunian aktifmu.');
      final end = resident['akhir_sewa'] as String?;
      if (end != null && end.compareTo(Clock.today()) >= 0 && date.compareTo(end) > 0) {
        throw const DataException('Tanggal keluar melewati akhir kontrak. Perpanjang sewa dahulu atau pilih tanggal dalam kontrak.');
      }
      await _ensureFree(txn, residentId);
      return txn.insert('sewa_lanjutan', {
        'penghuni_id': residentId, 'user_id': actor.id, 'pemohon_nama': actor.nama,
        'kos_nama_snapshot': resident['kos_nama'], 'kamar_nomor_snapshot': resident['nomor'],
        'jenis': SewaLanjutan.keluar, 'status': SewaLanjutan.menunggu,
        'mulai': date, 'catatan': note.trim(), 'dibuat_pada': Clock.today(),
      });
    });
  }

  Future<List<SewaLanjutan>> list(int actorId, {bool owner = false, int? kosId}) async {
    final actor = await requireActor(db, actorId, roles: {owner ? Role.pemilik : Role.pencari});
    final rows = await db.rawQuery('''$_select WHERE ${owner ? 'k.owner_id' : 'sl.user_id'} = ?
      ${owner && kosId != null ? 'AND k.id = ?' : ''}
      ORDER BY (sl.status = 'menunggu' OR (sl.jenis = 'keluar' AND sl.status = 'disetujui')) DESC, sl.id DESC''',
      [actor.id, if (owner && kosId != null) kosId]);
    return rows.map(SewaLanjutan.fromMap).toList();
  }

  Future<void> cancel(int actorId, int id) async {
    await db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pencari});
      final open = await txn.query('sewa_lanjutan', where: 'id = ? AND user_id = ?', whereArgs: [id, actor.id], limit: 1);
      if (open.isNotEmpty && open.first['jenis'] == 'keluar' && open.first['status'] == 'disetujui') {
        final resident = await _resident(txn, open.first['penghuni_id'] as int);
        final next = await txn.query('pengajuan', columns: ['id'],
          where: "(kamar_id = ? OR user_id = ?) AND status = 'diterima' AND penghuni_id IS NULL AND akhir_sewa > ?",
          whereArgs: [resident['kamar_id'], actor.id, open.first['mulai']], limit: 1);
        if (next.isNotEmpty) throw const DataException('Kamar sudah dipesan setelah rencana keluar. Hubungi pemilik untuk menyelesaikan reservasi berikutnya sebelum menarik rencana.');
      }
      final count = await txn.update('sewa_lanjutan', {
        'status': SewaLanjutan.dibatalkan, 'diputuskan_pada': Clock.today(),
      }, where: "id = ? AND user_id = ? AND (status = 'menunggu' OR (jenis = 'keluar' AND status = 'disetujui'))",
        whereArgs: [id, actor.id]);
      if (count == 0) throw const DataException('Pengajuan ini tidak dapat dibatalkan. Perpanjangan yang sudah disetujui menjadi bagian kontrak.');
    });
  }

  static Future<SewaLanjutan> _owned(DatabaseExecutor txn, int actorId, int id) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
    final rows = await txn.rawQuery('$_select WHERE sl.id = ? AND k.owner_id = ?', [id, actor.id]);
    if (rows.isEmpty) throw const AccessDenied('Pengajuan ini tidak tersedia untuk akunmu.');
    return SewaLanjutan.fromMap(rows.first);
  }

  Future<void> decide(int actorId, int id, {required bool approve, String reason = ''}) async {
    _note(reason);
    if (!approve && reason.trim().isEmpty) throw const DataException('Isi alasan penolakan.');
    await db.transaction((txn) async {
      final item = await _owned(txn, actorId, id);
      if (!item.isPending) throw const DataException('Pengajuan sudah diputuskan.');
      final resident = await _resident(txn, item.penghuniId);
      if (resident['tanggal_keluar'] != null) throw const DataException('Penghuni sudah keluar.');
      if (approve && item.isRenewal) {
        final users = await txn.query('sewa_lanjutan', columns: ['user_id'], where: 'id = ?', whereArgs: [id]);
        final userId = users.first['user_id'] as int?;
        if (userId == null || resident['user_id'] != userId) throw const DataException('Akun pemohon tidak lagi tertaut pada hunian ini.');
        await requireActor(txn, userId, roles: {Role.pencari});
        if (renewalStart(resident) != item.mulai || item.mulai.compareTo(Clock.today()) <= 0) {
          throw const DataException('Periode kontrak berubah atau telah berakhir. Tolak pengajuan ini dan minta pengajuan baru.');
        }
        await Availability.ensureIn(txn, resident['kamar_id'] as int, item.mulai, item.selesai!, exceptResident: item.penghuniId);
        await TagihanDao.syncIn(txn);
        for (var i = 0; i < item.durasi; i++) {
          final start = Clock.addMonths(item.mulai, i);
          final existing = await txn.query('tagihan', columns: ['id'],
            where: 'penghuni_id = ? AND bulan = ?', whereArgs: [item.penghuniId, start.substring(0, 7)], limit: 1);
          if (existing.isNotEmpty) throw const DataException('Periode tambahan sudah memiliki tagihan. Periksa kontrak sebelum melanjutkan.');
          await txn.insert('tagihan', {'penghuni_id': item.penghuniId, 'bulan': start.substring(0, 7),
            'mulai': start, 'selesai': Clock.addMonths(item.mulai, i + 1), 'jatuh_tempo': start,
            'jumlah': item.harga, 'kamar_nomor': resident['nomor']});
        }
        await txn.update('penghuni', {'akhir_sewa': item.selesai}, where: 'id = ?', whereArgs: [item.penghuniId]);
      }
      await txn.update('sewa_lanjutan', {
        'status': approve ? SewaLanjutan.disetujui : SewaLanjutan.ditolak,
        'alasan': reason.trim(), 'diputuskan_pada': Clock.today(),
      }, where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<void> confirmCheckout(int actorId, int id, String actualDate) async {
    await db.transaction((txn) async {
      final item = await _owned(txn, actorId, id);
      if (item.isRenewal || item.status != SewaLanjutan.disetujui) throw const DataException('Setujui pengajuan keluar sebelum mengonfirmasi check-out.');
      await PenghuniDao.checkoutIn(txn, actorId, item.penghuniId, actualDate);
    });
  }
}
