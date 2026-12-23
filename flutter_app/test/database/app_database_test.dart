import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/database/schema.dart';
import 'package:temu_kos/database/seed_data.dart';
import 'package:temu_kos/models/auth.dart';
import 'package:temu_kos/models/kamar.dart';
import 'package:temu_kos/models/kos.dart';
import 'package:temu_kos/models/penghuni.dart';
import 'package:temu_kos/models/user.dart';

import 'fixture.dart';

void main() {
  late DbFixture fx;
  setUp(() async => fx = await DbFixture.create());
  tearDown(() => fx.dispose());

  group('pembukaan dan schema', () {
    test('membuat schema terkini dengan FK aktif dan registry users', () async {
      final app = await fx.open(seed: false);
      expect(AppDatabase.isOpen, isTrue);
      expect(identical(AppDatabase.instance, app), isTrue);
      expect(await app.db.getVersion(), AppSchema.current.version);
      final fk = await app.db.rawQuery('PRAGMA foreign_keys');
      expect(fk.first.values.first, 1);
      final tables = (await app.db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name <> 'android_metadata'",
      )).map((r) => r['name']).toSet();
      expect(tables, {
        'users',
        'kos',
        'kamar',
        'penghuni',
        'favorit',
        'ulasan',
        'barang',
        'pengajuan',
        'tagihan',
        'pembayaran',
        'sewa_lanjutan',
      });
      final indexes = (await app.db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'ux_%'",
      )).map((r) => r['name']).toSet();
      expect(
        indexes,
        containsAll([
          'ux_kamar_kos_nomor',
          'ux_penghuni_kamar_aktif',
          'ux_penghuni_user_aktif',
        ]),
      );
      expect(await count(app.db, 'users'), 0);
    });

    test('pemanggilan bersamaan berbagi satu koneksi', () async {
      final results = await Future.wait([fx.open(), fx.open(), fx.open()]);
      expect(identical(results[0], results[1]), isTrue);
      expect(identical(results[1], results[2]), isTrue);
      expect(await count(results.first.db, 'users'), 13);
    });

    test('gagal membuka dapat dicoba ulang dari awal (Splash retry)', () async {
      // Path berupa folder: openDatabase gagal.
      final folder = Directory(p.join(fx.directory.path, 'bukan-file'))
        ..createSync();
      await expectLater(
        AppDatabase.open(factory: databaseFactoryFfi, path: folder.path),
        throwsA(anything),
      );
      expect(AppDatabase.isOpen, isFalse);
      expect(() => AppDatabase.instance, throwsStateError);
      final app = await fx.open();
      expect(await count(app.db, 'users'), 13);
    });

    test('onUpgrade hanya menambah part baru tanpa seed ulang', () async {
      var app = await fx.open();
      await app.db.delete('kos', where: "nama = 'Kos Bukit Asri'");
      final next = AppSchema.current.version + 1;
      final plan = SchemaPlan(
        version: next,
        parts: [
          ...AppSchema.current.parts,
          SchemaPart('catatan uji', const [
            'CREATE TABLE catatan_uji (id INTEGER PRIMARY KEY, '
                'kos_id INTEGER NOT NULL REFERENCES kos(id))',
          ], since: next),
        ],
      );
      app = await fx.reopen(schema: plan);
      expect(await app.db.getVersion(), next);
      expect(await count(app.db, 'catatan_uji'), 0);
      expect(await count(app.db, 'kos'), 5);
      expect(await count(app.db, 'users'), 13);
    });

    test('database dari versi lebih baru ditolak tanpa dihapus', () async {
      var app = await fx.open();
      await app.db.setVersion(9);
      await AppDatabase.close();
      await expectLater(fx.open(), throwsA(anything));
      expect(AppDatabase.isOpen, isFalse);
      final raw = await databaseFactoryFfi.openDatabase(fx.path);
      expect(await count(raw, 'users'), 13);
      await raw.close();
    });
  });

  group('seed sekali', () {
    test(
      'restart tidak menggandakan atau mengembalikan data terhapus',
      () async {
        var app = await fx.open();
        final before = {
          for (final t in ['users', 'kos', 'kamar', 'penghuni'])
            t: await count(app.db, t),
        };
        expect(before, {'users': 13, 'kos': 6, 'kamar': 21, 'penghuni': 12});

        await app.db.delete('kos', where: "nama = 'Kos Bukit Asri'");
        app = await fx.reopen();
        app = await fx.reopen();
        expect(await count(app.db, 'users'), 13);
        expect(await count(app.db, 'kos'), 5);
        expect(await count(app.db, 'kamar'), 21);
        expect(await count(app.db, 'penghuni'), 12);
      },
    );

    test('seed=false membuat database kosong', () async {
      final app = await fx.open(seed: false);
      for (final t in ['users', 'kos', 'kamar', 'penghuni']) {
        expect(await count(app.db, t), 0, reason: t);
      }
    });

    test('data demo konsisten dengan aturan bisnis', () async {
      final app = await fx.open();
      final db = app.db;
      // Kamar terisi = penghuni aktif; tiap kamar maksimal satu.
      expect(await count(db, 'penghuni', 'tanggal_keluar IS NULL'), 10);
      expect(await count(db, 'penghuni', 'tanggal_keluar IS NOT NULL'), 2);
      // Akun penghuni tertaut adalah pencari aktif.
      final linked = await db.rawQuery(
        'SELECT u.role, u.status_aktif FROM penghuni ph '
        'JOIN users u ON u.id = ph.user_id WHERE ph.tanggal_keluar IS NULL',
      );
      expect(linked, hasLength(2));
      expect(linked.every((r) => r['role'] == 'pencari'), isTrue);
      // Snapshot harga hunian = harga kamar; bulan tagihan = bulan berjalan.
      expect(
        await count(
          db,
          'penghuni ph',
          'harga_sewa <> (SELECT harga FROM kamar WHERE id = ph.kamar_id)',
        ),
        0,
      );
      expect(await count(db, 'penghuni', "tagihan_mulai = '2026-12'"), 12);
      // Tanggal relatif hari pertama dibuka (WITA).
      final komang = Penghuni.fromMap(
        (await db.query('penghuni', where: "nama = 'Komang Adi'")).single,
      );
      expect(komang.tanggalMasuk, '2026-09-01');
      expect(komang.isActive, isTrue);
      expect(komang.akhirSewa, isNull);
      final bima = Penghuni.fromMap(
        (await db.query('penghuni', where: "nama = 'Bima Pratama'")).single,
      );
      expect(bima.tanggalKeluar, '2026-08-31');
      expect(bima.kamarId, komang.kamarId);
      // Admin terlindungi; pemilik punya status verifikasi.
      expect(await count(db, 'users', "role = 'admin'"), 1);
      expect(
        await count(
          db,
          'users',
          "role = 'pemilik' AND status_verifikasi IS NULL",
        ),
        0,
      );
    });

    test('SeedRefs memetakan kunci stabil ke ID', () async {
      final app = await fx.open(seed: false);
      final refs = await app.db.transaction(SeedData.run);
      expect(refs.users, hasLength(13));
      expect(refs.kos, hasLength(6));
      expect(refs.kamar, hasLength(21));
      expect(refs.penghuni, hasLength(12));
      final teduh = Kos.fromMap(
        (await app.db.query(
          'kos',
          where: 'id = ?',
          whereArgs: [refs.kos['Kos Teduh']],
        )).single,
      );
      expect(teduh.ownerId, refs.users['rani@temukos.id']);
      expect(teduh.locationLabel, 'Renon, Denpasar');
      final a1 = Kamar.fromMap(
        (await app.db.query(
          'kamar',
          where: 'id = ?',
          whereArgs: [refs.kamar['A1']],
        )).single,
      );
      expect(a1.kosId, teduh.id);
      expect(a1.fasilitas, contains('Meja belajar'));
      expect(a1.biaya.listrik, 'konfirmasi');
      expect(a1.statusLabel, 'Kosong');
    });
  });

  group('auth A1 pada database bersama', () {
    test(
      'akun demo dapat masuk; nonaktif ditolak; tanggal registrasi WITA',
      () async {
        final app = await fx.open();
        final admin = await app.users.login(
          'admin@temukos.id',
          SeedData.demoPassword,
        );
        expect(admin.role, Role.admin);
        final kadek = await app.users.login(
          'KADEK@temukos.id ',
          SeedData.demoPassword,
        );
        expect(kadek.statusVerifikasi, Verification.pending);
        await expectLater(
          app.users.login('yoga@temukos.id', SeedData.demoPassword),
          throwsA(isA<AuthFailure>()),
        );
        await expectLater(
          app.users.login('rani@temukos.id', 'salah123'),
          throwsA(isA<AuthFailure>()),
        );
        final baru = await app.users.register(
          nama: 'Pencari Baru',
          email: 'baru@temukos.id',
          password: 'rahasia1',
          role: Role.pencari,
        );
        expect(baru.dibuatPada, '2026-12-23');
        // Tersimpan setelah restart.
        final reopened = await fx.reopen();
        expect(
          (await reopened.users.findById(baru.id))?.email,
          'baru@temukos.id',
        );
      },
    );
  });

  group('requireActor', () {
    test('memeriksa keberadaan, status aktif dan role dari DB', () async {
      final app = await fx.open();
      final db = app.db;
      Future<int> userId(String email) async =>
          (await db.query(
                'users',
                where: 'email = ?',
                whereArgs: [email],
              )).single['id']
              as int;

      final rani = await userId('rani@temukos.id');
      final user = await requireActor(db, rani, roles: {Role.pemilik});
      expect(user.nama, 'Rani Ayu');
      await expectLater(
        requireActor(db, rani, roles: {Role.admin}),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        requireActor(db, 99999),
        throwsA(isA<SessionInvalid>()),
      );
      await expectLater(
        requireActor(db, await userId('yoga@temukos.id')),
        throwsA(isA<SessionInvalid>()),
      );

      // Dapat dipakai di dalam transaksi tanpa transaksi bersarang; status
      // yang baru diubah di transaksi yang sama ikut terbaca.
      final alya = await userId('alya@temukos.id');
      await expectLater(
        db.transaction((txn) async {
          await txn.update(
            'users',
            {'status_aktif': 'nonaktif'},
            where: 'id = ?',
            whereArgs: [alya],
          );
          await requireActor(txn, alya);
        }),
        throwsA(isA<SessionInvalid>()),
      );
      expect((await requireActor(db, alya)).isActive, isTrue);
    });
  });
}
