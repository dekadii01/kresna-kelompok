import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/barang_services.dart';
import 'package:temu_kos/app/feature_pages.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/database/barang_dao.dart';
import 'package:temu_kos/main.dart';
import 'package:temu_kos/pages/penghuni/barang_list_page.dart';
import 'package:temu_kos/pages/penghuni/barang_form_page.dart';
import 'package:temu_kos/pages/penghuni/barang_detail_page.dart';
import 'package:temu_kos/widgets/bottom_nav.dart';
import 'package:temu_kos/widgets/common.dart';
import 'package:temu_kos/widgets/form_fields.dart';
import 'package:temu_kos/utils/session.dart';

import '../navigation/navigation_test.dart' show TestSessions, user;
import 'fixture.dart';

class DelayedDao extends BarangDao {
  DelayedDao(BarangDao source) : super(source.db, calendar: source.calendar);
  final gate = Completer<void>();
  int creates = 0;
  @override
  Future<int> create(
    int actorId,
    BarangInput input, {
    int? expectedPenghuniId,
  }) async {
    creates++;
    await gate.future;
    return super.create(actorId, input, expectedPenghuniId: expectedPenghuniId);
  }
}

Future<void> settleBarang(WidgetTester tester) async {
  // FFI IO pada isolate nyata; pompa jam virtual di antara penantian IO.
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (i >= 10 &&
        !tester.binding.hasScheduledFrame &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

Future<void> tapBarang(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      250,
      scrollable: find
          .byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                w.axisDirection == AxisDirection.down &&
                w.physics is! NeverScrollableScrollPhysics,
          )
          .last,
      maxScrolls: 35,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  for (var i = 0; i < 5 && f.hitTestable().evaluate().isEmpty; i++) {
    await tester.drag(
      find
          .byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                w.axisDirection == AxisDirection.down &&
                w.physics is! NeverScrollableScrollPhysics,
          )
          .last,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
  }
  await tester.tap(f);
  await settleBarang(tester);
}

void main() {
  late BarangFixture f;
  late AppState state;
  late TestSessions sessions;
  setUp(() async {
    f = await BarangFixture.create();
    sessions = TestSessions();
    state = AppState(sessions: sessions);
    sessions.users[1] = user(1, 'pencari');
    sessions.users[2] = user(2, 'pencari');
    sessions.users[3] = user(3, 'pencari');
    sessions.users[9] = user(9, 'pemilik');
  });
  tearDown(() async {
    state.dispose();
    await f.dispose();
  });
  Future<void> show(
    WidgetTester tester,
    Widget page, {
    int? actor = 1,
    BarangDao? dao,
    bool missing = false,
  }) async {
    if (actor != null) {
      await tester.runAsync(() => state.signIn(sessions.users[actor]!));
    }
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: BarangScope(
          dao: missing ? null : dao ?? f.dao,
          child: MaterialApp(
            theme: buildTheme(),
            navigatorKey: rootNavigatorKey,
            scaffoldMessengerKey: rootMessengerKey,
            locale: const Locale('id', 'ID'),
            supportedLocales: const [Locale('id', 'ID')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Scaffold(
              body: Builder(
                builder: (ctx) => PillButton(
                  label: 'Buka barang',
                  onPressed: () =>
                      Navigator.of(ctx)
                          .push(MaterialPageRoute<void>(builder: (_) => page)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka barang'));
    await settleBarang(tester);
  }

  Future<void> fill(
    WidgetTester tester, {
    String name = 'Lampu belajar',
    String qty = '2',
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), name);
    final select = find.byType(SelectField<String>);
    await tester.ensureVisible(select);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elektronik'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), qty);
    // Uji binding komponen DateField bersama; picker tanggal A2 diuji tersendiri.
    tester
        .widget<DateField>(find.byType(DateField))
        .onChanged(DateTime(2026, 12, 1));
    await tester.pump();
  }

  testWidgets(
    'tamu dan akun belum tertaut mendapat empty state tanpa form tambah',
    (tester) async {
      await show(tester, const BarangListPage(), actor: null);
      expect(find.text('Barangmu, ruang pribadimu.'), findsOneWidget);
      expect(find.text('Tambah Barang'), findsNothing);
      await tester.runAsync(() => state.signIn(sessions.users[3]!));
      await settleBarang(tester);
      await tester.tap(find.text('Buka barang'));
      await settleBarang(tester);
      expect(find.text('Hubungkan akunmu dulu.'), findsOneWidget);
      expect(find.text('Tambah Barang'), findsNothing);
    },
  );
  testWidgets('role pemilik pada daftar form dan detail langsung ditolak', (
    tester,
  ) async {
    for (final page in [
      const BarangListPage(),
      const BarangFormPage(),
      const BarangDetailPage(barangId: 1),
    ]) {
      await show(tester, page, actor: 9);
      expect(
        find.text(
          'Catatan barang hanya tersedia untuk akun pencari yang terhubung sebagai penghuni aktif.',
        ),
        findsOneWidget,
      );
      expect(find.text('Simpan Barang'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });
  testWidgets(
    'daftar menghitung barang/unit dan kombinasi pencarian kategori kondisi',
    (tester) async {
      await tester.runAsync(() async {
        await f.dao.create(1, item(nama: 'Lampu meja', jumlah: 2));
        await f.dao.create(
          1,
          item(nama: 'Kaos', kategori: 'Pakaian', jumlah: 3, kondisi: 'Rusak'),
        );
      });
      await show(tester, const BarangListPage());
      expect(find.text('2 barang · 5 unit'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'kaos');
      await tester.pumpAndSettle();
      expect(find.text('1 barang · 3 unit ditemukan'), findsOneWidget);
      expect(find.text('Kaos'), findsOneWidget);
      expect(find.text('Lampu meja'), findsNothing);
      await tapBarang(tester, find.text('Baik'));
      expect(find.text('Belum ketemu barangnya.'), findsOneWidget);
      await tapBarang(tester, find.text('Reset filter'));
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pakaian').last);
      await tester.pumpAndSettle();
      expect(find.text('1 barang · 3 unit ditemukan'), findsOneWidget);
    },
  );
  testWidgets(
    'alur daftar tambah detail ubah hapus terhubung ke SQLite dan refresh',
    (tester) async {
      await show(tester, const BarangListPage());
      await tapBarang(tester, find.text('Tambah Barang'));
      expect(find.byType(RoleBottomNav), findsNothing);
      await tapBarang(tester, find.text('Simpan Barang'));
      expect(find.text('Isi nama barang.'), findsOneWidget);
      await fill(tester);
      await tapBarang(tester, find.text('Simpan Barang'));
      expect(find.byType(BarangListPage), findsOneWidget);
      expect(find.text('Lampu belajar'), findsOneWidget);
      await tapBarang(tester, find.text('Lampu belajar'));
      expect(find.byType(BarangDetailPage), findsOneWidget);
      expect(find.text('01 Des 2026'), findsOneWidget);
      await tapBarang(tester, find.text('Ubah Barang'));
      expect(find.text('Lampu belajar'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Lampu baca');
      await tapBarang(tester, find.text('Simpan Perubahan'));
      expect(find.text('Lampu baca'), findsOneWidget);
      await tapBarang(tester, find.text('Hapus'));
      await tapBarang(tester, find.text('Batal'));
      expect((await tester.runAsync(() => f.dao.list(1)))!.length, 1);
      await tapBarang(tester, find.text('Hapus'));
      await tapBarang(tester, find.text('Hapus Barang'));
      expect(find.byType(BarangListPage), findsOneWidget);
      expect(find.text('Belum ada barang tercatat.'), findsOneWidget);
      expect(await tester.runAsync(() => f.dao.list(1)), isEmpty);
    },
  );
  testWidgets('form terbuka setelah checkout ditolak tanpa membuat barang', (
    tester,
  ) async {
    await show(tester, const BarangFormPage());
    await fill(tester);
    await tester.runAsync(
      () => f.auth.db.update('penghuni', {
        'tanggal_keluar': '2026-12-14',
      }, where: 'id = 10'),
    );
    await tapBarang(tester, find.text('Simpan Barang'));
    expect(
      find.text(
        'Catatan barang tersedia setelah akunmu terhubung sebagai penghuni aktif.',
      ),
      findsOneWidget,
    );
    expect(await tester.runAsync(() => f.auth.db.query('barang')), isEmpty);
  });
  testWidgets(
    'pergantian akun membuang daftar lama dan menolak detail ID akun sebelumnya',
    (tester) async {
      final id = await tester.runAsync(
        () => f.dao.create(1, item(nama: 'Rahasia akun pertama')),
      );
      await show(tester, const BarangListPage());
      expect(find.text('Rahasia akun pertama'), findsOneWidget);
      await tester.runAsync(() => state.signIn(sessions.users[2]!));
      await tester.pump();
      expect(find.text('Rahasia akun pertama'), findsNothing);
      await settleBarang(tester);
      await tester.tap(find.text('Buka barang'));
      await settleBarang(tester);
      expect(find.text('Belum ada barang tercatat.'), findsOneWidget);
      await show(tester, BarangDetailPage(barangId: id!), actor: 2);
      expect(
        find.text('Barang ini sudah dihapus atau tidak tersedia untuk akunmu.'),
        findsOneWidget,
      );
      expect(find.text('Rahasia akun pertama'), findsNothing);
    },
  );
  testWidgets(
    'koneksi belum dipasang menampilkan error retry tanpa data palsu',
    (tester) async {
      await show(tester, const BarangListPage(), missing: true);
      expect(
        find.text('Data barang belum dapat dimuat. Coba lagi.'),
        findsOneWidget,
      );
      expect(find.text('Belum ada barang tercatat.'), findsNothing);
    },
  );
  testWidgets('root menerima BarangDao dan tombol Kos Saya membuka daftar A6', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({SessionStore.key: 1});
    await tester.pumpWidget(
      KoswataBootstrapApp(
        openAuth: () async => f.auth.users,
        barangDao: f.dao,
        featureBuilders: {
          AppPage.beranda: (_) => const SizedBox(),
          AppPage.kosSaya: (_) => const BarangEntryButton(),
        },
      ),
    );
    await settleBarang(tester);
    await tester.tap(find.text('Kos Saya'));
    await settleBarang(tester);
    await tester.tap(find.text('Barang Saya'));
    await settleBarang(tester);
    expect(find.byType(BarangListPage), findsOneWidget);
    expect(find.text('Belum ada barang tercatat.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('kirim ganda dicegah selama simpan dan back menunggu transaksi', (
    tester,
  ) async {
    final dao = DelayedDao(f.dao);
    await show(tester, const BarangFormPage(), dao: dao);
    await fill(tester);
    final save = tester.widget<PillButton>(
      find.widgetWithText(PillButton, 'Simpan Barang'),
    );
    save.onPressed!();
    save.onPressed!();
    await tester.pump();
    expect(dao.creates, 1);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(BarangFormPage), findsOneWidget);
    dao.gate.complete();
    await settleBarang(tester);
    expect((await tester.runAsync(() => f.dao.list(1)))!.length, 1);
  });
  testWidgets(
    'daftar detail dan form aman pada teks besar keyboard dan nama panjang',
    (tester) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final id = await tester.runAsync(
        () => f.dao.create(
          1,
          item(
            nama: 'Lampu panjang untuk belajar dan membaca di kamar kos',
            jumlah: 100000,
            kondisi: 'Rusak',
          ),
        ),
      );
      await show(tester, const BarangListPage());
      await tapBarang(
        tester,
        find.text('Lampu panjang untuk belajar dan membaca di kamar kos'),
      );
      expect(find.byType(BarangDetailPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapBarang(tester, find.text('Ubah Barang'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(DateField));
      await tester.pumpAndSettle();
      expect(find.byType(BarangFormPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect((await tester.runAsync(() => f.dao.get(1, id!)))!.jumlah, 100000);
    },
  );
}
