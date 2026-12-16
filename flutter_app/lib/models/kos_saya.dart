import 'deposit.dart';
import 'pengajuan.dart';
import 'sewa_lanjutan.dart';
import 'tagihan.dart';

/// Tampilan utama tab Kos Saya (paket B8).
enum KosSayaMode {
  /// Belum masuk akun.
  tamu,

  /// Akun terhubung ke hunian aktif (setelah check-in).
  hunianAktif,

  /// Reservasi dikonfirmasi, menunggu check-in.
  menungguCheckIn,

  /// Pengajuan masih menunggu keputusan pemilik.
  menungguKeputusan,

  /// Belum punya hunian atau pengajuan terbuka.
  belumTerhubung,
}

/// Aturan tab Kos Saya: tetap tersedia walau belum menjadi penghuni.
///
/// Diadaptasi dari `pages/penghuni/kos_saya_page.dart` pada
/// `referensi/koswata/flutter_app/lib/`. Akses hunian ditentukan relasi
/// hunian aktif akun (R4), bukan role keempat.
class KosSaya {
  KosSaya._();

  static KosSayaMode tentukan({
    required bool masuk,
    required bool punyaHunianAktif,
    required Iterable<Pengajuan> pengajuan,
  }) {
    if (!masuk) return KosSayaMode.tamu;
    if (punyaHunianAktif) return KosSayaMode.hunianAktif;
    if (pengajuan.any((p) => p.isReserved)) return KosSayaMode.menungguCheckIn;
    if (pengajuan.any((p) => p.isPending)) {
      return KosSayaMode.menungguKeputusan;
    }
    return KosSayaMode.belumTerhubung;
  }

  /// Pengajuan yang tampil di atas empty state: semua yang terbuka, lalu
  /// tiga riwayat terakhir. [pengajuan] berurutan terbaru dulu (`mine`).
  static List<Pengajuan> pengajuanTampil(List<Pengajuan> pengajuan) => [
    ...pengajuan.where((p) => p.isOpen),
    ...pengajuan.where((p) => !p.isOpen).take(3),
  ];

  /// Judul dan pesan empty state sesuai mode.
  static ({String judul, String pesan}) pesanKosong(KosSayaMode mode) =>
      switch (mode) {
        KosSayaMode.tamu => (
          judul: 'Masuk untuk melihat\nkos yang kamu tempati.',
          pesan: 'Kos Saya menampilkan hunian, tagihan dan pengajuanmu.',
        ),
        KosSayaMode.menungguCheckIn || KosSayaMode.menungguKeputusan => (
          judul: 'Tinggal selangkah lagi.',
          pesan:
              'Setelah reservasi dikonfirmasi, hubungi pemilik untuk '
              'check-in. Info hunian aktif muncul setelah kedatangan '
              'dicatat.',
        ),
        _ => (
          judul: 'Belum terhubung\nke tempat pulang.',
          pesan:
              'Pilih kamar kosong di Detail Kos lalu tekan Ajukan sewa. '
              'Sudah tinggal di kos? Minta pemilik menghubungkan akunmu ke '
              'data penghuni.',
        ),
      };
}

/// Ringkasan hunian aktif untuk kartu Kos Saya: akses ke tagihan, deposit,
/// kelanjutan sewa dan barang dari data modul masing-masing.
class RingkasanHunian {
  const RingkasanHunian({
    required this.totalSisa,
    required this.terlambat,
    required this.jumlahBarang,
    this.tagihanBerikut,
    this.deposit,
    this.kelanjutanTerbuka,
  });

  /// Total sisa tagihan hunian ini, termasuk periode mendatang.
  final int totalSisa;

  /// Jumlah tagihan yang lewat jatuh tempo dan belum lunas.
  final int terlambat;
  final int jumlahBarang;

  /// Tagihan belum lunas dengan jatuh tempo paling awal.
  final Tagihan? tagihanBerikut;
  final DepositRecord? deposit;

  /// Perpanjangan/pengajuan keluar yang masih terbuka.
  final SewaLanjutan? kelanjutanTerbuka;

  factory RingkasanHunian.hitung({
    required int penghuniId,
    required String today,
    required Iterable<Tagihan> tagihan,
    Iterable<DepositRecord> deposit = const [],
    Iterable<SewaLanjutan> kelanjutan = const [],
    int jumlahBarang = 0,
  }) {
    final milik = tagihan.where((t) => t.penghuniId == penghuniId).toList();
    final belum = RingkasanTagihan.belumLunas(milik)
      ..sort((a, b) => a.jatuhTempo.compareTo(b.jatuhTempo));
    DepositRecord? depositHunian;
    for (final d in deposit) {
      if (d.penghuniId == penghuniId && d.wajib > 0) depositHunian = d;
    }
    SewaLanjutan? terbuka;
    for (final s in kelanjutan) {
      if (s.penghuniId == penghuniId && s.isOpen) terbuka ??= s;
    }
    return RingkasanHunian(
      totalSisa: RingkasanTagihan.totalSisa(milik),
      terlambat: belum
          .where((t) => t.statusPada(today) == TagihanStatus.terlambat)
          .length,
      jumlahBarang: jumlahBarang,
      tagihanBerikut: belum.isEmpty ? null : belum.first,
      deposit: depositHunian,
      kelanjutanTerbuka: terbuka,
    );
  }
}
