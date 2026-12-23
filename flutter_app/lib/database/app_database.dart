import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import '../utils/clock.dart';
import 'admin_dao.dart';
import 'dashboard_dao.dart';
import 'deposit_dao.dart';
import 'favorit_dao.dart';
import 'pembayaran_dao.dart';
import 'pengajuan_dao.dart';
import 'sewa_lanjutan_dao.dart';
import 'tagihan_dao.dart';
import 'ulasan_dao.dart';
import 'app_exception.dart';
import 'schema.dart';
import 'seed_data.dart';
import 'kamar_dao.dart';
import 'kos_dao.dart';
import 'penghuni_dao.dart';
import 'user_dao.dart';

/// Pembuka database SQLite tunggal dan registry DAO bersama (R1).
///
/// - Satu file `koswata.db` untuk seluruh domain; tidak ada database kedua.
/// - `PRAGMA foreign_keys = ON` di setiap koneksi.
/// - Seed dijalankan **sekali** di `onCreate`, di dalam transaksi pembuatan
///   schema. Restart tidak menambah ulang data, dan data yang dihapus
///   pengguna tidak dikembalikan.
/// - Kegagalan membuka diteruskan ke Splash A1 (error/retry); percobaan
///   berikutnya membuka ulang dari awal.
///
/// DAO setiap domain didaftarkan sebagai field di sini.
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/db_helper.dart`.
class AppDatabase {
  AppDatabase._(this.db)
    : users = UserDao(db, today: Clock.today),
      kos = KosDao(db),
      kamar = KamarDao(db),
      penghuni = PenghuniDao(db),
      admin = AdminDao(db),
      favorit = FavoritDao(db),
      ulasan = UlasanDao(db, today: Clock.today),
      pengajuan = PengajuanDao(db),
      tagihan = TagihanDao(db),
      pembayaran = PembayaranDao(db),
      deposit = DepositDao(db),
      sewaLanjutan = SewaLanjutanDao(db) {
    TagihanDao.registerHooks();
  }

  static const fileName = 'koswata.db';

  static AppDatabase? _instance;
  static Future<AppDatabase>? _opening;

  /// Instance aktif. Hanya valid setelah [open] berhasil (dari Splash).
  static AppDatabase get instance =>
      _instance ?? (throw StateError('Database belum dibuka.'));

  static bool get isOpen => _instance != null;

  final Database db;

  /// Auth/sesi A1 pada koneksi yang sama.
  final UserDao users;

  /// Kos publik dan milik pemilik (R2).
  final KosDao kos;

  /// Kamar dan aturan biaya (R3).
  final KamarDao kamar;

  /// Penghuni, penautan akun dan check-out aktual (R4).
  final PenghuniDao penghuni;

  /// Statistik, verifikasi pemilik dan kelola kos Super Admin (R6).
  final AdminDao admin;

  /// Favorit dan ulasan (A5). `BarangDao` A6 dibuat di `ConnectedServices`.
  final FavoritDao favorit;
  final UlasanDao ulasan;

  /// Pengajuan sewa, reservasi dan check-in (B1/B2).
  final PengajuanDao pengajuan;

  /// Tagihan (B4), pembayaran (B3) dan catatan deposit (B5).
  final TagihanDao tagihan;
  final PembayaranDao pembayaran;
  final DepositDao deposit;

  /// Perpanjangan dan pengajuan keluar (B6/B7).
  final SewaLanjutanDao sewaLanjutan;

  /// Ringkasan Dashboard pemilik (B8), disusun dari DAO di atas.
  late final DashboardDao dashboard = DashboardDao(this);

  /// Membuka (dan bila baru: membuat schema + seed) database.
  ///
  /// Pemanggilan bersamaan berbagi satu proses. [factory], [path], [seed]
  /// dan [schema] hanya diganti pada pengujian (sqflite_common_ffi).
  static Future<AppDatabase> open({
    DatabaseFactory? factory,
    String? path,
    bool seed = true,
    SchemaPlan? schema,
  }) {
    final ready = _instance;
    if (ready != null) return Future.value(ready);
    return _opening ??= _open(
      factory ?? databaseFactory,
      path,
      seed,
      schema ?? AppSchema.current,
    ).whenComplete(() => _opening = null);
  }

  static Future<AppDatabase> _open(
    DatabaseFactory dbFactory,
    String? path,
    bool seed,
    SchemaPlan plan,
  ) async {
    final dbPath = path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    final database = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: plan.version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await plan.create(db);
          if (seed) await SeedData.run(db);
        },
        onUpgrade: (db, oldVersion, _) => plan.upgrade(db, oldVersion),
        onDowngrade: (db, oldVersion, newVersion) => throw StateError(
          'Versi database perangkat ($oldVersion) lebih baru dari '
          'aplikasi ($newVersion). Perbarui aplikasi.',
        ),
      ),
    );
    await DbTables.detect(database);
    return _instance = AppDatabase._(database);
  }

  /// Menutup koneksi (pengujian). Tidak menghapus file database.
  static Future<void> close() async {
    final value = _instance;
    _instance = null;
    DbTables.reset();
    await value?.db.close();
  }
}

/// Pemeriksaan aktor dari DB pada setiap operasi yang dilindungi.
///
/// Dipanggil DAO semua anggota dengan `db` atau `txn` yang sama, sehingga
/// sesi lama di preferences tidak memberi akses setelah akun dihapus,
/// dinonaktifkan, atau berganti role. Kepemilikan data tetap diperiksa DAO.
Future<AppUser> requireActor(
  DatabaseExecutor db,
  int actorId, {
  Set<String>? roles,
}) async {
  final rows = await db.query(
    'users',
    where: 'id = ?',
    whereArgs: [actorId],
    limit: 1,
  );
  if (rows.isEmpty) throw const SessionInvalid();
  final user = AppUser.fromMap(rows.first);
  if (!user.isActive) {
    throw const SessionInvalid('Akunmu sedang dinonaktifkan. Hubungi admin.');
  }
  if (roles != null && !roles.contains(user.role)) throw const AccessDenied();
  return user;
}
