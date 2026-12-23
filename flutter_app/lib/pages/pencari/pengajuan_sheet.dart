import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/app_database.dart';
import '../../database/app_exception.dart';
import '../../models/detail.dart';
import '../../models/pengajuan.dart';
import '../../models/pengajuan_input.dart';
import '../../utils/clock.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/rent_fields.dart';
import '../../widgets/run_action.dart';
import '../../widgets/sheet.dart';

/// Isi sheet "Ajukan sewa" yang dibuka Detail Kos A4 (`rentalFormBuilder`).
/// Role, kos publik dan kamar sudah diperiksa `startDetailRental`; akun yang
/// masih punya pengajuan aktif mendapat penjelasan, bukan form.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/pages/pencari/pengajuan_sheet.dart`.
class PengajuanSheet extends StatelessWidget {
  const PengajuanSheet({super.key, required this.selection});
  final RentalSelection selection;

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    if (user == null) return const SizedBox.shrink();
    return DataLoader<List<Pengajuan>>(
      deps: [user.id],
      errorBuilder: loadError,
      load: () => AppDatabase.instance.pengajuan.mine(user.id),
      builder: (context, mine) {
        final open = mine.where((p) => p.isOpen).toList();
        return open.isEmpty
            ? _RequestForm(
                selection: selection,
                userId: user.id,
                defaultName: user.nama,
              )
            : _OpenRequest(item: open.first);
      },
    );
  }
}

class _OpenRequest extends StatelessWidget {
  const _OpenRequest({required this.item});
  final Pengajuan item;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Pengajuanmu untuk ${item.kosNama} · Kamar ${item.kamarNomor} masih aktif. '
        'Batalkan dulu dari Kos Saya bila ingin mengajukan kamar lain.',
        style: T.s(13, color: AppColors.inkMuted, height: 24),
      ),
      const SizedBox(height: 20),
      PillButton(
        label: 'Lihat Kos Saya',
        expand: true,
        onPressed: () => AppScope.read(context).goTab(2),
      ),
    ],
  );
}

class _RequestForm extends StatefulWidget {
  const _RequestForm({
    required this.selection,
    required this.userId,
    required this.defaultName,
  });
  final RentalSelection selection;
  final int userId;
  final String defaultName;
  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.defaultName);
  final _hp = TextEditingController();
  final _asal = TextEditingController();
  final _catatan = TextEditingController();
  late String _date = widget.selection.start;
  late int _months = widget.selection.months;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _asal.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await AppDatabase.instance.pengajuan.create(
        widget.userId,
        widget.selection.room.id,
        PengajuanInput(
          nama: _nama.text,
          noHp: _hp.text,
          asal: _asal.text,
          rencanaMasuk: _date,
          durasiBulan: _months,
          catatan: _catatan.text,
          biayaDilihat: SnapshotSewa(
            hargaBulanan: widget.selection.room.harga,
            deposit: widget.selection.room.biaya.deposit,
            listrik: widget.selection.room.biaya.listrik,
            air: widget.selection.room.biaya.air,
          ),
        ),
      );
      if (!mounted) return;
      final state = AppScope.read(context);
      Navigator.of(context).pop();
      state.bump();
      showToast('Pengajuan terkirim. Pantau statusnya di Kos Saya.');
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.selection.room;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetObjectCard(
            icon: 'bed',
            title: '${widget.selection.kos.nama} · Kamar ${room.nomor}',
            subtitle: '${Fmt.rupiah(room.harga)} / bulan · ${room.tipe}',
          ),
          const SizedBox(height: 16),
          Text(
            'Pemilik mengonfirmasi reservasi lebih dulu. Kamu menjadi penghuni aktif setelah pemilik mencatat check-in. Harga sewa berikut dikunci saat pengajuan; pembayaran dicatat terpisah.',
            style: T.s(12, color: AppColors.inkMuted, height: 22),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _nama,
            label: 'Nama lengkap',
            maxLength: 80,
            validator: PengajuanInput.validateNama,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _hp,
            label: 'Nomor HP',
            hint: 'Contoh: 081234567890',
            keyboardType: TextInputType.phone,
            maxLength: 18,
            validator: (v) => V.phone(v),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _asal,
            label: 'Asal',
            hint: 'Contoh: Singaraja',
            maxLength: 80,
            validator: PengajuanInput.validateAsal,
          ),
          const SizedBox(height: 16),
          TanggalField(
            label: 'Rencana tanggal masuk',
            value: _date,
            first: Clock.today(),
            last: PengajuanInput.tanggalTerakhir(const WitaCalendar()),
            helper: 'Hari ini sampai 90 hari ke depan.',
            validator: (v) =>
                PengajuanInput.validateTanggal(v, const WitaCalendar()),
            onChanged: (v) => setState(() => _date = v),
          ),
          const SizedBox(height: 16),
          SelectField<int>(
            label: 'Durasi sewa',
            value: _months,
            options: [
              for (var i = 1; i <= 12; i++) SelectOption(i, '$i bulan'),
            ],
            onChanged: (v) => setState(() => _months = v ?? 1),
          ),
          const SizedBox(height: 12),
          Text(
            'Tanggal check-out: ${Fmt.date(Clock.addMonths(_date, _months))}\n'
            '${room.biaya.summary(room.harga, _months)} '
            'Tanggal akhir adalah batas check-out; tanggal 29–31 disesuaikan ke akhir bulan tujuan.',
            style: T.s(12, color: AppColors.inkMuted, height: 22),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _catatan,
            label: 'Catatan untuk pemilik',
            required: false,
            hint: 'Mis. ingin survei dulu, jam kerja, dll.',
            maxLines: 3,
            maxLength: 300,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(_error!, style: T.s(12, height: 20)),
            ),
          ],
          const SizedBox(height: 20),
          PillButton(
            label: 'Kirim pengajuan',
            expand: true,
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}

