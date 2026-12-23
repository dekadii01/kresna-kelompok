import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/database/kamar_dao.dart';
import 'package:temu_kos/database/schema.dart';
import 'package:temu_kos/models/biaya_sewa.dart';

import '../availability/fixture.dart';
import '../database/fixture.dart';

KamarInput kamar(
  String nomor, {
  String tipe = 'AC',
  int harga = 1300000,
  List<String> fasilitas = const ['Wi-Fi', 'AC'],
  BiayaSewa biaya = const BiayaSewa(
    deposit: 500000,
    listrik: 'terpisah',
    air: 'termasuk',
  ),
}) => KamarInput(
  nomor: nomor,
  tipe: tipe,
  harga: harga,
  fasilitas: fasilitas,
  biaya: biaya,
);

void main() {
  late DbFixture fx;
  late AppDatabase app;
  late Map<String, int> users, kos, rooms;

  Future<void> openWith({SchemaPlan? schema}) async {
    app = await fx.open(schema: schema);
    Future<Map<String, int>> ids(String table, String key) async => {
      for (final r in await app.db.query(table))
        r[key] as String: r['id'] as int,
    };
    users = await ids('users', 'email');
    kos = await ids('kos', 'nama');
    rooms = await ids('kamar', 'nomor');
  }

  int u(String name) => users['$name@temukos.id']!;

  setUp(() async => fx = await DbFixture.create());
  tearDown(() => fx.dispose());

  group('schema produksi v1', () {
    setUp(() => openWith());

    test(
      'daftar kamar milik sendiri: urut alami, status terhitung, scope',
      () async {
        final all = await app.kamar.listForOwner(u('rani'));
        expect(all.map((r) => '${r.kosNama}/${r.nomor}'), [
          'Kos Lumbung/D1',
          'Kos Lumbung/D2',
          'Kos Lumbung/D3',
          'Kos Lumbung/D4',
          'Kos Teduh/A1',
          'Kos Teduh/A2',
          'Kos Teduh/A3',
          'Kos Teduh/A4',
          'Kos Teduh/A5',
        ]);
        final teduh = await app.kamar.listForOwner(
          u('rani'),
          kosId: kos['Kos Teduh'],
        );
        expect(teduh.map((r) => r.statusLabel), [
          'Kosong',
          'Terisi',
          'Kosong',
          'Terisi',
          'Terisi',
        ]);
        expect(teduh[1].activePenghuniNama, 'Komang Adi');
        expect(teduh[1].everOccupied, isTrue); // riwayat Bima + Komang
        await expectLater(
          app.kamar.listForOwner(u('arif'), kosId: kos['Kos Teduh']),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.kamar.getOwned(u('arif'), rooms['A1']!),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.kamar.listForOwner(u('alya')),
          throwsA(isA<AccessDenied>()),
        );
      },
    );

    test('tambah kamar: nomor unik per kos tanpa beda kapital/spasi', () async {
      final teduh = kos['Kos Teduh']!;
      for (final dup in ['a1', ' A1 ', 'A1']) {
        await expectLater(
          app.kamar.create(u('rani'), teduh, kamar(dup)),
          throwsA(
            isA<DataException>().having(
              (e) => e.message,
              'message',
              'Nomor kamar sudah digunakan di kos ini.',
            ),
          ),
          reason: dup,
        );
      }
      // Nomor sama di kos lain milik sendiri boleh.
      expect(
        await app.kamar.create(u('rani'), kos['Kos Lumbung']!, kamar('A1')),
        isPositive,
      );
      final id = await app.kamar.create(
        u('rani'),
        teduh,
        kamar(' A6 ', fasilitas: ['Meja belajar', 'AC', 'Wi-Fi']),
      );
      final room = await app.kamar.getOwned(u('rani'), id);
      expect(room.nomor, 'A6');
      expect(room.fasilitas, ['AC', 'Wi-Fi', 'Meja belajar']); // urut Ref
      expect(room.biaya.deposit, 500000);
      expect(room.biaya.listrik, 'terpisah');
      expect(room.biaya.air, 'termasuk');
      expect(room.statusLabel, 'Kosong');
      // Kos milik orang lain ditolak.
      await expectLater(
        app.kamar.create(u('arif'), teduh, kamar('Z1')),
        throwsA(isA<AccessDenied>()),
      );
    });

    test('validasi harga, deposit, utilitas dan fasilitas di DAO', () async {
      final teduh = kos['Kos Teduh']!;
      for (final bad in [
        kamar('X1', harga: 0),
        kamar('X2', harga: 1000000001),
        kamar('X3', biaya: const BiayaSewa(deposit: -1)),
        kamar('X4', biaya: const BiayaSewa(listrik: 'gratis')),
        kamar('X5', biaya: const BiayaSewa(air: '')),
        kamar('X6', fasilitas: ['Kolam renang']),
        kamar('   '),
        kamar('X7', tipe: ''),
      ]) {
        await expectLater(
          app.kamar.create(u('rani'), teduh, bad),
          throwsA(isA<DataException>()),
          reason: bad.nomor,
        );
      }
      expect(await count(app.db, 'kamar'), 21);
    });

    test(
      'ubah kamar: nomor tetap unik, harga baru tidak mengubah snapshot hunian',
      () async {
        final a2 = rooms['A2']!;
        await expectLater(
          app.kamar.update(u('rani'), a2, kamar('a1')),
          throwsA(isA<DataException>()),
        );
        await app.kamar.update(u('rani'), a2, kamar('A2', harga: 1600000));
        expect((await app.kamar.getOwned(u('rani'), a2)).harga, 1600000);
        final komang = (await app.db.query(
          'penghuni',
          where: "nama = 'Komang Adi'",
        )).single;
        expect(komang['harga_sewa'], 1400000);
        await expectLater(
          app.kamar.update(u('arif'), a2, kamar('A2')),
          throwsA(isA<AccessDenied>()),
        );
      },
    );

    test(
      'hapus kamar: ditolak bila pernah dihuni, sukses bila belum',
      () async {
        await expectLater(
          app.kamar.delete(u('rani'), rooms['A2']!),
          throwsA(
            isA<DataException>().having(
              (e) => e.message,
              'message',
              contains('pernah memiliki penghuni'),
            ),
          ),
        );
        await expectLater(
          app.kamar.delete(u('arif'), rooms['A1']!),
          throwsA(isA<AccessDenied>()),
        );
        await app.kamar.delete(u('rani'), rooms['A1']!);
        expect(await count(app.db, 'kamar', "nomor = 'A1'"), 0);
      },
    );

    test(
      'kamar kosong untuk form penghuni R4 menyertakan kamar saat ini',
      () async {
        final teduh = kos['Kos Teduh']!;
        final empty = await app.kamar.emptyRooms(u('rani'), teduh);
        expect(empty.map((r) => r.nomor), ['A1', 'A3']);
        final withCurrent = await app.kamar.emptyRooms(
          u('rani'),
          teduh,
          includeKamarId: rooms['A2'],
        );
        expect(withCurrent.map((r) => r.nomor), ['A1', 'A2', 'A3']);
      },
    );

    test(
      'penawaran kamar untuk snapshot B1/B6 dan jadwal milik sendiri',
      () async {
        await app.kamar.update(
          u('rani'),
          rooms['A1']!,
          kamar(
            'A1',
            harga: 1250000,
            biaya: const BiayaSewa(
              deposit: 750000,
              listrik: 'konfirmasi',
              air: 'terpisah',
            ),
          ),
        );
        final offer = await KamarDao.offerIn(app.db, rooms['A1']!);
        expect(offer.harga, 1250000);
        expect(offer.biaya.deposit, 750000);
        expect(offer.biaya.air, 'terpisah');
        expect(offer.kosId, kos['Kos Teduh']);
        await expectLater(
          KamarDao.offerIn(app.db, 9999),
          throwsA(isA<NotFound>()),
        );
        final holds = await app.kamar.holdsOwned(u('rani'), rooms['A2']!);
        expect(holds.single.nama, 'Komang Adi');
        await expectLater(
          app.kamar.holdsOwned(u('arif'), rooms['A2']!),
          throwsA(isA<AccessDenied>()),
        );
      },
    );

    test('urutan nomor alami', () {
      final list = ['A10', 'a2', 'A1', 'B1', 'A2b']
        ..sort(KamarDao.naturalCompare);
      expect(list, ['A1', 'a2', 'A2b', 'A10', 'B1']);
    });
  });

  group('schema lengkap (fixture B1/B6)', () {
    setUp(() => openWith(schema: availabilityPlan));

    test('kamar direservasi: status, filter kosong dan guard hapus', () async {
      await app.db.insert('pengajuan', {
        'user_id': u('nadia'),
        'kamar_id': rooms['A1'],
        'nama': 'Nadia',
        'no_hp': '081300000001',
        'asal': 'Denpasar',
        'rencana_masuk': '2027-01-10',
        'akhir_sewa': '2027-02-10',
        'harga_sewa': 1200000,
        'status': 'diterima',
        'dibuat_pada': '2026-12-22',
      });
      final a1 = await app.kamar.getOwned(u('rani'), rooms['A1']!);
      expect(a1.statusLabel, 'Direservasi');
      expect(a1.available, isFalse);
      expect(
        (await app.kamar.emptyRooms(
          u('rani'),
          kos['Kos Teduh']!,
        )).map((r) => r.nomor),
        ['A3'],
      );
      await expectLater(
        app.kamar.delete(u('rani'), rooms['A1']!),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('reservasi'),
          ),
        ),
      );
    });

    test('hapus kamar ditolak selama ada pengajuan menunggu', () async {
      final id = await app.db.insert('pengajuan', {
        'user_id': u('nadia'),
        'kamar_id': rooms['A1'],
        'nama': 'Nadia',
        'no_hp': '081300000001',
        'asal': 'Denpasar',
        'rencana_masuk': '2027-01-10',
        'akhir_sewa': '2027-02-10',
        'harga_sewa': 1200000,
        'status': 'menunggu',
        'dibuat_pada': '2026-12-22',
      });
      await expectLater(
        app.kamar.delete(u('rani'), rooms['A1']!),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('pengajuan sewa yang menunggu'),
          ),
        ),
      );
      expect(await count(app.db, 'pengajuan'), 1);
      await app.db.update(
        'pengajuan',
        {'status': 'ditolak'},
        where: 'id = ?',
        whereArgs: [id],
      );
      await app.kamar.delete(u('rani'), rooms['A1']!);
    });
  });
}
