import 'package:sqflite/sqflite.dart';
import '../models/tagihan.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'db_helper.dart';

/// Tagihan menyimpan harga dan periode; pembayaran hanya mencatat uang diterima.
class TagihanDao {
  TagihanDao(this.db);
  final Database db;

  static const select = '''
    SELECT t.*, ph.nama, k.id AS kos_id, k.nama AS kos_nama,
      t.kamar_nomor, COALESCE(pb.jumlah, 0) AS dibayar, pb.id AS pembayaran_id
    FROM tagihan t JOIN penghuni ph ON ph.id = t.penghuni_id
    JOIN kamar km ON km.id = ph.kamar_id JOIN kos k ON k.id = km.kos_id
    LEFT JOIN pembayaran pb ON pb.penghuni_id = t.penghuni_id AND pb.bulan = t.bulan
  ''';

  /// Kontrak tetap memiliki tagihan yang dibuat atomik saat check-in dan
  /// persetujuan perpanjangan. Sinkronisasi hanya membuat bulan kalender untuk
  /// hunian lama/manual tanpa akhir kontrak, sehingga harga tambahan tidak tertimpa.
  static Future<void> syncIn(DatabaseExecutor txn) async {
    final people = await txn.rawQuery('''SELECT ph.*, km.harga, km.nomor
      FROM penghuni ph JOIN kamar km ON km.id = ph.kamar_id''');
    for (final p in people) {
      final actualStart = p['tanggal_masuk'] as String;
      final start = (p['kontrak_mulai'] as String?) ?? actualStart;
      final end = p['akhir_sewa'] as String?;
      final keluar = p['tanggal_keluar'] as String?;
      final price = (p['harga_sewa'] as int?) ?? (p['harga'] as int);
      final id = p['id'] as int;
      final billingStart = (p['tagihan_mulai'] as String?) ?? Clock.currentMonth();
      var limit = end ?? Clock.dayOffset(Clock.today(), 1);
      if (keluar != null && keluar.compareTo(limit) < 0) limit = keluar;
      for (var i = 0; end == null; i++) {
        final from = '${Clock.monthOffset(billingStart, i)}-01';
        if (from.compareTo(limit) >= 0) break;
        // Rentang dimulai sejak migrasi/pencatatan agar tidak mengarang
        // tunggakan lama; bulan yang terlewat saat aplikasi ditutup tetap dibuat.
        final next = '${Clock.monthOffset(from.substring(0, 7), 1)}-01';
        await txn.rawInsert('''INSERT OR IGNORE INTO tagihan
          (penghuni_id, bulan, mulai, selesai, jatuh_tempo, jumlah, kamar_nomor)
          VALUES (?, ?, ?, ?, ?, ?, ?)''', [id, from.substring(0, 7),
          from.compareTo(start) < 0 ? start : from,
          next,
          from.compareTo(start) < 0 ? start : from, price, p['nomor']]);
      }
      // Check-out tidak menghapus tagihan yang sudah dibayar atau periode terpakai.
      if (keluar != null) {
        await txn.rawDelete('''DELETE FROM tagihan WHERE penghuni_id = ? AND mulai >= ?
          AND NOT EXISTS (SELECT 1 FROM pembayaran pb
            WHERE pb.penghuni_id = tagihan.penghuni_id AND pb.bulan = tagihan.bulan)''', [id, keluar]);
      }
    }
    // Pembayaran lama dipertahankan sebagai periode historis yang sudah dibayar.
    await txn.execute('''INSERT OR IGNORE INTO tagihan
      (penghuni_id, bulan, mulai, selesai, jatuh_tempo, jumlah, kamar_nomor)
      SELECT pb.penghuni_id, pb.bulan, pb.bulan || '-01',
        date(pb.bulan || '-01', '+1 month'), pb.bulan || '-01',
        pb.jumlah, pb.nomor_kamar_snapshot FROM pembayaran pb''');
  }

  Future<List<Tagihan>> list(int actorId, {bool owner = false, String? month}) => db.transaction((txn) async {
    final actor = await requireActor(txn, actorId, roles: {owner ? Role.pemilik : Role.pencari});
    await syncIn(txn);
    final rows = await txn.rawQuery('''$select
      WHERE ${owner ? 'k.owner_id' : 'ph.user_id'} = ?
      ${month == null ? '' : 'AND t.bulan = ?'}
      ORDER BY t.mulai DESC, ph.nama COLLATE NOCASE''', [actor.id, ?month]);
    return rows.map(Tagihan.fromMap).toList();
  });
}
