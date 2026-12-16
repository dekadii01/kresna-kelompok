import '../utils/formatters.dart';

/// Proyeksi baca A3 dari KosListing R2/R3/R5, bukan model persisten kedua.
class SearchKos {
  const SearchKos({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.kota,
    required this.jenis,
    this.fotoPath,
    this.luasKamar,
  });
  final int id;
  final String nama, alamat, kota, jenis;
  final String? fotoPath;
  final int? luasKamar;
  String? get areaLabel {
    final parts = alamat
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length >= 2 && parts.last.toLowerCase() == kota.toLowerCase()) {
      final area = parts[parts.length - 2];
      if (!area.toLowerCase().startsWith('jl')) return area;
    }
    return null;
  }

  String get locationLabel =>
      areaLabel == null ? '$kota, Bali' : '$areaLabel, $kota';
  String get cardTitle => '$nama\n${areaLabel ?? kota}';
}

class SearchRoom {
  SearchRoom({
    required this.id,
    required this.harga,
    required List<String> fasilitas,
  }) : fasilitas = List.unmodifiable(fasilitas);
  final int id, harga;
  final List<String> fasilitas;
  bool get kmDalam => fasilitas.contains('KM dalam');
}

class SearchListing {
  SearchListing({
    required this.kos,
    required List<SearchRoom> emptyRooms,
    required this.isPublic,
    this.ratingAvg,
    this.reviewCount = 0,
  }) : emptyRooms = List.unmodifiable(emptyRooms);
  final SearchKos kos;

  /// Hanya kamar yang tersedia pada periode query, dihitung DAO R5.
  final List<SearchRoom> emptyRooms;
  final bool isPublic;
  final double? ratingAvg;
  final int reviewCount;
  int? get minPrice => emptyRooms.isEmpty
      ? null
      : emptyRooms.map((e) => e.harga).reduce((a, b) => a < b ? a : b);
  List<SearchRoom> matchingRooms({
    int? min,
    int? max,
    List<String> facilities = const [],
  }) => emptyRooms
      .where(
        (r) =>
            (min == null || r.harga >= min) &&
            (max == null || r.harga <= max) &&
            facilities.every(r.fasilitas.contains),
      )
      .toList();
}

/// R7 menyediakan adapter Clock yang sama dengan kalender Bima, tanpa
/// mengulang algoritme akhir bulan atau menggunakan zona waktu komputer.
abstract interface class SearchCalendar {
  String today();
  String addDays(String date, int days);
  String addMonths(String date, int months);
  bool isDate(String? value);
}

class SearchOptions {
  static const regions = [
    'Denpasar',
    'Badung',
    'Gianyar',
    'Tabanan',
    'Buleleng',
    'Jembrana',
    'Klungkung',
    'Bangli',
    'Karangasem',
  ];
  static const types = ['Putra', 'Putri', 'Campur'];
  static const facilities = ['AC', 'Wi-Fi', 'KM dalam', 'Parkir motor'];
}

class SearchFilter {
  const SearchFilter({
    this.city,
    this.type,
    this.min,
    this.max,
    this.facilities = const [],
    this.start,
    this.months = 1,
  });
  final String? city, type, start;
  final int? min, max;
  final List<String> facilities;
  final int months;
  String? end(SearchCalendar calendar) =>
      start == null ? null : calendar.addMonths(start!, months);
  static String? validateDate(String? value, SearchCalendar calendar) {
    if (value == null || !calendar.isDate(value)) {
      return 'Pilih tanggal masuk yang valid.';
    }
    if (value.compareTo(calendar.today()) < 0 ||
        value.compareTo(calendar.addDays(calendar.today(), 90)) > 0) {
      return 'Tanggal masuk harus hari ini hingga 90 hari ke depan.';
    }
    return null;
  }

  String? validate(SearchCalendar calendar) {
    if (start != null) {
      final error = validateDate(start, calendar);
      if (error != null) return error;
    }
    if (months < 1 || months > 12) return 'Durasi sewa harus 1–12 bulan.';
    if ((min != null && (min! < 0 || min! > 1000000000)) ||
        (max != null && (max! < 0 || max! > 1000000000))) {
      return 'Harga harus antara 0 dan Rp 1.000.000.000.';
    }
    if (min != null && max != null && min! > max!) {
      return 'Harga minimum tidak boleh melebihi harga maksimum.';
    }
    if (city != null && !SearchOptions.regions.contains(city)) {
      return 'Pilih wilayah Bali.';
    }
    if (type != null && !SearchOptions.types.contains(type)) {
      return 'Pilih jenis kos yang valid.';
    }
    if (!facilities.every(SearchOptions.facilities.contains)) {
      return 'Pilih fasilitas yang tersedia.';
    }
    return null;
  }

  bool get isActive =>
      start != null ||
      city != null ||
      type != null ||
      min != null ||
      max != null ||
      facilities.isNotEmpty;
  List<String> get labels => [
    ?city,
    ?type,
    if (min != null) 'Min. ${Fmt.rupiah(min!)}',
    if (max != null) 'Maks. ${Fmt.rupiah(max!)}',
    ...facilities,
    if (start != null) '${Fmt.date(start)} · $months bulan',
  ];
}

/// Hasil UI dan harga minimum memakai kamar yang sama dengan filter fasilitas.
List<(SearchListing, List<SearchRoom>)> filterSearch(
  List<SearchListing> listings, {
  required SearchFilter filter,
  String query = '',
  String sort = 'recommended',
}) {
  final q = query.trim().toLowerCase();
  final rows = <(SearchListing, List<SearchRoom>)>[];
  for (final l in listings) {
    final k = l.kos;
    if (!l.isPublic ||
        (q.isNotEmpty && !'${k.nama} ${k.alamat}'.toLowerCase().contains(q)) ||
        (filter.city != null && k.kota != filter.city) ||
        (filter.type != null && k.jenis != filter.type)) {
      continue;
    }
    final matched = l.matchingRooms(
      min: filter.min,
      max: filter.max,
      facilities: filter.facilities,
    );
    if (matched.isNotEmpty) rows.add((l, matched));
  }
  if (sort == 'price') {
    int cheapest(List<SearchRoom> rooms) =>
        rooms.map((e) => e.harga).reduce((a, b) => a < b ? a : b);
    rows.sort((a, b) => cheapest(a.$2).compareTo(cheapest(b.$2)));
  } else if (sort == 'rating') {
    rows.sort((a, b) => (b.$1.ratingAvg ?? -1).compareTo(a.$1.ratingAvg ?? -1));
  }
  return rows;
}
