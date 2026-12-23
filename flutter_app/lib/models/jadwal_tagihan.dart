import 'kalender_sewa.dart';
import 'tagihan.dart';

/// Satu baris tagihan yang akan dibuat, sebelum mendapat ID.
class PeriodeTagihan {
  const PeriodeTagihan({
    required this.bulan,
    required this.mulai,
    required this.selesai,
    required this.jatuhTempo,
    required this.jumlah,
    required this.kamarNomor,
  });

  final String bulan;
  final String mulai;
  final String selesai;
  final String jatuhTempo;
  final int jumlah;
  final String kamarNomor;

  Map<String, Object?> toRow(int penghuniId) => {
    'penghuni_id': penghuniId,
    'bulan': bulan,
    'mulai': mulai,
    'selesai': selesai,
    'jatuh_tempo': jatuhTempo,
    'jumlah': jumlah,
    'kamar_nomor': kamarNomor,
  };

  @override
  bool operator ==(Object other) =>
      other is PeriodeTagihan &&
      other.bulan == bulan &&
      other.mulai == mulai &&
      other.selesai == selesai &&
      other.jatuhTempo == jatuhTempo &&
      other.jumlah == jumlah &&
      other.kamarNomor == kamarNomor;

  @override
  int get hashCode =>
      Object.hash(bulan, mulai, selesai, jatuhTempo, jumlah, kamarNomor);

  @override
  String toString() =>
      'PeriodeTagihan($bulan, $mulai–$selesai, $jumlah, $kamarNomor)';
}

/// Pembentukan jadwal tagihan (paket B4) yang dipakai check-in (B2),
/// persetujuan perpanjangan (B6) dan check-out (B7/R4).
///
/// Diadaptasi dari `PengajuanDao.checkIn`, `SewaLanjutanDao` dan
/// `TagihanDao.syncIn` pada `referensi/koswata/flutter_app/lib/database/`.
/// Ulang bulan memakai [KalenderSewa] (adapter `Clock` R7), bukan aturan
/// tanggal kedua.
class JadwalTagihan {
  JadwalTagihan._();

  static const maxRupiah = 1000000000;

  /// Tagihan kontrak tetap: satu periode per bulan sejak [mulai] selama
  /// [durasi] bulan dengan [harga] snapshot. Setiap periode dihitung dari
  /// [mulai] (bukan dari periode sebelumnya) sehingga tanggal tidak bergeser
  /// setelah akhir bulan pendek; periode terakhir berakhir tepat pada akhir
  /// kontrak. Jatuh tempo pada awal periode.
  static List<PeriodeTagihan> kontrak(
    KalenderSewa kalender, {
    required String mulai,
    required int durasi,
    required int harga,
    required String kamarNomor,
  }) {
    if (!kalender.isDate(mulai)) {
      throw ArgumentError.value(mulai, 'mulai', 'tanggal tidak valid');
    }
    if (durasi < 1 || durasi > 12) {
      throw RangeError.range(durasi, 1, 12, 'durasi');
    }
    if (harga < 1 || harga > maxRupiah) {
      throw RangeError.range(harga, 1, maxRupiah, 'harga');
    }
    return [
      for (var i = 0; i < durasi; i++)
        _periode(
          kalender.addMonths(mulai, i),
          kalender.addMonths(mulai, i + 1),
          harga,
          kamarNomor,
        ),
    ];
  }

  /// Tagihan bulan kalender untuk hunian bulanan lama tanpa akhir kontrak.
  ///
  /// Dimulai dari bulan [tagihanMulai] (`YYYY-MM`, saat hunian dicatat) agar
  /// tidak mengarang tunggakan lama, sampai bulan berjalan atau
  /// [tanggalKeluar] mana yang lebih dulu. Bulan pertama tidak dimulai
  /// sebelum [kontrakMulai]. Hunian dengan akhir kontrak tidak memakai jalur
  /// ini karena tagihannya dibuat atomik saat check-in/perpanjangan.
  static List<PeriodeTagihan> bulanan(
    KalenderSewa kalender, {
    required String kontrakMulai,
    required String tagihanMulai,
    required int harga,
    required String kamarNomor,
    String? tanggalKeluar,
  }) {
    var batas = kalender.addDays(kalender.today(), 1);
    if (tanggalKeluar != null && tanggalKeluar.compareTo(batas) < 0) {
      batas = tanggalKeluar;
    }
    final result = <PeriodeTagihan>[];
    for (var i = 0; ; i++) {
      final awalBulan = kalender.addMonths('$tagihanMulai-01', i);
      if (awalBulan.compareTo(batas) >= 0) break;
      final mulai = awalBulan.compareTo(kontrakMulai) < 0
          ? kontrakMulai
          : awalBulan;
      result.add(
        _periode(
          mulai,
          kalender.addMonths(awalBulan, 1),
          harga,
          kamarNomor,
          bulan: awalBulan.substring(0, 7),
        ),
      );
    }
    return result;
  }

  /// Perpanjangan tidak boleh menimpa bulan yang sudah memiliki tagihan;
  /// tagihan lama tetap dengan harga lamanya.
  static String? cekBentrok(
    Iterable<String> bulanTercatat,
    Iterable<PeriodeTagihan> baru,
  ) {
    final ada = bulanTercatat.toSet();
    return baru.any((p) => ada.contains(p.bulan))
        ? 'Periode tambahan sudah memiliki tagihan. '
              'Periksa kontrak sebelum melanjutkan.'
        : null;
  }

  /// Tagihan yang dihapus saat check-out aktual: periode yang dimulai pada
  /// atau sesudah [tanggalKeluar] dan belum memiliki pembayaran. Tagihan
  /// yang sudah dibayar dan periode terpakai tetap menjadi riwayat.
  static List<Tagihan> dihapusSaatCheckout(
    Iterable<Tagihan> milikPenghuni,
    String tanggalKeluar,
  ) => milikPenghuni
      .where((t) => t.mulai.compareTo(tanggalKeluar) >= 0)
      .where((t) => t.pembayaranId == null && t.dibayar == 0)
      .toList();

  static PeriodeTagihan _periode(
    String mulai,
    String selesai,
    int harga,
    String kamarNomor, {
    String? bulan,
  }) => PeriodeTagihan(
    bulan: bulan ?? mulai.substring(0, 7),
    mulai: mulai,
    selesai: selesai,
    jatuhTempo: mulai,
    jumlah: harga,
    kamarNomor: kamarNomor,
  );
}
