import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/widgets/data_loader.dart';

void main() {
  late AppState state;
  setUp(() => state = AppState());
  tearDown(() => state.dispose());

  Future<void> show(
    WidgetTester tester,
    String filter,
    Future<String> Function() load,
  ) => tester.pumpWidget(
    AppScope(
      state: state,
      child: MaterialApp(
        home: Scaffold(
          body: DataLoader<String>(
            deps: [filter],
            load: load,
            builder: (_, data) => Text(data),
          ),
        ),
      ),
    ),
  );

  testWidgets('filter baru menghapus hasil lama selama loading', (
    tester,
  ) async {
    await show(tester, 'Jan', () async => 'hasil Jan');
    await tester.pump();
    expect(find.text('hasil Jan'), findsOneWidget);
    final pending = Completer<String>();
    await show(tester, 'Feb', () => pending.future);
    expect(find.text('hasil Jan'), findsNothing);
    expect(find.byType(LoadingView), findsOneWidget);
    pending.complete('hasil Feb');
    await tester.pump();
    expect(find.text('hasil Feb'), findsOneWidget);
  });

  testWidgets('respons terlambat termasuk error tidak menimpa filter terbaru', (
    tester,
  ) async {
    final old = Completer<String>();
    await show(tester, 'Jan', () => old.future);
    await show(tester, 'Feb', () async => 'hasil Feb');
    await tester.pump();
    old.completeError(StateError('respons lama'));
    await tester.pump();
    expect(find.text('hasil Feb'), findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bump memuat ulang tanpa menampilkan data sebelum mutasi', (
    tester,
  ) async {
    var calls = 0;
    final pending = Completer<String>();
    await show(
      tester,
      'Jan',
      () => ++calls == 1 ? Future.value('lama') : pending.future,
    );
    await tester.pump();
    state.bump();
    await tester.pump();
    expect(find.text('lama'), findsNothing);
    pending.complete('baru');
    await tester.pump();
    expect(find.text('baru'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('error sinkron bisa dicoba ulang', (tester) async {
    var calls = 0;
    await show(tester, 'Jan', () {
      if (++calls == 1) throw StateError('DB belum siap');
      return Future.value('pulih');
    });
    await tester.pumpAndSettle();
    expect(find.text('Data belum dapat dimuat. Coba lagi.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('pulih'), findsOneWidget);
  });

  testWidgets('future selesai setelah dispose aman', (tester) async {
    final pending = Completer<String>();
    await show(tester, 'Jan', () => pending.future);
    await tester.pumpWidget(const SizedBox());
    pending.complete('sudah ditutup');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
