import 'package:temu_kos/database/barang_dao.dart';
import 'package:temu_kos/database/barang_schema.dart';

import '../auth/fixture.dart';
import '../search/fixture.dart';

class BarangFixture {
  BarangFixture(this.auth);
  final AuthFixture auth;
  BarangDao get dao => BarangDao(auth.db, calendar: CalendarFixture());
  static Future<BarangFixture> create() async {
    final f = await AuthFixture.create();
    final db = f.db;
    await db.execute('PRAGMA foreign_keys = ON');
    for (final u in [
      (1, 'pencari'),
      (2, 'pencari'),
      (3, 'pencari'),
      (4, 'admin'),
      (5, 'pencari'),
      (9, 'pemilik'),
    ]) {
      await db.insert('users', {
        'id': u.$1,
        'nama': 'User ${u.$1}',
        'email': '${u.$1}@test.id',
        'password_hash': 'unused',
        'salt': 'unused',
        'role': u.$2,
        'status_aktif': u.$1 == 5 ? 'nonaktif' : 'aktif',
        'status_verifikasi': u.$2 == 'pemilik' ? 'approved' : null,
        'dibuat_pada': '2026-12-01',
      });
    }
    // Bentuk minimum kontrak R1/R4, hanya di tes. Tidak masuk runtime A6.
    await db.execute(
      'CREATE TABLE kos(id INTEGER PRIMARY KEY, nama TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE kamar(id INTEGER PRIMARY KEY,kos_id INTEGER REFERENCES kos(id),nomor TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE penghuni(id INTEGER PRIMARY KEY,user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,kamar_id INTEGER REFERENCES kamar(id),tanggal_keluar TEXT)',
    );
    for (final k in [(30, 'Kos Teduh'), (31, 'Kos Ruang')]) {
      await db.insert('kos', {'id': k.$1, 'nama': k.$2});
    }
    for (final k in [(20, 30, 'A1'), (21, 31, 'B1')]) {
      await db.insert('kamar', {'id': k.$1, 'kos_id': k.$2, 'nomor': k.$3});
    }
    await db.insert('penghuni', {'id': 10, 'user_id': 1, 'kamar_id': 20});
    await db.insert('penghuni', {'id': 11, 'user_id': 2, 'kamar_id': 21});
    await db.insert('penghuni', {
      'id': 12,
      'user_id': 1,
      'kamar_id': 21,
      'tanggal_keluar': '2026-11-30',
    });
    await db.execute(BarangSchema.create);
    await db.execute(BarangSchema.index);
    return BarangFixture(f);
  }

  Future<void> dispose() => auth.dispose();
}

BarangInput item({
  String nama = 'Lampu meja',
  String kategori = 'Elektronik',
  int jumlah = 1,
  String kondisi = 'Baik',
  String tanggal = '2026-12-01',
}) => BarangInput(
  nama: nama,
  kategori: kategori,
  jumlah: jumlah,
  kondisi: kondisi,
  tanggalBeli: tanggal,
);
