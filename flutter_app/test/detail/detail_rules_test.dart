import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/detail_services.dart';
import 'package:temu_kos/models/detail.dart';
import 'package:temu_kos/widgets/external_actions.dart';

import 'fixture.dart';

void main() {
  test(
    'biaya sewa/deposit/utilitas sesuai snapshot tanpa total utilitas variabel',
    () {
      final costs = DetailCosts(
        deposit: 500000,
        listrik: 'terpisah',
        air: 'termasuk',
      );
      final text = costs.summary(1000000, 2);
      expect(text, contains('Sewa 2 bulan: Rp 2.000.000'));
      expect(text, contains('Total dasar + deposit: Rp 2.500.000'));
      expect(text, contains('Listrik: Ditagih terpisah'));
      expect(text, contains('Air: Termasuk sewa'));
      expect(text, contains('belum masuk total'));
      expect(
        () => DetailCosts(deposit: -1, listrik: 'termasuk', air: 'termasuk'),
        throwsArgumentError,
      );
      expect(
        () => DetailCosts(deposit: 0, listrik: 'gratis-baru', air: 'termasuk'),
        throwsArgumentError,
      );
    },
  );
  test(
    'tautan WhatsApp menormalkan nomor dan encode pesan tanpa pengiriman',
    () {
      final uri = Uri.parse(
        waUrl('+62 812-3456-7890', 'Halo & kos?\nBali / nyaman'),
      );
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/6281234567890');
      expect(uri.queryParameters['text'], 'Halo & kos?\nBali / nyaman');
      expect(Uri.parse(waUrl('081234567890', 'Halo')).path, uri.path);
      expect(() => waUrl('nomor salah', 'Halo'), throwsFormatException);
    },
  );
  test('maps memakai koordinat tepat dan menolak koordinat invalid', () {
    final uri = Uri.parse(mapsUrl(-8.65, 115.21));
    expect(uri.host, 'www.google.com');
    expect(uri.queryParameters, {'api': '1', 'query': '-8.65,115.21'});
    expect(() => mapsUrl(double.nan, 115), throwsFormatException);
    expect(() => mapsUrl(-91, 115), throwsFormatException);
  });
  test(
    'detail nonpublik/hilang/ID salah ditolak tanpa mengekspos isinya',
    () async {
      final source = DetailFixture();
      final service = DetailServices(repository: source);
      for (final result in [null, detail(public: false), detail(id: 99)]) {
        source.result = result;
        await expectLater(
          service.publicDetail(1, start: '2027-01-31', end: '2027-02-28'),
          throwsA(isA<DetailUnavailable>()),
        );
      }
    },
  );
  test(
    'detail publik tanpa kamar tetap boleh dibaca, kamar kos lain ditolak',
    () async {
      final source = DetailFixture()..result = detail(rooms: []);
      final service = DetailServices(repository: source);
      expect(
        (await service.publicDetail(
          1,
          start: '2027-01-31',
          end: '2027-02-28',
        )).emptyRooms,
        isEmpty,
      );
      source.result = detail(rooms: [detail(id: 9).emptyRooms.single]);
      await expectLater(
        service.publicDetail(1, start: '2027-01-31', end: '2027-02-28'),
        throwsStateError,
      );
    },
  );
}
