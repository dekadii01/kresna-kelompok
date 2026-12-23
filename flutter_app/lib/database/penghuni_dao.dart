import 'package:sqflite/sqflite.dart';

import '../models/kamar.dart';
import '../models/kos.dart';
import '../models/penghuni.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import 'app_database.dart';
import 'app_exception.dart';
import 'availability.dart';
import 'kamar_dao.dart';
import 'kos_dao.dart';
import 'schema.dart';

/// Data form penghuni manual (pemilik).
class PenghuniInput {
  const PenghuniInput({
    required this.kamarId,
    required this.nama,
    required this.noHp,
    required this.asal,
    required this.tanggalMasuk,
    this.userId,
  });
  final int kamarId;
  final String nama;
  final String noHp;
  final String asal;
  final String tanggalMasuk;
  final int? userId;

  String? get error =>
      V.requiredText(nama, 'Nama lengkap', max: 80) ??
      V.phone(noHp) ??
      V.requiredText(asal, 'Asal', max: 80) ??
      V.pastOrToday(tanggalMasuk, label: 'Tanggal masuk');

  void validate() {
    final message = error;
    if (message != null) throw DataException(message);
  }
}

/// Langkah tambahan check-out yang dimiliki domain lain, dijalankan di
/// transaksi `checkoutIn` yang sama (mis. B4 menghapus tagihan masa depan
/// yang belum dibayar via `JadwalTagihan.dihapusSaatCheckout`).
typedef CheckoutHook = Future<void> Function(
  DatabaseExecutor txn,
  Penghuni penghuni,
  String tanggalKeluar,
);

/// Langkah domain lain **sebelum** tarif/kamar hunian diganti karena pindah
/// kamar. B4 menerbitkan tagihan sampai bulan berjalan dengan [penghuni]
/// (tarif dan kamar lama) di transaksi yang sama.
typedef RoomMoveHook = Future<void> Function(
  DatabaseExecutor txn,
  Penghuni penghuni,
);

/// Penghuni, penautan akun, pindah kamar dan check-out aktual (R4).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/penghuni_dao.dart`.
/// Tabel domain lain (`tagihan`, `pembayaran`, `barang`, `pengajuan`,
/// `sewa_lanjutan`) dibaca hanya bila sudah diintegrasikan (`DbTables`).
class PenghuniDao {
  PenghuniDao(this.db);
  final Database db;

  /// Didaftarkan domain lain saat integrasi; urutan pendaftaran dipertahankan.
  static final List<CheckoutHook> checkoutHooks = [];

  /// Didaftarkan B4 saat integrasi; lihat [RoomMoveHook].
  static final List<RoomMoveHook> roomMoveHooks = [];

  static String _count(String table) => DbTables.has(table)
      ? '(SELECT COUNT(*) FROM $table x WHERE x.penghuni_id = ph.id)'
      : '0';

  static String get _select {
    final today = Clock.today();
    final currentBill = DbTables.has('tagihan')
        ? "(SELECT t.jumlah FROM tagihan t WHERE t.penghuni_id = ph.id "
              "AND t.mulai <= '$today' ORDER BY t.mulai DESC LIMIT 1), "
        : '';
    final requests = DbTables.has('sewa_lanjutan')
        ? _count('sewa_lanjutan')
        : '0';
    return '''
SELECT ph.*, km.nomor AS kamar_nomor,
  COALESCE(${currentBill}ph.harga_sewa, km.harga) AS harga,
  k.id AS kos_id, k.nama AS kos_nama,
  u.nama AS user_nama, u.email AS user_email,
  ${_count('pembayaran')} AS payment_count,
  ${_count('barang')} AS item_count,
  ${_count('tagihan')} AS bill_count,
  $requests AS request_count
FROM penghuni ph
JOIN kamar km ON km.id = ph.kamar_id
JOIN kos k ON k.id = km.kos_id
LEFT JOIN users u ON u.id = ph.user_id''';
  }

