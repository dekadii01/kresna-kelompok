import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/search.dart';

import 'fixture.dart';

void main() {
  test('harga dan fasilitas wajib cocok pada kamar yang sama', () {
    final rows = [
      listing(
        1,
        'Terpisah',
        rooms: [
          SearchRoom(id: 1, harga: 500000, fasilitas: []),
          SearchRoom(id: 2, harga: 1500000, fasilitas: ['AC']),
        ],
      ),
    ];
    expect(
      filterSearch(
        rows,
        filter: const SearchFilter(max: 1000000, facilities: ['AC']),
      ),
      isEmpty,
    );
    expect(
      filterSearch(
        rows,
        filter: const SearchFilter(max: 2000000, facilities: ['AC']),
      ).single.$2.single.id,
      2,
    );
  });
  test('query nama/alamat, wilayah/jenis, publik dan kamar tersedia', () {
    final rows = [
      listing(1, 'Teduh'),
      listing(2, 'Sela', city: 'Badung'),
      listing(3, 'Tutup', public: false),
      listing(4, 'Penuh', rooms: []),
    ];
    expect(filterSearch(rows, filter: const SearchFilter()).length, 2);
    expect(
      filterSearch(
        rows,
        filter: const SearchFilter(city: 'Denpasar', type: 'Campur'),
        query: ' RENON ',
      ).single.$1.kos.id,
      1,
    );
    expect(
      filterSearch(
        rows,
        filter: const SearchFilter(),
        query: 'sela',
      ).single.$1.kos.id,
      2,
    );
  });
  test('urutan harga memakai kamar cocok; rating dan rekomendasi stabil', () {
    final rows = [
      listing(
        1,
        'A',
        rating: 4,
        rooms: [
          SearchRoom(id: 1, harga: 100, fasilitas: []),
          SearchRoom(id: 2, harga: 2000, fasilitas: ['AC']),
        ],
      ),
      listing(
        2,
        'B',
        rating: 5,
        rooms: [
          SearchRoom(id: 3, harga: 1000, fasilitas: ['AC']),
        ],
      ),
    ];
    expect(
      filterSearch(
        rows,
        filter: const SearchFilter(facilities: ['AC']),
        sort: 'price',
      ).first.$1.kos.id,
      2,
    );
    expect(
      filterSearch(
        rows,
        filter: const SearchFilter(),
        sort: 'rating',
      ).first.$1.kos.id,
      2,
    );
    expect(filterSearch(rows, filter: const SearchFilter()).first.$1.kos.id, 1);
  });
  test('batas periode 90 hari, durasi, harga dan wilayah divalidasi', () {
    final clock = CalendarFixture();
    expect(
      SearchFilter(start: clock.today(), months: 12).validate(clock),
      isNull,
    );
    expect(
      SearchFilter(start: clock.addDays(clock.today(), 90)).validate(clock),
      isNull,
    );
    for (final f in [
      SearchFilter(start: clock.addDays(clock.today(), 91)),
      const SearchFilter(start: '2026-12-13'),
      const SearchFilter(start: '2026-02-31'),
      const SearchFilter(months: 13),
      const SearchFilter(min: 20, max: 10),
      const SearchFilter(max: 1000000001),
      const SearchFilter(city: 'Jakarta'),
    ]) {
      expect(f.validate(clock), isNotNull);
    }
  });
  test(
    'akhir eksklusif diteruskan melalui kalender, snapshot kamar immutable',
    () {
      final clock = CalendarFixture();
      expect(const SearchFilter(start: '2027-01-31').end(clock), '2027-02-28');
      final rooms = [
        SearchRoom(id: 1, harga: 100, fasilitas: ['AC']),
      ];
      final l = listing(1, 'A', rooms: rooms);
      rooms.clear();
      expect(l.emptyRooms, hasLength(1));
      expect(() => l.emptyRooms.clear(), throwsUnsupportedError);
    },
  );
}
