import 'package:flutter/material.dart';

import '../database/barang_dao.dart';
import '../pages/penghuni/barang_list_page.dart';
import '../widgets/common.dart';
import 'app_state.dart';

class BarangScope extends InheritedWidget {
  const BarangScope({super.key, required this.dao, required super.child});
  final BarangDao? dao;
  static BarangDao? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BarangScope>()?.dao;
  static BarangDao read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BarangScope>()?.dao ??
      (throw StateError('BarangDao belum terhubung ke database bersama.'));
  @override
  bool updateShouldNotify(BarangScope oldWidget) =>
      !identical(dao, oldWidget.dao);
}

/// Titik masuk A7/B8. DAO menentukan hak dari relasi hunian aktif, bukan flag UI.
void openBarang(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const BarangListPage()));

/// B8 dapat memakai tombol yang sama pada kartu hunian aktif Kos Saya.
class BarangEntryButton extends StatelessWidget {
  const BarangEntryButton({super.key});
  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    if (user == null || !user.isPencari || !user.isActive) {
      return const SizedBox.shrink();
    }
    return PillButton(
      label: 'Barang Saya',
      icon: 'box',
      variant: PillVariant.secondary,
      expand: true,
      onPressed: () => openBarang(context),
    );
  }
}
