import '../../app/search_services.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../models/search.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/kos_cards.dart';
import '../../widgets/sheet.dart';

class _CariData {
  const _CariData(this.listings, this.favorites);
  final List<SearchListing> listings;
  final Set<int> favorites;
}

/// Cari Kos (CRI-1..3, CRI-7, CRI-9): pencarian nama/alamat, filter wilayah,
/// tipe, harga, fasilitas (dicocokkan pada kamar kosong yang sama), urutan.
class CariKosPage extends StatefulWidget {
  const CariKosPage({super.key});
  @override
  State<CariKosPage> createState() => _CariKosPageState();
}

class _CariKosPageState extends State<CariKosPage> {
  final _query = TextEditingController();
  SearchFilter _filter = const SearchFilter();
  String _sort = 'recommended';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<_CariData> _load() async {
    final services = SearchScope.read(context);
    final filter = _filter;
    final user = AppScope.read(context).user;
    if (filter.start != null && filter.validate(services.clock) != null) {
      throw StateError('Periode pencarian tidak valid.');
    }
    final listings = await services.searchable(
      start: filter.start,
      end: filter.start == null ? null : filter.end(services.clock),
    );
    final favs = user != null && user.isPencari && services.favorites != null
        ? await services.favorites!.kosIds(user.id)
        : <int>{};
    return _CariData(listings, favs);
  }

  void _reset() {
    _query.clear();
    setState(() {
      _filter = const SearchFilter();
      _sort = 'recommended';
    });
  }

