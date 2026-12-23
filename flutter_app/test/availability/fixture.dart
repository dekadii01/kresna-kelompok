import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/schema.dart';

import '../database/fixture.dart';

/// Skema produksi lengkap (pengajuan, sewa_lanjutan dan trigger R5).
final availabilityPlan = AppSchema.current;

/// Data kecil: satu pemilik, dua kos, kamar sesuai kebutuhan tes.
class AvailabilityData {
  AvailabilityData._(this.fx, this.db, this.owner, this.owner2, this.user);
  final DbFixture fx;
  final Database db;
  final int owner, owner2, user;
  int _seq = 0;

  static Future<AvailabilityData> create() async {
    final fx = await DbFixture.create(); // hari ini 2026-12-23 WITA
    final db = (await fx.open(seed: false, schema: availabilityPlan)).db;
    Future<int> akun(String email, String role) => db.insert('users', {
      'nama': email,
      'email': email,
      'password_hash': 'h',
      'salt': 's',
      'role': role,
      'status_verifikasi': role == 'pemilik' ? 'approved' : null,
      'dibuat_pada': '2026-12-01',
    });
    return AvailabilityData._(
      fx,
      db,
      await akun('pemilik@uji.id', 'pemilik'),
      await akun('pemilik2@uji.id', 'pemilik'),
      await akun('pencari@uji.id', 'pencari'),
    );
  }

  Future<void> dispose() => fx.dispose();

  Future<int> kos({int? ownerId}) => db.insert('kos', {
    'owner_id': ownerId ?? owner,
    'nama': 'Kos ${++_seq}',
    'alamat': 'Jl. Uji, Renon, Denpasar',
    'kota': 'Denpasar',
    'jenis': 'Campur',
    'no_wa': '081234567890',
    'latitude': -8.65,
    'longitude': 115.22,
    'dibuat_pada': '2026-12-01',
  });

  Future<int> kamar(int kosId) => db.insert('kamar', {
    'kos_id': kosId,
    'nomor': 'K${++_seq}',
    'tipe': 'AC',
    'harga': 1000000,
  });

  Future<int> hunian(
    int kamarId, {
    String masuk = '2026-10-01',
    String? keluar,
    String? akhir,
  }) => db.insert('penghuni', {
    'kamar_id': kamarId,
    'nama': 'Penghuni ${++_seq}',
    'no_hp': '081234567890',
    'asal': 'Bali',
    'tanggal_masuk': masuk,
    'tanggal_keluar': keluar,
    'akhir_sewa': akhir,
  });

  Future<int> rencanaKeluar(
    int penghuniId,
    String tanggal, {
    String status = 'disetujui',
  }) => db.insert('sewa_lanjutan', {
    'penghuni_id': penghuniId,
    'pemohon_nama': 'Penghuni',
    'kos_nama_snapshot': 'Kos',
    'kamar_nomor_snapshot': 'K',
    'jenis': 'keluar',
    'status': status,
    'mulai': tanggal,
    'dibuat_pada': '2026-12-20',
  });

  /// Pengajuan; default reservasi terbuka (`diterima` tanpa penghuni).
  Future<int> pengajuan(
    int kamarId,
    String mulai,
    String akhir, {
    String status = 'diterima',
    int? penghuniId,
    int? userId,
  }) async {
    final u =
        userId ??
        await db.insert('users', {
          'nama': 'Pemesan',
          'email': 'p${++_seq}@uji.id',
          'password_hash': 'h',
          'salt': 's',
          'role': 'pencari',
          'dibuat_pada': '2026-12-01',
        });
    return db.insert('pengajuan', {
      'user_id': u,
      'kamar_id': kamarId,
      'nama': 'Pemesan $u',
      'no_hp': '081234567890',
      'asal': 'Bali',
      'rencana_masuk': mulai,
      'akhir_sewa': akhir,
      'harga_sewa': 1000000,
      'status': status,
      'penghuni_id': penghuniId,
      'dibuat_pada': '2026-12-20',
    });
  }
}
