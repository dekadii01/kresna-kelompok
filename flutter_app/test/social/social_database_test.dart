import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/social_schema.dart';
import 'package:temu_kos/database/social_access.dart';
import 'package:temu_kos/database/favorit_dao.dart';
import 'package:temu_kos/database/ulasan_dao.dart';
import 'package:temu_kos/app/social_services.dart';

import '../auth/fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthFixture f;
  late FavoritDao favorites;
  late UlasanDao reviews;
  setUp(() async {
    f = await AuthFixture.create();
    await f.db.execute('PRAGMA foreign_keys = ON');
    for (final entry in [
      (1, 'pencari'),
      (2, 'pencari'),
      (3, 'pemilik'),
      (4, 'admin'),
    ]) {
      await f.db.insert('users', {
        'id': entry.$1,
        'nama': 'User ${entry.$1}',
        'email': '${entry.$1}@test.id',
        'password_hash': 'unused',
        'salt': 'unused',
        'role': entry.$2,
        'status_verifikasi': entry.$2 == 'pemilik' ? 'approved' : null,
        'status_aktif': 'aktif',
        'dibuat_pada': '2026-12-15',
      });
    }
    // R2/R1 fixture minima, hanya tes. Tidak masuk runtime aplikasi.
    await f.db.execute(
      'CREATE TABLE kos(id INTEGER PRIMARY KEY, owner_id INTEGER REFERENCES users(id))',
    );
    await f.db.insert('kos', {'id': 10, 'owner_id': 3});
    await f.db.execute(SocialSchema.favorit);
    await f.db.execute(SocialSchema.ulasan);
    favorites = FavoritDao(f.db);
    reviews = UlasanDao(f.db, today: () => '2026-12-15');
  });
  tearDown(() async => f.dispose());
  test('favorit terisolasi, toggle atomik, menolak kos hilang', () async {
    await favorites.toggle(1, 10);
    expect(await favorites.kosIds(1), {10});
    expect(await favorites.kosIds(2), isEmpty);
    await favorites.toggle(2, 10);
    await favorites.toggle(1, 10);
    expect(await favorites.kosIds(1), isEmpty);
    expect(await favorites.kosIds(2), {10});
    await expectLater(favorites.toggle(1, 99), throwsA(isA<SocialFailure>()));
  });
  test(
    'seluruh operasi privat menolak role salah/nonaktif/ID hilang',
    () async {
      for (final id in [3, 4, 999]) {
        await expectLater(favorites.kosIds(id), throwsA(isA<SocialFailure>()));
        await expectLater(
          favorites.toggle(id, 10),
          throwsA(isA<SocialFailure>()),
        );
        await expectLater(
          reviews.save(id, 10, 5, 'Komentar valid'),
          throwsA(isA<SocialFailure>()),
        );
        await expectLater(reviews.mine(id), throwsA(isA<SocialFailure>()));
        await expectLater(
          reviews.deleteOwn(id, 10),
          throwsA(isA<SocialFailure>()),
        );
      }
      await f.db.update('users', {'status_aktif': 'nonaktif'}, where: 'id = 1');
      await expectLater(favorites.kosIds(1), throwsA(isA<SocialFailure>()));
      await expectLater(favorites.toggle(1, 10), throwsA(isA<SocialFailure>()));
      await expectLater(
        reviews.save(1, 10, 4, 'Komentar valid'),
        throwsA(isA<SocialFailure>()),
      );
      await expectLater(
        reviews.deleteOwn(1, 10),
        throwsA(isA<SocialFailure>()),
      );
      await expectLater(reviews.mine(1), throwsA(isA<SocialFailure>()));
    },
  );
  test(
    'satu akun satu ulasan, ubah mempertahankan ID, rata-rata dari tabel',
    () async {
      expect(await reviews.save(1, 10, 5, '  Sangat nyaman  '), true);
      final id = (await reviews.mine(1)).single.id;
      expect(await reviews.save(1, 10, 3, 'Sudah diubah'), false);
      expect((await reviews.mine(1)).single.id, id);
      await reviews.save(2, 10, 5, 'Bagus sekali');
      expect(
        (await f.db.rawQuery('SELECT AVG(rating) AS avg FROM ulasan'))
            .single['avg'],
        4,
      );
      await reviews.deleteOwn(1, 10);
      expect((await reviews.forKos(10)).single.userId, 2);
      expect(
        (await f.db.rawQuery('SELECT AVG(rating) AS avg FROM ulasan'))
            .single['avg'],
        5,
      );
      expect((await reviews.forKos(10)).single.dibuatPada, '2026-12-15');
    },
  );
  test('rating komentar dan kos sendiri ditolak tanpa mutasi', () async {
    for (final value in [
      (0, 'valid sekali'),
      (6, 'valid sekali'),
      (4, ' abc '),
      (5, 'a' * 601),
    ]) {
      await expectLater(
        reviews.save(1, 10, value.$1, value.$2),
        throwsA(isA<SocialFailure>()),
      );
    }
    await f.db.update('kos', {'owner_id': 1});
    await expectLater(
      reviews.save(1, 10, 5, 'Kos sendiri'),
      throwsA(isA<SocialFailure>()),
    );
    await expectLater(
      reviews.save(1, 99, 5, 'Kos hilang'),
      throwsA(isA<SocialFailure>()),
    );
    expect(await reviews.forKos(10), isEmpty);
  });
  test(
    'moderasi hanya admin aktif, hapus memperbarui agregat dan FK',
    () async {
      await reviews.save(1, 10, 3, 'Ulasan pertama');
      final id = (await reviews.forKos(10)).single.id;
      for (final actor in [1, 3, 999]) {
        await expectLater(
          reviews.adminDelete(actor, id),
          throwsA(isA<SocialFailure>()),
        );
        await expectLater(
          reviews.forAdmin(actor, 10),
          throwsA(isA<SocialFailure>()),
        );
      }
      expect((await reviews.forAdmin(4, 10)).length, 1);
      await reviews.adminDelete(4, id);
      expect(await reviews.forKos(10), isEmpty);
      await expectLater(
        reviews.adminDelete(4, id),
        throwsA(isA<SocialFailure>()),
      );
      await favorites.toggle(1, 10);
      await reviews.save(2, 10, 4, 'Kos nyaman');
      await f.db.delete('kos', where: 'id = 10');
      expect(await favorites.kosIds(1), isEmpty);
      expect(await reviews.mine(2), isEmpty);
    },
  );
  test('constraint DB mencegah duplikasi dan input invalid', () async {
    await favorites.toggle(1, 10);
    await expectLater(
      f.db.insert('favorit', {'user_id': 1, 'kos_id': 10}),
      throwsA(isA<DatabaseException>()),
    );
    await reviews.save(1, 10, 5, 'Nyaman sekali');
    await expectLater(
      f.db.insert('ulasan', {
        'user_id': 1,
        'kos_id': 10,
        'rating': 5,
        'komentar': 'Nyaman sekali',
        'dibuat_pada': '2026-12-15',
      }),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      f.db.update('ulasan', {'rating': 9}),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      f.db.update('ulasan', {'komentar': 'a'}),
      throwsA(isA<DatabaseException>()),
    );
  });
  test('data favorit/ulasan bertahan setelah koneksi dibuka ulang', () async {
    await favorites.toggle(1, 10);
    await reviews.save(1, 10, 4, 'Tetap tersimpan');
    await f.db.close();
    final reopened = await databaseFactoryFfi.openDatabase(f.path);
    try {
      expect(await FavoritDao(reopened).kosIds(1), {10});
      expect(
        (await UlasanDao(reopened, today: () => '2026-12-15').mine(1))
            .single
            .komentar,
        'Tetap tersimpan',
      );
    } finally {
      await reopened.close();
    }
  });
  test(
    'listing favorit tidak mengklaim kosong jika adapter R2 belum ada',
    () async {
      final services = SocialServices(favorites: favorites, reviews: reviews);
      expect(await services.saved(1), isEmpty);
      await favorites.toggle(1, 10);
      await expectLater(services.saved(1), throwsStateError);
    },
  );
}
