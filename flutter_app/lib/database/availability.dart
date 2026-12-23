import 'package:sqflite/sqflite.dart';

import '../utils/clock.dart';
import 'app_exception.dart';
import 'schema.dart';

/// Mesin ketersediaan kamar per periode (R5) — satu-satunya aturan irisan
/// yang dipakai pencarian (A3/R2), pengajuan/keputusan/check-in (B1/B2),
/// perpanjangan (B6) dan rencana keluar (B7). DAO lain **tidak** membuat
/// algoritme irisan sendiri.
///
/// Aturan (mengikuti `referensi/koswata/flutter_app/lib/database/availability.dart`):
/// - Periode `[mulai, selesai)`: `selesai` eksklusif, sehingga check-out dan
///   check-in berikutnya boleh pada tanggal yang sama.
/// - Reservasi = `pengajuan` berstatus `diterima` tanpa `penghuni_id`.
///   Pengajuan menunggu, ditolak, dibatalkan atau tidak datang tidak menahan.
/// - Hunian aktif (`tanggal_keluar IS NULL`) menahan kamar tanpa batas,
///   kecuali sudah ada rencana keluar **disetujui** (`sewa_lanjutan` jenis
///   `keluar`) dengan tanggal ≤ mulai periode baru dan mulai > hari ini.
///   Rencana keluar bukan check-out: kamar tetap terisi aktual sampai
///   `checkoutIn` R4, dan check-in hari ini tetap menunggu kamar kosong.
///
/// Tabel yang dibaca: `kamar`, `penghuni` (R1), `pengajuan` (B1) dan
/// `sewa_lanjutan` (B6/B7). Selama tabel B1/B6 belum diintegrasikan
/// ([DbTables.has] false), tabel itu diperlakukan kosong: tidak ada
/// reservasi dan tidak ada rencana keluar. Jumlah placeholder tetap sama
/// sehingga [args] tidak berubah.
class Availability {
  Availability._();

  static const _blockedMessage =
      'Kamar tidak tersedia selama periode ini. Pilih tanggal atau kamar lain.';

  static bool get _hasReservations => DbTables.has('pengajuan');
  static bool get _hasExitPlans => DbTables.has('sewa_lanjutan');

  /// Mengonsumsi tiga placeholder tanpa memengaruhi hasil (selalu true).
  static const _ignore3 = 'COALESCE(?, ?, ?, 1) IS NOT NULL';

  /// Hunian aktif pada kamar `km` yang tidak dilepas oleh rencana keluar
  /// disetujui. Placeholder: exceptResident, start, start, today.
  static String get _residentBlocks =>
      '''
EXISTS (SELECT 1 FROM penghuni ph WHERE ph.kamar_id = km.id
  AND ph.id <> ? AND ph.tanggal_keluar IS NULL
  AND ${_hasExitPlans ? '''NOT EXISTS (SELECT 1 FROM sewa_lanjutan sl WHERE sl.penghuni_id = ph.id
    AND sl.jenis = 'keluar' AND sl.status = 'disetujui'
    AND sl.mulai <= ? AND ? > ?)''' : _ignore3})''';

  /// Reservasi lain yang beririsan. Placeholder: exceptRequest, end, start.
  static String get _reservationBlocks => _hasReservations
      ? '''
EXISTS (SELECT 1 FROM pengajuan pj WHERE pj.kamar_id = km.id
  AND pj.id <> ? AND pj.status = 'diterima' AND pj.penghuni_id IS NULL
  AND pj.rencana_masuk < ? AND COALESCE(pj.akhir_sewa, '9999-12-31') > ?)'''
      : '(0 AND $_ignore3)';

  /// Fragment SQL untuk alias `km` (tabel `kamar`): true bila kamar bebas
  /// pada periode. Pasangkan selalu dengan [args] dengan urutan yang sama.
  static String get predicate =>
      'NOT $_residentBlocks AND NOT $_reservationBlocks';

  /// Argumen [predicate]. [today] hanya diganti pada pengujian.
  static List<Object?> args(
    String start,
    String end, {
    int exceptRequest = -1,
    int exceptResident = -1,
    String? today,
  }) => [
    exceptResident,
    start,
    start,
    today ?? Clock.today(),
    exceptRequest,
    end,
    start,
  ];

  /// Periode harus tanggal valid dengan `end > start`.
  static void validate(String start, String end) {
    if (!Clock.isDate(start) ||
        !Clock.isDate(end) ||
        end.compareTo(start) <= 0) {
      throw const DataException('Pilih periode sewa yang valid.');
    }
  }

  static Future<bool> isFree(
    DatabaseExecutor db,
    int roomId,
    String start,
    String end, {
    int exceptRequest = -1,
    int exceptResident = -1,
  }) async {
    validate(start, end);
    final rows = await db.rawQuery(
      'SELECT km.id FROM kamar km WHERE km.id = ? AND $predicate',
      [
        roomId,
        ...args(
          start,
          end,
          exceptRequest: exceptRequest,
          exceptResident: exceptResident,
        ),
      ],
    );
    return rows.isNotEmpty;
  }

