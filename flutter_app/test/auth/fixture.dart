import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/auth_schema.dart';
import 'package:temu_kos/database/user_dao.dart';

class AuthFixture {
  AuthFixture(this.db, this.directory);
  final Database db;
  final Directory directory;
  UserDao get users => UserDao(db, today: () => '2026-12-14');
  String get path => p.join(directory.path, 'shared-test.sqlite');
  static Future<AuthFixture> create() async {
    sqfliteFfiInit();
    final directory = await Directory.systemTemp.createTemp('koswata-auth-');
    final db = await databaseFactoryFfi.openDatabase(
      p.join(directory.path, 'shared-test.sqlite'),
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(AuthSchema.createUsers);
        },
      ),
    );
    return AuthFixture(db, directory);
  }

  Future<void> dispose() async {
    await db.close();
    final tempRoot = await Directory.systemTemp.resolveSymbolicLinks();
    final target = await directory.resolveSymbolicLinks();
    if (!p.isWithin(tempRoot, target) ||
        !p.basename(target).startsWith('koswata-auth-')) {
      throw StateError(
        'Folder fixture berada di luar direktori tes sementara.',
      );
    }
    await directory.delete(recursive: true);
  }
}
