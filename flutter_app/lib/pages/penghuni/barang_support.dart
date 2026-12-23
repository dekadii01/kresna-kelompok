import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/barang_dao.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';

Widget barangLoadError(BuildContext context, Object error, VoidCallback retry) {
  if (error is BarangDenied) {
    return EmptyState(
      icon: 'box',
      title: 'Barang tidak tersedia.',
      message: error.message,
    );
  }
  return ErrorView(
    message: 'Data barang belum dapat dimuat. Coba lagi.',
    onRetry: retry,
  );
}

class BarangErrorPage extends StatelessWidget {
  const BarangErrorPage({
    super.key,
    required this.title,
    required this.error,
    required this.retry,
  });
  final String title;
  final Object error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: ListView(
        children: [
          PageHeader(
            title: title,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter(context)),
            child: barangLoadError(context, error, retry),
          ),
        ],
      ),
    ),
  );
}

class BarangAccessPage extends StatelessWidget {
  const BarangAccessPage({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: ListView(
        children: [
          PageHeader(
            title: title,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter(context)),
            child: EmptyState(
              icon: 'box',
              title: 'Barangmu, ruang pribadimu.',
              message: 'Catatan barang hanya tersedia untuk akun pencari yang terhubung sebagai penghuni aktif.',
              action: PillButton(
                label: 'Lihat Kos Saya',
                onPressed: () => AppScope.read(context).goTab(2),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
