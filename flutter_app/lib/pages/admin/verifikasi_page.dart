import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/app_database.dart';
import '../../database/app_exception.dart';
import '../../models/user.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/sheet.dart';

/// Verifikasi Pemilik (R6): cari, filter status, detail, setujui/tolak
/// pengajuan pending dengan konfirmasi, tanggal keputusan dan catatan.
///
/// Diadaptasi dari `referensi/.../pages/admin/verifikasi_page.dart`.
class VerifikasiPage extends StatefulWidget {
  const VerifikasiPage({super.key});
  @override
  State<VerifikasiPage> createState() => _VerifikasiPageState();
}

class _VerifikasiPageState extends State<VerifikasiPage> {
  final _query = TextEditingController();
  String _status = Verification.pending;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final admin = state.user;
    if (admin == null) return const SizedBox.shrink();
    final g = gutter(context);
    return DataLoader<List<UserSummary>>(
      deps: [admin.id],
      load: () => AppDatabase.instance.admin.owners(admin.id),
      errorBuilder: (context, error, retry) => SingleChildScrollView(
        child: ErrorView(message: errorMessage(error), onRetry: retry),
      ),
      builder: (context, owners) {
        int count(String s) =>
            owners.where((o) => o.user.statusVerifikasi == s).length;
        final q = _query.text.trim().toLowerCase();
        final rows = owners
            .where(
              (o) =>
                  o.user.statusVerifikasi == _status &&
                  (q.isEmpty ||
                      '${o.user.nama} ${o.user.email}'.toLowerCase().contains(
                        q,
                      )),
            )
            .toList();
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            PageHeader(
              title: 'Verifikasi Pemilik',
              subtitle: 'Tinjau akun, jaga kepercayaan.',
              backLabel: 'Kembali ke dashboard admin',
              onBack: () => state.goTab(0),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: g),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Summary(
                    pending: count(Verification.pending),
                    total: owners.length,
                  ),
                  const SizedBox(height: 24),
                  SearchField(
                    controller: _query,
                    hint: 'Cari nama atau email…',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in const [
                        Verification.pending,
                        Verification.approved,
                        Verification.rejected,
                      ])
                        ChoicePill(
                          label: Verification.label(s),
                          count: count(s),
                          selected: _status == s,
                          fontSize: 11,
                          onTap: () => setState(() => _status = s),
                        ),
                    ],
                  ),
                  ResultBar(
                    text:
                        '${rows.length} pengajuan${q.isNotEmpty ? ' ditemukan' : ' · ${Verification.label(_status)}'}',
                    onReset: q.isNotEmpty ? () => setState(_query.clear) : null,
                  ),
                  if (rows.isEmpty)
                    EmptyState(
                      icon: q.isNotEmpty ? 'search' : 'shield',
                      title: q.isNotEmpty
                          ? 'Pengajuannya belum ketemu.'
                          : _status == Verification.pending
                          ? 'Antrean sudah kosong.'
                          : 'Belum ada catatan di sini.',
                      message: q.isNotEmpty
                          ? 'Coba nama atau email pemilik lainnya.'
                          : _status == Verification.pending
                          ? 'Semua pengajuan pemilik sudah ditinjau.'
                          : 'Pengajuan dengan status ${Verification.label(_status).toLowerCase()} akan muncul di sini.',
                      action: q.isNotEmpty
                          ? PillButton(
                              label: 'Reset pencarian',
                              height: 44,
                              onPressed: () => setState(_query.clear),
                            )
                          : null,
                    )
                  else
                    for (final o in rows) ...[
                      _OwnerCard(summary: o),
                      const SizedBox(height: 12),
                    ],
                  const FootNote(
                    'Status verifikasi terpisah dari status aktif akun.',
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

class _Summary extends StatelessWidget {
  const _Summary({required this.pending, required this.total});
  final int pending;
  final int total;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.muted,
      borderRadius: BorderRadius.circular(25),
    ),
    child: Row(
      children: [
        const IconTile(icon: 'shield', size: 52, radius: 18),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: Fmt.twoDigits(pending),
                      style: T.s(30, weight: T.w500, height: 36, spacing: -1),
                    ),
                    TextSpan(
                      text: '  menunggu ditinjau',
                      style: T.s(12, color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dari $total akun pemilik terdaftar',
                style: T.s(11, color: AppColors.subtle, height: 20),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({required this.summary});
  final UserSummary summary;
  @override
  Widget build(BuildContext context) {
    final u = summary.user;
    final pending = u.statusVerifikasi == Verification.pending;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(name: u.nama),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u.nama,
                      style: T.s(18, weight: T.w600, height: 28, spacing: -.4),
                    ),
                    Text(
                      u.email,
                      style: T.s(11, color: AppColors.subtle, height: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE5E5E5)),
          const SizedBox(height: 16),
          InfoRow(label: 'Tanggal daftar', value: Fmt.date(u.dibuatPada)),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Status',
            value: Verification.label(u.statusVerifikasi),
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Status akun',
            value: u.isActive ? 'Aktif' : 'Nonaktif',
          ),
          const SizedBox(height: 16),
          PillButton(
            label: pending ? 'Tinjau pengajuan' : 'Lihat detail',
            variant: pending ? PillVariant.primary : PillVariant.secondary,
            expand: true,
            fontSize: 12,
            semanticLabel:
                '${pending ? 'Tinjau pengajuan' : 'Lihat detail'} ${u.nama}',
            onPressed: () => showOwnerApplication(context, summary),
          ),
        ],
      ),
    );
  }
}

