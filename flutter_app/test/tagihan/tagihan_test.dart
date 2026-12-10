import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/tagihan.dart';

Tagihan bill({
  int id = 1,
  int penghuniId = 9,
  String bulan = '2026-12',
  String mulai = '2026-12-15',
  String jatuhTempo = '2026-12-15',
  int jumlah = 1500000,
  int dibayar = 0,
  int? pembayaranId,
  int kosId = 2,
  String? tanggalKeluar,
}) => Tagihan(
  id: id,
  penghuniId: penghuniId,
  bulan: bulan,
  mulai: mulai,
  selesai: '2027-01-15',
  jatuhTempo: jatuhTempo,
  jumlah: jumlah,
  kamarNomor: 'A1',
  dibayar: dibayar,
  pembayaranId: pembayaranId,
  kosId: kosId,
  tanggalKeluar: tanggalKeluar,
);

void main() {
  group('sisa dan status', () {
    const today = '2026-12-10';

    test('belum ada pembayaran', () {
      final t = bill();
      expect(t.sisa, 1500000);
      expect(t.statusPada(today), TagihanStatus.belum);
    });

    test('pembayaran sebagian tetap belum lunas', () {
      final t = bill(dibayar: 750000, pembayaranId: 4);
      expect(t.sisa, 750000);
      expect(t.isLunas, isFalse);
      expect(t.statusPada(today), TagihanStatus.sebagian);
    });

    test('pembayaran penuh lunas, juga setelah jatuh tempo', () {
      final t = bill(dibayar: 1500000, pembayaranId: 4);
      expect(t.sisa, 0);
      expect(t.statusPada(today), TagihanStatus.lunas);
      expect(t.statusPada('2027-02-01'), TagihanStatus.lunas);
    });

    test('belum lunas setelah jatuh tempo menjadi terlambat', () {
      expect(bill().statusPada('2026-12-15'), TagihanStatus.belum);
      expect(bill().statusPada('2026-12-16'), TagihanStatus.terlambat);
      expect(
        bill(dibayar: 1).statusPada('2026-12-16'),
        TagihanStatus.terlambat,
      );
    });

    test('sisa tidak pernah negatif', () {
      expect(bill(dibayar: 2000000).sisa, 0);
    });
  });

  group('total pembayaran per periode (dipakai B3)', () {
    test('cicilan diubah sebagai total, maksimal nominal tagihan', () {
      final t = bill();
      expect(t.cekTotalPembayaran(750000), isNull);
      expect(t.cekTotalPembayaran(1500000), isNull);
      expect(t.cekTotalPembayaran(1500001), contains('melebihi'));
      expect(t.cekTotalPembayaran(0), isNotNull);
    });
  });

  group('ringkasan daftar', () {
    final items = [
      bill(id: 1, dibayar: 1500000, pembayaranId: 1),
      bill(id: 2, dibayar: 500000, pembayaranId: 2),
      bill(id: 3, bulan: '2027-01', mulai: '2027-01-15'),
      bill(id: 4, kosId: 5),
      bill(id: 5, penghuniId: 10, tanggalKeluar: '2026-12-20'),
    ];

    test('total sisa termasuk periode mendatang', () {
      expect(
        RingkasanTagihan.totalSisa(items),
        0 + 1000000 + 1500000 + 1500000 + 1500000,
      );
    });

    test('filter belum lunas menyertakan pembayaran sebagian', () {
      expect(RingkasanTagihan.belumLunas(items).map((t) => t.id), [2, 3, 4, 5]);
    });

    test('filter kos', () {
      expect(RingkasanTagihan.untukKos(items, 5).map((t) => t.id), [4]);
      expect(RingkasanTagihan.untukKos(items, null), hasLength(5));
    });

    test('Belum Bayar hanya bulan berjalan dan penghuni aktif', () {
      expect(RingkasanTagihan.belumBayar(items, '2026-12').map((t) => t.id), [
        2,
        4,
      ]);
    });

    test('riwayat penghuni yang sudah keluar tetap ada di daftar', () {
      expect(items.where((t) => !t.penghuniAktif).map((t) => t.id), [5]);
    });
  });

  test('fromMap: pembayaran kosong dibaca sebagai 0', () {
    final t = Tagihan.fromMap({
      'id': 1,
      'penghuni_id': 9,
      'bulan': '2026-12',
      'mulai': '2026-12-15',
      'selesai': '2027-01-15',
      'jatuh_tempo': '2026-12-15',
      'jumlah': 1500000,
      'kamar_nomor': 'A1',
      'dibayar': null,
      'pembayaran_id': null,
      'nama': 'Bima',
      'kos_id': 2,
      'kos_nama': 'Kos Teduh',
      'tanggal_keluar': null,
    });
    expect(t.dibayar, 0);
    expect(t.penghuniAktif, isTrue);
    expect(t.kosNama, 'Kos Teduh');
  });
}
