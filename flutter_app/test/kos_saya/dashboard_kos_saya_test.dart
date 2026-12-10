import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/dashboard_pemilik.dart';
import 'package:temu_kos/models/deposit.dart';
import 'package:temu_kos/models/kos_saya.dart';
import 'package:temu_kos/models/pembayaran.dart';
import 'package:temu_kos/models/pengajuan.dart';
import 'package:temu_kos/models/sewa_lanjutan.dart';
import 'package:temu_kos/models/tagihan.dart';

Tagihan tagihan({
  int id = 1,
  int penghuniId = 9,
  String bulan = '2026-12',
  String jatuhTempo = '2026-12-01',
  int dibayar = 0,
  String? keluar,
}) => Tagihan(
  id: id,
  penghuniId: penghuniId,
  bulan: bulan,
  mulai: jatuhTempo,
  selesai: '2027-01-01',
  jatuhTempo: jatuhTempo,
  jumlah: 1500000,
  kamarNomor: 'A1',
  dibayar: dibayar,
  tanggalKeluar: keluar,
);

Pembayaran bayar(int id, String bulan, int jumlah) => Pembayaran(
  id: id,
  penghuniId: id,
  bulan: bulan,
  jumlah: jumlah,
  tanggalBayar: '$bulan-05',
  nomorKamarSnapshot: 'A1',
);

Pengajuan pengajuan(int id, String status, {int? penghuniId}) => Pengajuan(
  id: id,
  userId: 7,
  kamarId: 3,
  nama: 'Bima',
  noHp: '081234567890',
  asal: 'Denpasar',
  rencanaMasuk: '2026-12-15',
  durasiBulan: 1,
  akhirSewa: '2027-01-15',
  snapshot: const SnapshotSewa(hargaBulanan: 1500000),
  status: PengajuanStatus.derive(stored: status, penghuniId: penghuniId),
  dibuatPada: '2026-12-10',
  penghuniId: penghuniId,
);

SewaLanjutan kelanjutan(int id, String jenis, String status) => SewaLanjutan(
  id: id,
  penghuniId: 9,
  jenis: jenis,
  status: status,
  mulai: '2027-03-15',
  dibuatPada: '2026-12-10',
);

