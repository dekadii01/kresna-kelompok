import '../models/kalender_sewa.dart';
import '../models/search.dart';

/// Waktu aplikasi mengikuti Asia/Makassar (WITA, UTC+8, tanpa DST).
///
/// Semua tanggal disimpan sebagai teks `YYYY-MM-DD` dan periode sewa sebagai
/// `YYYY-MM`, sehingga perbandingan string sama dengan perbandingan tanggal.
/// Zona waktu perangkat tidak dipakai: perangkat dengan zona lain tetap
/// mendapat "hari ini" versi WITA.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/utils/clock.dart` (R7).
class Clock {
  Clock._();

  static DateTime _systemNow() => DateTime.now().toUtc();

  /// Dapat diganti pada pengujian agar "hari ini" stabil. Kembalikan ke
  /// [useSystemTime] setelah tes selesai.
  static DateTime Function() nowProvider = _systemNow;

  /// Mengembalikan [nowProvider] ke jam sistem.
  static void useSystemTime() => nowProvider = _systemNow;

  static final _dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final _monthRe = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  /// Tanggal & jam saat ini dalam zona WITA (DateTime UTC yang komponennya
  /// sudah digeser +8 jam).
  static DateTime nowWita() =>
      nowProvider().toUtc().add(const Duration(hours: 8));

  /// Hari ini (WITA) dalam format `YYYY-MM-DD`.
  static String today() => dateKey(nowWita());

  /// Bulan berjalan (WITA) dalam format `YYYY-MM`.
  static String currentMonth() => today().substring(0, 7);

  static String dateKey(DateTime d) =>
      '${_pad(d.year, 4)}-${_pad(d.month, 2)}-${_pad(d.day, 2)}';

  static String monthKey(DateTime d) =>
      '${_pad(d.year, 4)}-${_pad(d.month, 2)}';

  /// Periode `YYYY-MM` dari tanggal `YYYY-MM-DD` yang valid.
  static String monthOf(String date) => monthKey(_requireDate(date));

  /// Menggeser periode `YYYY-MM` sebanyak [offset] bulan.
  static String monthOffset(String month, int offset) {
    final start = parseMonth(month);
    if (start == null) throw ArgumentError.value(month, 'month');
    return monthKey(DateTime.utc(start.year, start.month + offset, 1));
  }

  /// Menggeser tanggal `YYYY-MM-DD` sebanyak [days] hari.
  static String dayOffset(String date, int days) =>
      dateKey(_requireDate(date).add(Duration(days: days)));

  /// Ulang bulan dari tanggal asal; 31 Januari + 1 bulan menjadi akhir
  /// Februari. Hasil dipakai sebagai akhir periode **eksklusif** (tanggal
  /// check-out), sehingga 15 Jan + 1 bulan = 15 Feb.
  static String addMonths(String date, int months) {
    final start = _requireDate(date);
    final target = DateTime.utc(start.year, start.month + months, 1);
    final last = DateTime.utc(target.year, target.month + 1, 0).day;
    return dateKey(
      DateTime.utc(
        target.year,
        target.month,
        start.day > last ? last : start.day,
      ),
    );
  }

  /// Selisih hari kalender `to - from` (negatif bila [to] lebih awal).
  static int daysBetween(String from, String to) =>
      _requireDate(to).difference(_requireDate(from)).inDays;

  /// Parsing ketat `YYYY-MM-DD`; null jika format atau tanggal tidak ada
  /// (mis. `2026-02-30`).
  static DateTime? parseDate(String? value) {
    if (value == null || !_dateRe.hasMatch(value)) return null;
    final parts = value.split('-').map(int.parse).toList();
    final d = DateTime.utc(parts[0], parts[1], parts[2]);
    if (d.year != parts[0] || d.month != parts[1] || d.day != parts[2]) {
      return null;
    }
    return d;
  }

  /// Parsing ketat `YYYY-MM` (bulan 01–12); null bila tidak valid.
  static DateTime? parseMonth(String? value) {
    if (value == null || !_monthRe.hasMatch(value)) return null;
    final parts = value.split('-').map(int.parse).toList();
    return DateTime.utc(parts[0], parts[1], 1);
  }

  static bool isDate(String? value) => parseDate(value) != null;
  static bool isMonth(String? value) => parseMonth(value) != null;

  static DateTime _requireDate(String date) =>
      parseDate(date) ?? (throw ArgumentError.value(date, 'date'));

  static String _pad(int value, int width) =>
      value.toString().padLeft(width, '0');
}

/// Adapter produksi satu-satunya dari kontrak kalender bersama
/// (`today/addDays/addMonths/isDate`) ke [Clock] WITA.
///
/// Dipakai pencarian A3 (`SearchCalendar`), detail A4 dan reservasi B1
/// (`KalenderSewa`) sesuai kesepakatan
/// kalender 16 Desember 2026 di `docs/KONTRAK_MODUL.md`. Tidak ada
/// algoritme akhir bulan kedua: semua operasi mendelegasikan ke [Clock].
class WitaCalendar implements SearchCalendar, KalenderSewa {
  const WitaCalendar();

  @override
  String today() => Clock.today();

  @override
  String addDays(String date, int days) => Clock.dayOffset(date, days);

  @override
  String addMonths(String date, int months) => Clock.addMonths(date, months);

  @override
  bool isDate(String? value) => Clock.isDate(value);
}
