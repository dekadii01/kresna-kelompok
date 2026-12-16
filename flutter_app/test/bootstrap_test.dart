import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/main.dart';

void main() {
  testWidgets('tanpa R1 splash menampilkan error dan retry tanpa data palsu', (
    tester,
  ) async {
    await tester.pumpWidget(const KoswataBootstrapApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Belum bisa dibuka.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum bisa dibuka.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
