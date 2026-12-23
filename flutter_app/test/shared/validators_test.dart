import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/auth.dart';
import 'package:temu_kos/utils/clock.dart';
import 'package:temu_kos/utils/validators.dart';

void main() {
  setUp(() => Clock.nowProvider = () => DateTime.utc(2026, 12, 22, 17));
  tearDown(Clock.useSystemTime);

  test('tanggal lampau/hari ini memakai hari ini WITA', () {
    // Hari ini WITA = 2026-12-23.
    expect(V.pastOrToday('2026-12-23'), isNull);
    expect(V.pastOrToday('2026-12-24'), contains('masa depan'));
    expect(V.pastOrToday('2026-02-30'), contains('valid'));
    expect(V.pastOrToday(''), contains('wajib'));
    expect(
      V.pastOrToday(null, label: 'Tanggal bayar'),
      'Tanggal bayar wajib diisi.',
    );
    expect(V.date('2028-02-29'), isNull);
    expect(V.date('2027-02-29'), isNotNull);
  });

  test('tanggal mulai sewa hari ini hingga 90 hari ke depan', () {
    expect(V.startDate('2026-12-23'), isNull);
    expect(V.startDate('2027-03-23'), isNull);
    expect(V.startDate('2027-03-24'), contains('90 hari'));
    expect(V.startDate('2026-12-22'), contains('90 hari'));
    expect(V.startDate('2027-02-30'), 'Pilih tanggal masuk yang valid.');
  });

  test('durasi dan periode bulan', () {
    expect(V.months(1), isNull);
    expect(V.months(12), isNull);
    for (final bad in [null, 0, 13, -1]) {
      expect(V.months(bad), isNotNull, reason: '$bad');
    }
    expect(V.month('2026-12'), isNull);
    expect(V.month('2026-13'), isNotNull);
    expect(V.month('1999-12'), contains('2000'));
    expect(V.month('2101-01'), contains('2100'));
  });

  test('nominal rupiah bulat dengan batas', () {
    expect(V.rupiah('1'), isNull);
    expect(V.rupiah('1000000000'), isNull);
    for (final bad in [
      null,
      '',
      '0',
      '-5',
      '1000000001',
      '1.200.000',
      '12,5',
      '1e6',
      ' 9 9',
      '9999999999999999999999',
    ]) {
      expect(V.rupiah(bad, label: 'harga'), contains('harga'), reason: '$bad');
    }
    expect(V.rupiahOrZero('0', label: 'deposit'), isNull);
    expect(V.rupiahOrZero('-1', label: 'deposit'), contains('deposit'));
    expect(V.validRupiah(0), isFalse);
    expect(V.validRupiahOrZero(0), isTrue);
    expect(V.validRupiahOrZero(Ref.maxRupiah + 1), isFalse);
  });

  test('telepon 10–14 digit dengan pemisah umum', () {
    expect(V.phone('0812-3456-7890'), isNull);
    expect(V.phone('+62 812 3456 789'), isNull);
    expect(V.normalizePhone('+62 (812) 3456-789'), '628123456789');
    expect(V.phone('081234'), contains('10–14'));
    expect(V.phone('8123456789'), contains('08 atau 62'));
    expect(V.phone('0361234567'), contains('08 atau 62'));
    expect(V.phone('0812345678901234'), contains('10–14'));
    expect(V.phone('0812abc45678'), contains('10–14'));
    expect(V.phone('', label: 'Nomor WhatsApp'), 'Nomor WhatsApp wajib diisi.');
  });

  test('koordinat harus di dalam batas Bali', () {
    expect(V.point(-8.6854, 115.2322), isNull);
    expect(V.point(-9.0, 114.4), isNull);
    expect(V.point(-8.0, 115.8), isNull);
    expect(V.point(-6.2, 106.8), isNotNull); // Jakarta
    expect(V.point(null, 115.2), isNotNull);
    expect(V.point(double.nan, 115.2), isNotNull);
    expect(V.point(-8.5, double.infinity), isNotNull);
  });

  test('pilihan tetap dan teks', () {
    expect(V.region('Badung'), isNull);
    expect(V.region('Jakarta'), isNotNull);
    expect(V.kosType('Campur'), isNull);
    expect(V.kosType('campur'), isNotNull);
    expect(V.utility('terpisah'), isNull);
    expect(V.utility('gratis'), isNotNull);
    expect(V.requiredText('  ', 'Alamat'), 'Alamat wajib diisi.');
    expect(V.requiredText('a' * 81, 'Nama kos'), contains('maksimal 80'));
    expect(V.optionalText('', 'Catatan'), isNull);
    expect(V.optionalText('a' * 301, 'Catatan'), contains('300'));
    expect(V.quantity('3'), isNull);
    expect(V.quantity('0'), isNotNull);
    expect(V.rating(5), isNull);
    expect(V.rating(6), isNotNull);
    expect(V.reviewComment('Oke'), isNotNull);
    expect(V.normalizeRoomNumber('  A1 '), 'a1');
  });

  test('validator auth mendelegasikan aturan A1 yang sama', () {
    for (final value in [null, '', 'a@b', 'Rani@TemuKos.id', 'x' * 130]) {
      expect(V.email(value), AuthRules.email(value));
    }
    for (final value in [null, '', '12345', '123456', 'p' * 65]) {
      expect(V.password(value), AuthRules.password(value));
    }
    expect(V.name('  '), AuthRules.name('  '));
    expect(V.normalizeEmail(' Rani@TemuKos.ID '), 'rani@temukos.id');
  });
}
