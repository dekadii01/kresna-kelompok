import 'package:sqflite/sqflite.dart';

import '../models/auth.dart';

/// Kesalahan data yang aman ditampilkan ke pengguna (bahasa Indonesia).
///
/// DAO melempar turunan kelas ini untuk aturan bisnis/validasi; UI cukup
/// menampilkan [message]. Error SQL mentah tidak pernah diteruskan ke UI.
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/database/app_exception.dart`.
class DataException implements Exception {
  const DataException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Akses ditolak karena role/kepemilikan tidak sesuai, termasuk akses
/// langsung dengan ID milik akun lain.
class AccessDenied extends DataException {
  const AccessDenied([super.message = 'Data ini tidak tersedia untuk akunmu.']);
}

/// Sesi tidak lagi valid (akun dihapus/nonaktif).
class SessionInvalid extends DataException {
  const SessionInvalid([
    super.message = 'Sesi berakhir. Silakan masuk kembali.',
  ]);
}

/// Data yang diminta tidak ada (sudah dihapus atau ID salah).
class NotFound extends DataException {
  const NotFound([super.message = 'Data tidak ditemukan atau sudah dihapus.']);
}

/// Menerjemahkan pelanggaran constraint SQLite menjadi pesan ramah.
///
/// [unique], [foreignKey] dan [fallback] memberi pesan khusus konteks,
/// misalnya `unique: 'Nomor kamar sudah dipakai di kos ini.'`.
DataException friendlyDbError(
  Object error, {
  String? unique,
  String? foreignKey,
  String? fallback,
}) {
  if (error is DataException) return error;
  if (error is DatabaseException) {
    if (error.isUniqueConstraintError()) {
      return DataException(unique ?? 'Data yang sama sudah tercatat.');
    }
    final text = error.toString();
    if (text.contains('FOREIGN KEY')) {
      return DataException(
        foreignKey ??
            'Data masih dipakai oleh data lain sehingga tidak dapat '
                'diubah atau dihapus.',
      );
    }
    if (text.contains('CHECK constraint')) {
      return DataException(
        fallback ?? 'Ada nilai yang tidak valid. Periksa kembali isian form.',
      );
    }
    if (error.isNotNullConstraintError()) {
      return DataException(
        fallback ?? 'Ada data wajib yang belum diisi. Periksa kembali form.',
      );
    }
  }
  return DataException(
    fallback ?? 'Terjadi kesalahan saat menyimpan data. Coba lagi.',
  );
}

/// Pesan yang aman ditampilkan untuk error apa pun dari lapisan data.
///
/// Dipakai toast/`DataLoader.errorBuilder`: pesan domain (DataException,
/// AuthFailure A1) diteruskan, selain itu pesan generik tanpa detail SQL.
String errorMessage(
  Object error, {
  String fallback = 'Data belum dapat diproses. Coba lagi.',
}) => switch (error) {
  DataException(:final message) => message,
  AuthFailure(:final message) => message,
  DatabaseException() => friendlyDbError(error, fallback: fallback).message,
  _ => fallback,
};
