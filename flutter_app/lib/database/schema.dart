import 'package:sqflite/sqflite.dart';

import 'auth_schema.dart';
import 'barang_schema.dart';
import 'core_schema.dart';
import 'social_schema.dart';

/// Satu kelompok DDL domain beserta versi database saat ditambahkan.
///
/// Pemilik domain menulis DDL di file schema-nya sendiri (mis.
/// `PengajuanSchema.statements` B1); R1 hanya mendaftarkannya di
/// [AppSchema.current] dengan urutan yang memenuhi foreign key.
class SchemaPart {
  const SchemaPart(this.name, this.statements, {this.since = 1});

  /// Nama domain + ID paket, untuk pesan kesalahan dan dokumentasi.
  final String name;
  final List<String> statements;

  /// Versi database pertama yang memuat part ini.
  final int since;
}

/// Rencana schema: versi aktif dan part terurut.
///
/// - Database baru: semua part dijalankan di `onCreate`, lalu seed sekali.
/// - Database lama: `onUpgrade` hanya menjalankan part dengan
///   `since > oldVersion`; data pengguna tidak dihapus atau di-seed ulang.
///
/// Menambah domain setelah ada data perangkat: naikkan [version] dan beri
/// part baru `since: <versi baru>`. Jangan mengubah DDL part lama tanpa
/// migrasi (`ALTER`/salin tabel) yang mempertahankan data.
class SchemaPlan {
  const SchemaPlan({required this.version, required this.parts});
  final int version;
  final List<SchemaPart> parts;

  Future<void> create(DatabaseExecutor db) => _run(db, parts);

  Future<void> upgrade(DatabaseExecutor db, int oldVersion) =>
      _run(db, parts.where((p) => p.since > oldVersion));

  Future<void> _run(DatabaseExecutor db, Iterable<SchemaPart> selected) async {
    for (final part in selected) {
      for (final sql in part.statements) {
        try {
          await db.execute(sql);
        } on DatabaseException catch (e) {
          throw StateError('Schema "${part.name}" gagal dibuat: $e');
        }
      }
    }
  }
}

/// Tabel yang benar-benar ada pada koneksi aktif.
///
/// Diisi `AppDatabase.open` dari `sqlite_master`. Query bersama yang
/// membaca tabel domain anggota lain (mis. `pengajuan` B1, `ulasan` A5)
/// memakai [has] agar tetap benar ketika domain itu belum diintegrasikan:
/// tabel yang belum ada diperlakukan sebagai tabel kosong, bukan error.
/// Setelah part domain didaftarkan, query lengkap otomatis dipakai.
class DbTables {
  DbTables._();

  /// `null` = belum dideteksi; dianggap lengkap (semua tabel ada).
  static Set<String>? _present;

  static bool has(String table) => _present?.contains(table) ?? true;

  static Future<void> detect(DatabaseExecutor db) async {
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    _present = {for (final r in rows) r['name'] as String};
  }

  static void reset() => _present = null;
}

class AppSchema {
  AppSchema._();

  /// v1: users (A1) + kos/kamar/penghuni (R1) sebagai schema final.
  /// v2: favorit/ulasan (A5) dan barang (A6).
  ///
  /// Saat PR domain masuk main, tambahkan part sesuai urutan FK:
  /// `PengajuanSchema` (B1, setelah penghuni), `TagihanSchema` (B4),
  /// `PembayaranSchema` (B3), `SewaLanjutanSchema` (B6/B7) dan trigger
  /// ketersediaan R5. Selama belum ada
  /// rilis ke pengguna, part baru tetap boleh dengan versi naik + `since`
  /// sehingga perangkat penguji juga menerima tabelnya lewat onUpgrade.
  static final current = SchemaPlan(
    version: 2,
    parts: [
      const SchemaPart('users (A1)', [AuthSchema.createUsers]),
      SchemaPart('kos/kamar/penghuni (R1)', CoreSchema.statements),
      const SchemaPart('favorit/ulasan (A5)', [
        SocialSchema.favorit,
        SocialSchema.ulasan,
      ], since: 2),
      const SchemaPart('barang (A6)', [
        BarangSchema.create,
        BarangSchema.index,
      ], since: 2),
    ],
  );
}