/// Kartu status pengajuan untuk Kos Saya (pencari belum terhubung).
class PengajuanStatusCard extends StatelessWidget {
  const PengajuanStatusCard({
    super.key,
    required this.item,
    required this.onCancel,
  });
  final Pengajuan item;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pending = item.isOpen;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pending ? Colors.white : AppColors.muted,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: pending ? const Color(0xFFD4D4D4) : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.kosNama} · Kamar ${item.kamarNomor}',
                      style: T.s(14, weight: T.w600, height: 22),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Fmt.rupiah(item.harga)} / bulan · ${item.durasiBulan} bulan\n${Fmt.date(item.rencanaMasuk)} – ${Fmt.date(item.akhirSewa)} (check-out)',
                      style: T.s(11, color: AppColors.subtle, height: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: PengajuanStatus.label(item.status),
                strong: pending,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(switch (item.status) {
            PengajuanStatus.menunggu => 'Menunggu keputusan pemilik. Kamu bisa menghubungi pemilik lewat WhatsApp dari Detail Kos.',
            PengajuanStatus.ditolak =>
              'Ditolak${item.diputuskanPada != null ? ' pada ${Fmt.date(item.diputuskanPada)}' : ''}.${(item.alasanTolak ?? '').isNotEmpty ? ' Alasan: ${item.alasanTolak}' : ''}',
            PengajuanStatus.diterima => 'Reservasi dikonfirmasi. Hubungi pemilik untuk kedatangan; akses penghuni aktif terbuka setelah check-in.',
            PengajuanStatus.checkIn => 'Check-in sudah dicatat. Lihat informasi hunian dan tagihanmu di Kos Saya.',
            PengajuanStatus.tidakDatang => 'Pemilik mencatat calon penghuni tidak datang. Reservasi dilepas.',
            _ => 'Pengajuan dibatalkan.',
          }, style: T.s(12, color: AppColors.inkMuted, height: 20)),
          if ((item.alasanBatal ?? '').isNotEmpty)
            Text('Alasan: ${item.alasanBatal}', style: T.body()),
          if (pending) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextLink(
                label: 'Batalkan pengajuan',
                onTap: onCancel,
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
