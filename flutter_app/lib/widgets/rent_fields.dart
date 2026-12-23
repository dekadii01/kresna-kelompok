import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../utils/clock.dart';
import 'common.dart';
import 'form_fields.dart';
import 'sheet.dart';

/// Field tanggal alur sewa: memakai `YYYY-MM-DD` WITA yang sama dengan DAO,
/// di atas `DateField` A2.
class TanggalField extends StatelessWidget {
  const TanggalField({
    super.key,
    required this.label,
    required this.value,
    required this.last,
    required this.onChanged,
    this.first = '2000-01-01',
    this.validator,
    this.helper,
    this.enabled = true,
  });
  final String label;
  final String? value;
  final String first, last;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final String? helper;
  final bool enabled;

  @override
  Widget build(BuildContext context) => DateField(
    label: label,
    value: value == null ? null : DateTime.tryParse(value!),
    firstDate: DateTime.parse(first),
    lastDate: DateTime.parse(last),
    enabled: enabled,
    helper: helper,
    validator: validator == null ? null : (_) => validator!(value),
    onChanged: (d) => onChanged(
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}',
    ),
  );
}

Future<String?> pickMonth(
  BuildContext context,
  String initial, {
  String title = 'Pilih bulan',
}) {
  return showAppSheet<String>(
    context,
    title: title,
    builder: (_) => _MonthPicker(initial: initial),
  );
}

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.initial});
  final String initial;
  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int year =
      int.tryParse(widget.initial.split('-').first) ??
      int.parse(Clock.currentMonth().substring(0, 4));
  static const _names = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            CircleIconButton(
              icon: 'back',
              size: 44,
              iconSize: 16,
              label: 'Tahun sebelumnya',
              background: Colors.white,
              border: AppColors.border,
              onPressed: year <= 2000 ? null : () => setState(() => year--),
            ),
            Expanded(
              child: Text(
                '$year',
                textAlign: TextAlign.center,
                style: T.s(22, weight: T.w500),
              ),
            ),
            CircleIconButton(
              icon: 'arrow',
              size: 44,
              iconSize: 16,
              label: 'Tahun berikutnya',
              background: Colors.white,
              border: AppColors.border,
              onPressed: year >= 2100 ? null : () => setState(() => year++),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.6,
          children: [
            for (var m = 1; m <= 12; m++)
              Builder(
                builder: (context) {
                  final key = '$year-${m.toString().padLeft(2, '0')}';
                  final selected = key == widget.initial;
                  return Material(
                    color: selected ? AppColors.inkStrong : Colors.white,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: selected
                            ? AppColors.inkStrong
                            : AppColors.border,
                      ),
                    ),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => Navigator.of(context).pop(key),
                      child: Center(
                        child: Text(
                          _names[m - 1],
                          style: T.s(
                            13,
                            weight: T.w500,
                            color: selected ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}
