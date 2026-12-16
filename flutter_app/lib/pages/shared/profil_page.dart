import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/feature_pages.dart';
import '../../app/theme.dart';
import '../../models/user.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/sheet.dart';
import '../auth/register_page.dart';
import '../auth/login_page.dart';

/// Profil semua role (+ logout). Tombol demo lintas role HTML diganti sesi
/// akun sungguhan.
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _loggingOut = false;
  bool _confirming = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final g = gutter(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(g, 12, g, 32),
      children: [
        Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profil', style: T.tabTitle()),
              const SizedBox(height: 4),
              Text('Ruang kecil tentang kamu.', style: T.subtitle()),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (user == null)
          ..._guest(context, state)
        else
          ..._signedIn(context, user),
      ],
    );
  }

  List<Widget> _guest(BuildContext context, AppState state) => [
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.soft2),
            ),
            child: const Center(
              child: AppIcon('user', size: 32, color: AppColors.secondary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Halo, penjelajah.',
            textAlign: TextAlign.center,
            style: T.s(24, weight: T.w500, height: 32, spacing: -.7),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(
              'Masuk untuk menyimpan favorit, menulis ulasan, dan melihat kos yang kamu tempati.',
              textAlign: TextAlign.center,
              style: T.body(),
            ),
          ),
          const SizedBox(height: 24),
          PillButton(
            label: 'Masuk ke akun',
            expand: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LoginPage(pushed: true)),
            ),
          ),
          const SizedBox(height: 12),
          PillButton(
            label: 'Buat akun baru',
            variant: PillVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const RegisterPage())),
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    PillButton(
      label: 'Tetap jelajahi kos',
      variant: PillVariant.secondary,
      expand: true,
      onPressed: () => state.tab.value = 1,
    ),
    const SizedBox(height: 20),
    ..._accountLinks(context),
  ];

  List<Widget> _signedIn(BuildContext context, AppUser user) => [
    Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE9E9E9)),
            ),
            alignment: Alignment.center,
            child: Text(
              Fmt.initials(user.nama),
              style: T.s(
                23,
                weight: T.w500,
                color: const Color(0xFF555555),
                spacing: -.7,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            user.nama,
            style: T.s(25, weight: T.w600, height: 32, spacing: -.8),
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: T.s(13, color: AppColors.inkMuted, height: 24),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.inkStrong,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  Role.label(user.role),
                  style: T.s(
                    11,
                    weight: T.w500,
                    color: Colors.white,
                    height: 16,
                  ),
                ),
              ),
              SoftBadge(
                'Akun aktif',
                background: Colors.transparent,
                color: AppColors.inkMuted,
                border: const Color(0xFFE1E1E1),
              ),
              if (user.isPemilik)
                SoftBadge(
                  'Verifikasi: ${Verification.label(user.statusVerifikasi)}',
                  background: Colors.transparent,
                  color: AppColors.inkMuted,
                  border: const Color(0xFFE1E1E1),
                ),
            ],
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    if (user.isPencari) ...[
      if (FeaturePages.of(context).pencariSummary case final builder?)
        Builder(builder: builder),
      _linkRow(
        'house',
        'Kos Saya dan riwayat',
        () => AppScope.read(context).goTab(2),
      ),
      _linkRow('heart', 'Kos favorit', () => AppScope.read(context).goTab(3)),
    ],
    if (user.isPemilik) OwnerStatusCard(user: user),
    if (user.isAdmin)
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppIcon('shield', size: 20, color: AppColors.inkMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Akun Super Admin dibuat saat database pertama kali disiapkan dan dilindungi dari penonaktifan atau penghapusan.',
                style: T.s(12, color: AppColors.inkMuted, height: 24),
              ),
            ),
          ],
        ),
      ),
    const SizedBox(height: 8),
    ..._accountLinks(context),
    PillButton(
      label: 'Keluar dari akun',
      icon: 'logout',
      variant: PillVariant.secondary,
      expand: true,
      loading: _loggingOut,
      onPressed: _loggingOut || _confirming
          ? null
          : () => _confirmLogout(context),
    ),
    const SizedBox(height: 16),
    Text(
      'Koswata · Versi 0.1\nData tersimpan lokal di perangkat ini.',
      textAlign: TextAlign.center,
      style: T.s(10, color: AppColors.faint, height: 20),
    ),
  ];

  List<Widget> _accountLinks(BuildContext context) => [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Seputar akun'),
          const SizedBox(height: 12),
          _linkRow('chat', 'Bantuan singkat', () => _help(context)),
          const Divider(color: AppColors.soft2),
          _linkRow('spark', 'Tentang Koswata', () => _about(context)),
        ],
      ),
    ),
  ];

  Widget _linkRow(String icon, String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          AppIcon(icon, size: 16, color: AppColors.inkMuted),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: T.s(13))),
          Transform.rotate(
            angle: -1.5708,
            child: const AppIcon('chevron', size: 16, color: AppColors.subtle),
          ),
        ],
      ),
    ),
  );

  void _help(BuildContext context) => showAppSheet<void>(
    context,
    title: 'Sedikit bantuan',
    builder: (_) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (q, a) in const [
          (
            'Bagaimana menyimpan kos?',
            'Ketuk ikon hati di kartu atau detail kos. Pilihanmu dapat dilihat dari menu Favorit.',
          ),
          (
            'Ingin menanyakan kamar?',
            'Buka detail kos, pilih kamar kosong, lalu hubungi pengelola lewat WhatsApp.',
          ),
          (
            'Bagaimana mengajukan sewa?',
            'Pilih tanggal masuk dan durasi. Setelah reservasi disetujui, tunggu check-in pemilik untuk menjadi penghuni.',
          ),
          (
            'Akun belum terhubung ke kos?',
            'Minta pemilik menghubungkan akunmu ke data penghuni aktif. Role akun tetap pencari kos.',
          ),
          (
            'Akun pemilik menunggu verifikasi?',
            'Kamu tetap dapat mencatat kos. Kos tampil di pencarian setelah Super Admin menyetujui akunmu.',
          ),
        ]) ...[
          Text(
            q,
            style: T.s(13, weight: T.w600, color: Colors.black, height: 24),
          ),
          Text(a, style: T.s(13, color: AppColors.inkMuted, height: 24)),
          const SizedBox(height: 16),
        ],
      ],
    ),
  );

  void _about(BuildContext context) => showAppSheet<void>(
    context,
    title: 'Tentang Koswata',
    builder: (_) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tempat pulang, awal cerita.',
          style: T.s(14, color: Colors.black, height: 24),
        ),
        const SizedBox(height: 12),
        const Text(
          'Koswata membantu pencari menemukan kos di Bali dan membantu pemilik mencatat kamar, penghuni, serta pembayaran sewa dalam satu database lokal.',
        ),
        const SizedBox(height: 16),
        Text(
          'Data tersimpan di perangkat ini (SQLite). Peta dan WhatsApp memerlukan koneksi internet.',
          style: T.s(12, color: AppColors.inkMuted, height: 24),
        ),
        const SizedBox(height: 20),
        Text(
          'Versi 0.1 · Flutter native',
          style: T.s(11, color: AppColors.subtle2),
        ),
      ],
    ),
  );

  Future<void> _confirmLogout(BuildContext context) async {
    if (_loggingOut || _confirming) return;
    setState(() => _confirming = true);
    final state = AppScope.read(context);
    final accountId = state.user?.id;
    try {
      final ok = await showConfirmSheet(
        context,
        title: 'Keluar dulu?',
        object: const SizedBox.shrink(),
        message: 'Kamu akan keluar dari akun ini. Data yang sudah disimpan tetap ada di perangkat.',
        confirmLabel: 'Ya, keluar',
      );
      if (ok && context.mounted && state.user?.id == accountId) {
        setState(() => _loggingOut = true);
        await state.signOut();
        showToast('Kamu sudah keluar dari akun.');
      }
    } catch (_) {
      showToast('Sesi perangkat belum dapat dihapus. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _loggingOut = false;
          _confirming = false;
        });
      }
    }
  }
}