  /// Dipanggil di dalam transaksi pengajuan, keputusan reservasi, check-in
  /// dan perpanjangan. [exceptRequest] untuk reservasi yang sedang diputus;
  /// [exceptResident] untuk hunian yang diperpanjang.
  static Future<void> ensureIn(
    DatabaseExecutor txn,
    int roomId,
    String start,
    String end, {
    int exceptRequest = -1,
    int exceptResident = -1,
  }) async {
    final room = await txn.query(
      'kamar',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [roomId],
      limit: 1,
    );
    if (room.isEmpty) throw const NotFound('Kamar tidak ditemukan.');
    if (!await isFree(
      txn,
      roomId,
      start,
      end,
      exceptRequest: exceptRequest,
      exceptResident: exceptResident,
    )) {
      throw const DataException(_blockedMessage);
    }
  }

  /// ID kamar bebas pada periode, dibatasi [kosIds] bila diberikan.
  /// Satu baris per kamar (EXISTS, bukan JOIN) sehingga tidak terduplikasi.
  static Future<Set<int>> freeRoomIds(
    DatabaseExecutor db,
    String start,
    String end, {
    Iterable<int>? kosIds,
  }) async {
    validate(start, end);
    final ids = kosIds?.toList();
    if (ids != null && ids.isEmpty) return {};
    final rows = await db.rawQuery(
      'SELECT km.id FROM kamar km WHERE '
      '${ids == null ? '' : 'km.kos_id IN (${List.filled(ids.length, '?').join(',')}) AND '}'
      '$predicate',
      [...?ids, ...args(start, end)],
    );
    return {for (final r in rows) r['id'] as int};
  }

  // ------------------------------------------------------ Status aktual

  /// Kamar `km` tanpa penghuni aktif (kosong secara fisik hari ini).
  static const sqlVacantNow =
      'NOT EXISTS (SELECT 1 FROM penghuni ph WHERE ph.kamar_id = km.id '
      'AND ph.tanggal_keluar IS NULL)';

  /// Kamar `km` memiliki reservasi terbuka (kapan pun).
  static String get sqlReserved => _hasReservations
      ? "EXISTS (SELECT 1 FROM pengajuan pj WHERE pj.kamar_id = km.id "
            "AND pj.status = 'diterima' AND pj.penghuni_id IS NULL)"
      : '0';

  /// Kamar `km` kosong dan tidak direservasi (status "Kosong").
  static String get sqlRoomIsEmpty => '$sqlVacantNow AND NOT $sqlReserved';

  /// Kolom status terhitung untuk `Kamar.fromMap` (alias `km`). Status kamar
  /// tidak disimpan di tabel sehingga tidak ada sumber kedua yang berbeda.
  static String get statusColumns =>
      '''
(SELECT ph.id FROM penghuni ph WHERE ph.kamar_id = km.id
  AND ph.tanggal_keluar IS NULL) AS active_penghuni_id,
(SELECT ph.nama FROM penghuni ph WHERE ph.kamar_id = km.id
  AND ph.tanggal_keluar IS NULL) AS active_penghuni_nama,
$sqlReserved AS reserved,
(SELECT COUNT(*) FROM penghuni ph WHERE ph.kamar_id = km.id) AS ever_occupied''';

  /// Check-in/penghuni baru hanya ke kamar yang kosong aktual. Rencana
  /// keluar disetujui **tidak** cukup; tunggu check-out aktual.
  static Future<void> ensureVacantNow(
    DatabaseExecutor txn,
    int roomId, {
    int exceptResident = -1,
  }) async {
    final rows = await txn.query(
      'penghuni',
      columns: ['id'],
      where: 'kamar_id = ? AND tanggal_keluar IS NULL AND id <> ?',
      whereArgs: [roomId, exceptResident],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      throw const DataException(
        'Kamar masih ditempati. Check-in menunggu check-out aktual penghuni '
        'sebelumnya.',
      );
    }
  }

  /// Penghuni manual/pindah kamar ke kamar yang ditahan reservasi ditolak.
  static Future<void> ensureRoomUnreserved(
    DatabaseExecutor txn,
    int roomId, {
    int exceptRequest = -1,
  }) async {
    if (!_hasReservations) return;
    final rows = await txn.query(
      'pengajuan',
      columns: ['id'],
      where:
          "kamar_id = ? AND status = 'diterima' AND penghuni_id IS NULL "
          'AND id <> ?',
      whereArgs: [roomId, exceptRequest],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      throw const DataException(
        'Kamar ditahan untuk reservasi. Batalkan reservasi sebelum memakai '
        'kamar ini.',
      );
    }
  }