  Future<void> _openFilters({bool locationOnly = false}) async {
    if (SearchScope.read(context).calendar == null) {
      showToast('Filter periode belum tersedia.');
      return;
    }
    final result = await showAppSheet<SearchFilter>(
      context,
      title: locationOnly ? 'Mau ngekos di mana?' : 'Cari yang paling pas',
      builder: (_) => _FilterSheet(initial: _filter),
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final g = gutter(context);
    final userId = AppScope.of(context).user?.id;
    return DataLoader<_CariData>(
      load: _load,
      errorBuilder: searchLoadError,
      deps: [
        userId,
        _filter.start,
        _filter.months,
        SearchScope.of(context).repository,
        SearchScope.of(context).calendar,
        SearchScope.of(context).favorites,
      ],
      builder: (context, data) {
        final q = _query.text.trim().toLowerCase();
        final rows = filterSearch(
          data.listings,
          filter: _filter,
          query: q,
          sort: _sort,
        );
        final roomCount = rows.fold<int>(0, (sum, r) => sum + r.$2.length);
        final searching = _filter.isActive || q.isNotEmpty;
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(g, 12, g, 8),
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cari kos', style: T.tabTitle()),
                    Text(
                      'Temukan tempat pulangmu di Bali.',
                      style: T.subtitle(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(g, 16, g, 0),
              child: Row(
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _query,
                      hint: 'Nama kos atau alamat…',
                      filled: true,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Filter kos',
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: Color(0xFFE6E6E6)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _openFilters(),
                        child: SizedBox(
                          width: 52,
                          height: 52,
                          child: Stack(
                            children: [
                              const Center(
                                child: AppIcon(
                                  'filter',
                                  size: 20,
                                  color: AppColors.ink,
                                ),
                              ),
                              if (_filter.isActive)
                                Positioned(
                                  right: 10,
                                  top: 10,
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Colors.black,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(g, 12, g, 0),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _openFilters(locationOnly: true),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 32),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIcon(
                            'pin',
                            size: 14,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _filter.city ?? 'Seluruh Bali',
                            style: T.s(11, color: AppColors.secondary),
                          ),
                          const SizedBox(width: 4),
                          const AppIcon(
                            'chevron',
                            size: 12,
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      _filter.start == null
                          ? 'Pilih periode lewat filter.'
                          : 'Tersedia sesuai jadwal.',
                      style: T.s(11, color: AppColors.subtle2),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(g, 20, g, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          searching ? 'Hasil pencarian' : 'Pilihan di Bali',
                          style: T.s(
                            21,
                            weight: T.w600,
                            height: 28,
                            spacing: -.7,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            '${rows.length} kos · $roomCount kamar tersedia',
                            style: T.subtitle(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _sort,
                      isDense: true,
                      icon: const AppIcon(
                        'chevron',
                        size: 14,
                        color: Color(0xFF808080),
                      ),
                      style: T.s(12, color: const Color(0xFF808080)),
                      borderRadius: BorderRadius.circular(18),
                      dropdownColor: Colors.white,
                      items: const [
                        DropdownMenuItem(
                          value: 'recommended',
                          child: Text('Rekomendasi'),
                        ),
                        DropdownMenuItem(
                          value: 'price',
                          child: Text('Harga terendah'),
                        ),
                        DropdownMenuItem(
                          value: 'rating',
                          child: Text('Rating tertinggi'),
                        ),
                      ],
                      onChanged: (v) =>
                          setState(() => _sort = v ?? 'recommended'),
                    ),
                  ),
                ],
              ),
            ),
            if (searching)
              Padding(
                padding: EdgeInsets.fromLTRB(g, 0, g, 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final label in _filter.labels)
                      SoftBadge(
                        label,
                        background: AppColors.muted,
                        color: AppColors.ink,
                      ),
                    TextLink(
                      label: 'Reset',
                      onTap: _reset,
                      color: AppColors.inkMuted,
                    ),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: g),
              child: rows.isEmpty
                  ? EmptyState(
                      icon: 'search',
                      title: data.listings.isEmpty
                          ? 'Belum ada kos tersedia'
                          : 'Belum ketemu yang pas',
                      message: data.listings.isEmpty
                          ? 'Kos dari pemilik terverifikasi yang tersedia sesuai filter akan muncul di sini.'
                          : 'Coba wilayah lain, longgarkan budget, atau kurangi fasilitas pilihanmu.',
                      action: searching
                          ? PillButton(
                              label: 'Reset pencarian',
                              height: 44,
                              onPressed: _reset,
                            )
                          : null,
                    )
                  : Column(
                      children: [
                        for (final row in rows) ...[
                          KosCard(
                            listing: row.$1,
                            matchedRooms: row.$2,
                            saved: data.favorites.contains(row.$1.kos.id),
                            onOpen: () => openSearchDetail(
                              context,
                              row.$1.kos.id,
                              start: _filter.start,
                              months: _filter.months,
                            ),
                            onFavorite: () =>
                                toggleSearchFavorite(context, row.$1.kos.id),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final SearchFilter initial;
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _city = widget.initial.city;
  late String? _type = widget.initial.type;
  final _form = GlobalKey<FormState>();
  late final _min = TextEditingController(
    text: widget.initial.min?.toString() ?? '',
  );
  late final _max = TextEditingController(
    text: widget.initial.max?.toString() ?? '',
  );
  late final Set<String> _facilities = {...widget.initial.facilities};
  String? _error;
  late String? _start = widget.initial.start;
  late int _months = widget.initial.months;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _submit() {
    if (_start != null &&
        SearchFilter.validateDate(_start, SearchScope.read(context).clock) !=
            null) {
      setState(
        () => _error = SearchFilter.validateDate(
          _start,
          SearchScope.read(context).clock,
        ),
      );
      return;
    }
    if (!(_form.currentState?.validate() ?? false)) return;
    final min = int.tryParse(_min.text.trim());
    final max = int.tryParse(_max.text.trim());
    if (min != null && max != null && min > max) {
      setState(
        () => _error = 'Harga minimum tidak boleh melebihi harga maksimum.',
      );
      return;
    }
    final filter = SearchFilter(
      city: _city,
      start: _start,
      months: _months,
      type: _type,
      min: (min == null || min <= 0) ? null : min,
      max: (max == null || max <= 0) ? null : max,
      facilities: SearchOptions.facilities.where(_facilities.contains).toList(),
    );
    final error = filter.validate(SearchScope.read(context).clock);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(filter);
  }

  Widget _budgetField(String label, TextEditingController c, String hint) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.s(11, color: AppColors.ink)),
          const SizedBox(height: 4),
          TextFormField(
            controller: c,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            style: T.s(13, color: Colors.black),
            decoration: fieldDecoration(hint: hint),
            validator: (v) {
              final text = (v ?? '').trim();
              return text.isEmpty || int.tryParse(text) != null
                  ? null
                  : 'Isi angka yang valid.';
            },
            onChanged: (_) => setState(() => _error = null),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih kebutuhan dan periode sewamu. Kita carikan kamar yang tersedia.',
            style: T.s(13, color: AppColors.inkMuted, height: 24),
          ),
          const SizedBox(height: 20),
          DateField(
            label: 'Tanggal masuk (pilih untuk cek periode)',
            value: _start == null ? null : DateTime.parse(_start!),
            firstDate: DateTime.parse(SearchScope.read(context).clock.today()),
            lastDate: DateTime.parse(
              SearchScope.read(context).clock
                  .addDays(SearchScope.read(context).clock.today(), 90),
            ),
            onChanged: (v) => setState(
              () => _start =
                  '${v.year.toString().padLeft(4, '0')}-${v.month.toString().padLeft(2, '0')}-${v.day.toString().padLeft(2, '0')}',
            ),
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
          if (_start != null)
            Text(
              'Sampai ${Fmt.date(SearchScope.read(context).clock.addMonths(_start!, _months))} (check-out). '
              'Ketersediaan mengikuti jadwal. Check-in tetap menunggu kamar benar-benar kosong.',
              style: T.body(),
            ),
          TextLink(
            label: 'Tanpa filter periode',
            onTap: () => setState(() => _start = null),
          ),
          const SizedBox(height: 20),
          SelectField<String?>(
            label: 'Wilayah Bali',
            required: false,
            value: _city,
            hint: 'Seluruh Bali',
            options: [
              const SelectOption<String?>(null, 'Seluruh Bali'),
              for (final c in SearchOptions.regions)
                SelectOption<String?>(c, c),
            ],
            onChanged: (v) => setState(() => _city = v),
          ),
          const SizedBox(height: 20),
          Text(
            'Tipe kos',
            style: T.s(13, weight: T.w500, color: AppColors.toast),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in <String?>[null, ...SearchOptions.types])
                ChoicePill(
                  label: t ?? 'Semua',
                  selected: _type == t,
                  minHeight: 36,
                  onTap: () => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Budget per bulan',
            style: T.s(13, weight: T.w500, color: AppColors.toast),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _budgetField('Minimum', _min, 'Rp 0')),
              const SizedBox(width: 12),
              Expanded(child: _budgetField('Maksimum', _max, 'Tanpa batas')),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: T.s(12, color: AppColors.toast, height: 20),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Fasilitas kamar',
            style: T.s(13, weight: T.w500, color: AppColors.toast),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.2,
            children: [
              for (final f in SearchOptions.facilities)
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(
                      () => _facilities.contains(f)
                          ? _facilities.remove(f)
                          : _facilities.add(f),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _facilities.contains(f),
                            activeColor: Colors.black,
                            onChanged: (_) => setState(
                              () => _facilities.contains(f)
                                  ? _facilities.remove(f)
                                  : _facilities.add(f),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              f,
                              style: T.s(12, color: AppColors.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              PillButton(
                label: 'Reset',
                variant: PillVariant.secondary,
                onPressed: () => setState(() {
                  _city = null;
                  _start = null;
                  _months = 1;
                  _type = null;
                  _min.clear();
                  _max.clear();
                  _facilities.clear();
                  _error = null;
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PillButton(
                  label: 'Tampilkan kos',
                  expand: true,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
