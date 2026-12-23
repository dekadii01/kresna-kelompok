import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/user_dao.dart';
import 'package:temu_kos/database/barang_dao.dart';

import '../search/fixture.dart' show CalendarFixture;

import 'package:temu_kos/models/admin_user.dart';
import 'package:temu_kos/models/auth.dart';
import 'package:temu_kos/app/app_state.dart';
import 'package:temu_kos/app/auth_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdminFixture f;
  setUp(() async {
    f = await AdminFixture.create();
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() async => f.dispose());
  test(
    'daftar dan detail menghitung kos dan hunian aktif dari sumber yang sama',
    () async {
      final all = await f.users.listForAdmin(1);
      expect(all.length, 6);
      expect(all.first.user.nama, 'Admin Dua');
      expect((await f.users.summaryForAdmin(1, 4)).kosCount, 1);
      expect((await f.users.summaryForAdmin(1, 2)).linkedActive, true);
      expect((await f.users.summaryForAdmin(1, 3)).linkedActive, false);
      await expectLater(
        f.users.summaryForAdmin(1, 999),
        throwsA(isA<AdminUserFailure>()),
      );
    },
  );
  test('seluruh query dan mutasi menolak pencari pemilik nonaktif serta aktor hilang', () async {
    for (final actor in [2, 3, 4, 5, 999]) {
      for (final call in <Future<dynamic> Function()>[
        () => f.users.listForAdmin(actor),
        () => f.users.summaryForAdmin(actor, 2),
        () => f.users.setActive(actor, 2, false),
        () => f.users.deleteUser(actor, 2),
      ]) {
        await expectLater(call(), throwsA(isA<AdminUserFailure>()));
      }
    }
    expect((await f.users.findById(2))!.isActive, true);
    expect((await f.auth.db.query('barang')).length, 1);
  });
  test('admin yang berubah role tidak dapat memakai sesi lama', () async {
    await f.auth.db.update('users', {'role': 'pencari'}, where: 'id = 1');
    await expectLater(
      f.users.listForAdmin(1),
      throwsA(isA<AdminUserFailure>()),
    );
    await expectLater(
      f.users.deleteUser(1, 2),
      throwsA(isA<AdminUserFailure>()),
    );
    expect(await f.users.findById(2), isNotNull);
  });
  test('semua Super Admin terlindungi dari ubah status dan hapus termasuk diri sendiri', () async {
    for (final id in [1, 11]) {
      await expectLater(
        f.users.setActive(1, id, false),
        throwsA(isA<AdminUserFailure>()),
      );
      await expectLater(
        f.users.setActive(1, id, true),
        throwsA(isA<AdminUserFailure>()),
      );
      await expectLater(
        f.users.deleteUser(1, id),
        throwsA(isA<AdminUserFailure>()),
      );
      expect((await f.users.findById(id))!.isActive, true);
    }
  });
  test('aktif/nonaktif tetap memisahkan keputusan verifikasi, status stale ditolak', () async {
    await f.auth.db.update('users', {
      'catatan_penolakan': 'Catatan tetap',
      'diverifikasi_pada': '2026-12-01',
    }, where: 'id = 4');
    await f.users.setActive(1, 4, false, expectedActive: true);
    final owner = (await f.users.findById(4))!;
    expect(owner.statusVerifikasi, 'approved');
    expect(owner.catatanPenolakan, 'Catatan tetap');
    expect(owner.diverifikasiPada, '2026-12-01');
    await expectLater(
      f.users.setActive(1, 4, false, expectedActive: true),
      throwsA(isA<AdminUserFailure>()),
    );
    await f.users.setActive(1, 4, true, expectedActive: false);
    expect((await f.users.findById(4))!.isActive, true);
    expect((await f.users.summaryForAdmin(1, 4)).kosCount, 1);
  });
  test('pemilik berkos ditolak, pemeriksaan ulang menangkap kos yang baru ditambahkan', () async {
    await expectLater(
      f.users.deleteUser(1, 4),
      throwsA(isA<AdminUserFailure>()),
    );
    expect((await f.users.summaryForAdmin(1, 5)).kosCount, 0);
    await f.auth.db.insert('kos', {
      'id': 31,
      'owner_id': 5,
      'nama': 'Kos Baru',
    });
    await expectLater(
      f.users.deleteUser(1, 5),
      throwsA(isA<AdminUserFailure>()),
    );
    expect(await f.users.findById(5), isNotNull);
  });
  test(
    'hapus pemilik tanpa kos berhasil, target hilang tidak dianggap sukses',
    () async {
      await f.users.deleteUser(1, 5);
      expect(await f.users.findById(5), isNull);
      await expectLater(
        f.users.deleteUser(1, 5),
        throwsA(isA<AdminUserFailure>()),
      );
      await expectLater(
        f.users.setActive(1, 999, true),
        throwsA(isA<AdminUserFailure>()),
      );
    },
  );
  test('hapus pencari atomik melepas akun dan menjaga hunian pembayaran tagihan deposit barang serta kelanjutan', () async {
    final before = await f.auth.db.query('penghuni', where: 'id = 10');
    await f.users.deleteUser(1, 2);
    expect(await f.users.findById(2), isNull);
    final residents = await f.auth.db.query('penghuni');
    expect(residents.length, 2);
    expect(residents.every((r) => r['user_id'] == null), true);
    final active = residents.firstWhere((r) => r['id'] == 10);
    expect(active['tanggal_keluar'], isNull);
    expect(active['nama'], before.single['nama']);
    for (final col in [
      'deposit_wajib',
      'deposit_diterima',
      'deposit_dikembalikan',
    ]) {
      expect(active[col], before.single[col]);
    }
    expect((await f.auth.db.query('pembayaran')).single['jumlah'], 400000);
    expect((await f.auth.db.query('tagihan')).single['jumlah'], 1000000);
    expect((await f.auth.db.query('barang')).single['nama'], 'Lampu pribadi');
    final extension = (await f.auth.db.query('sewa_lanjutan')).single;
    expect(extension['user_id'], isNull);
    expect(extension['pemohon_nama'], 'Alya snapshot');
    for (final table in ['favorit', 'ulasan', 'pengajuan']) {
      expect((await f.auth.db.query(table)).single['user_id'], 3);
    }
    expect(
      (await f.auth.db.rawQuery('SELECT AVG(rating) AS avg FROM ulasan'))
          .single['avg'],
      4,
    );
    expect(await f.auth.db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });
  test('kegagalan penghapusan terakhir rollback seluruh pelepasan dan delete relasi', () async {
    await f.auth.db.execute(
      "CREATE TRIGGER reject_delete BEFORE DELETE ON users WHEN OLD.id=2 BEGIN SELECT RAISE(ABORT,'fixture reject'); END",
    );
    await expectLater(
      f.users.deleteUser(1, 2),
      throwsA(isA<DatabaseException>()),
    );
    expect(await f.users.findById(2), isNotNull);
    expect(
      (await f.auth.db.query('penghuni', where: 'id = 10')).single['user_id'],
      2,
    );
    for (final table in ['favorit', 'ulasan', 'pengajuan']) {
      expect((await f.auth.db.query(table, where: 'user_id = 2')).length, 1);
    }
    expect((await f.auth.db.query('sewa_lanjutan')).single['user_id'], 2);
  });
  test(
    'nonaktif mengakhiri sesi A1 dan login ditolak lalu dapat aktif lagi',
    () async {
      final services = AuthServices(openAuth: () async => f.users);
      await services.initialize();
      final state = AppState(sessions: services);
      addTearDown(state.dispose);
      await state.signIn((await f.users.findById(2))!);
      await f.users.setActive(1, 2, false);
      await state.refreshSession();
      expect(state.signedIn, false);
      await expectLater(
        f.users.login('user2@test.id', 'rahasia123'),
        throwsA(isA<AuthFailure>()),
      );
      await f.users.setActive(1, 2, true);
      expect((await f.users.login('user2@test.id', 'rahasia123')).id, 2);
    },
  );
  test(
    'hapus memutus pemulihan sesi A1 dan login akun hilang ditolak',
    () async {
      final services = AuthServices(openAuth: () async => f.users);
      await services.initialize();
      final state = AppState(sessions: services);
      addTearDown(state.dispose);
      await state.signIn((await f.users.findById(2))!);
      await f.users.deleteUser(1, 2);
      await state.refreshSession();
      expect(state.signedIn, false);
      await expectLater(
        f.users.login('user2@test.id', 'rahasia123'),
        throwsA(isA<AuthFailure>()),
      );
    },
  );
  test('status tersimpan sesudah koneksi SQLite dibuka ulang', () async {
    await f.users.setActive(1, 2, false);
    await f.auth.db.close();
    final db = await databaseFactoryFfi.openDatabase(f.auth.path);
    try {
      final users = UserDao(db, today: () => '2026-12-18');
      expect((await users.summaryForAdmin(1, 2)).user.isActive, false);
    } finally {
      await db.close();
    }
  });
  test('penghapusan A8 menutup akses BarangDao A6 dan mempertahankan kamar hunian aktual', () async {
    final barang = BarangDao(f.auth.db, calendar: CalendarFixture());
    expect((await barang.get(2, 102)).nama, 'Lampu pribadi');
    await f.users.setActive(1, 2, false);
    await expectLater(barang.get(2, 102), throwsA(isA<BarangDenied>()));
    await f.users.setActive(1, 2, true);
    await f.users.deleteUser(1, 2);
    await expectLater(barang.get(2, 102), throwsA(isA<BarangDenied>()));
    final active = (await f.auth.db.query('penghuni', where: 'id = 10')).single;
    expect(active['kamar_id'], 20);
    expect(active['tanggal_keluar'], isNull);
    expect((await f.auth.db.query('barang')).single['penghuni_id'], 10);
  });
}
