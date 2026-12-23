import 'package:temu_kos/models/kalender_sewa.dart';

/// Fixture tes B1: kalender dengan "hari ini" tetap. Hanya untuk tes
/// domain sebelum `Clock` R7 tersedia; bukan implementasi produksi.
class KalenderUji implements KalenderSewa {
  KalenderUji(this.hariIni);

  final String hariIni;

  @override
  String today() => hariIni;

  @override
  String addDays(String date, int days) =>
      _key(_parse(date).add(Duration(days: days)));

  @override
  String addMonths(String date, int months) {
    final start = _parse(date);
    final target = DateTime.utc(start.year, start.month + months, 1);
    final last = DateTime.utc(target.year, target.month + 1, 0).day;
    return _key(
      DateTime.utc(
        target.year,
        target.month,
        start.day > last ? last : start.day,
      ),
    );
  }

  @override
  bool isDate(String? value) {
    if (value == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return false;
    }
    return _key(_parse(value)) == value;
  }

  static DateTime _parse(String value) {
    final p = value.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]);
  }

  static String _key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
