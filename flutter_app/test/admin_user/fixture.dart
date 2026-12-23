import 'package:temu_kos/database/user_dao.dart';
import 'package:temu_kos/database/barang_schema.dart';
import 'package:temu_kos/database/social_schema.dart';
import 'package:temu_kos/utils/password.dart';

import '../auth/fixture.dart';

/// Kontrak minimum tabel R1/R4/A5/Bima, hanya fixture tes, bukan schema runtime.
class AdminFixture {
  AdminFixture(this.auth);
  final AuthFixture auth;
  UserDao get users => auth.users;
  static Future<AdminFixture> create() async {
    final f = await AuthFixture.create();
    final db = f.db;
    await db.execute('PRAGMA foreign_keys = ON');
    for (final u in [
      (1, 'Admin Satu', 'admin', null),
      (2, 'Alya', 'pencari', null),
      (3, 'Nadia', 'pencari', null),
      (4, 'Pemilik Kos', 'pemilik', 'approved'),
      (5, 'Pemilik Baru', 'pemilik', 'pending'),
      (11, 'Admin Dua', 'admin', null),
    ]) {
      final salt = 'salt-test-${u.$1}';
      await db.insert('users', {
        'id': u.$1,
        'nama': u.$2,
        'email': 'user${u.$1}@test.id',
        'password_hash': PasswordHasher.hash('rahasia123', salt),
        'salt': salt,
        'role': u.$3,
        'status_aktif': u.$1 == 3 ? 'nonaktif' : 'aktif',
        'status_verifikasi': u.$4,
        'dibuat_pada': '2026-12-01',
      });
    }
    await db.execute(
      'CREATE TABLE kos(id INTEGER PRIMARY KEY,owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,nama TEXT NOT NULL)',
    );
    await db.insert('kos', {'id': 30, 'owner_id': 4, 'nama': 'Kos Uji'});
    await db.execute(
      'CREATE TABLE kamar(id INTEGER PRIMARY KEY,kos_id INTEGER REFERENCES kos(id),nomor TEXT)',
    );
    await db.insert('kamar', {'id': 20, 'kos_id': 30, 'nomor': 'A1'});
    await db.execute(
      'CREATE TABLE penghuni(id INTEGER PRIMARY KEY,kamar_id INTEGER REFERENCES kamar(id),user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,nama TEXT,tanggal_keluar TEXT,deposit_wajib INTEGER,deposit_diterima INTEGER,deposit_dikembalikan INTEGER)',
    );
    await db.insert('penghuni', {
      'id': 10,
      'kamar_id': 20,
      'user_id': 2,
      'nama': 'Alya snapshot',
      'deposit_wajib': 500000,
      'deposit_diterima': 300000,
      'deposit_dikembalikan': 100000,
    });
    await db.insert('penghuni', {
      'id': 12,
      'kamar_id': 20,
      'user_id': 2,
      'nama': 'Alya riwayat',
      'tanggal_keluar': '2026-11-30',
      'deposit_wajib': 0,
      'deposit_diterima': 0,
      'deposit_dikembalikan': 0,
    });
    await db.execute(
      'CREATE TABLE pembayaran(id INTEGER PRIMARY KEY,penghuni_id INTEGER REFERENCES penghuni(id) ON DELETE RESTRICT,jumlah INTEGER)',
    );
    await db.execute(
      'CREATE TABLE tagihan(id INTEGER PRIMARY KEY,penghuni_id INTEGER REFERENCES penghuni(id) ON DELETE RESTRICT,jumlah INTEGER)',
    );
    await db.execute(BarangSchema.create);
    await db.insert('pembayaran', {
      'id': 100,
      'penghuni_id': 10,
      'jumlah': 400000,
    });
    await db.insert('tagihan', {
      'id': 101,
      'penghuni_id': 10,
      'jumlah': 1000000,
    });
    await db.insert('barang', {
      'id': 102,
      'penghuni_id': 10,
      'nama': 'Lampu pribadi',
      'kategori': 'Elektronik',
      'jumlah': 1,
      'kondisi': 'Baik',
      'tanggal_beli': '2026-12-01',
    });
    await db.execute(SocialSchema.favorit);
    await db.execute(SocialSchema.ulasan);
    for (final table in ['favorit', 'ulasan']) {
      await db.insert(table, {
        'id': 200,
        'user_id': 2,
        'kos_id': 30,
        if (table == 'ulasan') ...{
          'rating': 2,
          'komentar': 'Ulasan uji',
          'dibuat_pada': '2026-12-01',
        },
      });
      await db.insert(table, {
        'id': 201,
        'user_id': 3,
        'kos_id': 30,
        if (table == 'ulasan') ...{
          'rating': 4,
          'komentar': 'Ulasan uji',
          'dibuat_pada': '2026-12-01',
        },
      });
    }
    await db.execute(
      'CREATE TABLE pengajuan(id INTEGER PRIMARY KEY,user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,status TEXT,penghuni_id INTEGER REFERENCES penghuni(id))',
    );
    await db.insert('pengajuan', {
      'id': 300,
      'user_id': 2,
      'status': 'diterima',
      'penghuni_id': 10,
    });
    await db.insert('pengajuan', {
      'id': 301,
      'user_id': 3,
      'status': 'menunggu',
    });
    await db.execute(
      'CREATE TABLE sewa_lanjutan(id INTEGER PRIMARY KEY,user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,penghuni_id INTEGER REFERENCES penghuni(id) ON DELETE RESTRICT,pemohon_nama TEXT)',
    );
    await db.insert('sewa_lanjutan', {
      'id': 400,
      'user_id': 2,
      'penghuni_id': 10,
      'pemohon_nama': 'Alya snapshot',
    });
    return AdminFixture(f);
  }

  Future<void> dispose() => auth.dispose();
}
