import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/barang_dao.dart';
import '../../app/barang_services.dart';
import 'barang_support.dart';

import '../../models/barang.dart';

import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/sheet.dart';

/// Form Barang (BRG-1, BRG-5): nama, kategori, jumlah, kondisi, tanggal beli.
class BarangFormPage extends StatelessWidget {
  const BarangFormPage({super.key, this.barangId});
  final int? barangId;

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    final g = gutter(context);
    final editing = barangId != null;
    if (user == null || !user.isPencari || !user.isActive) {
      return const BarangAccessPage(title: 'Catatan barang');
    }
    return DataLoader<(BarangResidence?, Barang?)>(
      deps: [barangId, user.id, BarangScope.maybeOf(context)],
      load: () => BarangScope.read(context).editor(user.id, barangId),
      loading: const Scaffold(body: LoadingView()),
      errorBuilder: (context, error, retry) => BarangErrorPage(
        title: editing ? 'Ubah Barang' : 'Tambah Barang',
        error: error,
        retry: retry,
      ),
      builder: (context, data) {
        if (data.$1 == null) {
          return _Shell(
            title: editing ? 'Ubah Barang' : 'Tambah Barang',
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: g),
              child: EmptyState(
                icon: 'box',
                title: 'Hubungkan akunmu dulu.',
                message:
                    'Form barang hanya tersedia untuk akun penghuni aktif.',
                action: PillButton(
                  label: 'Lihat Kos Saya',
                  onPressed: () => AppScope.read(context).goTab(2),
                ),
              ),
            ),
          );
        }
        return _BarangForm(
          key: ValueKey((user.id, data.$1!.penghuniId, barangId)),
          userId: user.id,
          tenancy: data.$1!,
          barang: data.$2,
        );
      },
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: ListView(
        children: [
          PageHeader(
            title: title,
            subtitle: 'Barang kecil, catatan lebih rapi.',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          child,
        ],
      ),
    ),
  );
}

class _BarangForm extends StatefulWidget {
  const _BarangForm({
    super.key,
    required this.userId,
    required this.tenancy,
    required this.barang,
  });
  final int userId;
  final BarangResidence tenancy;
  final Barang? barang;
  @override
  State<_BarangForm> createState() => _BarangFormState();
}

class _BarangFormState extends State<_BarangForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.barang?.nama ?? '');
  late final _qty = TextEditingController(
    text: '${widget.barang?.jumlah ?? 1}',
  );
  late String? _category = widget.barang?.kategori;
  late String _condition = widget.barang?.kondisi ?? 'Baik';
  late String? _date = widget.barang?.tanggalBeli;
  bool _submitted = false;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.barang != null;

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || AppScope.read(context).user?.id != widget.userId) return;
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (!(_form.currentState?.validate() ?? false)) return;
    final state = AppScope.read(context);
    setState(() => _saving = true);
    final input = BarangInput(
      nama: _name.text,
      kategori: _category!,
      jumlah: int.parse(_qty.text.trim()),
      kondisi: _condition,
      tanggalBeli: _date!,
    );
    try {
      final db = BarangScope.read(context);
      if (_editing) {
        await db.update(
          widget.userId,
          widget.barang!.id,
          input,
          expectedPenghuniId: widget.tenancy.penghuniId,
        );
      } else {
        await db.create(
          widget.userId,
          input,
          expectedPenghuniId: widget.tenancy.penghuniId,
        );
      }
      if (state.user?.id == widget.userId) state.bump();
      if (!mounted || state.user?.id != widget.userId) return;
      Navigator.of(context).pop();
      showToast(
        _editing ? 'Perubahan barang disimpan.' : 'Barang ditambahkan.',
      );
    } on BarangFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Barang belum dapat disimpan. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = gutter(context);
    final t = widget.tenancy;
    final actor = AppScope.of(context).user;
    if (actor?.id != widget.userId ||
        actor?.isActive != true ||
        actor?.isPencari != true) {
      return const BarangAccessPage(title: 'Catatan barang');
    }
    final calendar = BarangScope.read(context).calendar;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: AbsorbPointer(
            absorbing: _saving,
            child: Form(
              key: _form,
              autovalidateMode: _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  PageHeader(
                    title: _editing ? 'Ubah Barang' : 'Tambah Barang',
                    subtitle: 'Barang kecil, catatan lebih rapi.',
                    backLabel: 'Kembali ke daftar barang',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: g),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.muted,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const AppIcon(
                                'box',
                                size: 20,
                                color: AppColors.inkMuted,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${t.kosNama} · Kamar ${t.kamarNomor}',
                                  style: T.s(
                                    12,
                                    color: AppColors.inkMuted,
                                    height: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          controller: _name,
                          label: 'Nama barang',
                          hint: 'Contoh: Lampu meja',
                          maxLength: 80,
                          validator: (v) => BarangRules.name(v),
                        ),
                        const SizedBox(height: 20),
                        SelectField<String>(
                          label: 'Kategori',
                          value: _category,
                          hint: 'Pilih kategori',
                          options: [
                            for (final c in BarangOptions.categories)
                              SelectOption(c, c),
                          ],
                          validator: (v) =>
                              v == null ? 'Pilih kategori barang.' : null,
                          onChanged: (v) => setState(() => _category = v),
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          controller: _qty,
                          label: 'Jumlah unit',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          maxLength: 6,
                          helper: 'Isi angka bulat, minimal 1 unit.',
                          validator: BarangRules.quantity,
                        ),
                        const SizedBox(height: 20),
                        const FieldLabel('Kondisi'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final c in BarangOptions.conditions) ...[
                              if (c != BarangOptions.conditions.first)
                                const SizedBox(width: 12),
                              Expanded(
                                child: ChoicePill(
                                  label: c,
                                  selected: _condition == c,
                                  minHeight: 48,
                                  fontSize: 13,
                                  onTap: () => setState(() => _condition = c),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 20),
                        DateField(
                          label: 'Tanggal beli',
                          value: _date == null ? null : DateTime.parse(_date!),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.parse(calendar.today()),
                          enabled: !_saving,
                          helper: 'Tanggal hari ini atau sebelumnya.',
                          validator: (_) => BarangRules.date(_date, calendar),
                          onChanged: (v) => setState(
                            () => _date =
                                '${v.year.toString().padLeft(4, '0')}-${v.month.toString().padLeft(2, '0')}-${v.day.toString().padLeft(2, '0')}',
                          ),
                        ),
                        if (_error != null)
                          Semantics(
                            liveRegion: true,
                            child: Text(_error!, style: T.s(12)),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          'Catatan ini terhubung ke barang pribadimu di kamar ${t.kamarNomor}.',
                          style: T.s(11, color: AppColors.subtle2, height: 24),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: FooterBar(
          children: [
            PillButton(
              label: 'Batal',
              variant: PillVariant.secondary,
              onPressed: _saving
                  ? null
                  : () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: PillButton(
                label: _editing ? 'Simpan Perubahan' : 'Simpan Barang',
                expand: true,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
