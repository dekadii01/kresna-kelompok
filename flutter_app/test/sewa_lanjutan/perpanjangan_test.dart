import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/perpanjangan.dart';
import 'package:temu_kos/models/sewa_lanjutan.dart';

import '../reservasi/kalender_uji.dart';

void main() {
  final kalender = KalenderUji('2026-12-10');
  const penawaran = PenawaranPerpanjangan(mulai: '2027-03-15', harga: 1750000);

  SewaLanjutan item({
    String jenis = SewaLanjutan.perpanjangan,
    String status = SewaLanjutan.menunggu,
    String mulai = '2027-03-15',
  }) => SewaLanjutan(
    id: 1,
    penghuniId: 9,
    jenis: jenis,
    status: status,
    mulai: mulai,
    selesai: jenis == SewaLanjutan.perpanjangan ? '2027-05-15' : null,
    durasi: jenis == SewaLanjutan.perpanjangan ? 2 : 0,
    harga: jenis == SewaLanjutan.perpanjangan ? 1750000 : 0,
    dibuatPada: '2026-12-10',
  );

  group('penawaran perpanjangan', () {
    test('dimulai tepat pada akhir kontrak dengan harga kamar terbaru', () {
      final p = PenawaranPerpanjangan.dari(
        kalender,
        akhirSewa: '2027-03-15',
        hargaKamar: 1750000,
      );
      expect(p, penawaran);
      expect(p.selesai(kalender, 2), '2027-05-15');
    });

    test('hunian bulanan lama dijadikan kontrak mulai bulan depan', () {
      final p = PenawaranPerpanjangan.dari(
        kalender,
        akhirSewa: null,
        hargaKamar: 1500000,
      );
      expect(p.mulai, '2027-01-01');
    });
  });

  group('validasi pengajuan', () {
    test('durasi 1–12 bulan dan catatan maksimal 300', () {
      expect(PerpanjanganInput.validateDurasi(1), isNull);
      expect(PerpanjanganInput.validateDurasi(12), isNull);
      expect(PerpanjanganInput.validateDurasi(0), isNotNull);
      expect(PerpanjanganInput.validateDurasi(13), isNotNull);
      final errors = PerpanjanganInput(
        durasi: 0,
        catatan: 'x' * 301,
        penawaranDilihat: penawaran,
      ).errors(kalender);
      expect(errors.keys, {
        PerpanjanganField.durasi,
        PerpanjanganField.catatan,
      });
    });

    test('penawaran yang masih sama diterima', () {
      const input = PerpanjanganInput(durasi: 2, penawaranDilihat: penawaran);
      expect(input.errors(kalender, penawaranTerkini: penawaran), isEmpty);
    });

    test('harga atau periode berubah saat form terbuka ditolak', () {
      const input = PerpanjanganInput(durasi: 2, penawaranDilihat: penawaran);
      for (final terkini in const [
        PenawaranPerpanjangan(mulai: '2027-03-15', harga: 1800000),
        PenawaranPerpanjangan(mulai: '2027-04-15', harga: 1750000),
      ]) {
        expect(
          input.firstError(kalender, penawaranTerkini: terkini),
          contains('berubah'),
        );
      }
    });

    test('kontrak yang sudah berakhir tidak dapat diperpanjang', () {
      const input = PerpanjanganInput(
        durasi: 1,
        penawaranDilihat: PenawaranPerpanjangan(
          mulai: '2026-12-10',
          harga: 1750000,
        ),
      );
      expect(input.firstError(kalender), contains('sudah berakhir'));
    });

    test('baris baru mengunci harga dan periode', () {
      final row =
          const PerpanjanganInput(
            durasi: 2,
            catatan: '  ',
            penawaranDilihat: penawaran,
          ).toRow(
            penghuniId: 9,
            userId: 7,
            pemohonNama: 'Bima',
            kosNama: 'Kos Teduh',
            kamarNomor: 'A1',
            kalender: kalender,
          );
      expect(row, {
        'penghuni_id': 9,
        'user_id': 7,
        'pemohon_nama': 'Bima',
        'kos_nama_snapshot': 'Kos Teduh',
        'kamar_nomor_snapshot': 'A1',
        'jenis': 'perpanjangan',
        'status': 'menunggu',
        'mulai': '2027-03-15',
        'selesai': '2027-05-15',
        'durasi': 2,
        'harga': 1750000,
        'catatan': null,
        'dibuat_pada': '2026-12-10',
      });
    });
  });

  group('keputusan pemilik', () {
    String? cek(
      SewaLanjutan s, {
      bool approve = true,
      String alasan = '',
      String today = '2026-12-10',
      String mulaiTerkini = '2027-03-15',
      bool keluar = false,
    }) => KeputusanPerpanjangan.cek(
      s,
      approve: approve,
      alasan: alasan,
      today: today,
      mulaiTerkini: mulaiTerkini,
      penghuniKeluar: keluar,
    );

    test('perpanjangan menunggu pada akhir kontrak terkini disetujui', () {
      expect(cek(item()), isNull);
    });

    test('penolakan wajib beralasan', () {
      expect(cek(item(), approve: false), 'Isi alasan penolakan.');
      expect(cek(item(), approve: false, alasan: 'Kamar direnovasi'), isNull);
      expect(cek(item(), alasan: 'x' * 301), isNotNull);
    });

    test('tidak bisa diputuskan dua kali atau setelah penghuni keluar', () {
      expect(
        cek(item(status: SewaLanjutan.disetujui)),
        'Pengajuan sudah diputuskan.',
      );
      expect(cek(item(), keluar: true), 'Penghuni sudah keluar.');
    });

    test('kontrak berubah atau periode sudah dimulai ditolak', () {
      expect(cek(item(), mulaiTerkini: '2027-04-15'), contains('berubah'));
      expect(cek(item(), today: '2027-03-15'), contains('berubah'));
    });
  });

  group('tagihan tambahan atomik', () {
    const lama = ['2026-12', '2027-01', '2027-02'];

    test('periode tambahan memakai harga terkunci, tagihan lama tetap', () {
      final baru = KeputusanPerpanjangan.tagihanTambahan(
        item(),
        kalender,
        kamarNomor: 'A1',
        bulanTercatat: lama,
      );
      expect(baru.map((p) => [p.bulan, p.mulai, p.selesai, p.jumlah]), [
        ['2027-03', '2027-03-15', '2027-04-15', 1750000],
        ['2027-04', '2027-04-15', '2027-05-15', 1750000],
      ]);
      expect(baru.last.selesai, item().selesai);
    });

    test('bentrok dengan tagihan tercatat membatalkan persetujuan', () {
      expect(
        () => KeputusanPerpanjangan.tagihanTambahan(
          item(mulai: '2027-02-15'),
          kalender,
          kamarNomor: 'A1',
          bulanTercatat: lama,
        ),
        throwsStateError,
      );
    });

    test('pengajuan keluar tidak membuat tagihan', () {
      expect(
        () => KeputusanPerpanjangan.tagihanTambahan(
          item(jenis: SewaLanjutan.keluar),
          kalender,
          kamarNomor: 'A1',
          bulanTercatat: lama,
        ),
        throwsArgumentError,
      );
    });
  });
}
