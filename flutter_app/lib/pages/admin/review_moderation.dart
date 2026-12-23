import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/social_services.dart';
import '../../app/theme.dart';
import '../../models/detail.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/sheet.dart';
import '../../utils/formatters.dart';

/// R6 memasang tombol pembuka pada Kelola Kos, tanpa mengubah shell admin.
Future<void> showReviewModeration(
  BuildContext context,
  int kosId,
  String name,
) => showAppSheet<void>(
  context,
  title: 'Kelola ulasan',
  builder: (_) => ReviewModeration(kosId: kosId, kosName: name),
);

class ReviewModeration extends StatefulWidget {
  const ReviewModeration({
    super.key,
    required this.kosId,
    required this.kosName,
  });
  final int kosId;
  final String kosName;
  @override
  State<ReviewModeration> createState() => _ReviewModerationState();
}

class _ReviewModerationState extends State<ReviewModeration> {
  bool _busy = false;
  String? _error;
  Future<void> _delete(DetailReview review) async {
    if (_busy) return;
    final state = AppScope.read(context);
    final actor = state.user;
    if (actor?.isAdmin != true || actor?.isActive != true) return;
    setState(() => _busy = true);
    try {
      final ok = await showConfirmSheet(
        context,
        title: 'Hapus ulasan?',
        object: SheetObjectCard(
          title: '${review.userNama} · ${review.rating}/5',
          subtitle: review.komentar,
        ),
        message: 'Ulasan akan dihapus dari kos ini dan perhitungan rating diperbarui. Tindakan ini tidak dapat dibatalkan.',
        confirmLabel: 'Hapus Ulasan',
      );
      if (!ok || !mounted || state.user?.id != actor!.id) return;
      await SocialScope.read(context).reviews.adminDelete(actor.id, review.id);
      if (mounted && state.user?.id == actor.id) {
        state.bump();
        showToast('Ulasan dihapus dan rating diperbarui.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Ulasan belum dapat dihapus. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actor = AppScope.of(context).user;
    final services = SocialScope.maybeOf(context);
    if (actor?.isAdmin != true || actor?.isActive != true) {
      return const Text('Halaman ini tidak tersedia untuk akunmu.');
    }
    return DataLoader<List<DetailReview>>(
      deps: [actor!.id, widget.kosId, services],
      load: () => (services ?? (throw StateError('A5 belum tersedia.'))).reviews
          .forAdmin(actor.id, widget.kosId),
      builder: (_, reviews) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${widget.kosName} · ${reviews.length} ulasan',
            style: T.s(13, color: AppColors.inkMuted, height: 24),
          ),
          const SizedBox(height: 16),
          if (_error != null) Text(_error!, semanticsLabel: _error),
          if (reviews.isEmpty)
            const EmptyState(
              icon: 'star',
              title: 'Belum ada ulasan.',
              message: 'Ulasan kos ini akan muncul di sini.',
            ),
          for (final review in reviews)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${review.userNama} · ${review.rating}/5',
                    style: T.s(14, weight: T.w600),
                  ),
                  Text(
                    Fmt.date(review.dibuatPada),
                    style: T.s(10, color: AppColors.subtle),
                  ),
                  const SizedBox(height: 12),
                  Text(review.komentar, style: T.s(13, height: 24)),
                  TextLink(
                    label: 'Hapus ulasan',
                    onTap: () {
                      if (!_busy) _delete(review);
                    },
                  ),
                ],
              ),
            ),
          PillButton(
            label: 'Kembali ke detail kos',
            variant: PillVariant.secondary,
            expand: true,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
