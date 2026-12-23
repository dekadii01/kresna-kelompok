import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/search_services.dart';
import '../../app/social_services.dart';
import '../../app/theme.dart';
import '../../database/app_database.dart';
import '../../models/detail.dart';
import '../../models/penghuni.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kos_image.dart';
import '../../widgets/sheet.dart';

class _Data {
  const _Data(this.favorites, this.reviews, this.kosNames, this.tenancy);
  final int favorites;
  final List<DetailReview> reviews;
  final Map<int, String> kosNames;
  final TenancyDetail? tenancy;
}

/// Isi `pencariSummary` Profil A7: jumlah favorit/ulasan (A5) dan hunian
/// aktif (R4). Diadaptasi dari `_PencariSummary` pada profil referensi.
class RingkasanProfilPencari extends StatelessWidget {
  const RingkasanProfilPencari({super.key});

  Future<_Data> _load(SocialServices social, int userId) async {
    final favorites = await social.favorites.kosIds(userId);
    final reviews = await social.reviews.mine(userId);
    final ids = {for (final r in reviews) r.kosId};
    final listings = ids.isEmpty || social.listings == null
        ? const []
        : await social.listings!(ids);
    return _Data(favorites.length, reviews, {
      for (final l in listings) l.kos.id: l.kos.nama,
    }, await AppDatabase.instance.penghuni.tenancyDetail(userId));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final social = SocialScope.maybeOf(context);
    if (user == null || !user.isPencari || social == null) {
      return const SizedBox.shrink();
    }
    return DataLoader<_Data>(
      deps: [user.id, social],
      load: () => _load(social, user.id),
      loading: const LoadingView(height: 120),
      builder: (context, data) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _CountTile(
                  icon: 'heart',
                  value: data.favorites,
                  label: 'Kos favorit',
                  onTap: () => state.goTab(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CountTile(
                  icon: 'star',
                  value: data.reviews.length,
                  label: 'Ulasanmu',
                  onTap: () => _myReviews(context, data),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _residence(context, data.tenancy),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _residence(BuildContext context, TenancyDetail? t) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(child: SectionTitle('Tempat pulangmu')),
          if (t != null)
            const SoftBadge(
              'Penghuni aktif',
              background: AppColors.placeholder,
              color: AppColors.secondary,
            ),
        ],
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(23),
        ),
        child: t == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Belum terhubung ke kos',
                    style: T.s(14, weight: T.w500, height: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sudah menjadi penghuni? Minta pemilik kos menghubungkan '
                    'akunmu agar informasi tempat tinggal muncul di sini.',
                    style: T.s(12, color: AppColors.inkMuted, height: 24),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: 64,
                          height: 76,
                          child: KosImage(path: t.kos.fotoPath),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.kos.nama,
                              style: T.s(16, weight: T.w600, height: 24),
                            ),
                            Text(
                              t.kos.locationLabel,
                              style: T.s(
                                12,
                                color: AppColors.inkMuted,
                                height: 20,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kamar ${t.kamar.nomor}',
                              style: T.s(12, weight: T.w500, height: 20),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InfoRow(
                    label: 'Mulai tinggal',
                    value: Fmt.date(t.penghuni.tanggalMasuk),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    label: 'Lihat Kos Saya',
                    icon: 'house',
                    variant: PillVariant.secondary,
                    expand: true,
                    onPressed: () => AppScope.read(context).goTab(2),
                  ),
                ],
              ),
      ),
    ],
  );

  void _myReviews(BuildContext context, _Data data) => showAppSheet<void>(
    context,
    title: 'Cerita yang kamu bagikan',
    builder: (ctx) => data.reviews.isEmpty
        ? EmptyState(
            icon: 'star',
            title: 'Belum ada cerita',
            message:
                'Setelah mengenal kosnya, kamu bisa berbagi pengalaman lewat '
                'halaman detail.',
            action: PillButton(
              label: 'Cari Kos',
              onPressed: () {
                Navigator.of(ctx).pop();
                AppScope.read(context).goTab(1);
              },
            ),
          )
        : Column(
            children: [
              for (final r in data.reviews)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: AppColors.muted,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        openSearchDetail(context, r.kosId);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    data.kosNames[r.kosId] ?? 'Kos',
                                    style: T.s(14, weight: T.w600),
                                  ),
                                ),
                                const AppIcon('star', size: 12, filled: true),
                                const SizedBox(width: 4),
                                Text('${r.rating}', style: T.s(12)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(r.komentar, style: T.body()),
                            const SizedBox(height: 12),
                            Text(
                              'Buka detail untuk mengubah ulasan',
                              style: T.s(11, color: AppColors.subtle),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
  );
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });
  final String icon, label;
  final int value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: AppColors.borderCard),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            AppIcon(icon, color: AppColors.inkMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$value',
                    style: T.s(23, weight: T.w500, height: 28, spacing: -.8),
                  ),
                  Text(
                    label,
                    style: T.s(11, color: AppColors.subtle, height: 20),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
