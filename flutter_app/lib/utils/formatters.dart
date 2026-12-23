import 'package:intl/intl.dart';

/// Format tampilan saja; aturan tanggal/nominal domain tetap milik R7.
class Fmt {
  Fmt._();
  static String money(num value) =>
      'Rp ${NumberFormat('#,##0', 'id_ID').format(value)}';
  static String twoDigits(int value) => value.toString().padLeft(2, '0');
  static String rupiah(int value) => money(value);
  static String rating(double value) =>
      NumberFormat('0.0', 'id_ID').format(value);
  static String ratingShort(double value) =>
      NumberFormat('0.#', 'id_ID').format(value);

  /// Format presentasi dari tanggal yang sudah divalidasi domain R7.
  static String date(String? value) {
    final date = DateTime.tryParse(value ?? '');
    return date == null ? '-' : DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  /// Periode `YYYY-MM` menjadi mis. "Desember 2026".
  static String month(String value) {
    final date = DateTime.tryParse('$value-01');
    return date == null ? value : DateFormat('MMMM yyyy', 'id_ID').format(date);
  }

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2);
    final text = parts
        .map((p) => String.fromCharCode(p.runes.first).toUpperCase())
        .join();
    return text.isEmpty ? '?' : text;
  }
}
