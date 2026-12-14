import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/app/motion.dart';
import 'package:temu_kos/app/theme.dart';
import 'package:temu_kos/widgets/common.dart';
import 'package:temu_kos/widgets/form_fields.dart';
import 'package:temu_kos/widgets/sheet.dart';

Widget host(Widget child, {bool reduced = false}) => MaterialApp(
  theme: buildTheme(),
  locale: const Locale('id', 'ID'),
  supportedLocales: const [Locale('id', 'ID')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, content) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
    child: content!,
  ),
  home: Scaffold(
    body: SafeArea(child: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('tanggal memakai batas caller dan mengembalikan pilihan', (
    tester,
  ) async {
    DateTime? selected;
    await tester.pumpWidget(
      host(
        DateField(
          label: 'Tanggal masuk',
          value: DateTime(2026, 12, 14),
          firstDate: DateTime(2026, 12, 14),
          lastDate: DateTime(2026, 12, 31),
          onChanged: (v) => selected = v,
        ),
      ),
    );
    expect(find.text('14 Des 2026'), findsOneWidget);
    await tester.tap(find.text('14 Des 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2026, 12, 14));
    expect(tester.takeException(), isNull);
  });
  testWidgets('tombol loading/disabled mencegah pengiriman ganda', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      host(
        PillButton(label: 'Simpan', loading: true, onPressed: () => calls++),
      ),
    );
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(calls, 0);
    await tester.pumpWidget(
      host(PillButton(label: 'Simpan', onPressed: () => calls++)),
    );
    await tester.tap(find.text('Simpan'));
    expect(calls, 1);
  });

  testWidgets('field menampilkan validasi inline', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      host(
        Form(
          key: form,
          child: AppTextField(
            controller: controller,
            label: 'Nama',
            validator: (v) =>
                v == null || v.isEmpty ? 'Nama wajib diisi.' : null,
          ),
        ),
      ),
    );
    expect(form.currentState!.validate(), false);
    await tester.pump();
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Made');
    expect(form.currentState!.validate(), true);
  });

  testWidgets('sheet pilihan mengembalikan pilihan dan konfirmasi batal aman', (
    tester,
  ) async {
    String? selected;
    bool? confirmed;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => Column(
            children: [
              SelectField<String>(
                label: 'Jenis',
                value: null,
                options: const [SelectOption('putri', 'Putri')],
                onChanged: (v) => selected = v,
              ),
              PillButton(
                label: 'Hapus',
                onPressed: () async {
                  confirmed = await showConfirmSheet(
                    context,
                    title: 'Hapus data?',
                    object: const Text('Objek uji'),
                    message: 'Konfirmasi tindakan.',
                    confirmLabel: 'Ya, hapus',
                  );
                },
              ),
            ],
          ),
        ),
        reduced: true,
      ),
    );
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Putri'));
    await tester.pumpAndSettle();
    expect(selected, 'putri');
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(confirmed, false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('layar sempit, teks besar dan keyboard tidak overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2),
            viewInsets: EdgeInsets.only(bottom: 260),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: Builder(
              builder: (context) {
                expect(motionDuration(context), Duration.zero);
                return const AppSheet(
                  title: 'Informasi tempat tinggal yang cukup panjang',
                  child: EmptyState(
                    icon: 'home',
                    title: 'Belum ada data',
                    message: 'Coba lagi nanti.',
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
