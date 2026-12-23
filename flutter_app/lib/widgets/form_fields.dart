import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../app/theme.dart';
import '../utils/clock.dart';
import 'app_icon.dart';

import 'sheet.dart';

/// Label 13 px dengan penanda wajib yang lebih redup.
class FieldLabel extends StatelessWidget {
  const FieldLabel(
    this.text, {
    super.key,
    this.required = true,
    this.size = 13,
  });
  final String text;
  final bool required;
  final double size;
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: text,
          style: T.s(size, weight: T.w500, height: 20),
        ),
        if (required)
          TextSpan(
            text: ' *',
            style: T.s(size, color: AppColors.subtle2, height: 20),
          ),
      ],
    ),
  );
}

InputDecoration fieldDecoration({
  String? hint,
  Widget? prefix,
  Widget? suffix,
  bool enabled = true,
}) {
  OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(17),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: T.s(13, color: AppColors.subtle2),
    isDense: true,
    filled: true,
    fillColor: enabled ? Colors.white : AppColors.muted,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    prefixIcon: prefix,
    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 20),
    suffixIcon: suffix,
    border: b(AppColors.border),
    enabledBorder: b(AppColors.border),
    disabledBorder: b(AppColors.border),
    focusedBorder: b(AppColors.inkStrong, 1.5),
    errorBorder: b(const Color(0xFF555555), 1.5),
    focusedErrorBorder: b(const Color(0xFF555555), 2),
    errorStyle: T.s(12, color: AppColors.ink, height: 20),
    errorMaxLines: 3,
  );
}

/// TextFormField bergaya input Koswata (min tinggi 52, radius 17).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.prefixText,
    this.helper,
    this.onChanged,
    this.enabled = true,
    this.obscure = false,
    this.suffix,
    this.required = true,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.helperWidget,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final String? prefixText;
  final String? helper;
  final Widget? helperWidget;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool obscure;
  final Widget? suffix;
  final bool required;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: required),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: obscure ? 1 : maxLines,
          minLines: 1,
          enabled: enabled,
          obscureText: obscure,
          onChanged: onChanged,
          textInputAction:
              textInputAction ??
              (maxLines > 1 ? TextInputAction.newline : TextInputAction.next),
          autofillHints: autofillHints,
          inputFormatters: [
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
            ...?inputFormatters,
          ],
          style: T.s(
            13.5,
            height: 24,
            color: enabled ? AppColors.ink : AppColors.secondary,
          ),
          decoration: fieldDecoration(
            hint: hint,
            enabled: enabled,
            suffix: suffix,
            prefix: prefixText == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 16, right: 6),
                    child: Text(
                      prefixText!,
                      style: T.s(13, color: AppColors.inkMuted),
                    ),
                  ),
          ),
        ),
        if (helperWidget != null) ...[const SizedBox(height: 8), helperWidget!],
        if (helper != null) ...[
          const SizedBox(height: 8),
          Text(helper!, style: T.s(11, color: AppColors.subtle, height: 20)),
        ],
      ],
    );
  }
}

class SelectOption<V> {
  const SelectOption(this.value, this.label, {this.subtitle});
  final V value;
  final String label;
  final String? subtitle;
}

