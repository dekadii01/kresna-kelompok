import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../models/kos.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/sheet.dart';

/// Komponen bersama halaman pemilik (R2–R4; dapat dipakai B3).
///
/// Diadaptasi dari `referensi/.../pages/pemilik/owner_common.dart` dan
/// `KosPicker` pada `referensi/.../widgets/form_fields.dart`. KosPicker
/// diletakkan di sini (bukan di widgets A2) karena hanya dipakai halaman
/// pemilik dan `_OptionList` A2 bersifat privat.

/// Pilihan kos milik pemilik untuk pemilih kos di daftar.
List<SelectOption<int?>> kosFilterOptions(List<OwnedKos> kos) => [
  const SelectOption<int?>(null, 'Semua kos'),
  for (final k in kos) SelectOption<int?>(k.kos.id, k.kos.nama),
];

/// Tombol kembali halaman pemilik: tab → Dashboard, halaman di-push → pop.
VoidCallback ownerBack(BuildContext context, bool asTab) => asTab
    ? () => AppScope.read(context).goTab(0)
    : () => Navigator.of(context).maybePop();

/// Empty state "Kos tidak tersedia" untuk filter kos yang bukan milik akun.
class KosUnavailable extends StatelessWidget {
  const KosUnavailable({
    super.key,
    this.message = 'Pilih kos yang kamu kelola untuk melihat datanya.',
  });
  final String message;
  @override
  Widget build(BuildContext context) => EmptyState(
    icon: 'house',
    title: 'Kos tidak tersedia.',
    message: message,
    action: PillButton(
      label: 'Kembali',
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// Pemilih kos bergaya referensi (ikon rumah, permukaan abu, radius 20).
class KosPicker extends StatelessWidget {
  const KosPicker({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label = 'Kos yang dikelola',
  });
  final List<SelectOption<int?>> options;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    var current = 'Semua kos';
    for (final o in options) {
      if (o.value == value) current = o.label;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: T.s(12, weight: T.w500)),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: '$label: $current',
          excludeSemantics: true,
          child: Material(
            color: AppColors.muted,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () async {
                final picked = await showAppSheet<SelectOption<int?>>(
                  context,
                  title: 'Pilih kos',
                  builder: (ctx) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final o in options)
                        _KosOption(
                          option: o,
                          selected: o.value == value,
                          onTap: () => Navigator.of(ctx).pop(o),
                        ),
                    ],
                  ),
                );
                if (picked != null) onChanged(picked.value);
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const AppIcon(
                        'house',
                        size: 20,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(current, style: T.s(13))),
                      const AppIcon(
                        'chevron',
                        size: 16,
                        color: AppColors.subtle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KosOption extends StatelessWidget {
  const _KosOption({
    required this.option,
    required this.selected,
    required this.onTap,
  });
  final SelectOption<int?> option;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: option.label,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                style: T.s(
                  14,
                  weight: selected ? T.w500 : FontWeight.w400,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (selected)
              const AppIcon('check', size: 18, color: AppColors.inkStrong),
          ],
        ),
      ),
    ),
  );
}
