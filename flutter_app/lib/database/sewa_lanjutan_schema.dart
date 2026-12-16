/// Definisi tabel `sewa_lanjutan` (paket B6/B7) untuk diintegrasikan R1.
///
/// Setara schema akhir v5 pada
/// `referensi/koswata/flutter_app/lib/database/db_helper.dart`. Satu tabel
/// untuk perpanjangan dan pengajuan keluar. R1 menjalankan [statements]
/// setelah tabel `users` dan `penghuni` dibuat.
class SewaLanjutanSchema {
  SewaLanjutanSchema._();

  static const _date = "GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'";

  static const table =
      '''
CREATE TABLE sewa_lanjutan (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  penghuni_id INTEGER NOT NULL REFERENCES penghuni(id) ON DELETE RESTRICT,
  user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
  pemohon_nama TEXT NOT NULL,
  kos_nama_snapshot TEXT NOT NULL,
  kamar_nomor_snapshot TEXT NOT NULL,
  jenis TEXT NOT NULL CHECK (jenis IN ('perpanjangan', 'keluar')),
  status TEXT NOT NULL
    CHECK (status IN ('menunggu', 'disetujui', 'ditolak', 'dibatalkan', 'selesai')),
  mulai TEXT NOT NULL CHECK (mulai $_date),
  selesai TEXT CHECK (selesai IS NULL OR selesai $_date),
  durasi INTEGER NOT NULL DEFAULT 0,
  harga INTEGER NOT NULL DEFAULT 0,
  catatan TEXT CHECK (catatan IS NULL OR length(catatan) <= 300),
  alasan TEXT CHECK (alasan IS NULL OR length(alasan) <= 300),
  dibuat_pada TEXT NOT NULL,
  diputuskan_pada TEXT,
  keluar_aktual TEXT,
  CHECK ((jenis = 'keluar' AND selesai IS NULL AND durasi = 0 AND harga = 0)
    OR (jenis = 'perpanjangan' AND selesai IS NOT NULL AND selesai > mulai
      AND durasi BETWEEN 1 AND 12 AND harga BETWEEN 1 AND 1000000000)),
  CHECK (status <> 'selesai' OR (jenis = 'keluar' AND keluar_aktual IS NOT NULL))
)''';

  /// Satu pengajuan kelanjutan terbuka per hunian.
  static const uniqueOpenPerResident = '''
CREATE UNIQUE INDEX ux_sewa_lanjutan_aktif ON sewa_lanjutan(penghuni_id)
  WHERE status = 'menunggu' OR (jenis = 'keluar' AND status = 'disetujui')''';

  static const indexUser =
      'CREATE INDEX ix_sewa_lanjutan_user ON sewa_lanjutan(user_id)';

  static const statements = [table, uniqueOpenPerResident, indexUser];
}
