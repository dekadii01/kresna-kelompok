import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/search_services.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/penghuni/barang_list_page.dart';
import 'package:temu_kos/pages/shared/deposit_page.dart';
import 'package:temu_kos/pages/shared/tagihan_page.dart';
import 'package:temu_kos/utils/session.dart';
import 'package:temu_kos/widgets/common.dart';

import '../database/fixture.dart';
import '../support/settle.dart';

/// Alur sewa lewat layar sungguhan (wiring `main()`), ukuran HP 390×844:
/// ajukan → konfirmasi → check-in → bayar → ajukan keluar → check-out.
void main() {
  late DbFixture fx;
  late AppDatabase app;

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async {
    fx = await DbFixture.create(); // 2026-12-23 WITA
    app = await fx.open();
  });
  tearDown(() => fx.dispose());

  Future<int> user(String name) async =>
      (await app.db.query(
            'users',
            where: 'email = ?',
            whereArgs: ['$name@temukos.id'],
          )).single['id']
          as int;

  Future<void> open(WidgetTester tester, String name) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    final id = await tester.runAsync(() => user(name));
    SharedPreferences.setMockInitialValues({SessionStore.key: id!});
    await tester.pumpWidget(
      koswataApp(mapBuilder: (_, _, _) => const Text('Peta')),
    );
    await settleDb(tester);
    await settleDb(tester);
  }

  /// Menggulir [ListView] halaman/sheet teratas sampai [finder] terlihat.
  Future<void> show(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 120 && finder.evaluate().isEmpty; i++) {
      // Data SQLite bisa datang terlambat saat mesin sibuk.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (i < 10 || finder.evaluate().isNotEmpty) continue;
      final list = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .hitTestable();
      if (list.evaluate().isEmpty) continue;
      // Turun sampai habis, lalu naik lagi bila datanya sudah terlewati.
      await tester.drag(list.last, Offset(0, i < 65 ? -240 : 240));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.ensureVisible(finder.first);
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await show(tester, finder);
    await reachable(tester, finder);
    await tester.tap(finder.hitTestable().first);
    await settleDb(tester);
  }

  Finder button(String label) => find.widgetWithText(PillButton, label);
  Future<void> press(WidgetTester tester, String label) =>
      tap(tester, button(label));

  /// Menekan tombol lalu memastikan pesan singkat [toast] sempat tampil.
  Future<void> pressToast(
    WidgetTester tester,
    String label,
    String toast,
  ) async {
    await show(tester, button(label));
    await reachable(tester, button(label).last);
    await tester.tap(button(label).hitTestable().last);
    for (var i = 0; i < 100 && find.text(toast).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(toast), findsWidgets);
    // Toast hilang dulu agar tidak menutupi tombol berikutnya.
    await tester.pump(const Duration(seconds: 3));
    await settleDb(tester);
  }

  Future<void> tab(WidgetTester tester, String label) =>
      tap(tester, find.text(label).last);

  Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.textContaining(label, findRichText: true),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'AppTextField',
      ),
    ),
    matching: find.byType(EditableText),
  );

  testWidgets('pencari mengajukan sampai check-out aktual', (tester) async {
    // 1. Dimas mengajukan kamar A3 dari Detail Kos.
    await open(tester, 'dimas');
    final teduh = await tester.runAsync(
      () async =>
          (await app.db.query('kos', where: "nama = 'Kos Teduh'")).single['id']
              as int,
    );
    openSearchDetail(tester.element(find.byType(Scaffold).first), teduh!);
    await settleDb(tester);
    await press(tester, 'Ajukan sewa');
    expect(find.textContaining('Kamar A3'), findsWidgets);
    await press(tester, 'Kirim pengajuan');
    expect(find.text('Nomor HP wajib diisi.'), findsOneWidget);
    await tester.enterText(field('Nomor HP'), '0812-3456-7890');
    await tester.enterText(field('Asal'), 'Singaraja');
    await pressToast(
      tester,
      'Kirim pengajuan',
      'Pengajuan terkirim. Pantau statusnya di Kos Saya.',
    );
    // Pengajuan kedua ditahan dengan penjelasan.
    await press(tester, 'Ajukan sewa');
    await press(tester, 'Lihat Kos Saya');
    expect(find.text('Tinggal selangkah lagi.'), findsOneWidget);
    expect(find.text('Menunggu'), findsOneWidget);

    // 2. Rani mengonfirmasi lalu mencatat check-in.
    await open(tester, 'rani');
    expect(find.text('Ruang kelolamu.'), findsOneWidget);
    expect(find.text('3 penghuni belum bayar'), findsOneWidget);
    await tap(tester, find.text('2 pengajuan sewa menunggu'));
    expect(find.text('Dimas Saputra'), findsOneWidget);
    await press(tester, 'Terima');
    await press(tester, 'Konfirmasi reservasi');
    await tap(tester, find.text('Reservasi dikonfirmasi'));
    await press(tester, 'Konfirmasi check-in');
    await pressToast(
      tester,
      'Sudah tiba, check-in',
      'Check-in dicatat dan tagihan sewa dibuat.',
    );
    await tester.pageBack2();
    await settleDb(tester);
    expect(find.text('4 penghuni belum bayar'), findsOneWidget);

    // 3. Rani mencatat pembayaran penuh dari Tagihan.
    await tab(tester, 'Pembayaran');
    expect(find.text('Rp 2.100.000'), findsOneWidget); // Gede + Luh
    await press(tester, 'Lihat tagihan & sisa pembayaran');
    await tap(tester, find.text('Belum lunas'));
    expect(find.text('Dimas Saputra'), findsOneWidget);
    await press(tester, 'Catat pembayaran');
    await pressToast(
      tester,
      'Simpan Pembayaran',
      'Pembayaran berhasil dicatat.',
    );
    expect(find.text('Dimas Saputra'), findsNothing);

    // 4. Dimas melihat hunian, tagihan dan mengajukan keluar.
    await open(tester, 'dimas');
    await tab(tester, 'Kos Saya');
    expect(find.text('Penghuni aktif'), findsOneWidget);
    await press(tester, 'Tagihan & riwayat sewa');
    expect(find.byType(TagihanPage), findsOneWidget);
    expect(find.textContaining('Lunas'), findsOneWidget);
    await press(tester, 'Lihat catatan deposit');
    expect(find.byType(DepositPage), findsOneWidget);
    await tester.pageBack2();
    await settleDb(tester);
    await tester.pageBack2();
    await settleDb(tester);
    await press(tester, 'Perpanjangan & pengajuan keluar');
    await press(tester, 'Ajukan keluar');
    await press(tester, 'Kirim pengajuan keluar');
    expect(find.text('Menunggu keputusan'), findsOneWidget);

    // 5. Rani menyetujui; kamar baru kosong setelah check-out aktual.
    await open(tester, 'rani');
    await tap(tester, find.text('Kelanjutan Sewa'));
    await press(tester, 'Setujui rencana keluar');
    await press(tester, 'Ya, setujui');
    expect(find.text('Menunggu check-out'), findsOneWidget);
    await press(tester, 'Konfirmasi check-out');
    await pressToast(
      tester,
      'Sudah keluar, konfirmasi check-out',
      'Check-out dicatat. Kamar kembali tersedia.',
    );

    // 6. Akses hunian Dimas berakhir, riwayatnya tetap.
    await open(tester, 'dimas');
    await tab(tester, 'Kos Saya');
    expect(find.text('Belum terhubung\nke tempat pulang.'), findsOneWidget);
    expect(find.text('Sudah check-in'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('penghuni: barang dan perpanjangan dari Kos Saya', (
    tester,
  ) async {
    await open(tester, 'alya');
    await tab(tester, 'Kos Saya');
    await tap(tester, find.text('Barang Saya'));
    expect(find.byType(BarangListPage), findsOneWidget);
    await tester.pageBack2();
    await settleDb(tester);
    await press(tester, 'Perpanjangan & pengajuan keluar');
    await press(tester, 'Ajukan perpanjangan');
    expect(find.textContaining('Mulai tambahan: 01 Jan'), findsOneWidget);
    await press(tester, 'Setuju rincian, kirim pengajuan');
    expect(find.text('Menunggu keputusan'), findsOneWidget);
    await press(tester, 'Batalkan pengajuan');
    await tap(tester, button('Batalkan pengajuan').hitTestable().last);
    expect(find.text('Belum ada pengajuan di sini.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pemilik: pembayaran sebagian, ubah dan hapus', (tester) async {
    await open(tester, 'rani');
    await tap(tester, find.text('3 penghuni belum bayar'));
    expect(find.text('Alya Putri'), findsOneWidget);
    await tab(tester, 'Pembayaran');
    await press(tester, 'Catat Pembayaran');
    // Rani punya beberapa kos: pilih kos dan penghuni.
    await tap(tester, find.text('Pilih kos yang dikelola'));
    await tap(tester, find.text('Kos Teduh').hitTestable());
    await tap(tester, find.text('Pilih penghuni'));
    await tap(tester, find.text('Alya Putri · Kamar A5').hitTestable());
    await show(tester, field('Nominal pembayaran'));
    await tester.enterText(field('Nominal pembayaran'), '900001');
    await press(tester, 'Simpan Pembayaran');
    expect(find.textContaining('melebihi'), findsOneWidget);
    await tester.enterText(field('Nominal pembayaran'), '400000');
    await press(tester, 'Simpan Pembayaran');
    await show(tester, find.byType(SearchField));
    await tester.enterText(find.byType(EditableText).first, 'alya');
    await tester.pump();
    await show(tester, find.text('Alya Putri'));
    expect(find.text('Rp 400.000'), findsWidgets);
    await press(tester, 'Hapus');
    await pressToast(tester, 'Hapus Pembayaran', 'Pembayaran dihapus.');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}

extension on WidgetTester {
  /// Kembali satu halaman seperti tombol kembali Android.
  Future<void> pageBack2() => binding.handlePopRoute();
}
