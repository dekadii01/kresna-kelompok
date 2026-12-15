import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/widgets/map_widgets.dart';

class AssetTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      const AssetImage('assets/images/kos-teduh.jpg');
}

void main() {
  testWidgets(
    'peta native memasang pin koordinat dan attribution tanpa jaringan',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: Scaffold(
            body: KosLocationMap(
              latitude: -8.65,
              longitude: 115.21,
              tileProvider: AssetTiles(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final marker = tester
          .widget<MarkerLayer>(find.byType(MarkerLayer))
          .markers
          .single;
      expect(marker.point.latitude, -8.65);
      expect(marker.point.longitude, 115.21);
      expect(find.byType(MapPin), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('koordinat invalid menampilkan fallback tanpa membangun peta', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KosLocationMap(latitude: double.nan, longitude: 115),
        ),
      ),
    );
    expect(find.text('Titik lokasi belum tersedia.'), findsOneWidget);
    expect(find.byType(FlutterMap), findsNothing);
  });
}
