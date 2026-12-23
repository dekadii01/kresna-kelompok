import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/app_exception.dart';

import 'fixture.dart';

/// Pengaman tingkat database untuk aturan R1–R4. DAO tetap memvalidasi
/// lebih dulu; constraint ini mencegah data rusak bila ada jalur yang lolos.
void main() {
  late DbFixture fx;
  late Database db;
  late int owner, pencari, pencari2, kos, kamarA, kamarB;

  setUp(() async {
    fx = await DbFixture.create();
    db = (await fx.open(seed: false)).db;
    Future<int> user(String email, String role) => db.insert('users', {
      'nama': email,
      'email': email,
      'password_hash': 'h',
      'salt': 's',
      'role': role,
      'status_verifikasi': role == 'pemilik' ? 'approved' : null,
      'dibuat_pada': '2026-12-23',
    });
    owner = await user('pemilik@uji.id', 'pemilik');
    pencari = await user('pencari@uji.id', 'pencari');
    pencari2 = await user('pencari2@uji.id', 'pencari');
    kos = await db.insert('kos', _kos(owner));
    kamarA = await db.insert('kamar', _kamar(kos, 'A1'));
    kamarB = await db.insert('kamar', _kamar(kos, 'B1'));
  });
  tearDown(() => fx.dispose());

  Future<Object> failure(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (e) {
      return e;
    }
    fail('Operasi seharusnya ditolak database.');
  }

  Map<String, Object?> hunian(int kamar, {int? user, String? keluar}) => {
    'kamar_id': kamar,
    'user_id': user,
    'nama': 'Penghuni',
    'no_hp': '081234567890',
    'asal': 'Denpasar',
    'tanggal_masuk': '2026-12-01',
    'tanggal_keluar': keluar,
  };

  test('nomor kamar unik per kos tanpa beda kapital dan spasi', () async {
    for (final nomor in ['a1', ' A1 ', 'A1']) {
      final e = await failure(() => db.insert('kamar', _kamar(kos, nomor)));
      expect(
        friendlyDbError(e, unique: 'Nomor kamar sudah dipakai.').message,
        'Nomor kamar sudah dipakai.',
        reason: nomor,
      );
    }
    // Nomor sama di kos lain diperbolehkan.
    final kos2 = await db.insert('kos', _kos(owner));
    expect(await db.insert('kamar', _kamar(kos2, 'A1')), isPositive);
  });

  test('satu penghuni aktif per kamar dan per akun; riwayat tetap', () async {
    await db.insert('penghuni', hunian(kamarA, user: pencari));
    // Kamar sama, penghuni aktif kedua.
    expect(
      friendlyDbError(
        await failure(() => db.insert('penghuni', hunian(kamarA))),
      ).message,
      contains('sudah tercatat'),
    );
    // Akun sama aktif di kamar lain.
    await failure(() => db.insert('penghuni', hunian(kamarB, user: pencari)));
    // Riwayat keluar tidak menghalangi hunian baru.
    await db.insert(
      'penghuni',
      hunian(kamarB, user: pencari2, keluar: '2026-12-10'),
    );
    expect(
      await db.insert('penghuni', hunian(kamarB, user: pencari2)),
      isPositive,
    );
    // Akun dihapus: relasi dilepas, riwayat hunian tidak ikut terhapus.
    await db.delete('users', where: 'id = ?', whereArgs: [pencari]);
    expect(await count(db, 'penghuni', 'user_id IS NULL'), 1);
    expect(await count(db, 'penghuni'), 3);
  });

  test(
    'guard hapus: kos berkamar, kamar berpenghuni, pemilik berkos',
    () async {
      await db.insert('penghuni', hunian(kamarA, keluar: '2026-12-05'));
      final kosError = await failure(
        () => db.delete('kos', where: 'id = ?', whereArgs: [kos]),
      );
      expect(friendlyDbError(kosError).message, contains('masih dipakai'));
      await failure(
        () => db.delete('kamar', where: 'id = ?', whereArgs: [kamarA]),
      );
      await failure(
        () => db.delete('users', where: 'id = ?', whereArgs: [owner]),
      );
      // Kamar tanpa riwayat boleh dihapus.
      expect(await db.delete('kamar', where: 'id = ?', whereArgs: [kamarB]), 1);
    },
  );

  test('foreign key menolak relasi ke data yang tidak ada', () async {
    await failure(() => db.insert('kamar', _kamar(9999, 'Z1')));
    await failure(() => db.insert('kos', _kos(9999)));
    await failure(() => db.insert('penghuni', hunian(9999)));
  });

  test('CHECK wilayah, titik Bali, WA, harga, utilitas dan tanggal', () async {
    final invalidKos = <Map<String, Object?>>[
      {..._kos(owner), 'kota': 'Jakarta'},
      {..._kos(owner), 'jenis': 'campur'},
      {..._kos(owner), 'latitude': -6.2},
      {..._kos(owner), 'longitude': 116.0},
      {..._kos(owner), 'no_wa': '0812-345-678'},
      {..._kos(owner), 'no_wa': '081234'},
      {..._kos(owner), 'nama': '   '},
      {..._kos(owner), 'dibuat_pada': '23-12-2026'},
    ];
    for (final row in invalidKos) {
      await failure(() => db.insert('kos', row));
    }
    final invalidKamar = <Map<String, Object?>>[
      {..._kamar(kos, 'X1'), 'harga': 0},
      {..._kamar(kos, 'X2'), 'harga': 1000000001},
      {..._kamar(kos, 'X3'), 'deposit': -1},
      {..._kamar(kos, 'X4'), 'listrik': 'gratis'},
      {..._kamar(kos, 'X5'), 'air': null},
    ];
    for (final row in invalidKamar) {
      await failure(() => db.insert('kamar', row));
    }
    final invalidHunian = <Map<String, Object?>>[
      {...hunian(kamarA), 'tanggal_keluar': '2026-11-30'},
      {...hunian(kamarA), 'akhir_sewa': '2026-12-01'},
      {...hunian(kamarA), 'tagihan_mulai': '2026-13'},
      {...hunian(kamarA), 'tanggal_masuk': '2026/12/01'},
      {...hunian(kamarA), 'harga_sewa': 0},
    ];
    for (final row in invalidHunian) {
      await failure(() => db.insert('penghuni', row));
    }
    expect(await count(db, 'penghuni'), 0);
  });

  test('deposit: kembali ≤ diterima ≤ wajib', () async {
    final id = await db.insert('penghuni', {
      ...hunian(kamarA),
      'deposit_wajib': 500000,
    });
    Future<void> set(Map<String, Object?> v) =>
        db.update('penghuni', v, where: 'id = ?', whereArgs: [id]);
    await set({'deposit_diterima': 500000, 'deposit_dikembalikan': 200000});
    await failure(() => set({'deposit_diterima': 600000}));
    await failure(() => set({'deposit_dikembalikan': 500001}));
    await failure(() => set({'deposit_catatan': 'x' * 301}));
    final row = (await db.query(
      'penghuni',
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    expect(row['deposit_diterima'], 500000);
    expect(row['deposit_dikembalikan'], 200000);
  });

  test('users: email ternormalisasi unik dan admin selalu aktif', () async {
    Map<String, Object?> akun(
      String email,
      String role, {
      String aktif = 'aktif',
    }) => {
      'nama': 'Uji',
      'email': email,
      'password_hash': 'h',
      'salt': 's',
      'role': role,
      'status_aktif': aktif,
      'status_verifikasi': role == 'pemilik' ? 'pending' : null,
      'dibuat_pada': '2026-12-23',
    };
    await failure(() => db.insert('users', akun('pencari@uji.id', 'pencari')));
    await failure(() => db.insert('users', akun('Besar@Uji.id', 'pencari')));
    await failure(
      () =>
          db.insert('users', akun('admin@uji.id', 'admin', aktif: 'nonaktif')),
    );
    await failure(
      () => db.insert('users', {
        ...akun('p@uji.id', 'pemilik'),
        'status_verifikasi': null,
      }),
    );
  });
}

Map<String, Object?> _kos(int owner) => {
  'owner_id': owner,
  'nama': 'Kos Uji',
  'alamat': 'Jl. Uji No. 1, Renon, Denpasar',
  'kota': 'Denpasar',
  'jenis': 'Campur',
  'no_wa': '081234567890',
  'latitude': -8.65,
  'longitude': 115.22,
  'dibuat_pada': '2026-12-23',
};

Map<String, Object?> _kamar(int kos, String nomor) => {
  'kos_id': kos,
  'nomor': nomor,
  'tipe': 'AC',
  'harga': 1000000,
  'fasilitas': 'AC|Wi-Fi',
};
