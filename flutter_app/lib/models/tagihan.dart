/// Model tagihan sewa per periode (paket B4).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/tagihan.dart`.
/// Perbedaannya: status dihitung terhadap tanggal `today` yang diberikan
/// pemanggil (WITA dari `Clock` R7), sehingga model tidak bergantung pada jam
/// dan dapat diuji tanpa database.
library;

/// Status tampilan tagihan; diturunkan dari nominal, pembayaran dan jatuh
/// tempo, tidak disimpan di database.
class TagihanStatus {
  TagihanStatus._();

  static const lunas = 'Lunas';
  static const terlambat = 'Terlambat';
  static const sebagian = 'Dibayar sebagian';
  static const belum = 'Belum dibayar';

  static const all = [belum, sebagian, terlambat, lunas];
}

/// Tagihan menyimpan harga dan periode; pembayaran (B3) hanya mencatat total
/// uang diterima untuk periode yang sama (`penghuni_id`, `bulan`).
class Tagihan {
  const Tagihan({
    required this.id,
    required this.penghuniId,
    required this.bulan,
    required this.mulai,
    required this.selesai,
    required this.jatuhTempo,
    required this.jumlah,
    required this.kamarNomor,
    this.dibayar = 0,
    this.pembayaranId,
    this.nama = '',
    this.kosId = 0,
    this.kosNama = '',
    this.tanggalKeluar,
  });

  final int id;
  final int penghuniId;

  /// Periode `YYYY-MM`; satu tagihan per penghuni per bulan.
  final String bulan;
  final String mulai;

  /// Akhir periode eksklusif (batas check-out).
  final String selesai;
  final String jatuhTempo;

  /// Harga historis periode ini; tidak berubah bila harga kamar diubah.
  final int jumlah;

  /// Label kamar saat tagihan dibuat.
  final String kamarNomor;

  /// Total pembayaran tercatat untuk periode ini (0 bila belum ada).
  final int dibayar;
  final int? pembayaranId;

  // Kolom gabungan untuk tampilan.
  final String nama;
  final int kosId;
  final String kosNama;

  /// Tanggal keluar aktual penghuni; riwayat tetap tampil setelah keluar.
  final String? tanggalKeluar;

  int get sisa => jumlah > dibayar ? jumlah - dibayar : 0;
  bool get isLunas => sisa == 0;
  bool get penghuniAktif => tanggalKeluar == null;

  /// Pembayaran sebagian tidak pernah dianggap lunas. Tagihan yang belum
  /// lunas setelah jatuh tempo berstatus terlambat.
  String statusPada(String today) {
    if (isLunas) return TagihanStatus.lunas;
    if (jatuhTempo.compareTo(today) < 0) return TagihanStatus.terlambat;
    return dibayar > 0 ? TagihanStatus.sebagian : TagihanStatus.belum;
  }

  /// Validasi total pembayaran (B3) terhadap nominal tagihan ini.
  /// Cicilan dicatat dengan mengubah total, bukan menambah catatan baru.
  String? cekTotalPembayaran(int total) {
    if (total < 1) return 'Isi total pembayaran lebih dari Rp 0.';
    if (total > jumlah) {
      return 'Total pembayaran melebihi nominal tagihan periode ini.';
    }
    return null;
  }

  factory Tagihan.fromMap(Map<String, Object?> m) => Tagihan(
    id: m['id'] as int,
    penghuniId: m['penghuni_id'] as int,
    bulan: m['bulan'] as String,
    mulai: m['mulai'] as String,
    selesai: m['selesai'] as String,
    jatuhTempo: m['jatuh_tempo'] as String,
    jumlah: m['jumlah'] as int,
    kamarNomor: m['kamar_nomor'] as String,
    dibayar: (m['dibayar'] as int?) ?? 0,
    pembayaranId: m['pembayaran_id'] as int?,
    nama: (m['nama'] as String?) ?? '',
    kosId: (m['kos_id'] as int?) ?? 0,
    kosNama: (m['kos_nama'] as String?) ?? '',
    tanggalKeluar: m['tanggal_keluar'] as String?,
  );
}

/// Perhitungan daftar Tagihan Sewa dan Belum Bayar dari satu sumber data.
class RingkasanTagihan {
  RingkasanTagihan._();

  /// Tagihan pada satu kos (atau semua bila [kosId] null).
  static List<Tagihan> untukKos(Iterable<Tagihan> items, int? kosId) =>
      items.where((t) => kosId == null || t.kosId == kosId).toList();

  /// Filter "Belum lunas", termasuk pembayaran sebagian.
  static List<Tagihan> belumLunas(Iterable<Tagihan> items) =>
      items.where((t) => !t.isLunas).toList();

  /// Total sisa, termasuk periode mendatang.
  static int totalSisa(Iterable<Tagihan> items) =>
      items.fold(0, (sum, t) => sum + t.sisa);

  /// Belum Bayar: penghuni aktif dengan sisa tagihan pada [bulan] berjalan.
  /// Tunggakan lintas bulan tetap terlihat di daftar Tagihan Sewa.
  static List<Tagihan> belumBayar(Iterable<Tagihan> items, String bulan) =>
      items
          .where((t) => t.penghuniAktif && t.bulan == bulan && !t.isLunas)
          .toList();
}
