import 'package:sqflite/sqflite.dart';

import '../models/barang.dart';
import '../models/search.dart';
import '../models/user.dart';

class BarangFailure implements Exception {
  const BarangFailure(this.message);
  final String message;
}

class BarangDenied extends BarangFailure {
  const BarangDenied(super.message);
}

class BarangRules {
  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Isi nama barang.';
    return v.length > 80 ? 'Nama barang maksimal 80 karakter.' : null;
  }

  static String? quantity(String? value) {
    final v = (value ?? '').trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(v) ||
        (int.tryParse(v) ?? 0) < 1 ||
        (int.tryParse(v) ?? 0) > 100000) {
      return 'Jumlah harus berupa angka bulat minimal 1.';
    }
    return null;
  }

  static String? date(String? value, SearchCalendar calendar) {
    if (!calendar.isDate(value) || value!.compareTo('1900-01-01') < 0) {
      return 'Masukkan tanggal beli yang valid.';
    }
    if (value.compareTo(calendar.today()) > 0) {
      return 'Tanggal beli tidak boleh di masa depan.';
    }
    return null;
  }
}

class BarangInput {
  const BarangInput({
    required this.nama,
    required this.kategori,
    required this.jumlah,
    required this.kondisi,
    required this.tanggalBeli,
  });
  final String nama, kategori, kondisi, tanggalBeli;
  final int jumlah;
  void validate(SearchCalendar calendar) {
    final error =
        BarangRules.name(nama) ??
        (BarangOptions.categories.contains(kategori)
            ? null
            : 'Pilih kategori barang.') ??
        BarangRules.quantity('$jumlah') ??
        (BarangOptions.conditions.contains(kondisi)
            ? null
            : 'Pilih kondisi barang.') ??
        BarangRules.date(tanggalBeli, calendar);
    if (error != null) throw BarangFailure(error);
  }

  Map<String, Object?> toMap() => {
    'nama': nama.trim(),
    'kategori': kategori,
    'jumlah': jumlah,
    'kondisi': kondisi,
    'tanggal_beli': tanggalBeli,
  };
}

/// Adaptasi BarangDao referensi A6, semua read/write dilindungi dalam transaksi.
/// Koneksi R1 dan kalender R7 dipasok caller; tidak membuat sumber data kedua.
class BarangDao {
  BarangDao(this.db, {required this.calendar});
  final Database db;
  final SearchCalendar calendar;
  Future<BarangResidence?> _residence(DatabaseExecutor tx, int actorId) async {
    final users = await tx.query(
      'users',
      columns: ['role', 'status_aktif'],
      where: 'id = ?',
      whereArgs: [actorId],
      limit: 1,
    );
    if (users.isEmpty ||
        users.single['role'] != Role.pencari ||
        users.single['status_aktif'] != 'aktif') {
      throw const BarangDenied(
        'Catatan barang hanya tersedia untuk akun pencari aktif.',
      );
    }
    final rows = await tx.rawQuery(
      """SELECT p.id, k.nama AS kos_nama, km.nomor AS kamar_nomor
      FROM penghuni p JOIN kamar km ON km.id = p.kamar_id JOIN kos k ON k.id = km.kos_id
      WHERE p.user_id = ? AND p.tanggal_keluar IS NULL LIMIT 2""",
      [actorId],
    );
    if (rows.length > 1) {
      throw const BarangDenied('Relasi hunian perlu diperiksa pemilik.');
    }
    if (rows.isEmpty) return null;
    final r = rows.single;
    return BarangResidence(
      penghuniId: r['id'] as int,
      kosNama: r['kos_nama'] as String,
      kamarNomor: r['kamar_nomor'] as String,
    );
  }

  Future<BarangResidence> _active(
    DatabaseExecutor tx,
    int actorId, {
    int? expected,
  }) async {
    final r = await _residence(tx, actorId);
    if (r == null) {
      throw const BarangDenied(
        'Catatan barang tersedia setelah akunmu terhubung sebagai penghuni aktif.',
      );
    }
    if (expected != null && expected != r.penghuniId) {
      throw const BarangDenied(
        'Hunian berubah. Buka ulang daftar barang sebelum menyimpan.',
      );
    }
    return r;
  }

  /// Hunian dan item dibaca pada snapshot transaksi yang sama untuk form/detail.
  Future<(BarangResidence?, Barang?)> editor(int actorId, int? itemId) =>
      db.transaction((tx) async {
        final r = await _residence(tx, actorId);
        if (r == null) return (null, null);
        if (itemId == null) return (r, null);
        final rows = await tx.query(
          'barang',
          where: 'id = ? AND penghuni_id = ?',
          whereArgs: [itemId, r.penghuniId],
          limit: 1,
        );
        if (rows.isEmpty) {
          throw const BarangDenied(
            'Barang ini sudah dihapus atau tidak tersedia untuk akunmu.',
          );
        }
        return (r, Barang.fromMap(rows.single));
      });
  Future<BarangResidence?> residence(int actorId) =>
      db.transaction((tx) => _residence(tx, actorId));
  Future<BarangData> snapshot(int actorId) => db.transaction((tx) async {
    final r = await _residence(tx, actorId);
    if (r == null) return BarangData(null, []);
    final rows = await tx.query(
      'barang',
      where: 'penghuni_id = ?',
      whereArgs: [r.penghuniId],
      orderBy: 'nama COLLATE NOCASE, id',
    );
    return BarangData(r, rows.map(Barang.fromMap).toList());
  });
  Future<List<Barang>> list(int actorId) => db.transaction((tx) async {
    final r = await _active(tx, actorId);
    return (await tx.query(
      'barang',
      where: 'penghuni_id = ?',
      whereArgs: [r.penghuniId],
      orderBy: 'nama COLLATE NOCASE, id',
    )).map(Barang.fromMap).toList();
  });
  Future<Barang> get(int actorId, int id) => db.transaction((tx) async {
    final r = await _active(tx, actorId);
    final rows = await tx.query(
      'barang',
      where: 'id = ? AND penghuni_id = ?',
      whereArgs: [id, r.penghuniId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const BarangDenied(
        'Barang ini sudah dihapus atau tidak tersedia untuk akunmu.',
      );
    }
    return Barang.fromMap(rows.single);
  });
  Future<int> create(
    int actorId,
    BarangInput input, {
    int? expectedPenghuniId,
  }) => db.transaction((tx) async {
    final r = await _active(tx, actorId, expected: expectedPenghuniId);
    input.validate(calendar);
    return tx.insert('barang', {...input.toMap(), 'penghuni_id': r.penghuniId});
  });
  Future<void> update(
    int actorId,
    int id,
    BarangInput input, {
    int? expectedPenghuniId,
  }) => db.transaction((tx) async {
    final r = await _active(tx, actorId, expected: expectedPenghuniId);
    input.validate(calendar);
    final n = await tx.update(
      'barang',
      input.toMap(),
      where: 'id = ? AND penghuni_id = ?',
      whereArgs: [id, r.penghuniId],
    );
    if (n == 0) {
      throw const BarangDenied(
        'Barang ini sudah dihapus atau tidak tersedia untuk akunmu.',
      );
    }
  });
  Future<void> delete(int actorId, int id) => db.transaction((tx) async {
    final r = await _active(tx, actorId);
    final n = await tx.delete(
      'barang',
      where: 'id = ? AND penghuni_id = ?',
      whereArgs: [id, r.penghuniId],
    );
    if (n == 0) {
      throw const BarangDenied(
        'Barang ini sudah dihapus atau tidak tersedia untuk akunmu.',
      );
    }
  });
}
