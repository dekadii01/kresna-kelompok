import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Menunggu IO SQLite nyata (isolate FFI) sambil memajukan jam virtual.
///
/// Pada mesin sibuk IO bisa lebih lama dari jumlah putaran tetap; selama
/// masih ada frame/spinner, atau [until] belum tampil, tunggu lagi.
Future<void> settleDb(WidgetTester tester, {Finder? until}) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    if (i >= 15 &&
        !tester.binding.hasScheduledFrame &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty &&
        (until == null || until.evaluate().isNotEmpty)) {
      break;
    }
  }
}
