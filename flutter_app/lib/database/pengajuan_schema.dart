/// Definisi tabel `pengajuan` (paket B1) untuk diintegrasikan R1.
///
/// Setara schema akhir v5 pada
/// `referensi/koswata/flutter_app/lib/database/db_helper.dart`, ditulis
/// langsung sebagai schema final: `akhir_sewa` dan `harga_sewa` wajib karena
/// tidak ada data lama yang perlu dimigrasi. R1 menjalankan [statements]
/// setelah tabel `users`, `kamar` dan `penghuni` dibuat. Trigger penjaga
/// irisan reservasi milik R5 (`guard_reservasi_*`) tidak didefinisikan di
/// sini.
class PengajuanSchema {
  PengajuanSchema._();

  static const table = '''
CREATE TABLE pengajuan (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  kamar_id INTEGER NOT NULL REFERENCES kamar(id) ON DELETE CASCADE,
  nama TEXT NOT NULL CHECK (length(trim(nama)) BETWEEN 1 AND 80),
  no_hp TEXT NOT NULL
    CHECK (length(no_hp) BETWEEN 10 AND 14 AND no_hp NOT GLOB '*[^0-9]*'),
  asal TEXT NOT NULL CHECK (length(trim(asal)) BETWEEN 1 AND 80),
  rencana_masuk TEXT NOT NULL
    CHECK (rencana_masuk GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  durasi_bulan INTEGER NOT NULL DEFAULT 1 CHECK (durasi_bulan BETWEEN 1 AND 12),
  akhir_sewa TEXT NOT NULL
    CHECK (akhir_sewa GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
      AND akhir_sewa > rencana_masuk),
  harga_sewa INTEGER NOT NULL CHECK (harga_sewa BETWEEN 1 AND 1000000000),
  deposit INTEGER NOT NULL DEFAULT 0 CHECK (deposit BETWEEN 0 AND 1000000000),
  listrik TEXT NOT NULL DEFAULT 'konfirmasi'
    CHECK (listrik IN ('termasuk', 'terpisah', 'konfirmasi')),
  air TEXT NOT NULL DEFAULT 'konfirmasi'
    CHECK (air IN ('termasuk', 'terpisah', 'konfirmasi')),
  catatan TEXT NULL CHECK (catatan IS NULL OR length(catatan) <= 300),
  status TEXT NOT NULL DEFAULT 'menunggu'
    CHECK (status IN ('menunggu', 'diterima', 'ditolak', 'dibatalkan')),
  alasan_tolak TEXT NULL
    CHECK (alasan_tolak IS NULL OR length(alasan_tolak) <= 240),
  alasan_batal TEXT NULL
    CHECK (alasan_batal IS NULL OR length(alasan_batal) <= 240),
  tidak_datang INTEGER NOT NULL DEFAULT 0 CHECK (tidak_datang IN (0, 1)),
  penghuni_id INTEGER NULL REFERENCES penghuni(id) ON DELETE SET NULL,
  dibuat_pada TEXT NOT NULL,
  diputuskan_pada TEXT NULL
)''';

  /// Satu pengajuan menunggu atau reservasi sebelum check-in per akun.
  static const uniqueOpenPerUser = '''
CREATE UNIQUE INDEX ux_pengajuan_aktif_user ON pengajuan(user_id)
  WHERE status = 'menunggu' OR (status = 'diterima' AND penghuni_id IS NULL)''';

  static const indexKamar =
      'CREATE INDEX ix_pengajuan_kamar ON pengajuan(kamar_id)';

  /// Dipakai pemeriksaan irisan periode R5.
  static const indexPeriode =
      'CREATE INDEX ix_reservasi_periode '
      'ON pengajuan(kamar_id, rencana_masuk, akhir_sewa)';

  static const statements = [
    table,
    uniqueOpenPerUser,
    indexKamar,
    indexPeriode,
  ];
}
