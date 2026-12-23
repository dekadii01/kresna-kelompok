import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/app_database.dart';
import '../../database/app_exception.dart';
import '../../models/admin.dart';
import '../../utils/formatters.dart';
import '../../utils/photo_storage.dart';
import '../../utils/validators.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kos_image.dart';
import '../../widgets/sheet.dart';

/// Moderasi ulasan milik A5, dipasang pada detail kos admin.
typedef ReviewModeration = Future<void> Function(
  BuildContext context,
  AdminKos kos,
);

/// Kelola Kos (R6): semua kos/pemilik/wilayah, status tampil, detail, hapus
/// dengan guard kamar, dan titik pasang moderasi ulasan A5.
///
/// Diadaptasi dari `referensi/.../pages/admin/kelola_kos_page.dart`.
/// Tombol "Kelola ulasan" hanya tampil bila [moderateReviews] dipasok
/// (komponen/operasi moderasi A5 belum di main).
class KelolaKosPage extends StatefulWidget {
  const KelolaKosPage({super.key, this.moderateReviews});
  final ReviewModeration? moderateReviews;
  @override
  State<KelolaKosPage> createState() => _KelolaKosPageState();
}

class _KelolaKosPageState extends State<KelolaKosPage> {
  final _query = TextEditingController();
  String _city = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _reset() {
    _query.clear();
    setState(() => _city = '');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final admin = state.user;
    if (admin == null) return const SizedBox.shrink();
    final g = gutter(context);
    return DataLoader<List<AdminKos>>(
      deps: [admin.id],
      load: () => AppDatabase.instance.admin.listKos(admin.id),
      errorBuilder: (context, error, retry) => SingleChildScrollView(
        child: ErrorView(message: errorMessage(error), onRetry: retry),
      ),
      builder: (context, all) {
        final q = _query.text.trim().toLowerCase();
        final rows = all
            .where(
              (k) =>
                  (_city.isEmpty || k.kos.kota == _city) &&
                  (q.isEmpty ||
                      '${k.kos.nama} ${k.kos.alamat} ${k.kos.kota} ${k.owner}'
                          .toLowerCase()
                          .contains(q)),
            )
            .toList();
        final filtered = q.isNotEmpty || _city.isNotEmpty;
        final owners = all.map((k) => k.kos.ownerId).toSet().length;
        final visible = all.where((k) => k.visible).length;
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            PageHeader(
              title: 'Kelola Kos',
              subtitle: 'Jaga kualitas tempat pulang.',
              backLabel: 'Kembali ke dashboard admin',
              onBack: () => state.goTab(0),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: g),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StatGrid(
                    items: [
                      (all.length, 'Total kos'),
                      (owners, 'Pemilik'),
                      (visible, 'Tampil publik'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SearchField(
                    controller: _query,
                    hint: 'Cari kos, pemilik, atau wilayah…',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    label: 'Filter wilayah kos',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.muted,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _city,
                          isExpanded: true,
                          itemHeight: 48,
                          icon: const AppIcon(
                            'chevron',
                            size: 14,
                            color: AppColors.subtle,
                          ),
                          style: T.s(12, color: AppColors.ink),
                          borderRadius: BorderRadius.circular(17),
                          dropdownColor: Colors.white,
                          items: [
                            const DropdownMenuItem(
                              value: '',
                              child: Text('Semua wilayah Bali'),
                            ),
                            for (final c in Ref.baliRegions)
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (v) => setState(() => _city = v ?? ''),
                        ),
                      ),
                    ),
                  ),
                  ResultBar(
                    text:
                        '${rows.length} kos${filtered ? ' ditemukan' : ' terdaftar'}',
                    onReset: filtered ? _reset : null,
                    resetLabel: 'Reset filter',
                  ),
                  if (rows.isEmpty)
                    EmptyState(
                      icon: filtered ? 'search' : 'house',
                      title: filtered
                          ? 'Kosnya belum ketemu.'
                          : 'Belum ada kos tercatat.',
                      message: filtered
                          ? 'Coba nama kos, pemilik, atau wilayah lainnya.'
                          : 'Kos yang ditambahkan pemilik akan muncul di sini.',
                      action: filtered
                          ? PillButton(
                              label: 'Reset pencarian',
                              height: 44,
                              onPressed: _reset,
                            )
                          : null,
                    )
                  else
                    for (final k in rows) ...[
                      _AdminKosCard(
                        item: k,
                        moderateReviews: widget.moderateReviews,
                      ),
                      const SizedBox(height: 16),
                    ],
                  const FootNote(
                    'Status tampil dihitung dari status pemilik dan kamar kosong.',
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AdminKosCard extends StatelessWidget {
  const _AdminKosCard({required this.item, required this.moderateReviews});
  final AdminKos item;
  final ReviewModeration? moderateReviews;
  @override
  Widget build(BuildContext context) {
    final kos = item.kos;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.border2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1.8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                KosImage(path: kos.fotoPath, semanticLabel: 'Foto ${kos.nama}'),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: SoftBadge(
                    kos.jenis,
                    background: Colors.white.withValues(alpha: .95),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kos.locationLabel,
                  style: T.s(11, color: AppColors.subtle, height: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  kos.nama,
                  style: T.s(21, weight: T.w600, height: 28, spacing: -.6),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const AppIcon('user', size: 14, color: AppColors.secondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.owner,
                        style: T.s(12, color: AppColors.secondary, height: 24),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: Color(0xFFE5E5E5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.totalRooms} kamar · ${item.reviewCount} ulasan',
                        style: T.s(11, color: AppColors.inkMuted),
                      ),
                    ),
                    if (item.ratingAvg == null)
                      Text(
                        'Belum ada rating',
                        style: T.s(11, color: AppColors.inkMuted),
                      )
                    else ...[
                      const AppIcon(
                        'star',
                        size: 14,
                        color: AppColors.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Fmt.ratingShort(item.ratingAvg!),
                        style: T.s(11, color: AppColors.inkMuted),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                StatusBadge(
                  label: item.visibilityReason,
                  strong: item.visible,
                  icon: item.visible ? 'check' : null,
                ),
                const SizedBox(height: 16),
                PillButton(
                  label: 'Lihat detail',
                  icon: 'arrow',
                  variant: PillVariant.secondary,
                  height: 44,
                  fontSize: 12,
                  expand: true,
                  semanticLabel: 'Lihat detail ${kos.nama}',
                  onPressed: () => showAdminKosDetail(
                    context,
                    item,
                    moderateReviews: moderateReviews,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Detail kos admin dengan hapus terjaga dan moderasi ulasan (bila ada).
void showAdminKosDetail(
  BuildContext context,
  AdminKos item, {
  ReviewModeration? moderateReviews,
}) {
  final kos = item.kos;
  showAppSheet<void>(
    context,
    title: 'Detail kos',
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1.8,
            child: KosImage(path: kos.fotoPath),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          kos.nama,
          style: T.s(
            23,
            weight: T.w500,
            color: AppColors.ink,
            height: 32,
            spacing: -.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(kos.alamat, style: T.s(12, color: AppColors.inkMuted, height: 24)),
        const SizedBox(height: 20),
        InfoRow(label: 'Pemilik', value: item.owner),
        const SizedBox(height: 12),
        InfoRow(label: 'Tipe kos', value: kos.jenis),
        const SizedBox(height: 12),
        InfoRow(label: 'Wilayah', value: kos.kota),
        const SizedBox(height: 12),
        InfoRow(
          label: 'Jumlah kamar',
          value: '${item.totalRooms} kamar · ${item.emptyRooms} kosong',
        ),
        const SizedBox(height: 12),
        InfoRow(label: 'Status tampil', value: item.visibilityReason),
        const SizedBox(height: 24),
        if (moderateReviews != null) ...[
          PillButton(
            label: 'Kelola ulasan (${item.reviewCount})',
            icon: 'star',
            expand: true,
            onPressed: () {
              Navigator.of(ctx).pop();
              moderateReviews(context, item);
            },
          ),
          const SizedBox(height: 12),
        ],
        PillButton(
          label: 'Hapus Kos',
          variant: PillVariant.secondary,
          expand: true,
          onPressed: item.totalRooms > 0
              ? null
              : () {
                  Navigator.of(ctx).pop();
                  _deleteKos(context, item);
                },
        ),
        if (item.totalRooms > 0) ...[
          const SizedBox(height: 12),
          Text(
            'Kos masih memiliki ${item.totalRooms} kamar sehingga tidak dapat dihapus.',
            style: T.s(11, color: AppColors.inkMuted, height: 24),
          ),
        ],
      ],
    ),
  );
}

Future<void> _deleteKos(BuildContext context, AdminKos item) async {
  final state = AppScope.read(context);
  final ok = await showConfirmSheet(
    context,
    title: 'Hapus kos?',
    object: SheetObjectCard(
      title: item.kos.nama,
      subtitle: '${item.kos.locationLabel} · Tidak memiliki kamar',
    ),
    message:
        'Kos beserta ulasan dan favoritnya akan dihapus dari platform. '
        'Tindakan ini tidak dapat dibatalkan.',
    confirmLabel: 'Hapus Kos',
  );
  if (!ok) return;
  try {
    final db = AppDatabase.instance;
    final photo = await db.admin.deleteKos(state.user!.id, item.kos.id);
    if (photo != null && await db.kos.photoUsage(photo) == 0) {
      await PhotoStorage.deleteIfOwned(photo);
    }
    state.bump();
    showToast('Kos dihapus.');
  } catch (e) {
    showToast(errorMessage(e));
  }
}
