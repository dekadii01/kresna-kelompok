import 'kalender_sewa.dart';
import 'tagihan.dart';

/// Catatan pembayaran sewa (paket B3): satu catatan total uang diterima per
/// penghuni per periode `YYYY-MM`. Cicilan dicatat dengan mengubah total;
/// sisa dihitung dari tagihan (B4). Deposit dicatat terpisah (B5) dan tidak
/// pernah masuk pembayaran sewa.
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/pembayaran.dart`.
class Pembayaran {
  const Pembayaran({
    required this.id,
    required this.penghuniId,
    required this.bulan,
    required this.jumlah,
    required this.tanggalBayar,
    required this.nomorKamarSnapshot,
    this.penghuniNama = '',
    this.kosId = 0,
    this.kosNama = '',
    this.penghuniKeluar = false,
  });

  final int id;
  final int penghuniId;

  /// Periode sewa `YYYY-MM`, terpisah dari tanggal bayar.
  final String bulan;

  /// Total uang diterima untuk periode ini.
  final int jumlah;
  final String tanggalBayar;

  /// Label kamar saat pembayaran dicatat; riwayat tetap utuh setelah
  /// penghuni pindah kamar atau keluar.
  final String nomorKamarSnapshot;

  // Kolom gabungan untuk tampilan.
  final String penghuniNama;
  final int kosId;
  final String kosNama;
  final bool penghuniKeluar;

  factory Pembayaran.fromMap(Map<String, Object?> m) => Pembayaran(
    id: m['id'] as int,
    penghuniId: m['penghuni_id'] as int,
    bulan: m['bulan'] as String,
    jumlah: m['jumlah'] as int,
    tanggalBayar: m['tanggal_bayar'] as String,
    nomorKamarSnapshot: m['nomor_kamar_snapshot'] as String,
    penghuniNama: (m['penghuni_nama'] as String?) ?? '',
    kosId: (m['kos_id'] as int?) ?? 0,
    kosNama: (m['kos_nama'] as String?) ?? '',
    penghuniKeluar: m['penghuni_keluar'] != null,
  );
}

/// Kolom form pembayaran untuk pesan validasi inline.
enum PembayaranField { bulan, jumlah, tanggalBayar, tagihan }

/// Data form catat/ubah pembayaran oleh pemilik.
///
/// Diadaptasi dari `PembayaranInput` dan aturan `PembayaranDao` pada
/// referensi. Pesan bulan/nominal/tanggal mengikuti validator referensi;
/// setelah `V` R7 tersedia, validasi di sini diarahkan ke sana.
class PembayaranInput {
  const PembayaranInput({
    required this.penghuniId,
    required this.bulan,
    required this.jumlah,
    required this.tanggalBayar,
  });

  static const maxRupiah = 1000000000;
  static const pesanDuplikat =
      'Penghuni ini sudah memiliki pembayaran untuk bulan tersebut. '
      'Ubah catatan yang sudah ada.';

  final int penghuniId;
  final String bulan;
  final int jumlah;
  final String tanggalBayar;

  /// Periode `YYYY-MM` antara 2000-01 dan 2100-12.
  static String? validateBulan(String? value) {
    if (value == null || !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(value)) {
      return 'Pilih bulan sewa yang valid.';
    }
    if (value.compareTo('2000-01') < 0 || value.compareTo('2100-12') > 0) {
      return 'Pilih bulan yang valid antara tahun 2000 dan 2100.';
    }
    return null;
  }

  static String? validateJumlah(int? value) =>
      value == null || value < 1 || value > maxRupiah
      ? 'Isi nominal bulat lebih dari Rp 0, maksimal Rp 1.000.000.000.'
      : null;

  /// Tanggal bayar valid dan tidak di masa depan (WITA).
  static String? validateTanggalBayar(String? value, KalenderSewa kalender) {
    if (value == null || value.isEmpty) return 'Tanggal bayar wajib diisi.';
    if (!kalender.isDate(value)) return 'Masukkan Tanggal bayar yang valid.';
    if (value.compareTo(kalender.today()) > 0) {
      return 'Tanggal bayar tidak boleh di masa depan.';
    }
    return null;
  }

  /// Pembayaran harus menunjuk tagihan penghuni/periode yang sama dan
  /// totalnya tidak melebihi nominal tagihan. [tagihan] null berarti periode
  /// itu belum memiliki tagihan.
  String? validateTagihan(Tagihan? tagihan) {
    if (tagihan == null ||
        tagihan.penghuniId != penghuniId ||
        tagihan.bulan != bulan) {
      return 'Tidak ada tagihan untuk periode ini. '
          'Pilih periode pada daftar Tagihan Sewa.';
    }
    return tagihan.cekTotalPembayaran(jumlah);
  }

  /// Satu catatan per penghuni per periode. [exceptId] untuk mode ubah.
  String? cekDuplikat(Iterable<Pembayaran> tercatat, {int? exceptId}) =>
      tercatat.any(
        (p) =>
            p.id != exceptId && p.penghuniId == penghuniId && p.bulan == bulan,
      )
      ? pesanDuplikat
      : null;

  /// Semua pesan validasi per kolom; kosong bila input valid. DAO mengisi
  /// [tagihan] dari tabel `tagihan` di dalam transaksi yang sama.
  Map<PembayaranField, String> errors(
    KalenderSewa kalender, {
    required Tagihan? tagihan,
  }) {
    final result = <PembayaranField, String>{};
    void put(PembayaranField field, String? error) {
      if (error != null) result[field] = error;
    }

    put(PembayaranField.bulan, validateBulan(bulan));
    put(PembayaranField.jumlah, validateJumlah(jumlah));
    put(
      PembayaranField.tanggalBayar,
      validateTanggalBayar(tanggalBayar, kalender),
    );
    if (result.isEmpty) put(PembayaranField.tagihan, validateTagihan(tagihan));
    return result;
  }

  /// Pesan pertama sesuai urutan form, atau null bila valid.
  String? firstError(KalenderSewa kalender, {required Tagihan? tagihan}) {
    final all = errors(kalender, tagihan: tagihan);
    for (final field in PembayaranField.values) {
      if (all[field] != null) return all[field];
    }
    return null;
  }

  /// Snapshot kamar: catatan baru memakai kamar tagihan; saat diubah,
  /// snapshot lama dipertahankan bila penghuninya sama.
  String snapshotKamar(Tagihan tagihan, {Pembayaran? sebelumnya}) =>
      sebelumnya != null && sebelumnya.penghuniId == penghuniId
      ? sebelumnya.nomorKamarSnapshot
      : tagihan.kamarNomor;

  Map<String, Object?> toRow({required String nomorKamarSnapshot}) => {
    'penghuni_id': penghuniId,
    'bulan': bulan,
    'jumlah': jumlah,
    'tanggal_bayar': tanggalBayar,
    'nomor_kamar_snapshot': nomorKamarSnapshot,
  };
}

/// Filter daftar Pembayaran pemilik dan totalnya.
class DaftarPembayaran {
  DaftarPembayaran._();

  /// Filter bulan, kos dan nama penghuni (tanpa beda kapital), diurutkan
  /// tanggal bayar terbaru lalu nama.
  static List<Pembayaran> filter(
    Iterable<Pembayaran> items, {
    required String bulan,
    int? kosId,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    final rows = items
        .where(
          (p) =>
              p.bulan == bulan &&
              (kosId == null || p.kosId == kosId) &&
              (q.isEmpty || p.penghuniNama.toLowerCase().contains(q)),
        )
        .toList();
    rows.sort((a, b) {
      final byDate = b.tanggalBayar.compareTo(a.tanggalBayar);
      if (byDate != 0) return byDate;
      return a.penghuniNama.toLowerCase().compareTo(
        b.penghuniNama.toLowerCase(),
      );
    });
    return rows;
  }

  /// Total uang sewa diterima pada hasil filter aktif.
  static int total(Iterable<Pembayaran> items) =>
      items.fold(0, (sum, p) => sum + p.jumlah);
}
