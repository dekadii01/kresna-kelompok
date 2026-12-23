/// Definisi tabel `pembayaran` (paket B3) untuk diintegrasikan R1.
///
/// Setara schema akhir v5 pada
/// `referensi/koswata/flutter_app/lib/database/db_helper.dart`. Satu catatan
/// total per `(penghuni_id, bulan)`, sama dengan kunci tabel `tagihan` (B4).
/// R1 menjalankan [statements] setelah tabel `penghuni` dibuat.
class PembayaranSchema {
  PembayaranSchema._();

  static const table = '''
CREATE TABLE pembayaran (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  penghuni_id INTEGER NOT NULL REFERENCES penghuni(id) ON DELETE RESTRICT,
  bulan TEXT NOT NULL CHECK (bulan GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'
    AND substr(bulan, 6, 2) BETWEEN '01' AND '12'),
  jumlah INTEGER NOT NULL CHECK (jumlah BETWEEN 1 AND 1000000000),
  tanggal_bayar TEXT NOT NULL
    CHECK (tanggal_bayar GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  nomor_kamar_snapshot TEXT NOT NULL
    CHECK (length(trim(nomor_kamar_snapshot)) >= 1),
  UNIQUE (penghuni_id, bulan)
)''';

  static const indexBulan =
      'CREATE INDEX ix_pembayaran_bulan ON pembayaran(bulan)';

  static const statements = [table, indexBulan];
}
