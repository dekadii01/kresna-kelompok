import 'package:flutter/material.dart';

import '../database/favorit_dao.dart';
import '../database/ulasan_dao.dart';
import '../models/search.dart';

/// R2 memasok listListings(onlyPublic:false, ids:ids) pada koneksi yang sama.
/// Kos penuh/tersembunyi tetap boleh disimpan; detail publik tetap diperiksa A4.
typedef FavoriteListings = Future<List<SearchListing>> Function(Set<int> ids);

class SocialServices {
  const SocialServices({
    required this.favorites,
    required this.reviews,
    this.listings,
  });
  final FavoritDao favorites;
  final UlasanDao reviews;
  final FavoriteListings? listings;
  Future<List<SearchListing>> saved(int actorId) async {
    final ids = await favorites.kosIds(actorId);
    if (ids.isEmpty) return [];
    final query =
        listings ?? (throw StateError('Adapter listing R2 belum tersedia.'));
    return (await query(ids)).where((l) => ids.contains(l.kos.id)).toList();
  }
}

class SocialScope extends InheritedWidget {
  const SocialScope({super.key, required this.services, required super.child});
  final SocialServices? services;
  static SocialServices? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SocialScope>()?.services;
  static SocialServices read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SocialScope>()?.services ??
      (throw StateError('A5 belum terhubung ke database bersama.'));
  @override
  bool updateShouldNotify(SocialScope oldWidget) =>
      !identical(services, oldWidget.services);
}
