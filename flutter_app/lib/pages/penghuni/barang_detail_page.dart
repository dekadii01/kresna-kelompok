import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../app/barang_services.dart';
import 'barang_support.dart';

import '../../models/barang.dart';
import '../../database/barang_dao.dart';
import '../../utils/formatters.dart';

import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/sheet.dart';
import 'barang_form_page.dart';

/// Detail Barang (BRG-4): seluruh data + tombol ubah dan hapus.
class BarangDetailPage extends StatefulWidget {
  const BarangDetailPage({super.key, required this.barangId});
  final int barangId;
  @override
  State<BarangDetailPage> createState() => _BarangDetailPageState();
}

class _BarangDetailPageState extends State<BarangDetailPage> {
  bool _deleting = false;

  Future<void> _delete(BuildContext context, int userId, Barang b) async {
    if (_deleting) return;
    final state = AppScope.read(context);
    setState(() => _deleting = true);
    try {
      final ok = await showConfirmSheet(
        context,
        title: 'Hapus barang?',
        object: SheetObjectCard(
          icon: Barang.iconFor(b.kategori),
          title: b.nama,
          subtitle: '${b.kategori} · ${b.jumlah} unit',
        ),
        message: 'Barang akan dihapus dari catatanmu. Tindakan ini tidak dapat dibatalkan.',
        confirmLabel: 'Hapus Barang',
      );
      if (!ok ||
          !context.mounted ||
          AppScope.read(context).user?.id != userId) {
        return;
      }
      await BarangScope.read(context).delete(userId, b.id);
      if (state.user?.id == userId) state.bump();
      if (context.mounted && state.user?.id == userId) {
        Navigator.of(context).pop();
        showToast('Barang berhasil dihapus.');
      }
    } on BarangFailure catch (e) {
      showToast(e.message);
    } catch (_) {
      showToast('Barang belum dapat dihapus. Coba lagi.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    final g = gutter(context);
    if (user == null || !user.isPencari || !user.isActive) {
      return const BarangAccessPage(title: 'Detail Barang');
    }
    return DataLoader<(Barang, BarangResidence?)>(
      deps: [widget.barangId, user.id, BarangScope.maybeOf(context)],
      load: () async {
        final data = await BarangScope.read(context)
            .editor(user.id, widget.barangId);
        if (data.$1 == null || data.$2 == null) {
          throw const BarangDenied(
            'Catatan barang hanya tersedia untuk penghuni aktif.',
          );
        }
        return (data.$2!, data.$1);
      },
      loading: const Scaffold(body: LoadingView()),
      errorBuilder: (context, error, retry) =>
          BarangErrorPage(title: 'Detail Barang', error: error, retry: retry),
      builder: (context, data) {
        final b = data.$1;
        final t = data.$2;
        final rusak = b.kondisi == 'Rusak';
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 32),
              children: [
                PageHeader(
                  title: 'Detail Barang',
                  backLabel: 'Kembali ke daftar barang',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: g),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.muted,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconTile(
                              icon: Barang.iconFor(b.kategori),
                              size: 64,
                              radius: 22,
                              iconSize: 32,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              b.kategori,
                              style: T.s(
                                12,
                                color: AppColors.inkMuted,
                                height: 20,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              b.nama,
                              style: T.s(
                                28,
                                weight: T.w500,
                                height: 36,
                                spacing: -.8,
                              ),
                            ),
                            const SizedBox(height: 24),
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Jumlah barang',
                                          style: T.s(
                                            11,
                                            color: AppColors.inkMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: '${b.jumlah} ',
                                                  style: T.s(
                                                    30,
                                                    weight: T.w500,
                                                    height: 40,
                                                    spacing: -1,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: 'unit',
                                                  style: T.s(
                                                    12,
                                                    color: AppColors.inkMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const VerticalDivider(
                                    width: 1,
                                    color: AppColors.borderAction,
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Kondisi',
                                          style: T.s(
                                            11,
                                            color: AppColors.inkMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              99,
                                            ),
                                            border: Border.all(
                                              color: rusak
                                                  ? const Color(0xFFA9A9A9)
                                                  : Colors.transparent,
                                            ),
                                          ),
                                          child: Wrap(
                                            alignment: WrapAlignment.center,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              if (!rusak) ...[
                                                const AppIcon(
                                                  'check',
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 6),
                                              ],
                                              Text(b.kondisi, style: T.s(12)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Tentang barang ini',
                        style: T.s(19, weight: T.w600, spacing: -.4),
                      ),
                      const SizedBox(height: 8),
                      _row(
                        'Tanggal beli',
                        Text(
                          Fmt.date(b.tanggalBeli),
                          textAlign: TextAlign.right,
                          style: T.s(13, height: 24),
                        ),
                      ),
                      const Divider(),
                      _row(
                        'Tempat tinggal',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(t?.kosNama ?? '-', style: T.s(13, height: 24)),
                            Text(
                              'Kamar ${t?.kamarNomor ?? '-'}',
                              style: T.s(11, color: AppColors.subtle),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppIcon(
                              'box',
                              size: 20,
                              color: AppColors.inkMuted,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Catatan barang pribadimu. Perbarui jika jumlah atau kondisinya berubah.',
                                style: T.s(
                                  12,
                                  color: AppColors.inkMuted,
                                  height: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: FooterBar(
            children: [
              PillButton(
                label: 'Hapus',
                variant: PillVariant.secondary,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                onPressed: _deleting
                    ? null
                    : () => _delete(context, user.id, b),
              ),
              Expanded(
                child: PillButton(
                  label: 'Ubah Barang',
                  icon: 'pencil',
                  expand: true,
                  onPressed: _deleting
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BarangFormPage(barangId: b.id),
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: InfoRow(label: label, value: '', valueWidget: value, fontSize: 13),
  );
}
