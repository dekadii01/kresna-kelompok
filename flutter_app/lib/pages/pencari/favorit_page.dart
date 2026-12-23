import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../app/social_services.dart';
import '../../app/search_services.dart';
import '../../app/detail_services.dart';
import '../../models/search.dart';

import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kos_cards.dart';

/// Favorit (CRI-6, CRI-7): kos tersimpan milik akun pencari.
class FavoritPage extends StatelessWidget {
  const FavoritPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final g = gutter(context);
    final services = SocialScope.maybeOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(g, 12, g, 32),
      children: [
        Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Favorit', style: T.tabTitle()),
              const SizedBox(height: 4),
              Text('Pilihan yang ingin kamu lihat lagi.', style: T.subtitle()),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (user == null)
          EmptyState(
            large: true,
            icon: 'heart',
            title: 'Simpan dulu,\npilih nanti.',
            message: 'Masuk ke akun pencari agar kos yang kamu suka tersimpan dan siap dipertimbangkan lagi.',
            action: PillButton(
              label: 'Masuk ke akun',
              icon: 'user',
              onPressed: () => promptDetailLogin(
                context,
                message: 'Masuk untuk menyimpan dan melihat kos favoritmu.',
              ),
            ),
            secondary: TextLink(
              label: 'Jelajahi kos dulu',
              onTap: () => state.tab.value = 1,
              color: AppColors.inkMuted,
            ),
          )
        else if (!user.isPencari || !user.isActive)
          const Text('Halaman ini tidak tersedia untuk akunmu.')
        else
          DataLoader<List<SearchListing>>(
            deps: [user.id, services],
            load: () => (services ?? (throw StateError('A5 belum tersedia.')))
                .saved(user.id),
            builder: (context, data) {
              final rows = data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      rows.isEmpty
                          ? 'Belum ada kos tersimpan'
                          : '${rows.length} kos tersimpan',
                      style: T.subtitle(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (rows.isEmpty)
                    EmptyState(
                      large: true,
                      icon: 'heart',
                      title: 'Simpan dulu,\npilih nanti.',
                      message: 'Ketuk hati pada kos yang kamu suka. Semuanya akan terkumpul di sini, siap kamu pertimbangkan lagi.',
                      action: PillButton(
                        label: 'Cari Kos',
                        icon: 'search',
                        onPressed: () => state.tab.value = 1,
                      ),
                    )
                  else ...[
                    for (final l in rows) ...[
                      KosCard(
                        listing: l,
                        saved: true,
                        note: !l.isPublic
                            ? 'Kos sedang tidak tampil di pencarian. Kamu tetap bisa menyimpannya.'
                            : l.emptyRooms.isEmpty
                            ? 'Kamar sedang penuh. Kamu tetap bisa menyimpan kos ini.'
                            : null,
                        onOpen: () => openSearchDetail(context, l.kos.id),
                        onFavorite: () =>
                            toggleSearchFavorite(context, l.kos.id),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 8),
                    PillButton(
                      label: 'Temukan pilihan lain',
                      icon: 'search',
                      variant: PillVariant.secondary,
                      expand: true,
                      onPressed: () => state.tab.value = 1,
                    ),
                  ],
                ],
              );
            },
          ),
      ],
    );
  }
}
