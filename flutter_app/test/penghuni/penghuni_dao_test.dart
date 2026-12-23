import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/database/penghuni_dao.dart';
import 'package:temu_kos/database/schema.dart';
import 'package:temu_kos/models/penghuni.dart';

import '../availability/fixture.dart';
import '../database/fixture.dart';

/// Hari ini pada fixture: 2026-12-23 WITA.
void main() {
  late DbFixture fx;
  late AppDatabase app;
  late Map<String, int> users, kos, rooms, people;

  Future<void> openWith({SchemaPlan? schema}) async {
    app = await fx.open(schema: schema);
    Future<Map<String, int>> ids(String table, String key) async => {
      for (final r in await app.db.query(table))
        r[key] as String: r['id'] as int,
    };
    users = await ids('users', 'email');
    kos = await ids('kos', 'nama');
    rooms = await ids('kamar', 'nomor');
    people = await ids('penghuni', 'nama');
  }

  int u(String name) => users['$name@temukos.id']!;

  PenghuniInput input(
    String kamar, {
    String nama = 'Penghuni Baru',
    String hp = '0812-3456-7890',
    String asal = 'Gianyar',
    String masuk = '2026-12-20',
    int? userId,
  }) => PenghuniInput(
    kamarId: rooms[kamar]!,
    nama: nama,
    noHp: hp,
    asal: asal,
    tanggalMasuk: masuk,
    userId: userId,
  );

  PenghuniInput from(Penghuni p, {String? kamar, int? userId, String? masuk}) =>
      PenghuniInput(
        kamarId: kamar == null ? p.kamarId : rooms[kamar]!,
        nama: p.nama,
        noHp: p.noHp,
        asal: p.asal,
        tanggalMasuk: masuk ?? p.tanggalMasuk,
        userId: userId ?? p.userId,
      );

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async => fx = await DbFixture.create());
  tearDown(() async {
    PenghuniDao.checkoutHooks.clear();
    PenghuniDao.roomMoveHooks.clear();
    await fx.dispose();
  });

  group('schema produksi', () {
    setUp(() => openWith());

    test(
      'daftar milik sendiri dengan harga berlaku dan scope pemilik',
      () async {
        final list = await app.penghuni.listForOwner(u('rani'));
        expect(list.map((p) => p.nama), [
          'Alya Putri',
          'Bima Pratama',
          'Gede Wirawan',
          'Komang Adi',
          'Luh Sekar',
          'Novi Anggraini',
        ]);
        final komang = list.firstWhere((p) => p.nama == 'Komang Adi');
        expect(komang.harga, 1400000);
        expect(komang.kamarNomor, 'A2');
        expect(komang.isActive, isTrue);
        expect(komang.hasHistory, isTrue);
        final alya = list.firstWhere((p) => p.nama == 'Alya Putri');
        expect(alya.userEmail, 'alya@temukos.id');
        expect(
          list.firstWhere((p) => p.nama == 'Bima Pratama').isActive,
          isFalse,
        );
        await expectLater(
          app.penghuni.getOwned(u('arif'), people['Komang Adi']!),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.penghuni.listForOwner(u('arif'), kosId: kos['Kos Teduh']),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.penghuni.listForOwner(u('alya')),
          throwsA(isA<AccessDenied>()),
        );
        final forKos = await app.penghuni.forKos(u('rani'), kos['Kos Teduh']!);
        expect(forKos.last.nama, 'Bima Pratama'); // keluar di akhir
      },
    );

    test(
      'tambah penghuni: kamar kosong aktual, snapshot harga/deposit',
      () async {
        await expectLater(
          app.penghuni.create(u('rani'), input('A2')),
          throwsA(
            isA<DataException>().having(
              (e) => e.message,
              'message',
              contains('sudah ditempati'),
            ),
          ),
        );
        await app.db.update(
          'kamar',
          {'deposit': 600000},
          where: 'id = ?',
          whereArgs: [rooms['A1']],
        );
        final id = await app.penghuni.create(
          u('rani'),
          input('A1', userId: u('nadia')),
        );
        final row = (await app.db.query(
          'penghuni',
          where: 'id = ?',
          whereArgs: [id],
        )).single;
        expect(row['no_hp'], '081234567890');
        expect(row['harga_sewa'], 1200000);
        expect(row['deposit_wajib'], 600000);
        expect(row['tagihan_mulai'], '2026-12');
        expect(row['akhir_sewa'], isNull);
        expect(
          (await app.kamar.getOwned(u('rani'), rooms['A1']!)).statusLabel,
          'Terisi',
        );
        expect((await app.penghuni.activeTenancy(u('nadia')))!.id, id);
      },
    );

    test('validasi input dan penautan akun', () async {
      for (final bad in [
        input('A1', masuk: '2026-12-24'),
        input('A1', masuk: '2026-02-30'),
        input('A1', hp: '0812'),
        input('A1', nama: ' '),
        input('A1', asal: ''),
      ]) {
        await expectLater(
          app.penghuni.create(u('rani'), bad),
          throwsA(isA<DataException>()),
        );
      }
      for (final who in ['alya', 'admin', 'arif', 'yoga']) {
        await expectLater(
          app.penghuni.create(u('rani'), input('A1', userId: u(who))),
          throwsA(isA<DataException>()),
          reason: who,
        );
      }
      await expectLater(
        app.penghuni.create(u('arif'), input('A1')),
        throwsA(isA<AccessDenied>()),
      );
    });

    test('penautan akun lewat email, tanpa daftar akun', () async {
      final nadia = await app.penghuni.findLinkable(
        u('rani'),
        ' Nadia@temukos.id ',
      );
      expect(nadia.id, u('nadia'));
      for (final who in ['alya', 'gede', 'yoga', 'rani', 'tidakada']) {
        await expectLater(
          app.penghuni.findLinkable(u('rani'), '$who@temukos.id'),
          throwsA(isA<DataException>()),
          reason: who,
        );
      }
      await expectLater(
        app.penghuni.findLinkable(u('rani'), 'nadia'),
        throwsA(isA<DataException>()),
      );
      // Akun yang sedang tertaut ke hunian yang diedit boleh dicari lagi,
      // tetapi hanya oleh pemilik hunian itu.
      final alya = await app.penghuni.findLinkable(
        u('rani'),
        'alya@temukos.id',
        exceptPenghuniId: people['Alya Putri'],
      );
      expect(alya.id, u('alya'));
      await expectLater(
        app.penghuni.findLinkable(
          u('arif'),
          'alya@temukos.id',
          exceptPenghuniId: people['Alya Putri'],
        ),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        app.penghuni.findLinkable(u('alya'), 'nadia@temukos.id'),
        throwsA(isA<AccessDenied>()),
      );
    });

    test('pindah kamar: tarif dan deposit mengikuti kamar baru', () async {
      final id = people['Komang Adi']!;
      Future<Map<String, Object?>> row() async => (await app.db.query(
        'penghuni',
        where: 'id = ?',
        whereArgs: [id],
      )).single;
      for (final (kamar, harga, deposit) in [
        ('A1', 2222000, 777000),
        ('A2', 1500000, 300000),
      ]) {
        await app.db.update(
          'kamar',
          {'harga': harga, 'deposit': deposit},
          where: 'id = ?',
          whereArgs: [rooms[kamar]],
        );
      }
      // Tanpa pindah kamar, snapshot tarif lama tidak berubah.
      var p = await app.penghuni.getOwned(u('rani'), id);
      await app.penghuni.update(u('rani'), id, from(p));
      expect((await row())['harga_sewa'], 1400000);

      // Hook B4 berjalan sebelum tarif diganti.
      final seen = <Object?>[];
      PenghuniDao.roomMoveHooks.add((txn, old) async {
        final now = (await txn.query(
          'penghuni',
          where: 'id = ?',
          whereArgs: [old.id],
        )).single;
        seen.addAll([old.kamarNomor, now['harga_sewa']]);
      });
      await app.penghuni.update(u('rani'), id, from(p, kamar: 'A1'));
      expect(seen, ['A2', 1400000]);
      expect((await row())['harga_sewa'], 2222000);
      expect((await row())['deposit_wajib'], 777000);
      p = await app.penghuni.getOwned(u('rani'), id);
      // Harga berlaku = tagihan bulan berjalan; tarif baru mulai bulan depan.
      expect(p.harga, 1400000);

      // Deposit yang sudah diterima tidak diganti.
      await app.db.update(
        'penghuni',
        {'deposit_diterima': 500000},
        where: 'id = ?',
        whereArgs: [id],
      );
      p = await app.penghuni.getOwned(u('rani'), id);
      await app.penghuni.update(u('rani'), id, from(p, kamar: 'A2'));
      expect((await row())['harga_sewa'], 1500000);
      expect((await row())['deposit_wajib'], 777000);
    });

    test('tanggal masuk tidak menimpa penghuni sebelumnya', () async {
      final first = await app.penghuni.create(
        u('rani'),
        input('A1', nama: 'Satu', masuk: '2026-10-01'),
      );
      await app.penghuni.checkout(u('rani'), first, '2026-12-10');
      final overlap = throwsA(
        isA<DataException>().having(
          (e) => e.message,
          'message',
          contains('masih ditempati Satu'),
        ),
      );
      await expectLater(
        app.penghuni.create(u('rani'), input('A1', masuk: '2026-12-09')),
        overlap,
      );
      // Masuk pada hari penghuni lama keluar tetap boleh.
      final second = await app.penghuni.create(
        u('rani'),
        input('A1', nama: 'Dua', masuk: '2026-12-10'),
      );
      final p = await app.penghuni.getOwned(u('rani'), second);
      await expectLater(
        app.penghuni.update(u('rani'), second, from(p, masuk: '2026-11-01')),
        overlap,
      );
      await app.penghuni.update(
        u('rani'),
        second,
        from(p, masuk: '2026-12-15'),
      );
    });

    test('pindah kamar hanya ke kamar kosong di kos yang sama', () async {
      final komang = await app.penghuni.getOwned(
        u('rani'),
        people['Komang Adi']!,
      );
      await expectLater(
        app.penghuni.update(u('rani'), komang.id, from(komang, kamar: 'A4')),
        throwsA(isA<DataException>()),
      );
      await expectLater(
        app.penghuni.update(u('rani'), komang.id, from(komang, kamar: 'D1')),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('kos yang sama'),
          ),
        ),
      );
      await app.penghuni.update(
        u('rani'),
        komang.id,
        from(komang, kamar: 'A1'),
      );
      final rooms0 = {
        for (final r in await app.kamar.listForOwner(
          u('rani'),
          kosId: kos['Kos Teduh'],
        ))
          r.nomor: r.statusLabel,
      };
      expect(rooms0['A1'], 'Terisi');
      expect(rooms0['A2'], 'Kosong');
      // Riwayat Bima tetap di A2.
      final bima = await app.penghuni.getOwned(
        u('rani'),
        people['Bima Pratama']!,
      );
      expect(bima.kamarNomor, 'A2');
    });

    test('hunian berkontrak: kamar dan tanggal check-in terkunci', () async {
      await app.db.update(
        'penghuni',
        {'akhir_sewa': '2027-03-01', 'kontrak_mulai': '2026-09-01'},
        where: 'id = ?',
        whereArgs: [people['Komang Adi']],
      );
      final komang = await app.penghuni.getOwned(
        u('rani'),
        people['Komang Adi']!,
      );
      expect(komang.hasFixedContract, isTrue);
      await expectLater(
        app.penghuni.update(u('rani'), komang.id, from(komang, kamar: 'A1')),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('kontrak'),
          ),
        ),
      );
      await expectLater(
        app.penghuni.update(
          u('rani'),
          komang.id,
          from(komang, masuk: '2026-09-02'),
        ),
        throwsA(isA<DataException>()),
      );
    });

    test('riwayat keluar: hanya data pribadi yang berubah', () async {
      final bima = await app.penghuni.getOwned(
        u('rani'),
        people['Bima Pratama']!,
      );
      await app.penghuni.update(
        u('rani'),
        bima.id,
        PenghuniInput(
          kamarId: rooms['A1']!, // diabaikan untuk riwayat
          nama: 'Bima P.',
          noHp: '081200000099',
          asal: 'Tabanan',
          tanggalMasuk: bima.tanggalMasuk,
          userId: u('nadia'), // diabaikan untuk riwayat
        ),
      );
      final after = await app.penghuni.getOwned(u('rani'), bima.id);
      expect(after.nama, 'Bima P.');
      expect(after.kamarNomor, 'A2');
      expect(after.userId, isNull);
      expect(after.tanggalKeluar, bima.tanggalKeluar);
      await expectLater(
        app.penghuni.update(
          u('rani'),
          bima.id,
          from(after, masuk: '2026-09-01'), // setelah tanggal keluar
        ),
        throwsA(isA<DataException>()),
      );
    });

    test(
      'check-out aktual: tanggal valid, kamar kosong, riwayat tetap',
      () async {
        final alya = people['Alya Putri']!; // masuk 2026-11-01, kamar A5
        for (final bad in ['2026-10-31', '2026-12-24', 'x']) {
          await expectLater(
            app.penghuni.checkout(u('rani'), alya, bad),
            throwsA(isA<DataException>()),
            reason: bad,
          );
        }
        await expectLater(
          app.penghuni.checkout(u('arif'), alya, '2026-12-23'),
          throwsA(isA<AccessDenied>()),
        );
        await app.penghuni.checkout(u('rani'), alya, '2026-12-23');
        final after = await app.penghuni.getOwned(u('rani'), alya);
        expect(after.tanggalKeluar, '2026-12-23');
        expect(after.userId, u('alya')); // riwayat tautan tetap
        expect(await app.penghuni.activeTenancy(u('alya')), isNull);
        expect(
          (await app.kamar.getOwned(u('rani'), rooms['A5']!)).statusLabel,
          'Kosong',
        );
        await expectLater(
          app.penghuni.checkout(u('rani'), alya, '2026-12-23'),
          throwsA(
            isA<DataException>().having(
              (e) => e.message,
              'message',
              contains('sudah tidak aktif'),
            ),
          ),
        );
        // Akun bisa ditautkan lagi ke hunian baru setelah keluar.
        expect(
          await app.penghuni.create(
            u('rani'),
            input('A5', masuk: '2026-12-23', userId: u('alya')),
          ),
          isPositive,
        );
      },
    );

    test(
      'checkoutIn di transaksi pemanggil + hook domain; gagal = rollback',
      () async {
        final calls = <String>[];
        PenghuniDao.checkoutHooks.add((txn, p, date) async {
          calls.add('${p.nama}@$date');
          await txn.rawQuery('SELECT 1'); // memakai txn yang sama
        });
        await app.db.transaction(
          (txn) => PenghuniDao.checkoutIn(
            txn,
            u('rani'),
            people['Komang Adi']!,
            '2026-12-22',
          ),
        );
        expect(calls, ['Komang Adi@2026-12-22']);

        // Hook gagal → seluruh check-out dibatalkan.
        PenghuniDao.checkoutHooks
          ..clear()
          ..add(
            (txn, p, date) async => throw const DataException('Tagihan gagal'),
          );
        await expectLater(
          app.penghuni.checkout(
            u('rani'),
            people['Gede Wirawan']!,
            '2026-12-22',
          ),
          throwsA(isA<DataException>()),
        );
        expect(
          (await app.penghuni.getOwned(
            u('rani'),
            people['Gede Wirawan']!,
          )).isActive,
          isTrue,
        );
      },
    );

    test('hapus: tanpa riwayat boleh, dengan deposit ditolak', () async {
      await app.db.update(
        'penghuni',
        {'deposit_wajib': 500000, 'deposit_diterima': 500000},
        where: 'id = ?',
        whereArgs: [people['Gede Wirawan']],
      );
      await expectLater(
        app.penghuni.delete(u('rani'), people['Gede Wirawan']!),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('catatan deposit'),
          ),
        ),
      );
      await expectLater(
        app.penghuni.delete(u('arif'), people['Komang Adi']!),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        app.penghuni.delete(u('rani'), people['Komang Adi']!),
        throwsA(isA<DataException>()),
      );
      final baru = await app.penghuni.create(u('rani'), input('A1'));
      await app.penghuni.delete(u('rani'), baru);
      expect(await count(app.db, 'penghuni', 'id = $baru'), 0);
    });

    test('relasi aktif untuk Kos Saya', () async {
      final detail = await app.penghuni.tenancyDetail(u('alya'));
      expect(detail!.kos.nama, 'Kos Teduh');
      expect(detail.ownerNama, 'Rani Ayu');
      expect(detail.kamar.nomor, 'A5');
      expect(detail.itemCount, 12);
      expect(await app.penghuni.tenancyDetail(u('nadia')), isNull);
      expect(await app.penghuni.activeTenancy(u('rani')), isNull);
      await expectLater(
        app.penghuni.activeTenancy(u('yoga')),
        throwsA(isA<SessionInvalid>()),
      );
    });
  });

  group('pengajuan B1/B6/B7', () {
    setUp(() => openWith(schema: availabilityPlan));

    Future<int> lanjutan(int penghuni, String jenis, String status) =>
        app.db.insert('sewa_lanjutan', {
          'penghuni_id': penghuni,
          'pemohon_nama': 'Penghuni',
          'kos_nama_snapshot': 'Kos Teduh',
          'kamar_nomor_snapshot': 'A',
          'jenis': jenis,
          'status': status,
          'mulai': '2027-01-10',
          'selesai': jenis == 'perpanjangan' ? '2027-04-10' : null,
          'durasi': jenis == 'perpanjangan' ? 3 : 0,
          'harga': jenis == 'perpanjangan' ? 1050000 : 0,
          'dibuat_pada': '2026-12-20',
        });

    test(
      'check-out menutup pengajuan keluar dan membatalkan perpanjangan',
      () async {
        final luh = people['Luh Sekar']!;
        final keluar = await lanjutan(luh, 'keluar', 'disetujui');
        final novi = people['Novi Anggraini']!;
        final panjang = await lanjutan(novi, 'perpanjangan', 'menunggu');
        await app.penghuni.checkout(u('rani'), luh, '2026-12-23');
        await app.penghuni.checkout(u('rani'), novi, '2026-12-23');
        final k = (await app.db.query(
          'sewa_lanjutan',
          where: 'id = ?',
          whereArgs: [keluar],
        )).single;
        expect(k['status'], 'selesai');
        expect(k['keluar_aktual'], '2026-12-23');
        final p = (await app.db.query(
          'sewa_lanjutan',
          where: 'id = ?',
          whereArgs: [panjang],
        )).single;
        expect(p['status'], 'dibatalkan');
        expect(p['alasan'], contains('diakhiri'));
        // Riwayat pengajuan membuat data penghuni tidak dapat dihapus.
        await expectLater(
          app.penghuni.delete(u('rani'), luh),
          throwsA(isA<DataException>()),
        );
      },
    );

    test('pengajuan terbuka mengunci perubahan kamar/akun/tanggal', () async {
      final komang = await app.penghuni.getOwned(
        u('rani'),
        people['Komang Adi']!,
      );
      await lanjutan(komang.id, 'keluar', 'menunggu');
      await expectLater(
        app.penghuni.update(u('rani'), komang.id, from(komang, kamar: 'A1')),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('Selesaikan pengajuan'),
          ),
        ),
      );
      // Data pribadi tetap boleh diubah.
      await app.penghuni.update(
        u('rani'),
        komang.id,
        PenghuniInput(
          kamarId: komang.kamarId,
          nama: 'Komang A.',
          noHp: komang.noHp,
          asal: komang.asal,
          tanggalMasuk: komang.tanggalMasuk,
        ),
      );
    });

    test('kamar direservasi dan akun pemegang reservasi ditolak', () async {
      await app.db.insert('pengajuan', {
        'user_id': u('dimas'),
        'kamar_id': rooms['A1'],
        'nama': 'Dimas',
        'no_hp': '081300000001',
        'asal': 'Denpasar',
        'rencana_masuk': '2027-01-10',
        'akhir_sewa': '2027-02-10',
        'harga_sewa': 1200000,
        'status': 'diterima',
        'dibuat_pada': '2026-12-22',
      });
      await expectLater(
        app.penghuni.create(u('rani'), input('A1')),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('reservasi'),
          ),
        ),
      );
      await expectLater(
        app.penghuni.create(u('rani'), input('A3', userId: u('dimas'))),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('memiliki reservasi'),
          ),
        ),
      );
      await expectLater(
        app.penghuni.findLinkable(u('rani'), 'dimas@temukos.id'),
        throwsA(isA<DataException>()),
      );
    });
  });
}
