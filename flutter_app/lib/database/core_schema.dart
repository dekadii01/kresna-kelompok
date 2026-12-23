import '../utils/validators.dart';

/// DDL inti R1: `kos`, `kamar`, `penghuni` dan index-nya.
///
/// Ditulis langsung sebagai schema final setara referensi v5
/// (`referensi/koswata/flutter_app/lib/database/db_helper.dart`), tanpa
/// mengulang migrasi v1–v5. Tabel `users` berasal dari `AuthSchema` (A1) dan
/// dibuat lebih dulu. Domain lain (pengajuan, tagihan, pembayaran, deposit,
/// sewa lanjutan, favorit, ulasan, barang) didaftarkan pemiliknya melalui
/// `AppSchema.parts` saat PR-nya masuk main.
///
/// Status kamar **tidak disimpan**: dihitung dari hunian/reservasi (R3/R5).
class CoreSchema {
  CoreSchema._();

  static const _date = "GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'";
  static const _month = "GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'";
  static final _regions = Ref.baliRegions.map((r) => "'$r'").join(', ');
  static final _types = Ref.kosTypes.map((t) => "'$t'").join(', ');
  static final _utility = Ref.utilityModes.map((u) => "'$u'").join(', ');

  static final kos =
      '''
CREATE TABLE kos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  nama TEXT NOT NULL CHECK (length(trim(nama)) BETWEEN 1 AND 80),
  alamat TEXT NOT NULL CHECK (length(trim(alamat)) BETWEEN 1 AND 240),
  kota TEXT NOT NULL CHECK (kota IN ($_regions)),
  jenis TEXT NOT NULL CHECK (jenis IN ($_types)),
  no_wa TEXT NOT NULL
    CHECK (length(no_wa) BETWEEN 10 AND 14 AND no_wa NOT GLOB '*[^0-9]*'),
  foto_path TEXT NULL,
  latitude REAL NOT NULL CHECK (latitude BETWEEN ${Ref.latMin} AND ${Ref.latMax}),
  longitude REAL NOT NULL CHECK (longitude BETWEEN ${Ref.lngMin} AND ${Ref.lngMax}),
  deskripsi TEXT NULL CHECK (deskripsi IS NULL OR length(deskripsi) <= 600),
  luas_kamar INTEGER NULL CHECK (luas_kamar IS NULL OR luas_kamar BETWEEN 1 AND 500),
  dibuat_pada TEXT NOT NULL CHECK (dibuat_pada $_date)
)''';

  /// Harga, deposit sekali dan aturan utilitas terkini; snapshot disalin
  /// ke pengajuan/hunian oleh B1/B2.
  static final kamar =
      '''
CREATE TABLE kamar (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  kos_id INTEGER NOT NULL REFERENCES kos(id) ON DELETE RESTRICT,
  nomor TEXT NOT NULL CHECK (length(trim(nomor)) BETWEEN 1 AND 20),
  tipe TEXT NOT NULL CHECK (length(trim(tipe)) BETWEEN 1 AND 40),
  harga INTEGER NOT NULL CHECK (harga BETWEEN 1 AND ${Ref.maxRupiah}),
  fasilitas TEXT NOT NULL DEFAULT '',
  deposit INTEGER NOT NULL DEFAULT 0 CHECK (deposit BETWEEN 0 AND ${Ref.maxRupiah}),
  listrik TEXT NOT NULL DEFAULT 'konfirmasi' CHECK (listrik IN ($_utility)),
  air TEXT NOT NULL DEFAULT 'konfirmasi' CHECK (air IN ($_utility))
)''';

  /// Nomor kamar unik per kos setelah trim, tanpa membedakan kapital.
  static const uxKamarNomor =
      'CREATE UNIQUE INDEX ux_kamar_kos_nomor ON kamar(kos_id, lower(trim(nomor)))';

  /// Hunian. `akhir_sewa` eksklusif (null = hunian bulanan lama);
  /// `kontrak_mulai`/`harga_sewa` snapshot check-in; kolom deposit sama
  /// persis dengan `DepositSchema.columns` B5 (0 ≤ kembali ≤ terima ≤ wajib).
  static final penghuni =
      '''
CREATE TABLE penghuni (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  kamar_id INTEGER NOT NULL REFERENCES kamar(id) ON DELETE RESTRICT,
  user_id INTEGER NULL REFERENCES users(id) ON DELETE SET NULL,
  nama TEXT NOT NULL CHECK (length(trim(nama)) BETWEEN 1 AND 80),
  no_hp TEXT NOT NULL
    CHECK (length(no_hp) BETWEEN 10 AND 14 AND no_hp NOT GLOB '*[^0-9]*'),
  asal TEXT NOT NULL CHECK (length(trim(asal)) BETWEEN 1 AND 80),
  tanggal_masuk TEXT NOT NULL CHECK (tanggal_masuk $_date),
  tanggal_keluar TEXT NULL CHECK (tanggal_keluar IS NULL OR
    (tanggal_keluar $_date AND tanggal_keluar >= tanggal_masuk)),
  akhir_sewa TEXT NULL CHECK (akhir_sewa IS NULL OR
    (akhir_sewa $_date AND akhir_sewa > tanggal_masuk)),
  kontrak_mulai TEXT NULL CHECK (kontrak_mulai IS NULL OR kontrak_mulai $_date),
  tagihan_mulai TEXT NULL CHECK (tagihan_mulai IS NULL OR
    (tagihan_mulai $_month AND substr(tagihan_mulai, 6, 2) BETWEEN '01' AND '12')),
  harga_sewa INTEGER NULL
    CHECK (harga_sewa IS NULL OR harga_sewa BETWEEN 1 AND ${Ref.maxRupiah}),
  deposit_wajib INTEGER NOT NULL DEFAULT 0
    CHECK (deposit_wajib BETWEEN 0 AND ${Ref.maxRupiah}),
  deposit_diterima INTEGER NOT NULL DEFAULT 0
    CHECK (deposit_diterima BETWEEN 0 AND deposit_wajib),
  deposit_dikembalikan INTEGER NOT NULL DEFAULT 0
    CHECK (deposit_dikembalikan BETWEEN 0 AND deposit_diterima),
  deposit_catatan TEXT NULL
    CHECK (deposit_catatan IS NULL OR length(deposit_catatan) <= 300)
)''';

  /// Satu penghuni aktif per kamar dan satu relasi aktif per akun.
  static const uxPenghuniKamarAktif =
      'CREATE UNIQUE INDEX ux_penghuni_kamar_aktif ON penghuni(kamar_id) '
      'WHERE tanggal_keluar IS NULL';
  static const uxPenghuniUserAktif =
      'CREATE UNIQUE INDEX ux_penghuni_user_aktif ON penghuni(user_id) '
      'WHERE user_id IS NOT NULL AND tanggal_keluar IS NULL';

  static const indexes = [
    'CREATE INDEX ix_kos_owner ON kos(owner_id)',
    'CREATE INDEX ix_kamar_kos ON kamar(kos_id)',
    'CREATE INDEX ix_penghuni_kamar ON penghuni(kamar_id)',
    'CREATE INDEX ix_penghuni_user ON penghuni(user_id)',
  ];

  static List<String> get statements => [
    kos,
    kamar,
    uxKamarNomor,
    penghuni,
    uxPenghuniKamarAktif,
    uxPenghuniUserAktif,
    ...indexes,
  ];
}