void main() {
  group('dashboard pemilik', () {
    DashboardPemilik dash({
      int totalRooms = 10,
      int active = 4,
      int reserved = 2,
      List<Tagihan> bills = const [],
    }) => DashboardPemilik.hitung(
      bulan: '2026-12',
      kosCount: 2,
      totalRooms: totalRooms,
      activeResidents: active,
      reservedRooms: reserved,
      pembayaran: [
        bayar(1, '2026-12', 1500000),
        bayar(2, '2026-12', 750000),
        bayar(3, '2026-11', 1500000),
      ],
      tagihan: bills,
      pengajuan: [
        pengajuan(1, PengajuanStatus.menunggu),
        pengajuan(2, PengajuanStatus.diterima),
        pengajuan(3, PengajuanStatus.menunggu),
      ],
      kelanjutan: [
        kelanjutan(1, SewaLanjutan.keluar, SewaLanjutan.disetujui),
        kelanjutan(2, SewaLanjutan.perpanjangan, SewaLanjutan.menunggu),
        kelanjutan(3, SewaLanjutan.perpanjangan, SewaLanjutan.disetujui),
      ],
      deposit: const [
        DepositRecord(
          penghuniId: 9,
          wajib: 500000,
          diterima: 500000,
          dikembalikan: 0,
        ),
      ],
    );

    test('hitungan kamar dan tingkat hunian', () {
      final d = dash();
      expect(d.occupiedRooms, 4);
      expect(d.emptyRooms, 4);
      expect(d.occupancyRate, 40);
      expect(dash(totalRooms: 0, active: 0, reserved: 0).occupancyRate, 0);
    });

    test('kamar kosong tidak pernah negatif', () {
      expect(dash(totalRooms: 3, active: 3, reserved: 1).emptyRooms, 0);
    });

    test('pembayaran hanya periode bulan berjalan, deposit terpisah', () {
      final d = dash();
      expect(d.paidTotal, 2250000);
      expect(d.depositDipegang, 500000);
    });

    test('belum bayar: penghuni aktif dengan sisa bulan berjalan', () {
      final d = dash(
        bills: [
          tagihan(id: 1, penghuniId: 9, dibayar: 750000),
          tagihan(id: 2, penghuniId: 10),
          tagihan(id: 3, penghuniId: 11, dibayar: 1500000),
          tagihan(id: 4, penghuniId: 12, keluar: '2026-12-05'),
          tagihan(id: 5, penghuniId: 9, bulan: '2027-01'),
        ],
      );
      expect(d.unpaidCount, 2);
      expect(d.unpaidTotal, 750000 + 1500000);
      expect(d.unpaidLabel, '2 penghuni belum bayar');
      expect(dash().unpaidLabel, 'Semua pembayaran tercatat');
    });

    test('pengajuan menunggu dan kelanjutan terbuka', () {
      final d = dash();
      expect(d.pendingRequests, 2);
      expect(d.openChanges, 2);
    });
  });

  group('mode tab Kos Saya', () {
    KosSayaMode mode(
      List<Pengajuan> p, {
      bool masuk = true,
      bool aktif = false,
    }) => KosSaya.tentukan(masuk: masuk, punyaHunianAktif: aktif, pengajuan: p);

    test(
      'tamu, hunian aktif, menunggu check-in/keputusan, belum terhubung',
      () {
        expect(mode(const [], masuk: false), KosSayaMode.tamu);
        expect(mode(const [], aktif: true), KosSayaMode.hunianAktif);
        expect(
          mode([pengajuan(1, PengajuanStatus.diterima)]),
          KosSayaMode.menungguCheckIn,
        );
        expect(
          mode([pengajuan(1, PengajuanStatus.menunggu)]),
          KosSayaMode.menungguKeputusan,
        );
        expect(
          mode([pengajuan(1, PengajuanStatus.ditolak)]),
          KosSayaMode.belumTerhubung,
        );
      },
    );

    test('reservasi yang sudah check-in tidak dianggap menunggu', () {
      expect(
        mode([pengajuan(1, PengajuanStatus.diterima, penghuniId: 9)]),
        KosSayaMode.belumTerhubung,
      );
    });

    test('pengajuan terbuka lalu tiga riwayat terakhir', () {
      final list = [
        pengajuan(6, PengajuanStatus.ditolak),
        pengajuan(5, PengajuanStatus.menunggu),
        pengajuan(4, PengajuanStatus.dibatalkan),
        pengajuan(3, PengajuanStatus.ditolak),
        pengajuan(2, PengajuanStatus.ditolak),
        pengajuan(1, PengajuanStatus.ditolak),
      ];
      expect(KosSaya.pengajuanTampil(list).map((p) => p.id), [5, 6, 4, 3]);
    });

    test('pesan empty state sesuai mode', () {
      expect(
        KosSaya.pesanKosong(KosSayaMode.menungguCheckIn).judul,
        'Tinggal selangkah lagi.',
      );
      expect(
        KosSaya.pesanKosong(KosSayaMode.belumTerhubung).pesan,
        contains('Ajukan sewa'),
      );
    });
  });

  group('ringkasan hunian aktif', () {
    test('sisa, tagihan berikut, terlambat, deposit dan kelanjutan', () {
      final r = RingkasanHunian.hitung(
        penghuniId: 9,
        today: '2026-12-10',
        tagihan: [
          tagihan(
            id: 1,
            jatuhTempo: '2026-11-01',
            bulan: '2026-11',
            dibayar: 1500000,
          ),
          tagihan(id: 3, jatuhTempo: '2027-01-01', bulan: '2027-01'),
          tagihan(id: 2, jatuhTempo: '2026-12-01', dibayar: 500000),
          tagihan(id: 4, penghuniId: 10),
        ],
        deposit: const [
          DepositRecord(
            penghuniId: 10,
            wajib: 500000,
            diterima: 0,
            dikembalikan: 0,
          ),
          DepositRecord(
            penghuniId: 9,
            wajib: 500000,
            diterima: 250000,
            dikembalikan: 0,
          ),
        ],
        kelanjutan: [
          kelanjutan(1, SewaLanjutan.perpanjangan, SewaLanjutan.disetujui),
          kelanjutan(2, SewaLanjutan.keluar, SewaLanjutan.menunggu),
        ],
        jumlahBarang: 3,
      );
      expect(r.totalSisa, 1000000 + 1500000);
      expect(r.tagihanBerikut?.id, 2);
      expect(r.terlambat, 1);
      expect(r.deposit?.status, DepositStatus.diterimaSebagian);
      expect(r.kelanjutanTerbuka?.id, 2);
      expect(r.jumlahBarang, 3);
    });

    test('hunian tanpa tagihan, deposit atau pengajuan', () {
      final r = RingkasanHunian.hitung(
        penghuniId: 9,
        today: '2026-12-10',
        tagihan: const [],
      );
      expect(r.totalSisa, 0);
      expect(r.tagihanBerikut, isNull);
      expect(r.deposit, isNull);
      expect(r.kelanjutanTerbuka, isNull);
    });
  });
}
