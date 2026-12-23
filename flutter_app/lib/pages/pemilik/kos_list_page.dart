import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../database/app_database.dart';
import '../../database/app_exception.dart';
import '../../models/kamar.dart';
import '../../models/kos.dart';
import '../../utils/formatters.dart';
import '../../utils/photo_storage.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kos_image.dart';
import '../../widgets/sheet.dart';
import 'kamar_list_page.dart';
import 'kos_form_page.dart';
import 'pemilik_shell.dart';

/// Daftar Kos milik pemilik (R2): ringkasan, pencarian, urutan, tambah/ubah,
/// ringkasan kamar, Lihat kamar (R3) dan hapus kos tanpa kamar.
///
/// Diadaptasi dari `referensi/.../pages/pemilik/kos_list_page.dart` dan
/// `owner_common.dart`.
class KosListPage extends StatefulWidget {
  const KosListPage({super.key, this.asTab = false});

  /// true: dipasang sebagai body tab shell (tanpa Scaffold/nav ganda).
  final bool asTab;

  @override
  State<KosListPage> createState() => _KosListPageState();
}

class _KosListPageState extends State<KosListPage> {
  final _query = TextEditingController();
  String _sort = 'name';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    if (user == null) return const SizedBox.shrink();
    final body = DataLoader<List<OwnedKos>>(
      deps: [user.id],
      load: () => AppDatabase.instance.kos.listOwned(user.id),
      errorBuilder: (context, error, retry) => SingleChildScrollView(
        child: ErrorView(message: errorMessage(error), onRetry: retry),
      ),
      builder: (context, all) => _content(context, all, user.nama),
    );
    return widget.asTab ? body : OwnerPushedScaffold(current: 1, child: body);
  }

  Widget _content(BuildContext context, List<OwnedKos> all, String owner) {
    final g = gutter(context);
    final q = _query.text.trim().toLowerCase();
    final rows =
        all
            .where(
              (o) =>
                  q.isEmpty ||
                  '${o.kos.nama} ${o.kos.alamat} ${o.kos.locationLabel}'
                      .toLowerCase()
                      .contains(q),
            )
            .toList()
          ..sort((a, b) {
            final byName = a.kos.nama.toLowerCase().compareTo(
              b.kos.nama.toLowerCase(),
            );
            if (_sort != 'vacant') return byName;
            final byEmpty = b.emptyRooms.compareTo(a.emptyRooms);
            return byEmpty != 0 ? byEmpty : byName;
          });
    final totalRooms = all.fold<int>(0, (s, o) => s + o.totalRooms);
    final emptyRooms = all.fold<int>(0, (s, o) => s + o.emptyRooms);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        PageHeader(
          title: 'Daftar Kos',
          subtitle: 'Semua tempat yang kamu kelola.',
          backLabel: 'Kembali',
          onBack: widget.asTab ? null : () => Navigator.of(context).maybePop(),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: g),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatGrid(
                items: [
                  (all.length, 'Kos dikelola'),
                  (totalRooms, 'Total kamar'),
                  (emptyRooms, 'Kamar kosong'),
                ],
              ),
              const SizedBox(height: 20),
              PillButton(
                label: 'Tambah Kos',
                icon: 'plus',
                expand: true,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const KosFormPage()),
                ),
              ),
              const SizedBox(height: 20),
              SearchField(
                controller: _query,
                hint: 'Cari nama kos atau alamat…',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        '${rows.length} kos${q.isNotEmpty ? ' ditemukan' : ' milikmu'}',
                        style: T.meta(),
                      ),
                    ),
                  ),
                  _SortMenu(
                    value: _sort,
                    onChanged: (v) => setState(() => _sort = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (rows.isEmpty)
                EmptyState(
                  icon: q.isNotEmpty ? 'search' : 'house',
                  title: q.isNotEmpty
                      ? 'Kosnya belum ketemu.'
                      : 'Belum ada kos dikelola.',
                  message: q.isNotEmpty
                      ? 'Coba nama kos, alamat, atau wilayah lainnya.'
                      : 'Daftar kos milikmu akan muncul di sini.',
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
                  _KosCard(owned: o),
                  const SizedBox(height: 16),
                ],
              FootNote('Kos milik $owner'),
            ],
          ),
        ),
      ],
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(left: 16, right: 10),
    decoration: BoxDecoration(
      color: AppColors.muted,
      borderRadius: BorderRadius.circular(99),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isDense: true,
        itemHeight: 48,
        icon: const Padding(
          padding: EdgeInsets.only(left: 6),
          child: AppIcon('chevron', size: 14, color: AppColors.subtle),
        ),
        style: T.s(11, color: AppColors.ink),
        borderRadius: BorderRadius.circular(18),
        dropdownColor: Colors.white,
        items: const [
          DropdownMenuItem(value: 'name', child: Text('Nama kos A–Z')),
          DropdownMenuItem(
            value: 'vacant',
            child: Text('Kamar kosong terbanyak'),
          ),
        ],
        onChanged: (v) => onChanged(v ?? 'name'),
      ),
    ),
  );
}

