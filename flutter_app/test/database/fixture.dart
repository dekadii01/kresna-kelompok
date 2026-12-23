import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/schema.dart';
import 'package:temu_kos/utils/clock.dart';

/// Folder SQLite sementara untuk tes R1; AppDatabase memakai file sungguhan
/// (bukan in-memory) agar buka-ulang/seed sekali dapat dibuktikan.
class DbFixture {
  DbFixture._(this.directory);
  final Directory directory;

  String get path => p.join(directory.path, 'koswata-test.db');

  static Future<DbFixture> create() async {
    sqfliteFfiInit();
    // 23 Desember 2026, 10:00 WITA.
    Clock.nowProvider = () => DateTime.utc(2026, 12, 23, 2);
    await AppDatabase.close();
    return DbFixture._(await Directory.systemTemp.createTemp('koswata-r1-'));
  }

  Future<AppDatabase> open({bool seed = true, SchemaPlan? schema}) =>
      AppDatabase.open(
        factory: databaseFactoryFfi,
        path: path,
        seed: seed,
        schema: schema,
      );

  /// Tutup lalu buka file yang sama, seperti restart aplikasi.
  Future<AppDatabase> reopen({bool seed = true, SchemaPlan? schema}) async {
    await AppDatabase.close();
    return open(seed: seed, schema: schema);
  }

  Future<void> dispose() async {
    await AppDatabase.close();
    Clock.useSystemTime();
    final tempRoot = await Directory.systemTemp.resolveSymbolicLinks();
    final target = await directory.resolveSymbolicLinks();
    if (!p.isWithin(tempRoot, target) ||
        !p.basename(target).startsWith('koswata-r1-')) {
      throw StateError('Folder fixture di luar direktori tes sementara.');
    }
    await directory.delete(recursive: true);
  }
}

Future<int> count(DatabaseExecutor db, String table, [String? where]) async {
  final rows = await db.rawQuery(
    'SELECT COUNT(*) AS n FROM $table${where == null ? '' : ' WHERE $where'}',
  );
  return rows.first['n'] as int;
}
