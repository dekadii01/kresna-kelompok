import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/app/connected_services.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/kos_detail_repository.dart';
import 'package:temu_kos/database/schema.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/pencari/detail_kos_page.dart';
import 'package:temu_kos/pages/penghuni/barang_list_page.dart';
import 'package:temu_kos/utils/session.dart';
import 'package:temu_kos/widgets/common.dart';
import 'package:temu_kos/widgets/kos_cards.dart';

import '../admin_user/admin_widgets_test.dart' show settleAdmin;
import '../database/fixture.dart';
import '../support/settle.dart';

/// A4–A8 di atas AppDatabase R1 dengan schema, seed dan wiring produksi.
void main() {
  late DbFixture fx;
  late AppDatabase app;

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async => fx = await DbFixture.create()); // 2026-12-23 WITA
  tearDown(() => fx.dispose());

  Future<int> id(String table, String where) async =>
      (await app.db.query(table, where: where)).single['id'] as int;
  Future<int> user(String name) => id('users', "email = '$name@temukos.id'");
  Future<int> kos(String name) => id('kos', "nama = '$name'");

  group('schema dan seed', () {
    test(
      'upgrade v1 menambah tabel A5/A6 tanpa menghapus/seed ulang',
      () async {
        app = await fx.open(
          schema: SchemaPlan(
            version: 1,
            parts: AppSchema.current.parts.where((p) => p.since == 1).toList(),
          ),
          seed: false,
        );
        await app.db.insert('users', {
          'nama': 'Lama',
          'email': 'lama@temukos.id',
          'password_hash': 'x',
          'salt': 'y',
          'role': 'pencari',
          'status_aktif': 'aktif',
          'dibuat_pada': '2026-12-01',
        });
        app = await fx.reopen();
        expect(await app.db.getVersion(), AppSchema.current.version);
        expect(await count(app.db, 'users'), 1);
        for (final t in ['favorit', 'ulasan', 'barang']) {
          expect(DbTables.has(t), isTrue, reason: t);
          expect(await count(app.db, t), 0, reason: t);
        }
      },
    );

    test('seed A5/A6 satu kali dan tidak kembali setelah dihapus', () async {
      app = await fx.open();
      expect(await count(app.db, 'ulasan'), 12);
      expect(await count(app.db, 'favorit'), 3);
      expect(await count(app.db, 'barang'), 14);
      await app.db.delete('ulasan');
      app = await fx.reopen();
      expect(await count(app.db, 'ulasan'), 0);
      expect(await count(app.db, 'barang'), 14);
    });
  });

  group('layanan', () {
    setUp(() async => app = await fx.open());

    test('detail memetakan data R2/R3 dan menolak kos nonpublik', () async {
      final repo = KosDetailRepository(() => AppDatabase.instance.kos);
      Future<dynamic> detail(int id) =>
          repo.publicDetail(id, start: '2026-12-23', end: '2027-01-23');
      final teduh = await detail(await kos('Kos Teduh'));
      expect(teduh.ownerNama, 'Rani Ayu');
      expect(teduh.kos.ownerId, await user('rani'));
      expect(teduh.totalRooms, 5);
      expect(teduh.emptyRooms, isNotEmpty);
      expect(teduh.ratingAvg, 4.5);
      expect(teduh.reviewCount, 4);
      expect(await detail(await kos('Kos Pesisir')), isNull);
      expect(await detail(99999), isNull);
    });

    test(
      'rating pencarian mengikuti ulasan; favorit memuat kos nonpublik',
      () async {
        final social = ConnectedServices.fromDatabase(app).social!;
        final nadia = await user('nadia');
        final teduh = await kos('Kos Teduh');
        await social.reviews.save(nadia, teduh, 1, 'Berubah pikiran.');
        final rows = await app.kos.searchable();
        expect(rows.firstWhere((l) => l.kos.id == teduh).ratingAvg, 3.5);

        final pesisir = await kos('Kos Pesisir');
        await social.favorites.toggle(nadia, pesisir);
        final saved = await social.saved(nadia);
        expect(saved.map((l) => l.kos.id).toSet(), {teduh, pesisir});
        expect(saved.firstWhere((l) => l.kos.id == pesisir).isPublic, isFalse);
      },
    );

    test('hapus akun melepas relasi tanpa menghapus hunian/barang/uang', () async {
      final admin = await user('admin');
      final alya = await user('alya');
      final services = ConnectedServices.fromDatabase(app);
      final bayar = await count(app.db, 'pembayaran');
      await services.adminUsers!.deleteUser(admin, alya);
      expect(await count(app.db, 'users', 'id = $alya'), 0);
      expect(await count(app.db, 'favorit', 'user_id = $alya'), 0);
      expect(await count(app.db, 'barang'), 14);
      expect(await count(app.db, 'pembayaran'), bayar);
      expect(
        await count(
          app.db,
          'penghuni',
          "nama = 'Alya Putri' AND user_id IS NULL AND tanggal_keluar IS NULL",
        ),
        1,
      );
    });
  });

  group('wiring main()', () {
    setUp(() async => app = await fx.open());

    Future<void> open(WidgetTester tester, String name) async {
      final userId = await tester.runAsync(() => user(name));
      SharedPreferences.setMockInitialValues({SessionStore.key: userId!});
      await tester.pumpWidget(
        koswataApp(mapBuilder: (_, _, _) => const Text('Peta')),
      );
      await settleAdmin(tester);
      await settleAdmin(tester);
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await reachable(tester, finder);
      await tester.tap(finder);
      await settleAdmin(tester);
    }

    testWidgets('pencari: ringkasan Profil dan Barang Saya', (tester) async {
      await open(tester, 'alya');
      await tap(tester, find.text('Profil'));
      expect(find.text('Kos favorit'), findsWidgets);
      expect(find.text('2'), findsOneWidget); // favorit Alya dari seed
      expect(find.text('Ulasanmu'), findsOneWidget);
      expect(find.text('Penghuni aktif'), findsOneWidget);
      expect(find.text('Kamar A5'), findsOneWidget);
      await tap(tester, find.text('Lihat Kos Saya'));
      await tap(tester, find.text('Barang Saya'));
      expect(find.byType(BarangListPage), findsOneWidget);
      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('Rice cooker'), findsNothing); // milik Gede
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('pencari: Favorit membuka detail berisi ulasan', (
      tester,
    ) async {
      await open(tester, 'nadia');
      await tap(tester, find.text('Favorit'));
      expect(find.text('1 kos tersimpan'), findsOneWidget);
      expect(find.byType(KosCard), findsOneWidget);
      tester.widget<KosCard>(find.byType(KosCard)).onOpen();
      await settleAdmin(tester);
      expect(find.byType(DetailKosPage), findsOneWidget);
      expect(find.text('Kos tidak tersedia'), findsNothing);
      final scrollable = find
          .descendant(
            of: find.byType(DetailKosPage),
            matching: find.byType(Scrollable),
          )
          .first;
      // Pengelola (R2) lalu ulasan (A5) berada di bawah layar pertama.
      for (final text in ['Rani Ayu', 'Dari 4 ulasan', 'Nadia · Ulasanmu']) {
        await tester.scrollUntilVisible(
          find.textContaining(text),
          300,
          scrollable: scrollable,
        );
        await settleAdmin(tester);
        expect(find.textContaining(text), findsWidgets);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('admin: tab User dan moderasi ulasan', (tester) async {
      await open(tester, 'admin');
      await tap(tester, find.text('User').last);
      expect(find.text('13 akun terdaftar'), findsOneWidget);
      await tap(tester, find.text('Kos').last);
      await tap(tester, find.widgetWithText(PillButton, 'Lihat detail').first);
      await tap(tester, find.textContaining('Kelola ulasan ('));
      expect(find.text('Kelola ulasan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
