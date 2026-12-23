import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temu_kos/database/app_database.dart';
import 'package:temu_kos/database/app_exception.dart';
import 'package:temu_kos/database/penghuni_dao.dart';
import 'package:temu_kos/database/schema.dart';
import 'package:temu_kos/models/deposit.dart';
import 'package:temu_kos/models/pembayaran.dart';
import 'package:temu_kos/models/pengajuan.dart';
import 'package:temu_kos/models/pengajuan_input.dart';
import 'package:temu_kos/models/pengajuan_keluar.dart';
import 'package:temu_kos/models/perpanjangan.dart';
import 'package:temu_kos/models/sewa_lanjutan.dart';
import 'package:temu_kos/models/tagihan.dart';
import 'package:temu_kos/utils/clock.dart';

import '../database/fixture.dart';

/// Alur sewa B1–B8 pada AppDatabase, skema dan seed produksi.
/// Mengikuti database_rules/periods_costs/sewa_lanjutan_test referensi.
void main() {
  late DbFixture fx;
  late AppDatabase app;

  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() async {
    fx = await DbFixture.create(); // 2026-12-23 WITA
    app = await fx.open();
  });
  tearDown(() => fx.dispose());

  void today(String date) =>
      Clock.nowProvider = () => DateTime.parse('${date}T02:00:00Z');

  Future<int> id(String table, String where) async =>
      (await app.db.query(table, where: where)).single['id'] as int;
  Future<int> user(String name) => id('users', "email = '$name@temukos.id'");
  Future<int> kamar(String nomor) => id('kamar', "nomor = '$nomor'");
  Future<int> penghuni(String nama) => id('penghuni', "nama = '$nama'");
  Future<Map<String, Object?>> row(String table, int id) async =>
      (await app.db.query(table, where: 'id = ?', whereArgs: [id])).single;

  Matcher gagal(String text) => throwsA(
    isA<DataException>().having((e) => e.message, 'message', contains(text)),
  );

  Future<PengajuanInput> input(
    int kamarId, {
    String masuk = '2026-12-23',
    int durasi = 1,
    String hp = '081234567890',
  }) async => PengajuanInput(
    nama: 'Calon Penghuni',
    noHp: hp,
    asal: 'Denpasar',
    rencanaMasuk: masuk,
    durasiBulan: durasi,
    biayaDilihat: SnapshotSewa.fromMap(await row('kamar', kamarId)),
  );

  Future<int> ajukan(
    String akun,
    String nomor, {
    String masuk = '2026-12-23',
    int durasi = 1,
  }) async {
    final k = await kamar(nomor);
    return app.pengajuan.create(
      await user(akun),
      k,
      await input(k, masuk: masuk, durasi: durasi),
    );
  }

  Future<int> reservasi(
    String akun,
    String nomor, {
    String owner = 'rani',
    String masuk = '2026-12-23',
    int durasi = 1,
  }) async {
    final p = await ajukan(akun, nomor, masuk: masuk, durasi: durasi);
    await app.pengajuan.accept(await user(owner), p, masuk);
    return p;
  }

  Future<int> hunian(
    String akun,
    String nomor, {
    String owner = 'rani',
    int durasi = 2,
  }) async => app.pengajuan.checkIn(
    await user(owner),
    await reservasi(akun, nomor, owner: owner, durasi: durasi),
  );

  Future<PerpanjanganInput> penawaran(int penghuniId, int durasi) async {
    final p = await row('penghuni', penghuniId);
    return PerpanjanganInput(
      durasi: durasi,
      penawaranDilihat: PenawaranPerpanjangan.dari(
        const WitaCalendar(),
        akhirSewa: p['akhir_sewa'] as String?,
        hargaKamar: (await row('kamar', p['kamar_id'] as int))['harga'] as int,
      ),
    );
  }

  group('skema dan seed', () {
    test('upgrade v2 → v3 menjaga data dan menerbitkan tagihan', () async {
      await fx.dispose();
      fx = await DbFixture.create();
      app = await fx.open(
        schema: SchemaPlan(
          version: 2,
          parts: AppSchema.current.parts.where((p) => p.since <= 2).toList(),
        ),
      );
      expect(DbTables.has('tagihan'), isFalse);
      final sebelum = await count(app.db, 'penghuni');
      app = await fx.reopen();
      expect(await app.db.getVersion(), 3);
      expect(await count(app.db, 'penghuni'), sebelum);
      expect(await count(app.db, 'pembayaran'), 0);
      final bills = await app.tagihan.list(await user('alya'));
      expect(bills.single.bulan, '2026-12');
      expect(bills.single.jumlah, 900000);
    });

    test('seed konsisten: setiap pembayaran punya tagihan lunas', () async {
      expect(await count(app.db, 'pembayaran'), 29);
      final yatim = await app.db.rawQuery(
        'SELECT 1 FROM pembayaran pb WHERE NOT EXISTS (SELECT 1 FROM tagihan t '
        'WHERE t.penghuni_id = pb.penghuni_id AND t.bulan = pb.bulan '
        'AND t.jumlah = pb.jumlah)',
      );
      expect(yatim, isEmpty);
      final belum = await app.tagihan.belumBayar(await user('rani'));
      expect(belum.map((t) => t.nama), [
        'Alya Putri',
        'Komang Adi',
        'Novi Anggraini',
      ]);
      expect(await app.pengajuan.pendingCount(await user('rani')), 1);
    });
  });

  group('reservasi dan check-in', () {
    test('konfirmasi menahan kamar; check-in membuat hunian+tagihan', () async {
      final p = await reservasi('dimas', 'A3', durasi: 3);
      expect(await count(app.db, 'penghuni', "nama = 'Calon Penghuni'"), 0);
      expect(
        await count(app.db, 'penghuni', "nama = 'Calon Penghuni'"),
        await count(app.db, 'tagihan', "kamar_nomor = 'A3'"),
      );
      await expectLater(
        ajukan('ayu', 'A3', masuk: '2027-01-10'),
        gagal('Kamar tidak tersedia'),
      );
      final h = await app.pengajuan.checkIn(await user('rani'), p);
      expect((await row('pengajuan', p))['penghuni_id'], h);
      final bills = await app.tagihan.list(await user('dimas'));
      expect(bills.map((t) => (t.bulan, t.mulai, t.selesai)), [
        ('2027-02', '2027-02-23', '2027-03-23'),
        ('2027-01', '2027-01-23', '2027-02-23'),
        ('2026-12', '2026-12-23', '2027-01-23'),
      ]);
      expect(
        (await app.penghuni.tenancyDetail(await user('dimas')))!.kamar.nomor,
        'A3',
      );
      expect(
        (await app.pengajuan.mine(await user('dimas'))).first.status,
        PengajuanStatus.checkIn,
      );
      await expectLater(
        app.pengajuan.checkIn(await user('rani'), p),
        gagal('tidak tersedia untuk check-in'),
      );
    });

    test('masa depan belum bisa check-in; batal melepas kamar', () async {
      final p = await reservasi('dimas', 'A3', masuk: '2026-12-30');
      final rani = await user('rani');
      await expectLater(app.pengajuan.checkIn(rani, p), gagal('tanggal mulai'));
      await expectLater(
        app.pengajuan.cancelByOwner(rani, p, reason: 'x', noShow: true),
        gagal('Tidak datang baru bisa'),
      );
      await expectLater(
        app.pengajuan.cancelByOwner(rani, p, reason: ' '),
        gagal('alasan'),
      );
      await app.pengajuan.cancel(
        await user('dimas'),
        p,
        reason: 'Batal pindah',
      );
      final r = (await app.pengajuan.mine(await user('dimas'))).single;
      expect(r.status, PengajuanStatus.dibatalkan);
      expect(r.alasanBatal, 'Batal pindah');
      await reservasi('ayu', 'A3', masuk: '2026-12-30');
    });

    test('tidak datang dicatat dan periode dilepas', () async {
      final p = await reservasi('dimas', 'A3');
      await app.pengajuan.cancelByOwner(
        await user('rani'),
        p,
        reason: 'Tidak bisa dihubungi',
        noShow: true,
      );
      expect(
        (await app.pengajuan.mine(await user('dimas'))).single.status,
        PengajuanStatus.tidakDatang,
      );
      await ajukan('ayu', 'A3');
    });

    test('check-in terlambat tetap memakai periode kontrak', () async {
      final p = await reservasi('dimas', 'A3', durasi: 2);
      today('2027-01-05');
      final h = await app.pengajuan.checkIn(await user('rani'), p);
      final r = await row('penghuni', h);
      expect(r['tanggal_masuk'], '2027-01-05');
      expect(r['kontrak_mulai'], '2026-12-23');
      expect(r['akhir_sewa'], '2027-02-23');
      expect(
        (await app.tagihan.list(await user('dimas'))).last.mulai,
        '2026-12-23',
      );
    });

    test('periode berurutan boleh, irisan menunggu ditolak otomatis', () async {
      final a = await ajukan('dimas', 'A3');
      final b = await ajukan('ayu', 'A3', masuk: '2027-01-10');
      final c = await ajukan('rizky', 'A3', masuk: '2027-01-23');
      final rani = await user('rani');
      await app.pengajuan.accept(rani, a, '2026-12-23');
      expect((await row('pengajuan', b))['status'], 'ditolak');
      await app.pengajuan.accept(rani, c, '2027-01-23');
      // Dua reservasi, tetapi kamar dihitung satu kali.
      final d = await app.dashboard.dashboard(rani);
      expect(d.reservedRooms, 1);
      expect(d.totalRooms, d.emptyRooms + d.occupiedRooms + d.reservedRooms);
    });

    test('validasi pengajuan dan batas akses', () async {
      final a3 = await kamar('A3');
      final dimas = await user('dimas');
      await expectLater(
        app.pengajuan.create(dimas, a3, await input(a3, hp: '9912345678')),
        throwsA(isA<DataException>()),
      );
      await expectLater(
        ajukan('dimas', 'A3', masuk: '2026-12-22'),
        gagal('sebelum hari ini'),
      );
      await expectLater(ajukan('alya', 'A3'), gagal('penghuni aktif'));
      await expectLater(ajukan('nadia', 'A3'), gagal('pengajuan'));
      await expectLater(ajukan('dimas', 'E1'), gagal('tidak tersedia'));
      await expectLater(ajukan('rani', 'A3'), throwsA(isA<AccessDenied>()));

      final lama = await input(a3);
      await app.db.update(
        'kamar',
        {'harga': 1234567},
        where: 'id = ?',
        whereArgs: [a3],
      );
      await expectLater(
        app.pengajuan.create(dimas, a3, lama),
        gagal('berubah'),
      );
      final p = await ajukan('dimas', 'A3');
      final arif = await user('arif');
      for (final aksi in [
        () => app.pengajuan.accept(arif, p, '2026-12-23'),
        () => app.pengajuan.reject(arif, p),
        () => app.pengajuan.checkIn(arif, p),
        () => app.pengajuan.cancelByOwner(arif, p, reason: 'x'),
      ]) {
        await expectLater(aksi(), throwsA(isA<AccessDenied>()));
      }
      await expectLater(
        app.pengajuan.cancel(await user('ayu'), p, reason: 'x'),
        throwsA(isA<AccessDenied>()),
      );
    });

    test('pemohon nonaktif tidak mengakhiri sesi pemilik', () async {
      final p = await ajukan('dimas', 'A3');
      await app.db.update(
        'users',
        {'status_aktif': 'nonaktif'},
        where: 'id = ?',
        whereArgs: [await user('dimas')],
      );
      await expectLater(
        app.pengajuan.accept(await user('rani'), p, '2026-12-23'),
        throwsA(allOf(isA<DataException>(), isNot(isA<SessionInvalid>()))),
      );
    });
  });

  group('tagihan, pembayaran, deposit', () {
    test(
      'cicilan tetap belum lunas; harga baru tidak mengubah tagihan',
      () async {
        final rani = await user('rani');
        final alya = await penghuni('Alya Putri');
        PembayaranInput bayar(int jumlah, [String bulan = '2026-12']) =>
            PembayaranInput(
              penghuniId: alya,
              bulan: bulan,
              jumlah: jumlah,
              tanggalBayar: '2026-12-20',
            );
        final p = await app.pembayaran.create(rani, bayar(400000));
        await app.db.update(
          'kamar',
          {'harga': 2000000},
          where: 'id = ?',
          whereArgs: [await kamar('A5')],
        );
        var bill = (await app.tagihan.belumBayar(rani))
            .firstWhere((t) => t.penghuniId == alya);
        expect(
          (bill.jumlah, bill.dibayar, bill.sisa),
          (900000, 400000, 500000),
        );
        await expectLater(
          app.pembayaran.create(rani, bayar(100000)),
          gagal('sudah memiliki pembayaran'),
        );
        await expectLater(
          app.pembayaran.update(rani, p, bayar(900001)),
          gagal('melebihi'),
        );
        await expectLater(
          app.pembayaran.create(rani, bayar(900000, '2027-03')),
          gagal('Tidak ada tagihan'),
        );
        await app.pembayaran.update(rani, p, bayar(900000));
        expect(
          (await app.tagihan.belumBayar(rani)).any((t) => t.penghuniId == alya),
          isFalse,
        );
        final d = await app.dashboard.dashboard(rani);
        expect(d.unpaidCount, 2);
        expect(d.paidTotal, 900000 + 1100000 + 1000000);

        final arif = await user('arif');
        await expectLater(
          app.pembayaran.getOwned(arif, p),
          throwsA(isA<AccessDenied>()),
        );
        await expectLater(
          app.pembayaran.create(arif, bayar(1)),
          throwsA(isA<AccessDenied>()),
        );
        await app.pembayaran.delete(rani, p);
        bill = (await app.tagihan.belumBayar(rani))
            .firstWhere((t) => t.penghuniId == alya);
        expect(bill.sisa, 900000);
      },
    );

    test('bulan yang terlewat tetap terbit satu kali', () async {
      await app.tagihan.list(await user('alya'));
      today('2027-03-02');
      for (var i = 0; i < 2; i++) {
        final bills = await app.tagihan.list(await user('alya'));
        expect(bills.map((t) => t.bulan), [
          '2027-03',
          '2027-02',
          '2027-01',
          '2026-12',
          '2026-11',
        ]);
      }
    });

    test(
      'pindah kamar: bulan berjalan tarif lama, berikutnya tarif baru',
      () async {
        final rani = await user('rani');
        final komang = await app.penghuni.getOwned(
          rani,
          await penghuni('Komang Adi'),
        );
        today('2027-01-10');
        await app.penghuni.update(
          rani,
          komang.id,
          PenghuniInput(
            kamarId: await kamar('A3'),
            nama: komang.nama,
            noHp: komang.noHp,
            asal: komang.asal,
            tanggalMasuk: komang.tanggalMasuk,
          ),
        );
        today('2027-02-10');
        final bills = {
          for (final t in await app.tagihan.list(rani, owner: true))
            if (t.penghuniId == komang.id) t.bulan: (t.jumlah, t.kamarNomor),
        };
        expect(bills['2027-01'], (1400000, 'A2'));
        expect(bills['2027-02'], (1000000, 'A3'));
      },
    );

    test('koreksi tanggal masuk menggeser periode belum dibayar', () async {
      final rani = await user('rani');
      PenghuniInput data(String masuk, int kamarId) => PenghuniInput(
        kamarId: kamarId,
        nama: 'Baru',
        noHp: '081234567899',
        asal: 'Ubud',
        tanggalMasuk: masuk,
      );
      final a3 = await kamar('A3');
      final h = await app.penghuni.create(rani, data('2026-12-10', a3));
      Future<List<Tagihan>> bills() async => (await app.tagihan.list(
        rani,
        owner: true,
      )).where((t) => t.penghuniId == h).toList();
      expect((await bills()).single.mulai, '2026-12-10');
      await app.penghuni.update(rani, h, data('2026-12-15', a3));
      expect((await bills()).single.jatuhTempo, '2026-12-15');
      today('2027-01-20');
      expect(await bills(), hasLength(2));
      await app.penghuni.update(rani, h, data('2027-01-05', a3));
      expect((await bills()).map((t) => t.mulai), ['2027-01-05']);
    });

    test('biaya disalin saat pengajuan; deposit manual terpisah', () async {
      final a3 = await kamar('A3');
      await app.db.update(
        'kamar',
        {'deposit': 500000, 'listrik': 'terpisah'},
        where: 'id = ?',
        whereArgs: [a3],
      );
      final p = await reservasi('dimas', 'A3');
      await app.db.update(
        'kamar',
        {'deposit': 900000},
        where: 'id = ?',
        whereArgs: [a3],
      );
      final rani = await user('rani');
      final h = await app.pengajuan.checkIn(rani, p);
      expect(
        (await app.tagihan.list(await user('dimas'))).single.jumlah,
        1000000,
      );
      expect(
        (await app.deposit.list(await user('dimas'))).single.wajib,
        500000,
      );
      await expectLater(
        app.deposit.update(
          rani,
          h,
          const DepositInput(diterima: 500001, dikembalikan: 0),
        ),
        gagal('melebihi'),
      );
      const catat = DepositInput(diterima: 500000, dikembalikan: 100000);
      await expectLater(
        app.deposit.update(await user('arif'), h, catat),
        throwsA(isA<AccessDenied>()),
      );
      await app.deposit.update(rani, h, catat);
      expect((await app.dashboard.dashboard(rani)).depositDipegang, 400000);
    });
  });

  group('perpanjangan dan keluar', () {
    test('persetujuan menambah tagihan tanpa mengubah yang lama', () async {
      final h = await hunian('dimas', 'A3');
      final dimas = await user('dimas'), rani = await user('rani');
      await app.db.update(
        'kamar',
        {'harga': 1100000},
        where: 'id = ?',
        whereArgs: [await kamar('A3')],
      );
      final r = await app.sewaLanjutan.requestRenewal(
        dimas,
        h,
        await penawaran(h, 2),
      );
      expect((await row('penghuni', h))['akhir_sewa'], '2027-02-23');
      await expectLater(
        app.sewaLanjutan.requestExit(
          dimas,
          h,
          const PengajuanKeluarInput(rencanaKeluar: '2027-01-01'),
        ),
        gagal('Masih ada pengajuan aktif'),
      );
      await expectLater(
        app.sewaLanjutan.decide(await user('arif'), r, approve: true),
        throwsA(isA<AccessDenied>()),
      );
      await app.sewaLanjutan.decide(rani, r, approve: true);
      expect((await row('penghuni', h))['akhir_sewa'], '2027-04-23');
      expect((await app.tagihan.list(dimas)).map((t) => t.jumlah), [
        1100000,
        1100000,
        1000000,
        1000000,
      ]);
      await expectLater(
        app.sewaLanjutan.cancel(dimas, r),
        gagal('tidak dapat dibatalkan'),
      );
    });

    test('hunian bulanan menjadi kontrak mulai bulan depan', () async {
      final alya = await user('alya');
      final h = await penghuni('Alya Putri');
      final r = await app.sewaLanjutan.requestRenewal(
        alya,
        h,
        await penawaran(h, 2),
      );
      await app.sewaLanjutan.decide(await user('rani'), r, approve: true);
      expect((await row('penghuni', h))['akhir_sewa'], '2027-03-01');
      today('2027-02-10');
      expect((await app.tagihan.list(alya)).map((t) => t.bulan), [
        '2027-02',
        '2027-01',
        '2026-12',
        '2026-11',
      ]);
    });

    test('konflik saat keputusan membatalkan seluruh perubahan', () async {
      final h = await hunian('dimas', 'A3');
      final dimas = await user('dimas'), rani = await user('rani');
      final r = await app.sewaLanjutan.requestRenewal(
        dimas,
        h,
        await penawaran(h, 1),
      );
      final a3 = await kamar('A3');
      await app.db.insert('pengajuan', {
        ...(await input(a3, masuk: '2027-02-23')).toRow(
          userId: await user('ayu'),
          kamarId: a3,
          kalender: const WitaCalendar(),
        ),
        'status': 'diterima',
      });
      await expectLater(
        app.sewaLanjutan.decide(rani, r, approve: true),
        gagal('Kamar tidak tersedia'),
      );
      expect((await row('penghuni', h))['akhir_sewa'], '2027-02-23');
      expect(await app.tagihan.list(dimas), hasLength(2));
      await expectLater(
        app.sewaLanjutan.decide(rani, r, approve: false),
        gagal('alasan'),
      );
      await app.sewaLanjutan.decide(rani, r, approve: false, reason: 'Penuh');
      expect(
        (await app.sewaLanjutan.list(dimas)).single.status,
        SewaLanjutan.ditolak,
      );
    });

    test(
      'rencana keluar disetujui tidak melepas kamar; check-out ya',
      () async {
        final h = await hunian('dimas', 'A3', durasi: 3);
        final dimas = await user('dimas'), rani = await user('rani');
        // Bulan ketiga sudah dibayar di muka, bulan kedua belum.
        await app.pembayaran.create(
          rani,
          PembayaranInput(
            penghuniId: h,
            bulan: '2027-02',
            jumlah: 1000000,
            tanggalBayar: '2026-12-23',
          ),
        );
        final r = await app.sewaLanjutan.requestExit(
          dimas,
          h,
          const PengajuanKeluarInput(rencanaKeluar: '2027-01-10'),
        );
        await expectLater(
          app.sewaLanjutan.confirmCheckout(rani, r, '2026-12-23'),
          gagal('Setujui'),
        );
        await app.sewaLanjutan.decide(rani, r, approve: true);
        expect((await row('penghuni', h))['tanggal_keluar'], isNull);

        // Periode sesudah rencana keluar dapat dipesan, sebelum itu tidak.
        await expectLater(
          ajukan('ayu', 'A3', masuk: '2027-01-05'),
          gagal('Kamar tidak tersedia'),
        );
        final next = await reservasi('ayu', 'A3', masuk: '2027-01-10');
        await expectLater(
          app.sewaLanjutan.cancel(dimas, r),
          gagal('sudah dipesan'),
        );
        today('2027-01-10');
        await expectLater(
          app.pengajuan.checkIn(rani, next),
          gagal('sudah ditempati'),
        );
        await app.sewaLanjutan.confirmCheckout(rani, r, '2027-01-10');
        expect(
          (await app.sewaLanjutan.list(dimas)).single.keluarAktual,
          '2027-01-10',
        );
        // Januari (belum dibayar) dihapus; Februari terbayar tetap riwayat.
        expect((await app.tagihan.list(dimas)).map((t) => t.bulan), [
          '2027-02',
          '2026-12',
        ]);
        expect(await app.penghuni.tenancyDetail(dimas), isNull);
        await app.pengajuan.checkIn(rani, next);
      },
    );

    test('checkout manual pemilik menutup pengajuan terbuka', () async {
      final h = await hunian('dimas', 'A3');
      final dimas = await user('dimas');
      await app.sewaLanjutan.requestRenewal(dimas, h, await penawaran(h, 1));
      await app.penghuni.checkout(await user('rani'), h, '2026-12-23');
      expect(
        (await app.sewaLanjutan.list(dimas)).single.status,
        SewaLanjutan.dibatalkan,
      );
      expect(await app.tagihan.list(dimas), isEmpty);
    });

    test('penghuni memesan hunian berikut setelah jadwal keluar', () async {
      final alya = await user('alya'), rani = await user('rani');
      final h = await penghuni('Alya Putri');
      final r = await app.sewaLanjutan.requestExit(
        alya,
        h,
        const PengajuanKeluarInput(rencanaKeluar: '2027-01-01'),
      );
      await app.sewaLanjutan.decide(rani, r, approve: true);
      await reservasi('alya', 'A3', masuk: '2027-01-01');
      expect((await app.penghuni.tenancyDetail(alya))!.kamar.nomor, 'A5');
    });

    test('hanya penghuni aktif terkait yang dapat mengajukan', () async {
      final h = await penghuni('Alya Putri');
      await expectLater(
        app.sewaLanjutan.requestExit(
          await user('gede'),
          h,
          const PengajuanKeluarInput(rencanaKeluar: '2027-01-01'),
        ),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        app.sewaLanjutan.requestExit(
          await user('alya'),
          h,
          const PengajuanKeluarInput(rencanaKeluar: '2026-12-22'),
        ),
        gagal('sebelum hari ini'),
      );
    });
  });
}
