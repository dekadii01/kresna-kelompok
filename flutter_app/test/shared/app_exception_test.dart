import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/models/auth.dart';

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE induk (id INTEGER PRIMARY KEY, kode TEXT NOT NULL UNIQUE)',
          );
          await db.execute(
            'CREATE TABLE anak (id INTEGER PRIMARY KEY, '
            'induk_id INTEGER NOT NULL REFERENCES induk(id) ON DELETE RESTRICT, '
            'jumlah INTEGER NOT NULL CHECK (jumlah > 0))',
          );
        },
      ),
    );
  });
  tearDown(() => db.close());

  Future<Object> failure(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      return e;
    }
    fail('Operasi seharusnya gagal.');
  }

  test('UNIQUE diterjemahkan dengan pesan konteks', () async {
    await db.insert('induk', {'id': 1, 'kode': 'A1'});
    final error = await failure(() => db.insert('induk', {'kode': 'A1'}));
    expect(friendlyDbError(error).message, 'Data yang sama sudah tercatat.');
    expect(
      friendlyDbError(error, unique: 'Nomor kamar sudah dipakai.').message,
      'Nomor kamar sudah dipakai.',
    );
  });

  test('FOREIGN KEY dan RESTRICT menjadi pesan data masih dipakai', () async {
    final missing = await failure(
      () => db.insert('anak', {'induk_id': 99, 'jumlah': 1}),
    );
    expect(friendlyDbError(missing).message, contains('masih dipakai'));

    await db.insert('induk', {'id': 1, 'kode': 'A1'});
    await db.insert('anak', {'induk_id': 1, 'jumlah': 1});
    final restricted = await failure(() => db.delete('induk'));
    expect(
      friendlyDbError(
        restricted,
        foreignKey: 'Kos masih memiliki kamar.',
      ).message,
      'Kos masih memiliki kamar.',
    );
  });

  test('CHECK dan NOT NULL tidak membocorkan SQL', () async {
    await db.insert('induk', {'id': 1, 'kode': 'A1'});
    final check = await failure(
      () => db.insert('anak', {'induk_id': 1, 'jumlah': 0}),
    );
    final message = friendlyDbError(check).message;
    expect(message, contains('tidak valid'));
    expect(message, isNot(contains('anak')));

    final notNull = await failure(() => db.insert('anak', {'induk_id': 1}));
    expect(friendlyDbError(notNull).message, isNot(contains('NOT NULL')));
  });

  test('DataException diteruskan apa adanya', () {
    const denied = AccessDenied();
    expect(identical(friendlyDbError(denied), denied), isTrue);
    expect(const SessionInvalid().message, contains('masuk kembali'));
    expect(const NotFound().toString(), contains('tidak ditemukan'));
  });

  test('errorMessage aman untuk UI', () async {
    expect(errorMessage(const AccessDenied()), contains('akunmu'));
    expect(
      errorMessage(const AuthFailure('Email sudah terdaftar.')),
      'Email sudah terdaftar.',
    );
    expect(
      errorMessage(StateError('rahasia internal')),
      isNot(contains('rahasia')),
    );
    await db.insert('induk', {'id': 1, 'kode': 'A1'});
    final unique = await failure(() => db.insert('induk', {'kode': 'A1'}));
    expect(errorMessage(unique), 'Data yang sama sudah tercatat.');
  });
}
