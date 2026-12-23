import 'dart:async';

import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/detail_services.dart';
import 'package:temu_kos/models/detail.dart';
import 'package:temu_kos/models/user.dart';

DetailListing detail({
  String name = 'Kos Teduh',
  bool public = true,
  List<DetailRoom>? rooms,
  int id = 1,
}) => DetailListing(
  kos: DetailKos(
    id: id,
    nama: name,
    alamat: 'Jl. Uji, Renon, Denpasar',
    kota: 'Denpasar',
    jenis: 'Campur',
    ownerId: 9,
    noWa: '081234567890',
    latitude: -8.65,
    longitude: 115.21,
    luasKamar: 12,
    deskripsi: 'Kamar nyaman dekat kampus.',
  ),
  emptyRooms:
      rooms ??
      [
        DetailRoom(
          id: 10,
          harga: 1000000,
          fasilitas: ['AC', 'Wi-Fi', 'KM dalam'],
          kosId: id,
          nomor: 'A1',
          tipe: 'Standar',
          biaya: DetailCosts(
            deposit: 500000,
            listrik: 'terpisah',
            air: 'termasuk',
          ),
        ),
      ],
  isPublic: public,
  ownerNama: 'Pengelola Uji',
  totalRooms: 3,
  ratingAvg: 4.5,
  reviewCount: 1,
);

class DetailFixture implements DetailRepository {
  DetailListing? result = detail();
  bool fail = false;
  Future<DetailListing?> Function(int, String, String)? loader;
  final calls = <(int, String, String)>[];
  @override
  Future<DetailListing?> publicDetail(
    int id, {
    required String start,
    required String end,
  }) {
    calls.add((id, start, end));
    if (fail) throw StateError('storage fixture');
    return loader?.call(id, start, end) ?? Future.value(result);
  }
}

class ReviewsFixture implements DetailReviews {
  final rows = [
    const DetailReview(
      id: 1,
      userId: 2,
      kosId: 1,
      rating: 5,
      komentar: 'Kos nyaman.',
      dibuatPada: '2026-12-14',
      userNama: 'Penghuni Uji',
    ),
  ];
  @override
  Future<List<DetailReview>> forKos(int id) async => rows;
  @override
  Future<void> deleteOwn(int actorId, int kosId) async {
    rows.removeWhere((r) => r.userId == actorId && r.kosId == kosId);
  }
}

class DetailSessions implements SessionGateway {
  AppUser account(String role) => AppUser(
    id: 2,
    nama: 'Pencari Uji',
    email: 'uji@example.test',
    role: role,
    statusAktif: 'aktif',
    dibuatPada: '2026-12-14',
    statusVerifikasi: role == Role.pemilik ? 'pending' : null,
  );
  AppUser? current;
  @override
  Future<AppUser?> findById(int id) async => current;
  @override
  Future<int?> read() async => null;
  @override
  Future<void> write(int id) async {}
  @override
  Future<void> clear() async {}
}