class _KosCard extends StatelessWidget {
  const _KosCard({required this.owned});
  final OwnedKos owned;
  @override
  Widget build(BuildContext context) {
    final kos = owned.kos;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.borderCard),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: 'Lihat ringkasan ${kos.nama}',
            child: GestureDetector(
              onTap: () => showKosSummary(context, owned),
              child: AspectRatio(
                aspectRatio: 1.65,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    KosImage(
                      path: kos.fotoPath,
                      semanticLabel: 'Foto ${kos.nama}',
                    ),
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppIcon('pin', size: 14, color: AppColors.subtle),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        kos.locationLabel,
                        style: T.s(11, color: AppColors.subtle, height: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  kos.nama,
                  style: T.s(21, weight: T.w600, height: 28, spacing: -.6),
                ),
                const SizedBox(height: 4),
                Text(
                  kos.alamat,
                  style: T.s(12, color: AppColors.inkMuted, height: 24),
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE5E5E5)),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      for (final (i, stat) in [
                        (owned.totalRooms, 'Total kamar'),
                        (owned.emptyRooms, 'Kosong'),
                        (owned.occupiedRooms, 'Terisi'),
                      ].indexed) ...[
                        if (i > 0)
                          const VerticalDivider(
                            width: 1,
                            color: Color(0xFFE5E5E5),
                          ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                Fmt.twoDigits(stat.$1),
                                style: T.s(
                                  21,
                                  weight: T.w500,
                                  height: 28,
                                  spacing: -.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                stat.$2,
                                style: T.s(
                                  10,
                                  color: AppColors.subtle,
                                  height: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        label: 'Lihat kamar',
                        icon: 'bed',
                        height: 44,
                        fontSize: 12,
                        expand: true,
                        semanticLabel: 'Lihat kamar ${kos.nama}',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => KamarListPage(kosId: kos.id),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PillButton(
                      label: 'Ubah',
                      icon: 'pencil',
                      variant: PillVariant.secondary,
                      height: 44,
                      fontSize: 12,
                      semanticLabel: 'Ubah ${kos.nama}',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => KosFormPage(kosId: kos.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan kos (kamar + aksi ubah/hapus) dalam bottom sheet.
Future<void> showKosSummary(BuildContext context, OwnedKos owned) {
  final user = AppScope.read(context).user!;
  return showAppSheet<void>(
    context,
    title: owned.kos.nama,
    builder: (ctx) => DataLoader<List<Kamar>>(
      deps: [owned.kos.id],
      load: () =>
          AppDatabase.instance.kamar.listForOwner(user.id, kosId: owned.kos.id),
      loading: const LoadingView(height: 120),
      errorBuilder: (_, error, retry) =>
          ErrorView(message: errorMessage(error), onRetry: retry),
      builder: (_, rooms) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            owned.kos.alamat,
            style: T.s(13, color: AppColors.inkMuted, height: 24),
          ),
          const SizedBox(height: 16),
          if (rooms.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text('Belum ada kamar di kos ini.', style: T.body()),
            )
          else
            for (final r in rooms)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.muted,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kamar ${r.nomor}',
                            style: T.s(
                              14,
                              weight: T.w500,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            r.fasilitas.isEmpty
                                ? Fmt.rupiah(r.harga)
                                : r.fasilitas.join(' · '),
                            style: T.s(
                              11,
                              color: AppColors.inkMuted,
                              height: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      r.statusLabel,
                      style: T.s(12, color: AppColors.ink, height: 24),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: 'Lihat kamar',
                  icon: 'bed',
                  expand: true,
                  fontSize: 12,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => KamarListPage(kosId: owned.kos.id),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              PillButton(
                label: 'Ubah',
                icon: 'pencil',
                variant: PillVariant.secondary,
                fontSize: 12,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KosFormPage(kosId: owned.kos.id),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          PillButton(
            label: 'Hapus Kos',
            variant: PillVariant.secondary,
            expand: true,
            onPressed: rooms.isNotEmpty
                ? null
                : () async {
                    Navigator.of(ctx).pop();
                    await confirmDeleteKos(context, owned.kos);
                  },
          ),
          if (rooms.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Kos masih memiliki ${rooms.length} kamar sehingga tidak dapat dihapus.',
              style: T.s(11, color: AppColors.inkMuted, height: 22),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Hapus kos milik pemilik dengan konfirmasi; guard kamar tetap di DAO.
Future<void> confirmDeleteKos(BuildContext context, Kos kos) async {
  final state = AppScope.read(context);
  final user = state.user!;
  final ok = await showConfirmSheet(
    context,
    title: 'Hapus kos?',
    object: SheetObjectCard(
      title: kos.nama,
      subtitle: '${kos.locationLabel} · Tidak memiliki kamar',
    ),
    message:
        'Kos beserta favorit dan ulasannya akan dihapus. Tindakan ini tidak '
        'dapat dibatalkan.',
    confirmLabel: 'Hapus Kos',
  );
  if (!ok) return;
  try {
    final db = AppDatabase.instance;
    final photo = await db.kos.delete(user.id, kos.id);
    if (photo != null && await db.kos.photoUsage(photo) == 0) {
      await PhotoStorage.deleteIfOwned(photo);
    }
    state.bump();
    showToast('Kos dihapus.');
  } catch (e) {
    showToast(errorMessage(e));
  }
}
