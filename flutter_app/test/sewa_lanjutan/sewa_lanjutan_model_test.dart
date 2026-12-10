import 'package:flutter_test/flutter_test.dart';
import 'package:temu_kos/models/sewa_lanjutan.dart';

SewaLanjutan item(String jenis, String status) => SewaLanjutan(
  id: 1,
  penghuniId: 9,
  jenis: jenis,
  status: status,
  mulai: '2027-03-15',
  dibuatPada: '2026-12-10',
);

void main() {
  const renew = SewaLanjutan.perpanjangan;
  const exit = SewaLanjutan.keluar;

  test('pengajuan terbuka: menunggu atau rencana keluar disetujui', () {
    expect(item(renew, SewaLanjutan.menunggu).isOpen, isTrue);
    expect(item(exit, SewaLanjutan.menunggu).isOpen, isTrue);
    expect(item(exit, SewaLanjutan.disetujui).isOpen, isTrue);
    expect(item(renew, SewaLanjutan.disetujui).isOpen, isFalse);
    expect(item(exit, SewaLanjutan.tuntas).isOpen, isFalse);
    expect(item(renew, SewaLanjutan.ditolak).isOpen, isFalse);
  });

  test('label status membedakan perpanjangan dan keluar', () {
    expect(item(renew, SewaLanjutan.disetujui).statusLabel, 'Disetujui');
    expect(
      item(exit, SewaLanjutan.disetujui).statusLabel,
      'Menunggu check-out',
    );
    expect(item(exit, SewaLanjutan.tuntas).statusLabel, 'Sudah check-out');
    expect(
      item(renew, SewaLanjutan.menunggu).statusLabel,
      'Menunggu keputusan',
    );
  });

  test('satu pengajuan kelanjutan terbuka per hunian', () {
    expect(
      SewaLanjutan.cekPengajuanTerbuka([
        item(renew, SewaLanjutan.disetujui),
        item(exit, SewaLanjutan.dibatalkan),
      ]),
      isNull,
    );
    expect(
      SewaLanjutan.cekPengajuanTerbuka([item(exit, SewaLanjutan.disetujui)]),
      contains('Masih ada pengajuan aktif'),
    );
  });

  test(
    'perpanjangan disetujui sudah menjadi kontrak, tidak bisa dibatalkan',
    () {
      expect(item(renew, SewaLanjutan.menunggu).cekBolehDibatalkan(), isNull);
      expect(
        item(renew, SewaLanjutan.disetujui).cekBolehDibatalkan(),
        isNotNull,
      );
    },
  );

  test('fromMap membaca snapshot kos/kamar dan total periode', () {
    final s = SewaLanjutan.fromMap({
      'id': 1,
      'penghuni_id': 9,
      'jenis': 'perpanjangan',
      'status': 'menunggu',
      'mulai': '2027-03-15',
      'selesai': '2027-05-15',
      'durasi': 2,
      'harga': 1750000,
      'dibuat_pada': '2026-12-10',
      'pemohon_nama': 'Bima',
      'kos_nama_snapshot': 'Kos Teduh',
      'kamar_nomor_snapshot': 'A1',
    });
    expect(s.kosNama, 'Kos Teduh');
    expect(s.kamarNomor, 'A1');
    expect(s.total, 3500000);
    expect(s.title, 'Perpanjangan sewa');
  });
}
