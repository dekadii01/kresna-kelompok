import 'dart:async';

import 'package:temu_kos/models/search.dart';
import 'package:temu_kos/app/search_services.dart';

// Kalender fixture saja; produksi memakai adapter Clock R7.
class CalendarFixture implements SearchCalendar {
  @override
  String today() => '2026-12-14';
  String key(DateTime d) => d.toIso8601String().substring(0, 10);
  @override
  String addDays(String date, int days) =>
      key(DateTime.parse('${date}T00:00:00Z').add(Duration(days: days)));
  @override
  String addMonths(String date, int months) {
    final d = DateTime.parse(date);
    final end = DateTime.utc(d.year, d.month + months + 1, 0);
    return key(
      DateTime.utc(end.year, end.month, d.day > end.day ? end.day : d.day),
    );
  }

  @override
  bool isDate(String? value) {
    final d = DateTime.tryParse(value ?? '');
    return d != null && key(d) == value;
  }
}

SearchListing listing(
  int id,
  String name, {
  String city = 'Denpasar',
  bool public = true,
  double? rating,
  List<SearchRoom>? rooms,
}) => SearchListing(
  kos: SearchKos(
    id: id,
    nama: name,
    alamat: 'Jl. Uji, Renon, $city',
    kota: city,
    jenis: 'Campur',
  ),
  emptyRooms:
      rooms ??
      [
        SearchRoom(id: id, harga: 1000000, fasilitas: ['Wi-Fi']),
      ],
  isPublic: public,
  ratingAvg: rating,
  reviewCount: rating == null ? 0 : 1,
);

class SearchFixture implements SearchRepository {
  List<SearchListing> rows = [
    listing(1, 'Kos Satu'),
    listing(2, 'Kos Dua', city: 'Badung'),
  ];
  final calls = <(String?, String?)>[];
  bool fail = false;
  Completer<List<SearchListing>>? pending;
  @override
  Future<List<SearchListing>> searchable({String? start, String? end}) {
    calls.add((start, end));
    if (fail) throw StateError('fixture storage gagal');
    return pending?.future ?? Future.value(rows);
  }
}
