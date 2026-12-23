import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/deposit.dart';
import 'package:temu_kos/models/pembayaran.dart';
import 'package:temu_kos/models/pengajuan.dart';

void main() {
  DepositRecord record({
    int id = 9,
    int wajib = 500000,
    int diterima = 0,
    int dikembalikan = 0,
    String? keluar,
  }) => DepositRecord(
    penghuniId: id,
    wajib: wajib,
    diterima: diterima,
    dikembalikan: dikembalikan,
    tanggalKeluar: keluar,
  );

  group('batas nominal kumulatif', () {
    const wajib = 500000;

    test('penerimaan sebagian, penuh dan pengembalian valid', () {
      for (final input in const [
        DepositInput(diterima: 0, dikembalikan: 0),
        DepositInput(diterima: 250000, dikembalikan: 0),
        DepositInput(diterima: 500000, dikembalikan: 200000),
        DepositInput(diterima: 500000, dikembalikan: 500000),
      ]) {
        expect(input.errors(wajib), isEmpty);
      }
    });

    test('diterima tidak boleh melebihi deposit yang disepakati', () {
      expect(
        const DepositInput(diterima: 500001, dikembalikan: 0).errors(wajib),
        {
          DepositField.diterima:
              'Deposit diterima melebihi deposit yang disepakati.',
        },
      );
    });

    test('dikembalikan tidak boleh melebihi yang diterima', () {
      expect(
        const DepositInput(
          diterima: 300000,
          dikembalikan: 300001,
        ).firstError(wajib),
        'Pengembalian tidak boleh melebihi deposit diterima.',
      );
    });

    test('nominal negatif dan catatan terlalu panjang ditolak', () {
      final errors = DepositInput(
        diterima: -1,
        dikembalikan: -1,
        catatan: 'x' * 301,
      ).errors(wajib);
      expect(errors.keys, {
        DepositField.diterima,
        DepositField.dikembalikan,
        DepositField.catatan,
      });
    });

    test('tanpa kesepakatan deposit tidak ada uang yang dapat diterima', () {
      expect(
        const DepositInput(diterima: 1, dikembalikan: 0).errors(0),
        isNotEmpty,
      );
    });
  });

  group('status dan sisa dipegang', () {
    test('perjalanan deposit dari belum diterima sampai dikembalikan', () {
      expect(record().status, DepositStatus.belumDiterima);
      expect(record(diterima: 200000).status, DepositStatus.diterimaSebagian);
      expect(record(diterima: 500000).status, DepositStatus.dipegang);
      expect(
        record(diterima: 500000, dikembalikan: 100000).status,
        DepositStatus.dikembalikanSebagian,
      );
      expect(
        record(diterima: 500000, dikembalikan: 500000).status,
        DepositStatus.dikembalikan,
      );
    });

    test('dipegang dan kekurangan dihitung dari total kumulatif', () {
      final d = record(diterima: 400000, dikembalikan: 150000);
      expect(d.dipegang, 250000);
      expect(d.belumDiterima, 100000);
    });

    test('tidak ada potongan atau refund otomatis setelah keluar', () {
      final d = record(diterima: 500000, keluar: '2027-03-15');
      expect(d.huniAktif, isFalse);
      expect(d.dipegang, 500000);
      expect(d.status, DepositStatus.dipegang);
    });
  });

  group('check-in dan pembaruan', () {
    test('kesepakatan deposit diambil dari snapshot pengajuan', () {
      const snapshot = SnapshotSewa(hargaBulanan: 1500000, deposit: 750000);
      expect(DepositRecord.kolomCheckIn(snapshot), {
        'deposit_wajib': 750000,
        'deposit_diterima': 0,
        'deposit_dikembalikan': 0,
      });
    });

    test('pembaruan tidak mengubah deposit yang disepakati', () {
      final update = const DepositInput(
        diterima: 500000,
        dikembalikan: 0,
        catatan: '  Tunai  ',
      ).toUpdate();
      expect(update, {
        'deposit_diterima': 500000,
        'deposit_dikembalikan': 0,
        'deposit_catatan': 'Tunai',
      });
      expect(update.containsKey('deposit_wajib'), isFalse);
      expect(
        const DepositInput(diterima: 0, dikembalikan: 0).toUpdate(),
        containsPair('deposit_catatan', null),
      );
    });
  });

  group('daftar dan pemisahan dari sewa', () {
    final items = [
      record(id: 1, diterima: 500000),
      record(id: 3, wajib: 0),
      record(id: 2, diterima: 500000, dikembalikan: 200000, keluar: '2027-01'),
    ];

    test('hanya hunian dengan deposit, terbaru dulu, termasuk yang keluar', () {
      expect(RingkasanDeposit.daftar(items).map((d) => d.penghuniId), [2, 1]);
    });

    test('total dipegang tidak bercampur dengan total pembayaran sewa', () {
      expect(RingkasanDeposit.totalDipegang(items), 800000);
      const sewa = [
        Pembayaran(
          id: 1,
          penghuniId: 1,
          bulan: '2026-12',
          jumlah: 1500000,
          tanggalBayar: '2026-12-05',
          nomorKamarSnapshot: 'A1',
        ),
      ];
      expect(DaftarPembayaran.total(sewa), 1500000);
    });
  });

  test('fromMap membaca kolom penghuni dari referensi', () {
    final d = DepositRecord.fromMap({
      'id': 9,
      'deposit_wajib': 500000,
      'deposit_diterima': 500000,
      'deposit_dikembalikan': 0,
      'deposit_catatan': null,
      'nama': 'Bima',
      'kos_nama': 'Kos Teduh',
      'nomor': 'A1',
      'tanggal_keluar': null,
    });
    expect(d.penghuniId, 9);
    expect(d.kamarNomor, 'A1');
    expect(d.catatan, '');
    expect(d.huniAktif, isTrue);
  });
}