/// Status verifikasi pemilik, terpisah dari status aktif akun (AUTH-11).
class OwnerStatusCard extends StatelessWidget {
  const OwnerStatusCard({super.key, required this.user, this.compact = false});
  final AppUser user;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final status = user.statusVerifikasi;
    final (icon, title, message) = switch (status) {
      Verification.approved => (
        'shield',
        'Akun pemilik terverifikasi',
        'Kos yang tersedia sesuai periode tampil di pencarian${user.diverifikasiPada != null ? '. Disetujui ${Fmt.date(user.diverifikasiPada)}.' : '.'}',
      ),
      Verification.rejected => (
        'bell',
        'Pengajuan pemilik ditolak',
        'Kamu tetap dapat mengelola data kos, tetapi kos belum tampil di pencarian. Hubungi admin Koswata untuk peninjauan ulang.',
      ),
      _ => (
        'bell',
        'Menunggu verifikasi admin',
        'Kamu dapat mencatat kos, kamar, penghuni, dan pembayaran sekarang. Kos tampil di pencarian setelah akun disetujui Super Admin.',
      ),
    };
    if (compact && status == Verification.approved) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: EdgeInsets.only(bottom: compact ? 0 : 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: status == Verification.approved ? AppColors.muted : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: status == Verification.approved
              ? Colors.transparent
              : const Color(0xFFD4D4D4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.muted,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AppIcon(icon, size: 18, color: AppColors.secondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: T.s(13, weight: T.w600, height: 24)),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: T.s(11, color: AppColors.inkMuted, height: 20),
                ),
                if (status == Verification.rejected &&
                    (user.catatanPenolakan ?? '').isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.muted,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Catatan penolakan',
                          style: T.s(10, color: AppColors.subtle),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.catatanPenolakan!,
                          style: T.s(12, height: 20),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