  /// Hitungan kamar untuk dashboard tanpa duplikasi: tiap kamar masuk tepat
  /// satu kategori dengan prioritas terisi > direservasi > kosong.
  /// Pemanggil (DAO dashboard/admin) tetap memeriksa aktor dan kepemilikan.
  static Future<RoomCounts> countRooms(
    DatabaseExecutor db, {
    int? ownerId,
    Iterable<int>? kosIds,
  }) async {
    final where = <String>[];
    final whereArgs = <Object?>[];
    if (ownerId != null) {
      where.add('km.kos_id IN (SELECT id FROM kos WHERE owner_id = ?)');
      whereArgs.add(ownerId);
    }
    final ids = kosIds?.toList();
    if (ids != null) {
      if (ids.isEmpty) {
        return const RoomCounts(total: 0, occupied: 0, reserved: 0);
      }
      where.add('km.kos_id IN (${List.filled(ids.length, '?').join(',')})');
      whereArgs.addAll(ids);
    }
    final rows = await db.rawQuery(
      '''
SELECT COUNT(*) AS total,
  COALESCE(SUM(CASE WHEN NOT $sqlVacantNow THEN 1 ELSE 0 END), 0) AS occupied,
  COALESCE(SUM(CASE WHEN $sqlVacantNow AND $sqlReserved THEN 1 ELSE 0 END), 0) AS reserved
FROM kamar km${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'}''',
      whereArgs,
    );
    final r = rows.first;
    return RoomCounts(
      total: r['total'] as int,
      occupied: r['occupied'] as int,
      reserved: r['reserved'] as int,
    );
  }

  /// Jadwal yang menahan kamar, terurut, untuk penjelasan status di UI
  /// pemilik/detail. Riwayat yang sudah lewat tidak ditampilkan.
  static Future<List<RoomHold>> holds(DatabaseExecutor db, int roomId) async {
    final residents = await db.rawQuery(
      '''
SELECT ph.id, ph.nama, ph.tanggal_masuk, ph.akhir_sewa,
  ${_hasExitPlans ? '''(SELECT sl.mulai FROM sewa_lanjutan sl WHERE sl.penghuni_id = ph.id
    AND sl.jenis = 'keluar' AND sl.status = 'disetujui'
    ORDER BY sl.id DESC LIMIT 1)''' : 'NULL'} AS rencana_keluar
FROM penghuni ph WHERE ph.kamar_id = ? AND ph.tanggal_keluar IS NULL''',
      [roomId],
    );
    final reservations = !_hasReservations
        ? const <Map<String, Object?>>[]
        : await db.rawQuery(
            '''
SELECT pj.id, pj.nama, pj.rencana_masuk, pj.akhir_sewa FROM pengajuan pj
WHERE pj.kamar_id = ? AND pj.status = 'diterima' AND pj.penghuni_id IS NULL
ORDER BY pj.rencana_masuk, pj.id''',
            [roomId],
          );
    return [
      for (final r in residents)
        RoomHold.resident(
          id: r['id'] as int,
          nama: r['nama'] as String,
          mulai: r['tanggal_masuk'] as String,
          akhirKontrak: r['akhir_sewa'] as String?,
          rencanaKeluar: r['rencana_keluar'] as String?,
        ),
      for (final r in reservations)
        RoomHold.reservation(
          id: r['id'] as int,
          nama: r['nama'] as String,
          mulai: r['rencana_masuk'] as String,
          selesai: r['akhir_sewa'] as String?,
        ),
    ];
  }
}

/// Hitungan kamar tanpa duplikasi; [empty] = total − terisi − direservasi.
class RoomCounts {
  const RoomCounts({
    required this.total,
    required this.occupied,
    required this.reserved,
  });
  final int total;
  final int occupied;

  /// Kamar kosong aktual yang ditahan reservasi.
  final int reserved;
  int get empty => total - occupied - reserved;
}

enum RoomHoldKind { hunian, reservasi }

/// Satu periode yang menahan kamar. [selesai] eksklusif; null = belum ada
/// batas (hunian aktif tanpa rencana keluar disetujui).
class RoomHold {
  const RoomHold._({
    required this.kind,
    required this.id,
    required this.nama,
    required this.mulai,
    this.selesai,
    this.akhirKontrak,
  });

  factory RoomHold.resident({
    required int id,
    required String nama,
    required String mulai,
    String? akhirKontrak,
    String? rencanaKeluar,
  }) => RoomHold._(
    kind: RoomHoldKind.hunian,
    id: id,
    nama: nama,
    mulai: mulai,
    selesai: rencanaKeluar,
    akhirKontrak: akhirKontrak,
  );

  factory RoomHold.reservation({
    required int id,
    required String nama,
    required String mulai,
    String? selesai,
  }) => RoomHold._(
    kind: RoomHoldKind.reservasi,
    id: id,
    nama: nama,
    mulai: mulai,
    selesai: selesai,
  );

  final RoomHoldKind kind;
  final int id;
  final String nama;
  final String mulai;
  final String? selesai;

  /// Akhir kontrak hunian (informasi; tidak melepas kamar tanpa rencana keluar).
  final String? akhirKontrak;

  bool get isResident => kind == RoomHoldKind.hunian;
  bool get openEnded => selesai == null;
}
