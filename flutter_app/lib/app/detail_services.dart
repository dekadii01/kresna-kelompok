import 'package:flutter/material.dart';

import '../models/detail.dart';
import '../models/search.dart';
import '../models/user.dart';
import '../widgets/common.dart';
import '../widgets/sheet.dart';
import '../widgets/map_widgets.dart';
import '../pages/auth/login_page.dart';
import 'app_state.dart';
import 'search_services.dart';

abstract interface class DetailRepository {
  Future<DetailListing?> publicDetail(
    int kosId, {
    required String start,
    required String end,
  });
}

/// A5 menyediakan query/aksi ulasan, dengan otorisasi dan satu akun/satu kos.
abstract interface class DetailReviews {
  Future<List<DetailReview>> forKos(int kosId);
  Future<void> deleteOwn(int actorId, int kosId);
}

typedef ReviewEditorBuilder = Widget Function(
  BuildContext,
  DetailKos,
  DetailReview?,
  int actorId,
);
typedef RentalFormBuilder = Widget Function(BuildContext, RentalSelection);
typedef DetailMapBuilder = Widget Function(
  BuildContext,
  double latitude,
  double longitude,
);

class DetailServices {
  const DetailServices({
    this.repository,
    this.reviews,
    this.reviewEditorBuilder,
    this.rentalFormBuilder,
    this.mapBuilder,
  });
  final DetailRepository? repository;
  final DetailReviews? reviews;
  final ReviewEditorBuilder? reviewEditorBuilder;
  final RentalFormBuilder? rentalFormBuilder;

  /// Produksi memakai KosLocationMap. Hook ini juga memungkinkan tes tanpa tile jaringan.
  final DetailMapBuilder? mapBuilder;
  Future<DetailListing> publicDetail(
    int id, {
    required String start,
    required String end,
  }) async {
    final source =
        repository ?? (throw StateError('KosDao R2/R5 belum tersedia.'));
    final result = await source.publicDetail(id, start: start, end: end);
    if (result == null || !result.isPublic || result.kos.id != id) {
      throw const DetailUnavailable();
    }
    if (result.emptyRooms.any((r) => r.kosId != id)) {
      throw StateError('Data kamar tidak sesuai kos.');
    }
    return result;
  }

  Widget map(BuildContext context, double lat, double lng) =>
      mapBuilder?.call(context, lat, lng) ??
      KosLocationMap(latitude: lat, longitude: lng);
}

class DetailScope extends InheritedWidget {
  const DetailScope({super.key, required this.services, required super.child});
  final DetailServices services;
  static DetailServices of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DetailScope>()?.services ??
      const DetailServices();
  static DetailServices read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DetailScope>()?.services ??
      const DetailServices();
  @override
  bool updateShouldNotify(DetailScope oldWidget) =>
      !identical(services, oldWidget.services);
}

Future<void> promptDetailLogin(
  BuildContext context, {
  required String message,
}) => showAppSheet<void>(
  context,
  title: 'Masuk dulu, yuk',
  builder: (ctx) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(message),
      const SizedBox(height: 20),
      PillButton(
        label: 'Masuk',
        onPressed: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const LoginPage(pushed: true),
            ),
          );
        },
      ),
    ],
  ),
);

Future<void> startDetailRental(
  BuildContext context,
  DetailListing listing,
  DetailRoom room, {
  required String startDate,
  required int months,
}) async {
  final state = AppScope.read(context);
  final user = state.user;
  if (user == null) {
    await promptDetailLogin(
      context,
      message: 'Masuk ke akun pencari untuk mengajukan sewa kamar.',
    );
    return;
  }
  if (!user.isActive ||
      user.role != Role.pencari ||
      user.id == listing.kos.ownerId) {
    showToast('Pengajuan sewa tersedia untuk akun pencari kos.');
    return;
  }
  final clock = SearchScope.read(context).clock;
  final error = SearchFilter(start: startDate, months: months).validate(clock);
  if (error != null) {
    showToast(error);
    return;
  }
  if (!listing.isPublic ||
      room.kosId != listing.kos.id ||
      !listing.emptyRooms.contains(room)) {
    showToast(
      'Kamar tidak tersedia pada penawaran ini. Muat ulang detail kos.',
    );
    return;
  }
  final builder = DetailScope.read(context).rentalFormBuilder;
  if (builder == null) {
    showToast('Pengajuan sewa belum tersedia.');
    return;
  }
  final selection = RentalSelection(
    kos: listing.kos,
    room: room,
    start: startDate,
    end: clock.addMonths(startDate, months),
    months: months,
  );
  await showAppSheet<void>(
    context,
    title: 'Ajukan sewa',
    builder: (ctx) => builder(ctx, selection),
  );
}
