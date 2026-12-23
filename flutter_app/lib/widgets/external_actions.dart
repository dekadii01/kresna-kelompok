import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'sheet.dart';

typedef ExternalLauncher = Future<bool> Function(Uri uri);

class ExternalLinks extends InheritedWidget {
  const ExternalLinks({super.key, this.launcher, required super.child});
  final ExternalLauncher? launcher;
  static ExternalLauncher? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ExternalLinks>()?.launcher;
  @override
  bool updateShouldNotify(ExternalLinks oldWidget) =>
      launcher != oldWidget.launcher;
}

String waNumber(String raw) {
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('0')) digits = '62${digits.substring(1)}';
  return digits;
}

String waUrl(String number, String message) {
  final normalized = waNumber(number);
  if (!RegExp(r'^62[0-9]{8,13}$').hasMatch(normalized)) {
    throw const FormatException('Nomor WhatsApp tidak valid.');
  }
  return Uri.https('wa.me', '/$normalized', {'text': message}).toString();
}

String mapsUrl(double latitude, double longitude) {
  if (!latitude.isFinite ||
      !longitude.isFinite ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180) {
    throw const FormatException('Koordinat tidak valid.');
  }
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$latitude,$longitude',
  }).toString();
}

/// Hanya membuka draf WhatsApp/Maps; tidak mengirim pesan atau melakukan booking.
Future<bool> openExternal(
  BuildContext context,
  String Function() target, {
  String failMessage = 'Aplikasi tujuan tidak dapat dibuka.',
}) async {
  try {
    final uri = Uri.parse(target());
    if (uri.scheme != 'https' ||
        !{'wa.me', 'www.google.com'}.contains(uri.host)) {
      throw const FormatException();
    }
    final launcher = ExternalLinks.of(context);
    final opened =
        await (launcher?.call(uri) ??
            launchUrl(uri, mode: LaunchMode.externalApplication));
    if (!opened) showToast(failMessage);
    return opened;
  } catch (_) {
    showToast(failMessage);
    return false;
  }
}
