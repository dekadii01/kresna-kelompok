import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Database? _probe;

/// Semua database FFI pada satu berkas tes memakai isolate yang sama dan
/// melayani permintaan berurutan, jadi jawaban atas query ini berarti
/// permintaan aplikasi yang lebih dulu dikirim sudah selesai dikerjakan.
Future<void> _drainSqlite() async {
  sqfliteFfiInit();
  final db = _probe ??= await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );
  await db.rawQuery('SELECT 1');
  await Future<void>.delayed(const Duration(milliseconds: 5));
}

/// Menunggu IO SQLite nyata (isolate FFI) sambil memajukan jam virtual.
///
/// Selesai bila layar tenang beberapa putaran berturut-turut, dan [until]
/// (bila ada) sudah tampil. Saat tenang jam virtual maju sedikit saja supaya
/// pesan singkat (2,6 detik) masih bisa diperiksa.
Future<void> settleDb(WidgetTester tester, {Finder? until}) async {
  var quiet = 0;
  for (var i = 0; i < 400 && quiet < 20; i++) {
    await tester.runAsync(_drainSqlite);
    await tester.pump(Duration(milliseconds: quiet == 0 ? 100 : 40));
    final idle =
        !tester.binding.hasScheduledFrame &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty &&
        (until == null || until.evaluate().isNotEmpty);
    quiet = idle ? quiet + 1 : 0;
  }
}

/// Menunggu [finder] bisa disentuh: sheet mungkin masih bergeser mengikuti
/// kursor, atau pesan singkat masih menutupinya.
Future<void> reachable(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    if (finder.evaluate().isNotEmpty) {
      await tester.ensureVisible(finder.first);
    }
    await tester.pump();
    if (finder.hitTestable().evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
}
