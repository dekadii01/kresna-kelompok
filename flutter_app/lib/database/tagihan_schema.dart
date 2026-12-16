/// Definisi tabel `tagihan` (paket B4) untuk diintegrasikan R1.
///
/// Setara schema akhir v5 pada
/// `referensi/koswata/flutter_app/lib/database/db_helper.dart`. R1 menjalankan
/// [statements] setelah tabel `penghuni` dibuat. Tabel `pembayaran` (B3)
/// menyimpan total uang diterima per `(penghuni_id, bulan)` yang sama.
class TagihanSchema {
  TagihanSchema._();

  static const _date = "GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'";

  static const table =
      '''
CREATE TABLE tagihan (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  penghuni_id INTEGER NOT NULL REFERENCES penghuni(id) ON DELETE RESTRICT,
  bulan TEXT NOT NULL CHECK (bulan GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'
    AND substr(bulan, 6, 2) BETWEEN '01' AND '12'),
  mulai TEXT NOT NULL CHECK (mulai $_date),
  selesai TEXT NOT NULL CHECK (selesai $_date AND selesai > mulai),
  jatuh_tempo TEXT NOT NULL CHECK (jatuh_tempo $_date),
  jumlah INTEGER NOT NULL CHECK (jumlah BETWEEN 1 AND 1000000000),
  kamar_nomor TEXT NOT NULL CHECK (length(trim(kamar_nomor)) >= 1),
  UNIQUE (penghuni_id, bulan)
)''';

  /// Urutan daftar Tagihan Sewa dan pencarian Belum Bayar per bulan.
  static const indexBulan = 'CREATE INDEX ix_tagihan_bulan ON tagihan(bulan)';

  static const statements = [table, indexBulan];
}
