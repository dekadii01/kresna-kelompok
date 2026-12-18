import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/barang_dao.dart';

import 'fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BarangFixture f;
  setUp(() async {
    f = await BarangFixture.create();
  });
  tearDown(() async => f.dispose());
  test(
    'CRUD milik hunian aktif sendiri, trim, urut nama dan jumlah unit',
    () async {
      final id = await f.dao.create(
        1,
        item(nama: '  Lampu meja  ', jumlah: 2),
        expectedPenghuniId: 10,
      );
      await f.dao.create(1, item(nama: 'Adaptor'));
      final data = await f.dao.snapshot(1);
      expect(data.tenancy!.kosNama, 'Kos Teduh');
      expect(data.tenancy!.kamarNomor, 'A1');
      expect(data.items.map((b) => b.nama), ['Adaptor', 'Lampu meja']);
      expect(data.items.fold<int>(0, (s, b) => s + b.jumlah), 3);
      expect((await f.dao.get(1, id)).penghuniId, 10);
      await f.dao.update(
        1,
        id,
        item(nama: 'Lampu baca', jumlah: 3, kondisi: 'Rusak'),
        expectedPenghuniId: 10,
      );
      final changed = await f.dao.get(1, id);
      expect(changed.jumlah, 3);
      expect(changed.kondisi, 'Rusak');
      await f.dao.delete(1, id);
      expect((await f.dao.list(1)).length, 1);
    },
  );
  test('get update delete ID langsung akun lain ditolak', () async {
    final id = await f.dao.create(1, item());
    expect(await f.dao.list(2), isEmpty);
    await expectLater(f.dao.get(2, id), throwsA(isA<BarangDenied>()));
    await expectLater(f.dao.editor(2, id), throwsA(isA<BarangDenied>()));
    await expectLater(
      f.dao.update(2, id, item(nama: 'Dicuri')),
      throwsA(isA<BarangDenied>()),
    );
    await expectLater(f.dao.delete(2, id), throwsA(isA<BarangDenied>()));
    expect((await f.dao.get(1, id)).nama, 'Lampu meja');
  });
  test(
    'semua read dan write menolak admin pemilik nonaktif serta ID hilang',
    () async {
      final id = await f.dao.create(1, item());
      for (final actor in [4, 5, 9, 999]) {
        for (final call in <Future<dynamic> Function()>[
          () => f.dao.residence(actor),
          () => f.dao.snapshot(actor),
          () => f.dao.list(actor),
          () => f.dao.editor(actor, id),
          () => f.dao.get(actor, id),
          () => f.dao.create(actor, item()),
          () => f.dao.update(actor, id, item()),
          () => f.dao.delete(actor, id),
        ]) {
          await expectLater(call(), throwsA(isA<BarangDenied>()));
        }
      }
    },
  );
  test(
    'pencari belum tertaut mendapat empty akses dan tidak boleh membuat barang',
    () async {
      expect((await f.dao.snapshot(3)).tenancy, isNull);
      expect((await f.dao.editor(3, null)).$1, isNull);
      await expectLater(f.dao.list(3), throwsA(isA<BarangDenied>()));
      await expectLater(f.dao.create(3, item()), throwsA(isA<BarangDenied>()));
    },
  );
  test('check-out menutup akses tanpa menghapus riwayat barang', () async {
    final id = await f.dao.create(1, item());
    await f.auth.db.update('penghuni', {
      'tanggal_keluar': '2026-12-14',
    }, where: 'id = 10');
    expect((await f.dao.snapshot(1)).items, isEmpty);
    await expectLater(f.dao.get(1, id), throwsA(isA<BarangDenied>()));
    await expectLater(
      f.dao.update(1, id, item()),
      throwsA(isA<BarangDenied>()),
    );
    await expectLater(f.dao.delete(1, id), throwsA(isA<BarangDenied>()));
    await expectLater(f.dao.create(1, item()), throwsA(isA<BarangDenied>()));
    expect((await f.auth.db.query('barang')).single['id'], id);
  });
  test('form hunian lama ditolak sesudah check-in baru, barang lama tetap terisolasi', () async {
    final old = await f.dao.create(1, item());
    await f.auth.db.update('penghuni', {
      'tanggal_keluar': '2026-12-14',
    }, where: 'id = 10');
    await f.auth.db.insert('penghuni', {
      'id': 13,
      'user_id': 1,
      'kamar_id': 21,
    });
    await expectLater(
      f.dao.create(1, item(nama: 'Form lama'), expectedPenghuniId: 10),
      throwsA(isA<BarangDenied>()),
    );
    await expectLater(
      f.dao.update(1, old, item()),
      throwsA(isA<BarangDenied>()),
    );
    expect(await f.dao.list(1), isEmpty);
    final fresh = await f.dao.create(
      1,
      item(nama: 'Baru'),
      expectedPenghuniId: 13,
    );
    expect((await f.dao.get(1, fresh)).penghuniId, 13);
    expect((await f.auth.db.query('barang')).length, 2);
  });
  test(
    'akun dilepas/dihapus tidak memindahkan atau menghapus barang historis',
    () async {
      final id = await f.dao.create(1, item());
      await f.auth.db.delete('users', where: 'id = 1');
      expect((await f.auth.db.query('barang')).single['id'], id);
      await expectLater(f.dao.get(1, id), throwsA(isA<BarangDenied>()));
      await f.auth.db.update('penghuni', {'user_id': 3}, where: 'id = 12');
      expect((await f.dao.snapshot(3)).items, isEmpty);
    },
  );
  test('input invalid termasuk tanggal normalisasi/future dan jumlah ekstrem tidak termutasi', () async {
    for (final input in [
      item(nama: '  '),
      item(nama: 'a' * 81),
      item(kategori: 'Promo'),
      item(kondisi: 'Hilang'),
      item(jumlah: 0),
      item(jumlah: -1),
      item(jumlah: 100001),
      item(tanggal: '2026-02-30'),
      item(tanggal: '2026-12-15'),
      item(tanggal: '2026-1-01'),
    ]) {
      await expectLater(f.dao.create(1, input), throwsA(isA<BarangFailure>()));
    }
    expect(await f.dao.list(1), isEmpty);
    final id = await f.dao.create(
      1,
      item(jumlah: 100000, tanggal: '2024-02-29'),
    );
    await expectLater(
      f.dao.update(1, id, item(jumlah: 0)),
      throwsA(isA<BarangFailure>()),
    );
    expect((await f.dao.get(1, id)).jumlah, 100000);
  });
  test(
    'FK RESTRICT mempertahankan barang dan CHECK melindungi SQL langsung',
    () async {
      await f.dao.create(1, item());
      await expectLater(
        f.auth.db.delete('penghuni', where: 'id = 10'),
        throwsA(isA<DatabaseException>()),
      );
      for (final values in [
        {'jumlah': 0},
        {'kategori': 'Invalid'},
        {'kondisi': 'Invalid'},
        {'nama': ''},
        {'tanggal_beli': 'invalid'},
      ]) {
        await expectLater(
          f.auth.db.update('barang', values),
          throwsA(isA<DatabaseException>()),
        );
      }
      expect((await f.dao.list(1)).length, 1);
    },
  );
  test(
    'relasi aktif ganda ditolak dan tidak memilih hunian secara acak',
    () async {
      await f.auth.db.insert('penghuni', {
        'id': 13,
        'user_id': 1,
        'kamar_id': 21,
      });
      await expectLater(f.dao.snapshot(1), throwsA(isA<BarangDenied>()));
      await expectLater(f.dao.create(1, item()), throwsA(isA<BarangDenied>()));
    },
  );
  test(
    'database dibuka ulang mempertahankan catatan barang dan otorisasinya',
    () async {
      final id = await f.dao.create(1, item(jumlah: 4));
      await f.auth.db.close();
      final db = await databaseFactoryFfi.openDatabase(f.auth.path);
      try {
        final dao = BarangDao(db, calendar: f.dao.calendar);
        expect((await dao.get(1, id)).jumlah, 4);
        await expectLater(dao.get(2, id), throwsA(isA<BarangDenied>()));
      } finally {
        await db.close();
      }
    },
  );
}