/// Detail pengajuan pemilik; tombol keputusan hanya untuk status pending.
Future<void> showOwnerApplication(BuildContext context, UserSummary summary) {
  final u = summary.user;
  final pending = u.statusVerifikasi == Verification.pending;
  return showAppSheet<void>(
    context,
    title: 'Detail pengajuan',
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.muted,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(
                name: u.nama,
                size: 52,
                background: Colors.white,
                fontSize: 16,
              ),
              const SizedBox(height: 16),
              Text(
                u.nama,
                style: T.s(
                  22,
                  weight: T.w500,
                  color: AppColors.ink,
                  height: 32,
                  spacing: -.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                u.email,
                style: T.s(12, color: AppColors.inkMuted, height: 24),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        InfoRow(label: 'Tanggal daftar', value: Fmt.date(u.dibuatPada)),
        const SizedBox(height: 12),
        const InfoRow(label: 'Role akun', value: 'Pemilik kos'),
        const SizedBox(height: 12),
        InfoRow(label: 'Kos terdaftar', value: '${summary.kosCount} kos'),
        const SizedBox(height: 12),
        InfoRow(
          label: 'Status verifikasi',
          value: Verification.label(u.statusVerifikasi),
        ),
        const SizedBox(height: 12),
        InfoRow(label: 'Status akun', value: u.isActive ? 'Aktif' : 'Nonaktif'),
        if (u.diverifikasiPada != null) ...[
          const SizedBox(height: 12),
          InfoRow(label: 'Ditinjau admin', value: Fmt.date(u.diverifikasiPada)),
        ],
        if ((u.catatanPenolakan ?? '').isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catatan penolakan',
                  style: T.s(11, color: AppColors.subtle),
                ),
                const SizedBox(height: 4),
                Text(
                  u.catatanPenolakan!,
                  style: T.s(13, color: AppColors.ink, height: 24),
                ),
              ],
            ),
          ),
        ],
        if (pending) ...[
          const SizedBox(height: 20),
          Text(
            'Persetujuan memungkinkan kos pemilik tampil di pencarian jika '
            'memiliki kamar kosong.',
            style: T.s(12, color: AppColors.inkMuted, height: 24),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: 'Tolak',
                  variant: PillVariant.secondary,
                  expand: true,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _decide(context, u, approve: false);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PillButton(
                  label: 'Setujui',
                  expand: true,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _decide(context, u, approve: true);
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

Future<void> _decide(
  BuildContext context,
  AppUser owner, {
  required bool approve,
}) async {
  final state = AppScope.read(context);
  final note = await showAppSheet<String>(
    context,
    title: approve ? 'Setujui pemilik?' : 'Tolak pengajuan?',
    builder: (_) => _DecisionSheet(owner: owner, approve: approve),
  );
  if (note == null) return;
  try {
    await AppDatabase.instance.admin.decideOwner(
      state.user!.id,
      owner.id,
      approve: approve,
      note: note,
    );
    state.bump();
    showToast(approve ? 'Pemilik disetujui.' : 'Pengajuan ditolak.');
  } catch (e) {
    showToast(errorMessage(e));
  }
}

class _DecisionSheet extends StatefulWidget {
  const _DecisionSheet({required this.owner, required this.approve});
  final AppUser owner;
  final bool approve;
  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<_DecisionSheet> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetObjectCard(title: widget.owner.nama, subtitle: widget.owner.email),
        const SizedBox(height: 16),
        Text(
          widget.approve
              ? 'Akun akan ditandai terverifikasi. Kosnya dapat tampil di '
                    'pencarian setelah memiliki kamar kosong.'
              : 'Pengajuan akan dipindahkan ke riwayat ditolak. Kos pemilik tidak '
                    'ditampilkan di pencarian. Status aktif akun tidak berubah.',
          style: T.s(13, color: AppColors.inkMuted, height: 24),
        ),
        if (!widget.approve) ...[
          const SizedBox(height: 16),
          const FieldLabel(
            'Catatan penolakan (opsional)',
            required: false,
            size: 12,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _note,
            maxLines: 3,
            maxLength: 240,
            validator: (v) => (v ?? '').trim().length > 240
                ? 'Catatan maksimal 240 karakter.'
                : null,
            style: T.s(13, color: AppColors.ink, height: 24),
            decoration: fieldDecoration(hint: 'Tulis alasan singkat…'),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: PillButton(
                label: 'Batal',
                variant: PillVariant.secondary,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PillButton(
                label: widget.approve ? 'Ya, Setujui' : 'Ya, Tolak',
                expand: true,
                // Cegah keputusan terkirim dua kali.
                onPressed: _sent
                    ? null
                    : () {
                        if (!(_form.currentState?.validate() ?? false)) return;
                        setState(() => _sent = true);
                        Navigator.of(context).pop(_note.text.trim());
                      },
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppIcon('shield', size: 12, color: AppColors.subtle),
            const SizedBox(width: 6),
            Text(
              'Tanggal keputusan dicatat otomatis.',
              style: T.s(10, color: AppColors.subtle),
            ),
          ],
        ),
      ],
    ),
  );
}
