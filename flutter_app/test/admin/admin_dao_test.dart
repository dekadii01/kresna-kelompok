import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/models/user.dart';

import '../database/fixture.dart';

/// Hari ini pada fixture: 2026-12-23 WITA.
void main() {
  late DbFixture fx;
  late AppDatabase app;
  late Map<String, int> users, kos;

  int u(String name) => users['$name@temukos.id']!;

  setUp(() async {
    fx = await DbFixture.create();
    app = await fx.open();
    users = {
      for (final r in await app.db.query('users'))
        r['email'] as String: r['id'] as int,
    };
    kos = {
      for (final r in await app.db.query('kos'))
        r['nama'] as String: r['id'] as int,
    };
  });
  tearDown(() => fx.dispose());

  test('statistik admin dihitung dari SQLite; hanya admin aktif', () async {
    final s = await app.admin.stats(u('admin'));
    expect(
      [s.total, s.pencari, s.pemilik, s.admin, s.active, s.kos],
      [13, 8, 4, 1, 12, 6],
    );
    expect([s.approvedOwners, s.pendingOwners], [2, 1]);
    await expectLater(app.admin.stats(u('rani')), throwsA(isA<AccessDenied>()));
    await expectLater(app.admin.stats(u('alya')), throwsA(isA<AccessDenied>()));
    await expectLater(
      app.admin.stats(u('yoga')),
      throwsA(isA<SessionInvalid>()),
    );
  });

  test('daftar pemilik dengan jumlah kos, terbaru dulu', () async {
    final owners = await app.admin.owners(u('admin'));
    expect(owners.map((o) => o.user.email), [
      'kadek@temukos.id',
      'made@temukos.id',
      'arif@temukos.id',
      'rani@temukos.id',
    ]);
    expect(owners.first.kosCount, 1);
    expect(owners.last.kosCount, 3);
    await expectLater(
      app.admin.owners(u('rani')),
      throwsA(isA<AccessDenied>()),
    );
  });

  test('persetujuan membuat kos pemilik tampil di pencarian', () async {
    Future<bool> visible(String nama) async =>
        (await app.kos.searchable()).any((l) => l.kos.nama == nama);
    expect(await visible('Kos Pesisir'), isFalse);
    await expectLater(
      app.kos.publicDetail(kos['Kos Pesisir']!),
      throwsA(isA<AccessDenied>()),
    );
    await app.admin.decideOwner(u('admin'), u('kadek'), approve: true);
    final kadek = await app.users.findById(u('kadek'));
    expect(kadek!.statusVerifikasi, Verification.approved);
    expect(kadek.diverifikasiPada, '2026-12-23');
    expect(kadek.isActive, isTrue);
    expect(await visible('Kos Pesisir'), isTrue);
    expect((await app.kos.publicDetail(kos['Kos Pesisir']!)).isPublic, isTrue);
    // Keputusan tidak bisa diulang.
    await expectLater(
      app.admin.decideOwner(u('admin'), u('kadek'), approve: false),
      throwsA(
        isA<DataException>().having(
          (e) => e.message,
          'message',
          contains('sudah ditinjau'),
        ),
      ),
    );
    expect((await app.admin.stats(u('admin'))).pendingOwners, 0);
  });

  test('penolakan menyimpan catatan; validasi target dan aktor', () async {
    final baru = await app.users.register(
      nama: 'Pemilik Baru',
      email: 'baru@temukos.id',
      password: 'rahasia1',
      role: Role.pemilik,
    );
    await expectLater(
      app.admin.decideOwner(
        u('admin'),
        baru.id,
        approve: false,
        note: 'x' * 241,
      ),
      throwsA(isA<DataException>()),
    );
    await expectLater(
      app.admin.decideOwner(u('rani'), baru.id, approve: true),
      throwsA(isA<AccessDenied>()),
    );
    await expectLater(
      app.admin.decideOwner(u('admin'), u('alya'), approve: true),
      throwsA(
        isA<DataException>().having(
          (e) => e.message,
          'message',
          contains('bukan pemilik'),
        ),
      ),
    );
    await expectLater(
      app.admin.decideOwner(u('admin'), 9999, approve: true),
      throwsA(isA<NotFound>()),
    );
    await app.admin.decideOwner(
      u('admin'),
      baru.id,
      approve: false,
      note: '  Dokumen belum lengkap.  ',
    );
    final after = await app.users.findById(baru.id);
    expect(after!.statusVerifikasi, Verification.rejected);
    expect(after.catatanPenolakan, 'Dokumen belum lengkap.');
    expect(after.isActive, isTrue); // status aktif terpisah
    // Pemilik ditolak tetap bisa login dengan status jelas.
    final login = await app.users.login('baru@temukos.id', 'rahasia1');
    expect(login.statusVerifikasi, Verification.rejected);
  });

  test('kelola kos: status tampil per alasan', () async {
    String reason(List list, String nama) =>
        list.firstWhere((k) => k.kos.nama == nama).visibilityReason as String;
    var list = await app.admin.listKos(u('admin'));
    expect(list, hasLength(6));
    expect(reason(list, 'Kos Teduh'), 'Tampil di pencarian');
    expect(reason(list, 'Kos Pesisir'), 'Verifikasi pemilik belum disetujui');
    expect(reason(list, 'Kos Bukit Asri'), 'Belum ada kamar kosong');
    final teduh = list.firstWhere((k) => k.kos.nama == 'Kos Teduh');
    expect([teduh.totalRooms, teduh.emptyRooms], [5, 2]);
    expect(teduh.owner, 'Rani Ayu');
    await app.db.update(
      'users',
      {'status_aktif': 'nonaktif'},
      where: 'id = ?',
      whereArgs: [u('arif')],
    );
    list = await app.admin.listKos(u('admin'));
    expect(reason(list, 'Kos Ruang'), 'Akun pemilik nonaktif');
    await expectLater(
      app.admin.listKos(u('rani')),
      throwsA(isA<AccessDenied>()),
    );
  });

  test('hapus kos admin memakai guard kamar yang sama', () async {
    await expectLater(
      app.admin.deleteKos(u('admin'), kos['Kos Teduh']!),
      throwsA(
        isA<DataException>().having(
          (e) => e.message,
          'message',
          contains('5 kamar'),
        ),
      ),
    );
    await expectLater(
      app.admin.deleteKos(u('rani'), kos['Kos Bukit Asri']!),
      throwsA(isA<AccessDenied>()),
    );
    await app.admin.deleteKos(u('admin'), kos['Kos Bukit Asri']!);
    expect(await count(app.db, 'kos'), 5);
    await expectLater(
      app.admin.deleteKos(u('admin'), kos['Kos Bukit Asri']!),
      throwsA(isA<NotFound>()),
    );
  });
}