  /// Penghuni aktif dan riwayat pada kos milik aktor.
  Future<List<Penghuni>> listForOwner(int actorId, {int? kosId}) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    if (kosId != null) await KosDao.ownedIn(db, actor.id, kosId);
    final rows = await db.rawQuery(
      '$_select WHERE k.owner_id = ?${kosId != null ? ' AND k.id = ?' : ''} '
      'ORDER BY ph.nama COLLATE NOCASE, ph.id',
      [actor.id, ?kosId],
    );
    return rows.map(Penghuni.fromMap).toList();
  }

  /// Penghuni berdasarkan ID dengan scope pemilik; ID orang lain ditolak.
  Future<Penghuni> getOwned(int actorId, int id) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    return ownedIn(db, actor.id, id);
  }

  static Future<Penghuni> ownedIn(
    DatabaseExecutor txn,
    int ownerId,
    int id,
  ) async {
    final rows = await txn.rawQuery(
      '$_select WHERE ph.id = ? AND k.owner_id = ?',
      [id, ownerId],
    );
    if (rows.isEmpty) {
      throw const AccessDenied('Data penghuni tidak tersedia untuk akunmu.');
    }
    return Penghuni.fromMap(rows.first);
  }

  /// Semua penghuni (aktif lalu keluar) pada satu kos milik sendiri; form B3.
  Future<List<Penghuni>> forKos(int actorId, int kosId) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    await KosDao.ownedIn(db, actor.id, kosId);
    final rows = await db.rawQuery(
      '$_select WHERE k.id = ? '
      'ORDER BY (ph.tanggal_keluar IS NOT NULL), ph.nama COLLATE NOCASE',
      [kosId],
    );
    return rows.map(Penghuni.fromMap).toList();
  }

  /// Penghuni manual ke kamar yang kosong aktual dan tidak direservasi.
  /// Hunian manual adalah bulanan tanpa akhir kontrak; harga dan deposit
  /// disalin dari kamar sebagai snapshot.
  Future<int> create(int actorId, PenghuniInput input) async {
    input.validate();
    return db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      await KamarDao.ownedKosOfRoom(txn, actor.id, input.kamarId);
      await _ensureRoomVacant(txn, input.kamarId);
      await Availability.ensureRoomUnreserved(txn, input.kamarId);
      await _ensureNoOverlap(txn, input.kamarId, input.tanggalMasuk);
      if (input.userId != null) await _ensureLinkable(txn, input.userId!);
      final offer = await KamarDao.offerIn(txn, input.kamarId);
      try {
        return await txn.insert('penghuni', {
          'kamar_id': input.kamarId,
          'user_id': input.userId,
          'nama': input.nama.trim(),
          'no_hp': V.normalizePhone(input.noHp),
          'asal': input.asal.trim(),
          'tanggal_masuk': input.tanggalMasuk,
          'tagihan_mulai': Clock.currentMonth(),
          'harga_sewa': offer.harga,
          'deposit_wajib': offer.biaya.deposit,
        });
      } catch (e) {
        throw _constraintMessage(e);
      }
    });
  }

  /// Ubah penghuni.
  /// - Aktif: data pribadi, tanggal masuk (kecuali kontrak), pindah kamar
  ///   dalam kos yang sama ke kamar kosong (bukan hunian berkontrak), akun.
  /// - Pindah kamar: tarif kamar baru berlaku untuk tagihan berikutnya;
  ///   tagihan yang sudah terbit tetap. Deposit wajib mengikuti kamar baru
  ///   hanya bila belum ada deposit yang dicatat diterima.
  /// - Tanggal masuk tidak boleh beririsan dengan penghuni lain di kamar.
  /// - Sudah keluar: hanya data pribadi dan tanggal masuk; kamar, akun dan
  ///   tanggal keluar tetap sebagai riwayat.
  Future<void> update(int actorId, int id, PenghuniInput input) async {
    input.validate();
    await db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      final current = await ownedIn(txn, actor.id, id);
      if (current.hasFixedContract &&
          input.tanggalMasuk != current.tanggalMasuk) {
        throw const DataException(
          'Tanggal check-in hunian dengan kontrak tidak dapat diubah.',
        );
      }
      final structural =
          input.kamarId != current.kamarId ||
          input.userId != current.userId ||
          input.tanggalMasuk != current.tanggalMasuk;
      if (structural && await _hasOpenRequest(txn, id)) {
        throw const DataException(
          'Selesaikan pengajuan perpanjangan/keluar sebelum mengubah kamar, '
          'akun, atau tanggal masuk.',
        );
      }
      final personal = {
        'nama': input.nama.trim(),
        'no_hp': V.normalizePhone(input.noHp),
        'asal': input.asal.trim(),
        'tanggal_masuk': input.tanggalMasuk,
      };
      if (!current.isActive) {
        if (input.tanggalMasuk.compareTo(current.tanggalKeluar!) > 0) {
          throw const DataException(
            'Tanggal masuk harus sebelum atau sama dengan tanggal keluar.',
          );
        }
        await _ensureStartFree(txn, current, input.tanggalMasuk);
        await txn.update(
          'penghuni',
          personal,
          where: 'id = ?',
          whereArgs: [id],
        );
        return;
      }
      final newKosId = await KamarDao.ownedKosOfRoom(
        txn,
        actor.id,
        input.kamarId,
      );
      if (newKosId != current.kosId) {
        throw const DataException('Kamar baru harus berada di kos yang sama.');
      }
      final moveTerms = <String, Object?>{};
      if (input.kamarId != current.kamarId) {
        if (current.hasFixedContract) {
          throw const DataException(
            'Hunian dengan periode kontrak tidak bisa dipindahkan. Selesaikan '
            'sewa lalu buat reservasi baru.',
          );
        }
        await _ensureRoomVacant(txn, input.kamarId);
        await Availability.ensureRoomUnreserved(txn, input.kamarId);
        for (final hook in roomMoveHooks) {
          await hook(txn, current);
        }
        final offer = await KamarDao.offerIn(txn, input.kamarId);
        moveTerms['harga_sewa'] = offer.harga;
        if (!current.depositRecorded) {
          moveTerms['deposit_wajib'] = offer.biaya.deposit;
        }
      }
      await _ensureStartFree(txn, current, input.tanggalMasuk);
      if (input.userId != null && input.userId != current.userId) {
        await _ensureLinkable(txn, input.userId!, exceptPenghuniId: id);
      }
      try {
        await txn.update(
          'penghuni',
          {
            ...personal,
            ...moveTerms,
            'kamar_id': input.kamarId,
            'user_id': input.userId,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
      } catch (e) {
        throw _constraintMessage(e);
      }
    });
  }

  /// Penghuni keluar dari UI pemilik (transaksi sendiri).
  Future<void> checkout(int actorId, int id, String tanggalKeluar) =>
      db.transaction((txn) => checkoutIn(txn, actorId, id, tanggalKeluar));

  /// Proses check-out aktual bersama. Dipanggil di dalam transaksi pemanggil
  /// (mis. `confirmCheckout` B7) tanpa membuka transaksi bersarang.
  ///
  /// Menyimpan tanggal keluar aktual (kamar kosong kembali, riwayat tetap),
  /// menyelesaikan pengajuan keluar terbuka, membatalkan perpanjangan yang
  /// menunggu, lalu menjalankan [checkoutHooks] (penyelarasan tagihan B4).
  static Future<void> checkoutIn(
    DatabaseExecutor txn,
    int actorId,
    int id,
    String tanggalKeluar,
  ) async {
    final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
    final current = await ownedIn(txn, actor.id, id);
    if (!current.isActive) {
      throw const DataException('Penghuni ini sudah tidak aktif.');
    }
    final error = V.pastOrToday(tanggalKeluar, label: 'Tanggal keluar');
    if (error != null) throw DataException(error);
    if (tanggalKeluar.compareTo(current.tanggalMasuk) < 0) {
      throw const DataException(
        'Pilih tanggal antara tanggal masuk dan hari ini.',
      );
    }
    await txn.update(
      'penghuni',
      {'tanggal_keluar': tanggalKeluar},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (DbTables.has('sewa_lanjutan')) {
      final today = Clock.today();
      await txn.update(
        'sewa_lanjutan',
        {
          'status': 'selesai',
          'keluar_aktual': tanggalKeluar,
          'diputuskan_pada': today,
        },
        where:
            "penghuni_id = ? AND jenis = 'keluar' "
            "AND status IN ('menunggu', 'disetujui')",
        whereArgs: [id],
      );
      await txn.update(
        'sewa_lanjutan',
        {
          'status': 'dibatalkan',
          'alasan': 'Hunian telah diakhiri oleh pemilik.',
          'diputuskan_pada': today,
        },
        where: "penghuni_id = ? AND jenis = 'perpanjangan' AND status = 'menunggu'",
        whereArgs: [id],
      );
    }
    for (final hook in checkoutHooks) {
      await hook(txn, current, tanggalKeluar);
    }
  }

  /// Hapus data penghuni yang belum memiliki riwayat (pembayaran, barang,
  /// tagihan, pengajuan kelanjutan, deposit). Selain itu gunakan check-out.
  Future<void> delete(int actorId, int id) async {
    await db.transaction((txn) async {
      final actor = await requireActor(txn, actorId, roles: {Role.pemilik});
      final current = await ownedIn(txn, actor.id, id);
      if (current.hasHistory) {
        throw DataException(
          'Penghuni memiliki ${current.historyParts.join(', ')} sehingga tidak '
          'dapat dihapus.${current.isActive ? ' Gunakan Penghuni Keluar untuk '
                    'mengakhiri hunian.' : ''}',
        );
      }
      if (DbTables.has('pengajuan')) {
        // Pengajuan yang pernah check-in ke hunian ini kembali tercatat batal.
        await txn.update(
          'pengajuan',
          {'status': 'dibatalkan'},
          where: 'penghuni_id = ?',
          whereArgs: [id],
        );
      }
      try {
        await txn.delete('penghuni', where: 'id = ?', whereArgs: [id]);
      } catch (e) {
        throw friendlyDbError(
          e,
          foreignKey: 'Penghuni masih memiliki data terkait sehingga tidak dapat dihapus.',
        );
      }
    });
  }

  /// Mencari satu akun pencari lewat email lengkap untuk ditautkan. Pemilik
  /// tidak menerima daftar akun: ia harus mengetahui email penghuninya.
  Future<AppUser> findLinkable(
    int actorId,
    String email, {
    int? exceptPenghuniId,
  }) async {
    final actor = await requireActor(db, actorId, roles: {Role.pemilik});
    if (exceptPenghuniId != null) {
      await ownedIn(db, actor.id, exceptPenghuniId);
    }
    final error = V.email(email);
    if (error != null) throw DataException(error);
    final rows = await db.query(
      'users',
      where: "email = ? AND role = 'pencari' AND status_aktif = 'aktif'",
      whereArgs: [V.normalizeEmail(email)],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const DataException(
        'Tidak ada akun pencari aktif dengan email ini. Periksa penulisannya.',
      );
    }
    final user = AppUser.fromMap(rows.first);
    // Akun yang dilepas di form lalu dicari lagi masih tertaut ke hunian ini.
    final same = await db.query(
      'penghuni',
      columns: ['id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [exceptPenghuniId ?? -1, user.id],
      limit: 1,
    );
    if (same.isEmpty) {
      await _ensureLinkable(db, user.id, exceptPenghuniId: exceptPenghuniId);
    }
    return user;
  }

  /// Relasi aktif akun pencari (Kos Saya, Barang). Null bila tidak terhubung.
  Future<Penghuni?> activeTenancy(int userId) async {
    final user = await requireActor(db, userId);
    if (!user.isPencari) return null;
    final rows = await db.rawQuery(
      '$_select WHERE ph.user_id = ? AND ph.tanggal_keluar IS NULL LIMIT 1',
      [user.id],
    );
    return rows.isEmpty ? null : Penghuni.fromMap(rows.first);
  }

  /// Detail relasi aktif: kos, kamar, pengelola, ringkasan barang (A6).
  Future<TenancyDetail?> tenancyDetail(int userId) async {
    final tenancy = await activeTenancy(userId);
    if (tenancy == null) return null;
    final kosRows = await db.rawQuery(
      'SELECT k.*, u.nama AS owner_nama FROM kos k '
      'JOIN users u ON u.id = k.owner_id WHERE k.id = ?',
      [tenancy.kosId],
    );
    final kamarRows = await db.query(
      'kamar',
      where: 'id = ?',
      whereArgs: [tenancy.kamarId],
      limit: 1,
    );
    var items = 0, units = 0;
    if (DbTables.has('barang')) {
      final r = (await db.rawQuery(
        'SELECT COUNT(*) AS n, COALESCE(SUM(jumlah), 0) AS units '
        'FROM barang WHERE penghuni_id = ?',
        [tenancy.id],
      )).first;
      items = (r['n'] as int?) ?? 0;
      units = (r['units'] as int?) ?? 0;
    }
    return TenancyDetail(
      penghuni: tenancy,
      kos: Kos.fromMap(kosRows.first),
      ownerNama: kosRows.first['owner_nama'] as String,
      kamar: Kamar.fromMap(kamarRows.first),
      itemCount: items,
      unitCount: units,
    );
  }

  // --------------------------------------------------------------- helper

  static Future<void> _ensureRoomVacant(
    DatabaseExecutor txn,
    int kamarId,
  ) async {
    try {
      await Availability.ensureVacantNow(txn, kamarId);
    } on DataException {
      throw const DataException(
        'Kamar ini sudah ditempati penghuni aktif. Pilih kamar kosong.',
      );
    }
  }

  /// Koreksi tanggal masuk pada hunian yang sudah ada.
  static Future<void> _ensureStartFree(
    DatabaseExecutor txn,
    Penghuni current,
    String masuk,
  ) async {
    if (masuk == current.tanggalMasuk) return;
    await _ensureNoOverlap(
      txn,
      current.kamarId,
      masuk,
      keluar: current.tanggalKeluar,
      exceptId: current.id,
      previousStart: current.tanggalMasuk,
    );
  }

  /// Menolak periode [masuk, keluar) yang beririsan dengan penghuni lain di
  /// kamar yang sama. Keluar dan masuk pada hari yang sama tetap boleh.
  ///
  /// [previousStart]: irisan yang sudah ada sebelum koreksi diabaikan, karena
  /// penghuni yang pernah pindah kamar membawa tanggal masuk dari kamar lama.
  static Future<void> _ensureNoOverlap(
    DatabaseExecutor txn,
    int kamarId,
    String masuk, {
    String? keluar,
    int exceptId = -1,
    String? previousStart,
  }) async {
    const open = '9999-12-31';
    final rows = await txn.rawQuery(
      '''
SELECT nama, tanggal_keluar FROM penghuni
WHERE kamar_id = ? AND id <> ? AND tanggal_masuk < ?
  AND COALESCE(tanggal_keluar, '$open') > ?
  AND COALESCE(tanggal_keluar, '$open') <= ?
ORDER BY tanggal_keluar DESC LIMIT 1''',
      [kamarId, exceptId, keluar ?? open, masuk, previousStart ?? open],
    );
    if (rows.isEmpty) return;
    final until = rows.first['tanggal_keluar'] as String?;
    throw DataException(
      until == null
          ? 'Tanggal ini bertabrakan dengan penghuni lain di kamar yang sama.'
          : 'Kamar ini masih ditempati ${rows.first['nama']} sampai '
                '${Fmt.date(until)}. Pilih tanggal masuk setelahnya.',
    );
  }

  static Future<bool> _hasOpenRequest(DatabaseExecutor txn, int id) async {
    if (!DbTables.has('sewa_lanjutan')) return false;
    final rows = await txn.query(
      'sewa_lanjutan',
      columns: ['id'],
      where:
          "penghuni_id = ? AND (status = 'menunggu' "
          "OR (jenis = 'keluar' AND status = 'disetujui'))",
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  static Future<void> _ensureLinkable(
    DatabaseExecutor txn,
    int userId, {
    int? exceptPenghuniId,
  }) async {
    final users = await txn.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (users.isEmpty) {
      throw const DataException('Akun pencari tidak ditemukan.');
    }
    final user = AppUser.fromMap(users.first);
    if (!user.isPencari || !user.isActive) {
      throw const DataException(
        'Hanya akun pencari yang aktif yang dapat dihubungkan.',
      );
    }
    if (DbTables.has('pengajuan')) {
      final reserved = await txn.query(
        'pengajuan',
        columns: ['id'],
        where: "user_id = ? AND status = 'diterima' AND penghuni_id IS NULL",
        whereArgs: [userId],
        limit: 1,
      );
      if (reserved.isNotEmpty) {
        throw const DataException(
          'Akun ini memiliki reservasi. Gunakan Konfirmasi check-in dari '
          'Pengajuan Sewa atau batalkan reservasinya dahulu.',
        );
      }
    }
    final linked = await txn.rawQuery(
      'SELECT 1 FROM penghuni WHERE user_id = ? AND tanggal_keluar IS NULL '
      'AND id <> ? LIMIT 1',
      [userId, exceptPenghuniId ?? -1],
    );
    if (linked.isNotEmpty) {
      throw const DataException(
        'Akun ini sudah terhubung ke penghuni aktif lain.',
      );
    }
  }

  static DataException _constraintMessage(Object e) {
    if (e is DatabaseException && e.isUniqueConstraintError()) {
      return e.toString().contains('user_id')
          ? const DataException(
              'Akun ini sudah terhubung ke penghuni aktif lain.',
            )
          : const DataException(
              'Kamar ini sudah ditempati penghuni aktif. Pilih kamar kosong.',
            );
    }
    return friendlyDbError(e);
  }
}
