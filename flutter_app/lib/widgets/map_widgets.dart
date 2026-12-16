import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// `show` mencegah bentrok `Path` latlong2 dengan `Path` dart:ui.
import 'package:latlong2/latlong.dart' show LatLng;

import '../app/theme.dart';

const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _userAgent = 'com.kresna.koswata';

/// Penanda hitam dengan titik putih (sama dengan pin peta HTML).
class MapPin extends StatelessWidget {
  const MapPin({super.key});
  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size(32, 40), painter: _PinPainter());
}

class _PinPainter extends CustomPainter {
  const _PinPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * .44;
    final cx = w / 2;
    final cy = r + 2;
    final path = Path()
      ..moveTo(cx, h)
      ..cubicTo(cx - r * .3, h - r * .45, cx - r, cy + r * .7, cx - r, cy)
      ..arcToPoint(Offset(cx + r, cy), radius: Radius.circular(r))
      ..cubicTo(cx + r, cy + r * .7, cx + r * .3, h - r * .45, cx, h)
      ..close();
    canvas.drawShadow(path, Colors.black, 3, false);
    canvas.drawPath(path, Paint()..color = AppColors.inkStrong);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(Offset(cx, cy), r * .3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peta lokasi pada Detail Kos/Kos Saya (CRI-8). Memerlukan internet.
class KosLocationMap extends StatelessWidget {
  const KosLocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 210,
    this.tileProvider,
  });
  final double latitude;
  final double longitude;
  final double height;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: Text('Titik lokasi belum tersedia.', style: T.body()),
      );
    }
    final point = LatLng(latitude, longitude);
    // RepaintBoundary: tile peta tidak ikut digambar ulang setiap frame scroll.
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE9E9E9)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: Semantics(
                label: 'Peta lokasi kos',
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 15.5,
                    minZoom: 8,
                    maxZoom: 18,
                    backgroundColor: AppColors.muted,
                    // Peta dapat digeser & di-zoom (tanpa rotasi). Geseran yang
                    // dimulai di atas peta menggeser peta, bukan halaman.
                    interactionOptions: const InteractionOptions(
                      flags:
                          InteractiveFlag.drag |
                          InteractiveFlag.flingAnimation |
                          InteractiveFlag.pinchMove |
                          InteractiveFlag.pinchZoom |
                          InteractiveFlag.doubleTapZoom,
                    ),
                  ),
                  children: [
                    TileLayer(
                      tileProvider: tileProvider,
                      urlTemplate: _tileUrl,
                      userAgentPackageName: _userAgent,
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: point,
                          width: 32,
                          height: 40,
                          alignment: Alignment.topCenter,
                          child: const MapPin(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE9E9E9))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                '© OpenStreetMap · Memerlukan internet. Jika peta belum tampil, gunakan Google Maps di bawah.',
                style: T.s(10, color: AppColors.subtle, height: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
