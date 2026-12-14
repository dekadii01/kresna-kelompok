import 'package:flutter/material.dart';

import '../models/search.dart';
import '../widgets/common.dart';
import '../widgets/data_loader.dart';
import '../widgets/sheet.dart';
import '../pages/auth/login_page.dart';
import 'app_state.dart';

abstract interface class SearchRepository {
  Future<List<SearchListing>> searchable({String? start, String? end});
}

Widget searchLoadError(
  BuildContext context,
  Object error,
  VoidCallback retry,
) => SingleChildScrollView(
  child: ErrorView(
    message: 'Data belum dapat dimuat. Coba lagi.',
    onRetry: retry,
  ),
);

abstract interface class SearchFavorites {
  Future<Set<int>> kosIds(int actorId);
  Future<void> toggle(int actorId, int kosId);
}

typedef SearchDetailBuilder = Widget Function(
  BuildContext context,
  int kosId,
  String? start,
  int months,
);

class SearchServices {
  const SearchServices({
    this.repository,
    this.calendar,
    this.favorites,
    this.detailBuilder,
  });
  final SearchRepository? repository;
  final SearchCalendar? calendar;
  final SearchFavorites? favorites;
  final SearchDetailBuilder? detailBuilder;
  SearchCalendar get clock =>
      calendar ?? (throw StateError('Clock R7 belum tersedia.'));
  Future<List<SearchListing>> searchable({String? start, String? end}) async {
    final source =
        repository ?? (throw StateError('KosDao R2/R5 belum tersedia.'));
    return (await source.searchable(
      start: start,
      end: end,
    )).where((l) => l.isPublic && l.emptyRooms.isNotEmpty).toList();
  }
}

class SearchScope extends InheritedWidget {
  const SearchScope({super.key, required this.services, required super.child});
  final SearchServices services;
  static SearchServices of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SearchScope>()?.services ??
      const SearchServices();
  static SearchServices read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SearchScope>()?.services ??
      const SearchServices();
  @override
  bool updateShouldNotify(SearchScope oldWidget) =>
      !identical(services, oldWidget.services);
}

void openSearchDetail(
  BuildContext context,
  int id, {
  String? start,
  int months = 1,
}) {
  final builder = SearchScope.read(context).detailBuilder;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (ctx) =>
          builder?.call(ctx, id, start, months) ??
          Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  PageHeader(
                    title: 'Detail kos',
                    onBack: () => Navigator.of(ctx).pop(),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Detail kos belum tersedia.'),
                  ),
                ],
              ),
            ),
          ),
    ),
  );
}

final _savingFavorites = <(int, int)>{};
Future<void> toggleSearchFavorite(BuildContext context, int id) async {
  final state = AppScope.read(context);
  final user = state.user;
  if (user == null) {
    await showAppSheet<void>(
      context,
      title: 'Masuk dulu, yuk',
      builder: (ctx) => PillButton(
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
    );
    return;
  }
  if (!user.isPencari) {
    showToast('Favorit tersedia untuk akun pencari kos.');
    return;
  }
  final key = (user.id, id);
  if (!_savingFavorites.add(key)) return;
  try {
    final favorites = SearchScope.read(context).favorites;
    if (favorites == null) {
      showToast('Favorit belum tersedia.');
      return;
    }
    await favorites.toggle(user.id, id);
    state.bump();
  } catch (_) {
    showToast('Favorit belum dapat disimpan. Coba lagi.');
  } finally {
    _savingFavorites.remove(key);
  }
}
