import 'package:sqflite/sqflite.dart';

import 'auth_schema.dart';
import 'availability_schema.dart';
import 'barang_schema.dart';
import 'core_schema.dart';
import 'pembayaran_schema.dart';
import 'pengajuan_schema.dart';
import 'sewa_lanjutan_schema.dart';
import 'social_schema.dart';
import 'tagihan_schema.dart';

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
  /// v3: pengajuan (B1/B2), tagihan (B4), pembayaran (B3), sewa_lanjutan
  /// (B6/B7) dan trigger reservasi R5. Deposit B5 memakai kolom penghuni v1.
  ///
  /// Part baru: naikkan versi + `since` agar perangkat lama menerimanya
  /// lewat onUpgrade; jangan mengubah part yang sudah ada.
  static final current = SchemaPlan(
    version: 3,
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
      const SchemaPart(
        'pengajuan (B1/B2)',
        PengajuanSchema.statements,
        since: 3,
      ),
      const SchemaPart('tagihan (B4)', TagihanSchema.statements, since: 3),
      const SchemaPart(
        'pembayaran (B3)',
        PembayaranSchema.statements,
        since: 3,
      ),
      const SchemaPart(
        'sewa_lanjutan (B6/B7)',
        SewaLanjutanSchema.statements,
        since: 3,
      ),
      SchemaPart('ketersediaan (R5)', AvailabilitySchema.statements, since: 3),
    ],
  );
}
