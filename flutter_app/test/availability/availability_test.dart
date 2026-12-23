import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/database/availability.dart';
import 'package:temu_kos/models/kamar.dart';
import 'package:temu_kos/pages/shared/ketersediaan_kamar.dart';

import 'fixture.dart';

/// Hari ini pada fixture: 2026-12-23 WITA.
void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  late AvailabilityData d;
  late Database db;
  late int kos;

  setUp(() async {
    d = await AvailabilityData.create();
    db = d.db;
    kos = await d.kos();
  });
  tearDown(() => d.dispose());

  Future<bool> free(
    int kamar,
    String start,
    String end, {
    int exceptRequest = -1,
    int exceptResident = -1,
  }) => Availability.isFree(
    db,
    kamar,
    start,
    end,
    exceptRequest: exceptRequest,
    exceptResident: exceptResident,
  );

  group('validasi periode', () {
    test('menolak tanggal tidak valid dan akhir ≤ mulai', () {
      for (final p in [
        ['2027-01-10', '2027-01-10'],
        ['2027-01-10', '2027-01-09'],
        ['2027-02-30', '2027-03-30'],
        ['x', '2027-01-01'],
      ]) {
        expect(
          () => Availability.validate(p[0], p[1]),
          throwsA(isA<DataException>()),
          reason: '$p',
        );
      }
      Availability.validate('2027-01-31', '2027-02-28');
    });
  });

  group('hunian aktif dan rencana keluar', () {
    test('kamar kosong bebas untuk periode apa pun', () async {
      final k = await d.kamar(kos);
      expect(await free(k, '2026-12-23', '2027-01-23'), isTrue);
    });

    test(
      'hunian tanpa rencana keluar disetujui menahan semua periode',
      () async {
        final k = await d.kamar(kos);
        final ph = await d.hunian(k, akhir: '2027-01-01');
        // Akhir kontrak saja tidak melepas kamar.
        expect(await free(k, '2027-02-01', '2027-03-01'), isFalse);
        await d.rencanaKeluar(ph, '2027-01-10', status: 'menunggu');
        expect(await free(k, '2027-02-01', '2027-03-01'), isFalse);
      },
    );

    test(
      'rencana keluar disetujui membuka periode mulai tanggal keluar',
      () async {
        final k = await d.kamar(kos);
        final ph = await d.hunian(k);
        await d.rencanaKeluar(ph, '2027-01-10');
        expect(await free(k, '2027-01-10', '2027-02-10'), isTrue);
        expect(await free(k, '2027-01-09', '2027-02-09'), isFalse);
      },
    );

    test('periode mulai hari ini tetap menunggu kamar kosong aktual', () async {
      final k = await d.kamar(kos);
      final ph = await d.hunian(k);
      await d.rencanaKeluar(ph, '2026-12-20'); // rencana sudah lewat
      expect(await free(k, '2026-12-23', '2027-01-23'), isFalse);
      expect(await free(k, '2026-12-24', '2027-01-24'), isTrue);
      await expectLater(
        db.transaction((t) => Availability.ensureVacantNow(t, k)),
        throwsA(isA<DataException>()),
      );
      // Check-out aktual membebaskan kamar hari ini.
      await db.update(
        'penghuni',
        {'tanggal_keluar': '2026-12-23'},
        where: 'id = ?',
        whereArgs: [ph],
      );
      expect(await free(k, '2026-12-23', '2027-01-23'), isTrue);
      await db.transaction((t) => Availability.ensureVacantNow(t, k));
    });

    test(
      'perpanjangan mengecualikan hunian sendiri tetapi cek reservasi',
      () async {
        final k = await d.kamar(kos);
        final ph = await d.hunian(k, akhir: '2027-01-01');
        expect(
          await free(k, '2027-01-01', '2027-04-01', exceptResident: ph),
          isTrue,
        );
        final other = await d.hunian(await d.kamar(kos));
        await d.rencanaKeluar(ph, '2027-01-01');
        await d.pengajuan(k, '2027-03-01', '2027-06-01');
        expect(
          await free(k, '2027-01-01', '2027-04-01', exceptResident: ph),
          isFalse,
        );
        expect(
          await free(k, '2027-01-01', '2027-03-01', exceptResident: ph),
          isTrue,
        );
        expect(other, isPositive);
      },
    );
  });

  group('irisan reservasi', () {
    late int k;
    late int res;
    setUp(() async {
      k = await d.kamar(kos);
      res = await d.pengajuan(k, '2027-01-10', '2027-04-10');
    });

    test('akhir eksklusif: reservasi berurutan diperbolehkan', () async {
      expect(await free(k, '2027-04-10', '2027-05-10'), isTrue);
      expect(await free(k, '2026-12-25', '2027-01-10'), isTrue);
    });

    test('irisan sebagian, di dalam dan menutupi ditolak', () async {
      for (final p in [
        ['2027-04-09', '2027-05-09'],
        ['2026-12-25', '2027-01-11'],
        ['2027-02-01', '2027-03-01'],
        ['2027-01-01', '2027-06-01'],
        ['2027-01-10', '2027-04-10'],
      ]) {
        expect(await free(k, p[0], p[1]), isFalse, reason: '$p');
      }
    });

    test('keputusan reservasi mengecualikan dirinya sendiri', () async {
      expect(
        await free(k, '2027-01-10', '2027-04-10', exceptRequest: res),
        isTrue,
      );
    });

    test(
      'menunggu, ditolak, dibatalkan dan sudah check-in tidak menahan',
      () async {
        final k2 = await d.kamar(kos);
        await d.pengajuan(k2, '2027-01-10', '2027-02-10', status: 'menunggu');
        await d.pengajuan(k2, '2027-01-10', '2027-02-10', status: 'ditolak');
        await d.pengajuan(k2, '2027-01-10', '2027-02-10', status: 'dibatalkan');
        final past = await d.hunian(
          k2,
          masuk: '2026-01-01',
          keluar: '2026-06-01',
        );
        await d.pengajuan(k2, '2026-01-01', '2026-06-01', penghuniId: past);
        expect(await free(k2, '2027-01-10', '2027-02-10'), isTrue);
      },
    );

    test('ensureIn melempar pesan ramah; kamar tidak ada → NotFound', () async {
      await expectLater(
        db.transaction(
          (t) => Availability.ensureIn(t, k, '2027-02-01', '2027-03-01'),
        ),
        throwsA(
          isA<DataException>().having(
            (e) => e.message,
            'message',
            contains('tidak tersedia'),
          ),
        ),
      );
      await expectLater(
        db.transaction(
          (t) => Availability.ensureIn(t, 9999, '2027-02-01', '2027-03-01'),
        ),
        throwsA(isA<NotFound>()),
      );
      await db.transaction(
        (t) => Availability.ensureIn(t, k, '2027-04-10', '2027-05-10'),
      );
    });

    test(
      'trigger SQLite menolak reservasi beririsan walau DAO terlewati',
      () async {
        final e = await d
            .pengajuan(k, '2027-03-01', '2027-05-01')
            .then<Object?>((_) => null, onError: (Object e) => e);
        expect(e, isA<DatabaseException>());
        expect(friendlyDbError(e!).message, isNot(contains('pengajuan')));
        // Menunggu boleh, tetapi tidak dapat diterima saat bertabrakan.
        final waiting = await d.pengajuan(
          k,
          '2027-03-01',
          '2027-05-01',
          status: 'menunggu',
        );
        await expectLater(
          db.update(
            'pengajuan',
            {'status': 'diterima'},
            where: 'id = ?',
            whereArgs: [waiting],
          ),
          throwsA(isA<DatabaseException>()),
        );
        // Berurutan tetap diterima.
        expect(await d.pengajuan(k, '2027-04-10', '2027-05-10'), isPositive);
      },
    );

    test('kamar beres check-in tidak lagi dihitung reservasi', () async {
      await expectLater(
        db.transaction((t) => Availability.ensureRoomUnreserved(t, k)),
        throwsA(isA<DataException>()),
      );
      await db.transaction(
        (t) => Availability.ensureRoomUnreserved(t, k, exceptRequest: res),
      );
    });
  });

  group('pencarian, status dan hitungan', () {
    test('freeRoomIds per kos tanpa duplikasi', () async {
      final kos2 = await d.kos();
      final a = await d.kamar(kos);
      final b = await d.kamar(kos);
      final c = await d.kamar(kos2);
      await d.hunian(b);
      // Dua reservasi berurutan pada kamar a; tidak menggandakan hasil.
      await d.pengajuan(a, '2027-01-01', '2027-02-01');
      await d.pengajuan(a, '2027-02-01', '2027-03-01');
      expect(await Availability.freeRoomIds(db, '2027-03-01', '2027-04-01'), {
        a,
        c,
      });
      expect(
        await Availability.freeRoomIds(
          db,
          '2027-01-15',
          '2027-02-15',
          kosIds: [kos, kos2],
        ),
        {c},
      );
      expect(
        await Availability.freeRoomIds(
          db,
          '2027-03-01',
          '2027-04-01',
          kosIds: [],
        ),
        isEmpty,
      );
    });

    test(
      'hitungan kamar: terisi > direservasi > kosong, per pemilik',
      () async {
        final occupiedAndReserved = await d.kamar(kos);
        final ph = await d.hunian(occupiedAndReserved);
        await d.rencanaKeluar(ph, '2027-01-10');
        await d.pengajuan(occupiedAndReserved, '2027-01-10', '2027-02-10');
        final reservedTwice = await d.kamar(kos);
        await d.pengajuan(reservedTwice, '2027-01-01', '2027-02-01');
        await d.pengajuan(reservedTwice, '2027-02-01', '2027-03-01');
        await d.kamar(kos); // kosong
        final otherOwnerKos = await d.kos(ownerId: d.owner2);
        await d.hunian(await d.kamar(otherOwnerKos));

        final mine = await Availability.countRooms(db, ownerId: d.owner);
        expect(
          [mine.total, mine.occupied, mine.reserved, mine.empty],
          [3, 1, 1, 1],
        );
        final all = await Availability.countRooms(db);
        expect(
          [all.total, all.occupied, all.reserved, all.empty],
          [4, 2, 1, 1],
        );
        final none = await Availability.countRooms(db, kosIds: []);
        expect(none.total, 0);
      },
    );

    test(
      'statusColumns mengisi Kamar.fromMap tanpa sumber status kedua',
      () async {
        final a = await d.kamar(kos);
        final b = await d.kamar(kos);
        final c = await d.kamar(kos);
        await d.hunian(a, masuk: '2026-01-01', keluar: '2026-05-01');
        await d.hunian(a);
        await d.pengajuan(b, '2027-01-10', '2027-02-10');
        final rows = await db.rawQuery(
          'SELECT km.*, ${Availability.statusColumns} FROM kamar km '
          'WHERE km.kos_id = ? ORDER BY km.id',
          [kos],
        );
        final rooms = rows.map(Kamar.fromMap).toList();
        expect(rooms.map((r) => r.id), [a, b, c]);
        expect(rooms.map((r) => r.statusLabel), [
          'Terisi',
          'Direservasi',
          'Kosong',
        ]);
        expect(rooms[0].everOccupied, isTrue);
        expect(rooms[0].activePenghuniNama, isNotNull);
        expect(rooms[2].available, isTrue);
      },
    );
  });

  group('penjelasan jadwal', () {
    test('holds dan kalimat penjelasan sesuai jadwal', () async {
      final k = await d.kamar(kos);
      expect(
        describeHolds(await Availability.holds(db, k)).single,
        contains('Kosong'),
      );
      final ph = await d.hunian(k, akhir: '2027-01-01');
      var holds = await Availability.holds(db, k);
      expect(roomStatusLabel(holds), 'Terisi');
      expect(describeHolds(holds).single, contains('Belum ada rencana keluar'));
      await d.rencanaKeluar(ph, '2027-01-10');
      await d.pengajuan(k, '2027-01-10', '2027-02-10');
      holds = await Availability.holds(db, k);
      expect(holds.map((h) => h.kind), [
        RoomHoldKind.hunian,
        RoomHoldKind.reservasi,
      ]);
      final text = describeHolds(holds);
      expect(text[0], contains('rencana keluar 10 Jan 2027'));
      expect(text[0], contains('check-out aktual'));
      expect(text[1], contains('10 Jan 2027 s.d. check-out 10 Feb 2027'));
    });

    testWidgets('KetersediaanKamar menampilkan status dan penjelasan', (
      tester,
    ) async {
      final holds = [
        RoomHold.reservation(
          id: 1,
          nama: 'Nadia',
          mulai: '2027-01-10',
          selesai: '2027-02-10',
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: KetersediaanKamar(holds: holds)),
        ),
      );
      expect(find.text('Direservasi'), findsOneWidget);
      expect(find.textContaining('Direservasi Nadia'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Ketersediaan kamar')),
        findsOneWidget,
      );
    });
  });
}
