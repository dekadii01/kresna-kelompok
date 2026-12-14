import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/main.dart';

void main() {
  testWidgets('kerangka menampilkan nama dan status setup Koswata', (
    tester,
  ) async {
    await tester.pumpWidget(const KoswataBootstrapApp());
    expect(find.text('Koswata'), findsOneWidget);
    expect(
      find.textContaining('Persiapan aplikasi sedang berlangsung.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
