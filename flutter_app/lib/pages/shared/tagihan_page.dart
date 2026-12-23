import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/app_database.dart';
import '../../models/tagihan.dart';
import '../../utils/clock.dart';
import '../../utils/formatters.dart';
import '../../widgets/run_action.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../pemilik/pembayaran_form_page.dart';
import 'deposit_page.dart';

/// Satu tampilan tagihan untuk pemilik dan pencari, dengan akses dibatasi DAO.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/pages/shared/tagihan_page.dart`.
class TagihanPage extends StatefulWidget {
  const TagihanPage({super.key, this.owner = false, this.kosId});
  final bool owner;
  final int? kosId;
  @override
  State<TagihanPage> createState() => _TagihanPageState();
}

class _TagihanPageState extends State<TagihanPage> {
  bool _unpaidOnly = false;
  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      body: SafeArea(
        child: DataLoader<List<Tagihan>>(
          deps: [user.id, widget.owner],
          errorBuilder: loadError,
          load: () =>
              AppDatabase.instance.tagihan.list(user.id, owner: widget.owner),
          builder: (context, all) {
            final scoped = all
                .where((t) => widget.kosId == null || t.kosId == widget.kosId)
                .toList();
            final rows = scoped
                .where((t) => !_unpaidOnly || t.sisa > 0)
                .toList();
            final total = scoped.fold<int>(0, (sum, t) => sum + t.sisa);
            return ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                PageHeader(
                  title: 'Tagihan Sewa',
                  subtitle: 'Periode, jatuh tempo, dan pembayaran.',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PillButton(
                        label: 'Lihat catatan deposit',
                        variant: PillVariant.secondary,
                        expand: true,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DepositPage(owner: widget.owner),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Total sisa tagihan', style: T.subtitle()),
                      Text(Fmt.rupiah(total), style: T.dashboardTitle()),
                      Text(
                        'Termasuk periode mendatang. Tanggal akhir periode adalah batas check-out. '
                        'Pembayaran dicatat oleh pemilik setelah uang diterima.',
                        style: T.body(),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoicePill(
                            label: 'Semua',
                            selected: !_unpaidOnly,
                            onTap: () => setState(() => _unpaidOnly = false),
                          ),
                          ChoicePill(
                            label: 'Belum lunas',
                            selected: _unpaidOnly,
                            onTap: () => setState(() => _unpaidOnly = true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (rows.isEmpty)
                        const EmptyState(
                          icon: 'receipt',
                          title: 'Belum ada tagihan di sini.',
                          message: 'Tagihan dibuat setelah check-in. Reservasi saja belum membuat tagihan.',
                        ),
                      for (final t in rows) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.muted,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${t.kosNama} · Kamar ${t.kamarNomor}',
                                style: T.label(),
                              ),
                              if (widget.owner) Text(t.nama, style: T.body()),
                              Text(
                                '${Fmt.date(t.mulai)} – ${Fmt.date(t.selesai)}',
                                style: T.body(),
                              ),
                              Text(
                                'Jatuh tempo ${Fmt.date(t.jatuhTempo)} · ${t.statusPada(Clock.today())}',
                                style: T.label(),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tagihan ${Fmt.rupiah(t.jumlah)}\nDibayar ${Fmt.rupiah(t.dibayar)}\nSisa ${Fmt.rupiah(t.sisa)}',
                                style: T.body(),
                              ),
                              if (widget.owner) ...[
                                const SizedBox(height: 12),
                                PillButton(
                                  label: t.pembayaranId == null
                                      ? 'Catat pembayaran'
                                      : 'Ubah pembayaran',
                                  expand: true,
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PembayaranFormPage(
                                        kosId: t.kosId,
                                        pembayaranId: t.pembayaranId,
                                        prefillPenghuniId:
                                            t.pembayaranId == null
                                            ? t.penghuniId
                                            : null,
                                        initialMonth: t.bulan,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (widget.owner)
                        Text(
                          'Satu catatan menyimpan total pembayaran per periode. '
                          'Untuk cicilan berikutnya, ubah total yang sudah diterima; sisa dihitung otomatis.',
                          style: T.body(),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
