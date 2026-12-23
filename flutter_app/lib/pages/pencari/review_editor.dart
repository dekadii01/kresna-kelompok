import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../app/social_services.dart';
import '../../database/social_access.dart';
import '../../database/ulasan_dao.dart';
import '../../models/detail.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/sheet.dart';

class ReviewEditor extends StatefulWidget {
  const ReviewEditor({
    super.key,
    required this.kos,
    required this.own,
    required this.userId,
  });
  final DetailKos kos;
  final DetailReview? own;
  final int userId;
  @override
  State<ReviewEditor> createState() => _ReviewEditorState();
}

class _ReviewEditorState extends State<ReviewEditor> {
  late int _rating = widget.own?.rating ?? 0;
  late final _comment = TextEditingController(text: widget.own?.komentar ?? '');
  final _form = GlobalKey<FormState>();
  bool _checked = false;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final actor = AppScope.read(context).user;
    if (actor?.id != widget.userId ||
        actor?.isActive != true ||
        actor?.isPencari != true) {
      return;
    }
    _checked = true;
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final created = await SocialScope.read(context).reviews
          .save(widget.userId, widget.kos.id, _rating, _comment.text);
      if (!mounted || AppScope.read(context).user?.id != widget.userId) return;
      AppScope.read(context).bump();
      Navigator.of(context).pop();
      showToast(
        created ? 'Terima kasih sudah berbagi cerita.' : 'Ulasan diperbarui.',
      );
    } on SocialFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Ulasan belum dapat disimpan. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Pesan server dibersihkan dan validasi diperbarui saat isian berubah.
  void _changed() {
    setState(() => _error = null);
    if (_checked) _form.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    final actor = AppScope.of(context).user;
    if (actor?.id != widget.userId ||
        actor?.isActive != true ||
        actor?.isPencari != true ||
        actor?.id == widget.kos.ownerId) {
      return const Text('Ulasan hanya dapat ditulis oleh akun pencari kos.');
    }
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Ulasan untuk '),
                TextSpan(
                  text: widget.kos.nama,
                  style: T.s(13, weight: T.w500, color: Colors.black),
                ),
                const TextSpan(text: '. Satu akun, satu ulasan per kos.'),
              ],
            ),
            style: T.s(13, color: AppColors.inkMuted, height: 24),
          ),
          const SizedBox(height: 16),
          Text(
            'Rating kamu',
            style: T.s(12, weight: T.w500, color: Colors.black),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var v = 1; v <= 5; v++)
                Semantics(
                  button: true,
                  selected: v == _rating,
                  label: '$v bintang',
                  excludeSemantics: true,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _busy
                        ? null
                        : () {
                            _rating = v;
                            _changed();
                          },
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: AppIcon(
                          'star',
                          size: 28,
                          filled: true,
                          color: v <= _rating
                              ? AppColors.inkStrong
                              : const Color(0xFFCECECE),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Ceritakan pengalamanmu',
            style: T.s(12, weight: T.w500, color: Colors.black),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _comment,
            enabled: !_busy,
            minLines: 4,
            maxLines: 6,
            maxLength: 600,
            style: T.s(13, color: AppColors.ink, height: 24),
            decoration: fieldDecoration(
              hint: 'Apa yang kamu suka atau perlu diketahui pencari lain?',
            ),
            validator: (v) => ReviewRules.validate(_rating, v ?? ''),
            onChanged: (_) => _changed(),
          ),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: T.s(12, color: Colors.black, height: 20),
              ),
            ),
          const SizedBox(height: 16),
          PillButton(
            label: widget.own != null ? 'Simpan perubahan' : 'Simpan ulasan',
            expand: true,
            loading: _busy,
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}
