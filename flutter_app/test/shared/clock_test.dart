import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/search.dart';
import 'package:temu_kos/utils/clock.dart';

void main() {
  tearDown(Clock.useSystemTime);

  group('Clock WITA', () {
    test('hari ini mengikuti UTC+8, bukan zona perangkat', () {
      // 2026-12-31 16:30 UTC = 2027-01-01 00:30 WITA.
      Clock.nowProvider = () => DateTime.utc(2026, 12, 31, 16, 30);
      expect(Clock.today(), '2027-01-01');
      expect(Clock.currentMonth(), '2027-01');

      // 15:59 UTC masih tanggal yang sama di WITA.
      Clock.nowProvider = () => DateTime.utc(2026, 12, 31, 15, 59);
      expect(Clock.today(), '2026-12-31');
    });

    test('DateTime lokal dinormalisasi ke UTC sebelum digeser', () {
      final utc = DateTime.utc(2026, 6, 1, 20);
      Clock.nowProvider = () => utc.toLocal();
      expect(Clock.today(), '2026-06-02');
    });

    test('ulang bulan membulatkan ke akhir bulan', () {
      expect(Clock.addMonths('2026-01-31', 1), '2026-02-28');
      expect(Clock.addMonths('2028-01-31', 1), '2028-02-29');
      expect(Clock.addMonths('2026-01-15', 1), '2026-02-15');
      expect(Clock.addMonths('2026-03-31', 1), '2026-04-30');
      expect(Clock.addMonths('2026-11-30', 3), '2027-02-28');
      expect(Clock.addMonths('2026-08-31', 12), '2027-08-31');
      expect(Clock.addMonths('2026-12-10', 0), '2026-12-10');
    });

    test('ulang bulan dihitung dari tanggal asal, tidak berantai', () {
      // 31 Jan + 2 bulan = 31 Mar, bukan 28 Mar dari 28 Feb + 1.
      expect(Clock.addMonths('2026-01-31', 2), '2026-03-31');
    });

    test('offset bulan dan hari melintasi tahun', () {
      expect(Clock.monthOffset('2026-12', 1), '2027-01');
      expect(Clock.monthOffset('2026-01', -1), '2025-12');
      expect(Clock.monthOffset('2026-05', -17), '2024-12');
      expect(Clock.dayOffset('2026-12-31', 1), '2027-01-01');
      expect(Clock.dayOffset('2028-03-01', -1), '2028-02-29');
      expect(Clock.daysBetween('2026-12-23', '2027-03-23'), 90);
      expect(Clock.monthOf('2026-02-28'), '2026-02');
    });

    test('parsing ketat menolak tanggal yang tidak ada', () {
      expect(Clock.isDate('2026-02-28'), isTrue);
      expect(Clock.isDate('2028-02-29'), isTrue);
      for (final bad in [
        null,
        '',
        '2026-02-29',
        '2026-02-30',
        '2026-13-01',
        '2026-00-10',
        '2026-1-05',
        '26-01-05',
        '2026-01-05 ',
        '2026/01/05',
      ]) {
        expect(Clock.isDate(bad), isFalse, reason: '$bad');
      }
      expect(Clock.isMonth('2026-12'), isTrue);
      expect(Clock.isMonth('2026-13'), isFalse);
      expect(Clock.isMonth('2026-1'), isFalse);
    });

    test('operasi dengan tanggal tidak valid melempar ArgumentError', () {
      expect(() => Clock.addMonths('2026-02-30', 1), throwsArgumentError);
      expect(() => Clock.dayOffset('x', 1), throwsArgumentError);
      expect(() => Clock.monthOffset('2026-13', 1), throwsArgumentError);
    });
  });

  group('WitaCalendar', () {
    test('memenuhi kontrak kalender bersama dengan mendelegasikan Clock', () {
      Clock.nowProvider = () => DateTime.utc(2027, 1, 30, 18);
      const SearchCalendar calendar = WitaCalendar();
      expect(calendar.today(), '2027-01-31');
      expect(calendar.addMonths(calendar.today(), 1), '2027-02-28');
      expect(calendar.addDays('2027-01-31', 90), '2027-05-01');
      expect(calendar.isDate('2027-02-29'), isFalse);
      expect(calendar.isDate('2027-02-28'), isTrue);
    });

    test('dipakai validasi filter pencarian A3 tanpa aturan tanggal kedua', () {
      Clock.nowProvider = () => DateTime.utc(2026, 12, 22, 17); // 23 Des WITA
      const calendar = WitaCalendar();
      expect(SearchFilter.validateDate('2026-12-23', calendar), isNull);
      expect(SearchFilter.validateDate('2027-03-23', calendar), isNull);
      expect(SearchFilter.validateDate('2027-03-24', calendar), isNotNull);
      expect(SearchFilter.validateDate('2026-12-22', calendar), isNotNull);
      expect(
        const SearchFilter(start: '2027-01-31', months: 1).end(calendar),
        '2027-02-28',
      );
    });
  });
}
