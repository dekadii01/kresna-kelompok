import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// `show` mencegah bentrok `Path` latlong2 dengan `Path` dart:ui.
import 'package:latlong2/latlong.dart' show LatLng;

import '../../app/theme.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';

const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _userAgent = 'com.kresna.koswata';

/// Pemilih titik lokasi pada form kos (R2): ketuk peta untuk memasang atau
/// memindahkan pin; tombol +/− untuk zoom. Titik di luar Bali ditolak.
/// Memerlukan internet; koordinat manual tetap tersedia di form.
///
/// Diadaptasi dari `MapPicker` pada `referensi/.../widgets/map_widgets.dart`.
/// Pin digambar lokal ([_PickerPin], bentuk sama dengan `MapPin` A4) karena
/// `widgets/map_widgets.dart` A4 belum di main; ganti ke `MapPin` setelah A4
/// digabung agar tidak ada dua gambar pin.
class KosMapPicker extends StatefulWidget {
  const KosMapPicker({
    super.key,
    required this.point,
    required this.onChanged,
    required this.onInvalid,
  });
  final LatLng? point;
  final ValueChanged<LatLng> onChanged;
  final VoidCallback onInvalid;

  @override
  State<KosMapPicker> createState() => KosMapPickerState();
}

class KosMapPickerState extends State<KosMapPicker> {
  final MapController _controller = MapController();
  bool _ready = false;

  /// Memusatkan peta ke titik (mis. setelah koordinat diketik manual).
  void recenter(LatLng point) {
    if (!_ready) return;
    _controller.move(
      point,
      _controller.camera.zoom < 13 ? 15 : _controller.camera.zoom,
    );
  }

  void _zoom(double delta) {
    if (!_ready) return;
    final camera = _controller.camera;
    _controller.move(
      widget.point ?? camera.center,
      (camera.zoom + delta).clamp(8, 18).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.point ?? const LatLng(-8.5, 115.12);
    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: AppColors.placeholder,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: 'Pilih titik kos di peta Bali. Ketuk peta untuk memasang pin.',
              child: FlutterMap(
                mapController: _controller,
                options: MapOptions(
                  initialCenter: initial,
                  initialZoom: widget.point != null ? 14 : 9,
                  minZoom: 8,
                  maxZoom: 18,
                  backgroundColor: AppColors.placeholder,
                  cameraConstraint: CameraConstraint.containCenter(
                    bounds: LatLngBounds(
                      const LatLng(Ref.latMin, Ref.lngMin),
                      const LatLng(Ref.latMax, Ref.lngMax),
                    ),
                  ),
                  onMapReady: () => _ready = true,
                  onTap: (_, point) {
                    if (V.validPoint(point.latitude, point.longitude)) {
                      widget.onChanged(point);
                    } else {
                      widget.onInvalid();
                    }
                  },
                ),
                children: [
                  ColorFiltered(
                    colorFilter: const ColorFilter.matrix(<double>[
                      0.2126, 0.7152, 0.0722, 0, 0, //
                      0.2126, 0.7152, 0.0722, 0, 0, //
                      0.2126, 0.7152, 0.0722, 0, 0, //
                      0, 0, 0, 1, 0,
                    ]),
                    child: TileLayer(
                      urlTemplate: _tileUrl,
                      userAgentPackageName: _userAgent,
                    ),
                  ),
                  if (widget.point != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: widget.point!,
                          width: 32,
                          height: 40,
                          alignment: Alignment.topCenter,
                          child: const _PickerPin(),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Column(
              children: [
                CircleIconButton(
                  icon: 'plus',
                  size: 40,
                  iconSize: 18,
                  label: 'Perbesar peta',
                  background: Colors.white,
                  border: AppColors.border,
                  onPressed: () => _zoom(1),
                ),
                const SizedBox(height: 4),
                Semantics(
                  button: true,
                  label: 'Perkecil peta',
                  excludeSemantics: true,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.border),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _zoom(-1),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: Text(
                            '−',
                            style: T.s(20, color: AppColors.inkStrong),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerPin extends StatelessWidget {
  const _PickerPin();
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
