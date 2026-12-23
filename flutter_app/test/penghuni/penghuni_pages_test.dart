import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/feature_pages.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/pemilik/penghuni_form_page.dart';
import 'package:temu_kos/pages/pemilik/penghuni_list_page.dart';
import 'package:temu_kos/widgets/common.dart';

import '../database/fixture.dart';

/// Alur UI R4 pada SQLite sungguhan (hari ini 2026-12-23 WITA).
void main() {
  late DbFixture fx;
  late Map<String, int> users;

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async {
    fx = await DbFixture.create();
    final app = await fx.open();
    users = {
      for (final r in await app.db.query('users', columns: ['id', 'email']))
        r['email'] as String: r['id'] as int,
    };
  });
  tearDown(() => fx.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 25; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('tab Penghuni: ringkasan, filter, check-out, validasi form', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'temukos.session.user_id': users['rani@temukos.id']!,
    });
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () async => AppDatabase.instance.users,
        featureBuilders: {
          AppPage.penghuni: (_) => const PenghuniListPage(asTab: true),
        },
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Penghuni').last);
    await settle(tester);
    expect(find.text('Daftar Penghuni'), findsOneWidget);
    expect(find.text('1 penghuni sudah keluar'), findsOneWidget);
    expect(find.text('5 penghuni aktif'), findsOneWidget);

    await tap(tester, find.widgetWithText(ChoicePill, 'Sudah Keluar'));
    expect(find.text('1 penghuni sudah keluar'), findsWidgets);
    expect(find.text('Bima Pratama'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoicePill, 'Aktif'));

    // Check-out penghuni pertama (Alya Putri, urut nama) lewat sheet.
    await tap(tester, find.widgetWithText(PillButton, 'Penghuni Keluar').first);
    expect(find.text('Konfirmasi Keluar'), findsOneWidget);
    await tap(tester, find.text('Konfirmasi Keluar'));
    expect(find.text('4 penghuni aktif'), findsOneWidget);
    await tester.runAsync(() async {
      final row = (await AppDatabase.instance.db.query(
        'penghuni',
        where: "nama = 'Alya Putri'",
      )).single;
      expect(row['tanggal_keluar'], '2026-12-23');
    });

    // Form tambah: validasi inline tanpa menyimpan.
    await tap(tester, find.text('Tambah Penghuni'));
    expect(find.byType(PenghuniFormPage), findsOneWidget);
    await tester.tap(find.text('Simpan Penghuni'));
    await tester.pump();
    expect(
      find.text('Isi nama lengkap, maksimal 80 karakter.'),
      findsOneWidget,
    );
    expect(find.text('Nomor HP wajib diisi.'), findsOneWidget);
    await tester.runAsync(() async {
      expect(await count(AppDatabase.instance.db, 'penghuni'), 12);
    });

    // Penautan akun: cari lewat email lengkap lalu konfirmasi, tanpa daftar.
    final email = find.widgetWithText(
      TextFormField,
      'Minta email yang dipakai penghuni',
    );
    await tester.ensureVisible(email);
    await tester.enterText(email, 'tidakada@temukos.id');
    await tap(tester, find.text('Cari akun'));
    expect(find.textContaining('Tidak ada akun pencari aktif'), findsOneWidget);
    await tester.enterText(email, 'nadia@temukos.id');
    await tap(tester, find.text('Cari akun'));
    expect(find.text('Hubungkan akun ini?'), findsOneWidget);
    await tap(tester, find.text('Ya, hubungkan'));
    expect(find.text('nadia@temukos.id'), findsOneWidget);
    await tap(tester, find.text('Lepas'));
    expect(find.text('nadia@temukos.id'), findsNothing);
    expect(find.text('Cari akun'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
