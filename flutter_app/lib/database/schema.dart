import 'package:sqflite/sqflite.dart';

import 'auth_schema.dart';
import 'core_schema.dart';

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

class AppSchema {
  AppSchema._();

  /// v1: users (A1) + kos/kamar/penghuni (R1) sebagai schema final.
  ///
  /// Saat PR domain masuk main, tambahkan part sesuai urutan FK:
  /// `PengajuanSchema` (B1, setelah penghuni), `TagihanSchema` (B4),
  /// `PembayaranSchema` (B3), `SewaLanjutanSchema` (B6/B7), lalu favorit/
  /// ulasan/barang (A5/A6) dan trigger ketersediaan R5. Selama belum ada
  /// rilis ke pengguna, part baru tetap boleh dengan versi naik + `since`
  /// sehingga perangkat penguji juga menerima tabelnya lewat onUpgrade.
  static final current = SchemaPlan(
    version: 1,
    parts: [
      const SchemaPart('users (A1)', [AuthSchema.createUsers]),
      SchemaPart('kos/kamar/penghuni (R1)', CoreSchema.statements),
    ],
  );
}
