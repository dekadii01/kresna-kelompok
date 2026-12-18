/// DDL A6 untuk R1 pada koneksi bersama. Tidak membuka/reset/seed database.
class BarangSchema {
  static const create = """CREATE TABLE barang (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    penghuni_id INTEGER NOT NULL REFERENCES penghuni(id) ON DELETE RESTRICT,
    nama TEXT NOT NULL CHECK(length(trim(nama)) BETWEEN 1 AND 80),
    kategori TEXT NOT NULL CHECK(kategori IN ('Elektronik','Pakaian','Alat Makan','Lainnya')),
    jumlah INTEGER NOT NULL CHECK(jumlah >= 1),
    kondisi TEXT NOT NULL CHECK(kondisi IN ('Baik','Rusak')),
    tanggal_beli TEXT NOT NULL CHECK(tanggal_beli GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'))""";
  static const index = 'CREATE INDEX ix_barang_penghuni ON barang(penghuni_id)';
}
