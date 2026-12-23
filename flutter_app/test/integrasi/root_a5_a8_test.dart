import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/barang_services.dart';
import 'package:temu_kos/app/search_services.dart';
import 'package:temu_kos/app/social_services.dart';
import 'package:temu_kos/database/barang_dao.dart';
import 'package:temu_kos/database/favorit_dao.dart';
import 'package:temu_kos/database/ulasan_dao.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/admin/kelola_user_page.dart';
import 'package:temu_kos/pages/pencari/favorit_page.dart';
import 'package:temu_kos/utils/session.dart';

import '../admin_user/admin_widgets_test.dart' show settleAdmin;
import '../admin_user/fixture.dart';
import '../search/fixture.dart' show CalendarFixture;

/// Root yang sama memuat layanan A5, A6 dan A8 pada satu database.
void main() {
  late AdminFixture f;
  setUp(() async => f = await AdminFixture.create());
  tearDown(() => f.dispose());

  Future<void> open(WidgetTester tester, int userId) async {
    SharedPreferences.setMockInitialValues({SessionStore.key: userId});
    final db = f.auth.db;
    final barang = BarangDao(db, calendar: CalendarFixture());
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () async => f.users,
        adminUsers: f.users,
        barangDao: barang,
        socialServices: SocialServices(
          favorites: FavoritDao(db),
          reviews: UlasanDao(db, today: () => '2026-12-23'),
          listings: (ids) async => [],
        ),
      ),
    );
    await settleAdmin(tester);
  }

  testWidgets('admin membuka tab User A8', (tester) async {
    await open(tester, 1);
    await tester.tap(find.text('User'));
    await settleAdmin(tester);
    expect(find.byType(KelolaUserPage), findsOneWidget);
    expect(find.text('6 akun terdaftar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pencari membuka tab Favorit A5; scope A6 tersedia', (
    tester,
  ) async {
    await open(tester, 2);
    await tester.tap(find.text('Favorit'));
    await settleAdmin(tester);
    final page = find.byType(FavoritPage);
    expect(page, findsOneWidget);
    expect(find.text('Halaman belum tersedia'), findsNothing);
    final context = tester.element(page);
    expect(SocialScope.maybeOf(context), isNotNull);
    expect(
      context.getInheritedWidgetOfExactType<BarangScope>()!.dao,
      isNotNull,
    );
    expect(
      context.getInheritedWidgetOfExactType<SearchScope>()!.services.favorites,
      isA<FavoritDao>(),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
