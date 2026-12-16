/// Kontrak sementara B1 untuk operasi tanggal yang dipakai reservasi.
///
/// Implementasi produksi akan menjadi adapter tipis ke `Clock` milik R7
/// (`Clock.today`, `Clock.addMonths`, `Clock.dayOffset`, `Clock.parseDate`)
/// setelah R7 masuk `main`. B1 tidak membuat aturan ulang-bulan sendiri;
/// domain reservasi hanya memanggil antarmuka ini sehingga dapat diuji
/// dengan fixture sebelum dependensi tersedia.
///
/// Semua tanggal berupa teks `YYYY-MM-DD` dalam WITA.
abstract interface class KalenderSewa {
  /// Hari ini menurut WITA.
  String today();

  /// Menggeser tanggal sebanyak [days] hari.
  String addDays(String date, int days);

  /// Ulang bulan dari [date]; tanggal yang tidak ada dibulatkan ke akhir
  /// bulan (31 Jan + 1 bulan = akhir Februari). Hasilnya batas eksklusif.
  String addMonths(String date, int months);

  /// `true` bila [value] tanggal `YYYY-MM-DD` yang benar-benar ada.
  bool isDate(String? value);
}
