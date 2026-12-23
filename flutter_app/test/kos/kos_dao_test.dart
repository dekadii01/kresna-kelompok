import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/database/kos_dao.dart';
import 'package:temu_kos/database/kos_search_repository.dart';
import 'package:temu_kos/database/schema.dart';

import '../availability/fixture.dart';
import '../database/fixture.dart';

KosInput input({
  String nama = '  Kos Baru  ',
  String alamat = 'Jl. Baru No. 1, Renon, Denpasar',
  String kota = 'Denpasar',
  String jenis = 'Putri',
  String noWa = '0812-3456 7890',
  double lat = -8.67,
  double lng = 115.22,
  String? foto,
  String? deskripsi,
  int? luas,
}) => KosInput(
  nama: nama,
  alamat: alamat,
  kota: kota,
  jenis: jenis,
  noWa: noWa,
  latitude: lat,
  longitude: lng,
  fotoPath: foto,
  deskripsi: deskripsi,
  luasKamar: luas,
);

void main() {
  late DbFixture fx;
  late AppDatabase app;
  late Map<String, int> users;

  Future<void> openWith({SchemaPlan? schema}) async {
    app = await fx.open(schema: schema);
    users = {
      for (final r in await app.db.query('users', columns: ['id', 'email']))
        r['email'] as String: r['id'] as int,
    };
  }

  int u(String name) => users['$name@temukos.id']!;

  setUp(() async => fx = await DbFixture.create()); // 2026-12-23 WITA
  tearDown(() => fx.dispose());

  group('schema produksi v1 (tanpa tabel domain B1/A5)', () {
    setUp(() => openWith());

    test(
      'pencarian: hanya kos publik berkamar kosong, kamar urut harga',
      () async {
        expect(DbTables.has('pengajuan'), isFalse);
        expect(DbTables.has('ulasan'), isFalse);
        final rows = await app.kos.searchable();
        expect(rows.map((l) => l.kos.nama), [
          'Kos Lumbung',
          'Kos Ruang',
          'Kos Sela',
          'Kos Teduh',
        ]);
        final teduh = rows.last;
        expect(teduh.emptyRooms.map((r) => r.nomor), ['A3', 'A1']);
        expect(teduh.minPrice, 1000000);
        expect(teduh.totalRooms, 5);
        expect(teduh.ratingAvg, isNull);
        expect(teduh.reviewCount, 0);
        // Pemilik pending (Kos Pesisir) dan kos tanpa kamar tidak tampil.
        expect(rows.any((l) => l.kos.nama == 'Kos Pesisir'), isFalse);
        expect(rows.any((l) => l.kos.nama == 'Kos Bukit Asri'), isFalse);
      },
    );

    test('pencarian dengan periode memakai R5 dan validasi periode', () async {
      final rows = await app.kos.searchable(
        start: '2027-01-01',
        end: '2027-02-01',
      );
      expect(
        rows
            .firstWhere((l) => l.kos.nama == 'Kos Teduh')
            .emptyRooms
            .map((r) => r.nomor),
        ['A3', 'A1'],
      );
      await expectLater(
        app.kos.searchable(start: '2027-02-01', end: '2027-01-01'),
        throwsA(isA<DataException>()),
      );
    });

    test(
      'detail publik menolak pemilik belum disetujui dan ID hilang',
      () async {
        final ids = {
          for (final r in await app.db.query('kos')) r['nama']: r['id'] as int,
        };
        final teduh = await app.kos.publicDetail(ids['Kos Teduh']!);
        expect(teduh.ownerNama, 'Rani Ayu');
        await expectLater(
          app.kos.publicDetail(ids['Kos Pesisir']!),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(app.kos.publicDetail(9999), throwsA(isA<NotFound>()));
        // Pemilik dinonaktifkan: kosnya hilang dari publik.
        await app.db.update(
          'users',
          {'status_aktif': 'nonaktif'},
          where: 'id = ?',
          whereArgs: [u('rani')],
        );
        expect(
          (await app.kos.searchable()).map((l) => l.kos.nama),
          isNot(contains('Kos Teduh')),
        );
      },
    );

    test('daftar milik sendiri dengan hitungan kamar, terisolasi', () async {
      final mine = await app.kos.listOwned(u('rani'));
      expect(mine.map((o) => o.kos.nama), [
        'Kos Bukit Asri',
        'Kos Lumbung',
        'Kos Teduh',
      ]);
      final teduh = mine.last;
      expect(
        [teduh.totalRooms, teduh.occupiedRooms, teduh.emptyRooms],
        [5, 3, 2],
      );
      expect((await app.kos.listOwned(u('arif'))).map((o) => o.kos.nama), [
        'Kos Ruang',
        'Kos Sela',
      ]);
      // Akses langsung ID kos milik orang lain ditolak.
      await expectLater(
        app.kos.getOwned(u('arif'), teduh.kos.id),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        app.kamar.listForOwner(u('arif'), kosId: teduh.kos.id),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        app.kos.listOwned(u('alya')),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        app.kos.listOwned(u('yoga')),
        throwsA(isA<SessionInvalid>()),
      );
      final rooms = await app.kamar.listForOwner(
        u('rani'),
        kosId: teduh.kos.id,
      );
      expect(rooms.map((r) => '${r.nomor}:${r.statusLabel}'), [
        'A1:Kosong',
        'A2:Terisi',
        'A3:Kosong',
        'A4:Terisi',
        'A5:Terisi',
      ]);
    });

    test(
      'tambah kos: validasi ulang di DAO, normalisasi, tanggal WITA',
      () async {
        for (final bad in [
          input(kota: 'Jakarta'),
          input(jenis: 'campur'),
          input(noWa: '0812'),
          input(lat: -6.2, lng: 106.8),
          input(nama: '   '),
          input(deskripsi: 'x' * 601),
          input(luas: 0),
        ]) {
          await expectLater(
            app.kos.create(u('rani'), bad),
            throwsA(isA<DataException>()),
          );
        }
        final id = await app.kos.create(u('kadek'), input(luas: 12));
        final row = (await app.db.query(
          'kos',
          where: 'id = ?',
          whereArgs: [id],
        )).single;
        expect(row['nama'], 'Kos Baru');
        expect(row['no_wa'], '081234567890');
        expect(row['owner_id'], u('kadek'));
        expect(row['dibuat_pada'], '2026-12-23');
        expect(row['luas_kamar'], 12);
        // Admin dan pencari tidak dapat menambah kos.
        await expectLater(
          app.kos.create(u('admin'), input()),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.kos.create(u('alya'), input()),
          throwsA(isA<AccessDenied>()),
        );
        // Tersimpan setelah aplikasi dibuka ulang.
        app = await fx.reopen();
        expect(
          (await app.kos.listOwned(u('kadek'))).map((o) => o.kos.nama),
          contains('Kos Baru'),
        );
      },
    );

    test(
      'ubah kos milik sendiri; foto lama dikembalikan saat diganti',
      () async {
        final id = await app.kos.create(u('rani'), input(foto: '/app/a.jpg'));
        expect(
          await app.kos.update(u('rani'), id, input(foto: '/app/a.jpg')),
          isNull,
        );
        expect(
          await app.kos.update(
            u('rani'),
            id,
            input(nama: 'Kos Ganti', foto: '/app/b.jpg'),
          ),
          '/app/a.jpg',
        );
        expect((await app.kos.getOwned(u('rani'), id)).nama, 'Kos Ganti');
        await expectLater(
          app.kos.update(u('arif'), id, input()),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.kos.update(u('rani'), id, input(kota: 'Jakarta')),
          throwsA(isA<DataException>()),
        );
        expect(await app.kos.photoUsage('/app/b.jpg'), 1);
      },
    );

    test(
      'hapus kos: ditolak bila berkamar, milik orang lain, lalu sukses',
      () async {
        final mine = {
          for (final o in await app.kos.listOwned(u('rani'))) o.kos.nama: o.kos,
        };
        await expectLater(
          app.kos.delete(u('rani'), mine['Kos Teduh']!.id),
          throwsA(
            isA<DataException>().having(
              (e) => e.message,
              'message',
              contains('5 kamar'),
            ),
          ),
        );
        await expectLater(
          app.kos.delete(u('arif'), mine['Kos Bukit Asri']!.id),
          throwsA(isA<AccessDenied>()),
        );
        expect(
          await app.kos.delete(u('rani'), mine['Kos Bukit Asri']!.id),
          isNull,
        );
        expect(await count(app.db, 'kos', "nama = 'Kos Bukit Asri'"), 0);
        expect(await count(app.db, 'kamar'), 21);
      },
    );

    test(
      'adapter A3 memetakan KosListing tanpa model persisten kedua',
      () async {
        final repo = KosSearchRepository(() => AppDatabase.instance.kos);
        final rows = await repo.searchable(
          start: '2027-01-01',
          end: '2027-02-01',
        );
        final teduh = rows.firstWhere((l) => l.kos.nama == 'Kos Teduh');
        expect(teduh.isPublic, isTrue);
        expect(teduh.kos.locationLabel, 'Renon, Denpasar');
        expect(teduh.kos.fotoPath, 'asset:teduh');
        expect(teduh.emptyRooms.map((r) => r.harga), [1000000, 1200000]);
        expect(teduh.emptyRooms.last.fasilitas, contains('Meja belajar'));
        expect(teduh.minPrice, 1000000);
      },
    );
  });

  group('schema lengkap (fixture B1/B6)', () {
    setUp(() => openWith(schema: availabilityPlan));

    test(
      'kamar direservasi tidak tampil tanpa periode, bebas di luar periode',
      () async {
        expect(DbTables.has('pengajuan'), isTrue);
        final a1 =
            (await app.db.query('kamar', where: "nomor = 'A1'")).single['id']
                as int;
        await app.db.insert('pengajuan', {
          'user_id': u('nadia'),
          'kamar_id': a1,
          'nama': 'Nadia',
          'no_hp': '081300000001',
          'asal': 'Denpasar',
          'rencana_masuk': '2027-01-10',
          'akhir_sewa': '2027-02-10',
          'harga_sewa': 1200000,
          'status': 'diterima',
          'dibuat_pada': '2026-12-22',
        });
        Future<List<String>> teduhRooms({String? start, String? end}) async =>
            (await app.kos.searchable(start: start, end: end))
                .firstWhere((l) => l.kos.nama == 'Kos Teduh')
                .emptyRooms
                .map((r) => r.nomor)
                .toList();
        expect(await teduhRooms(), ['A3']);
        expect(await teduhRooms(start: '2027-01-15', end: '2027-02-15'), [
          'A3',
        ]);
        expect(await teduhRooms(start: '2027-02-10', end: '2027-03-10'), [
          'A3',
          'A1',
        ]);
        final teduh = (await app.kos.listOwned(u('rani')))
            .firstWhere((o) => o.kos.nama == 'Kos Teduh');
        expect(
          [teduh.occupiedRooms, teduh.reservedRooms, teduh.emptyRooms],
          [3, 1, 1],
        );
      },
    );
  });
}
