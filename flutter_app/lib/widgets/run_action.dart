import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../database/app_exception.dart';
import 'data_loader.dart';
import 'sheet.dart';

/// Menjalankan mutasi DAO: true bila berhasil, selain itu pesan ramah tampil.
/// Sesi yang tidak lagi sah mengakhiri sesi dan kembali ke Login.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final state = AppScope.read(context);
  try {
    await action();
    return true;
  } on SessionInvalid catch (e) {
    await state.signOut(notice: e.message);
  } catch (e) {
    showToast(errorMessage(e));
  }
  return false;
}

/// `DataLoader.errorBuilder` standar: pesan DAO + tombol coba lagi.
Widget loadError(BuildContext context, Object error, VoidCallback retry) =>
    ErrorView(message: errorMessage(error), onRetry: retry);