/// Field pilihan terkontrol yang membuka bottom sheet.
class SelectField<V> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint = 'Pilih',
    this.validator,
    this.enabled = true,
    this.helper,
    this.required = true,
    this.sheetTitle,
    this.emptyMessage = 'Belum ada pilihan.',
  });

  final String label;
  final V? value;
  final List<SelectOption<V>> options;
  final ValueChanged<V?> onChanged;
  final String hint;
  final String? Function(V?)? validator;
  final bool enabled;
  final String? helper;
  final bool required;
  final String? sheetTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    SelectOption<V>? current;
    for (final o in options) {
      if (o.value == value) current = o;
    }
    return FormField<V>(
      validator: (_) => validator?.call(value),
      builder: (state) {
        final hasError = state.hasError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(label, required: required),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              enabled: enabled,
              label: '$label: ${current?.label ?? hint}',
              child: InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: !enabled
                    ? null
                    : () async {
                        final picked = await showAppSheet<SelectOption<V>>(
                          context,
                          title: sheetTitle ?? label,
                          builder: (ctx) => _OptionList<V>(
                            options: options,
                            selected: value,
                            emptyMessage: emptyMessage,
                          ),
                        );
                        if (picked != null &&
                            context.mounted &&
                            state.mounted) {
                          onChanged(picked.value);
                          state.didChange(picked.value);
                          if (state.hasError) state.validate();
                        }
                      },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: enabled ? Colors.white : AppColors.muted,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: hasError
                          ? const Color(0xFF555555)
                          : AppColors.border,
                      width: hasError ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          current?.label ?? hint,
                          style: T.s(
                            13.5,
                            height: 24,
                            color: current == null
                                ? AppColors.subtle2
                                : enabled
                                ? AppColors.ink
                                : AppColors.secondary,
                          ),
                        ),
                      ),
                      if (enabled)
                        const AppIcon(
                          'chevron',
                          size: 16,
                          color: AppColors.subtle,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 8),
              Text(state.errorText!, style: T.s(12, height: 20)),
            ],
            if (helper != null) ...[
              const SizedBox(height: 8),
              Text(
                helper!,
                style: T.s(11, color: AppColors.subtle, height: 22),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _OptionList<V> extends StatelessWidget {
  const _OptionList({
    required this.options,
    required this.selected,
    required this.emptyMessage,
  });
  final List<SelectOption<V>> options;
  final V? selected;
  final String emptyMessage;
  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(emptyMessage, style: T.body()),
      );
    }
    return Column(
      children: [
        for (final o in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: o.value == selected ? AppColors.inkStrong : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: o.value == selected
                      ? AppColors.inkStrong
                      : const Color(0xFFE9E9E9),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).pop(o),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.label,
                              style: T.s(
                                14,
                                weight: T.w500,
                                color: o.value == selected
                                    ? Colors.white
                                    : AppColors.ink,
                                height: 22,
                              ),
                            ),
                            if (o.subtitle != null)
                              Text(
                                o.subtitle!,
                                style: T.s(
                                  11,
                                  color: o.value == selected
                                      ? Colors.white70
                                      : AppColors.subtle,
                                  height: 18,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (o.value == selected)
                        const AppIcon('check', size: 16, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Pemilih tanggal UI. Caller memasok tanggal/batas dari Clock WITA R7;
/// widget ini tidak menghitung hari ini, durasi kontrak, atau aturan reservasi.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.validator,
    this.enabled = true,
    this.helper,
  });
  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final FormFieldValidator<DateTime>? validator;
  final bool enabled;
  final String? helper;

  @override
  Widget build(BuildContext context) => FormField<DateTime>(
    initialValue: value,
    validator: (_) => validator?.call(value),
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: !enabled
                ? null
                : () async {
                    // Tanpa pilihan, buka bulan berjalan; batas di bawah
                    // tetap berlaku untuk rentang lampau/mendatang.
                    var initial = value ?? DateTime.parse(Clock.today());
                    if (initial.isBefore(firstDate)) initial = firstDate;
                    if (initial.isAfter(lastDate)) initial = lastDate;
                    // Tanpa ini keyboard field sebelumnya muncul lagi setelah
                    // kalender ditutup dan menutupi form.
                    FocusManager.instance.primaryFocus?.unfocus();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: initial,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      helpText: label,
                      cancelText: 'Batal',
                      confirmText: 'Pilih',
                    );
                    if (picked != null && context.mounted && field.mounted) {
                      onChanged(picked);
                      field.didChange(picked);
                      if (field.hasError) field.validate();
                    }
                  },
            child: InputDecorator(
              isEmpty: value == null,
              decoration: fieldDecoration(enabled: enabled)
                  .copyWith(errorText: field.errorText, helperText: helper),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null
                          ? 'Pilih tanggal'
                          : DateFormat('dd MMM yyyy', 'id_ID').format(value!),
                      style: T.s(13.5, height: 24),
                    ),
                  ),
                  const AppIcon('calendar', size: 18, color: AppColors.subtle),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
