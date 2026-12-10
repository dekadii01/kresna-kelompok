/// Kolom deposit (paket B5) yang dimasukkan R4/R1 ke `CREATE TABLE penghuni`.
///
/// Setara kolom v5 pada `referensi/koswata/flutter_app/lib/database/
/// db_helper.dart`. B5 tidak mengedit tabel `penghuni` milik R4; R1/R4
/// menyisipkan [columns] ke definisi tabel. Urutan CHECK menjamin
/// `0 <= dikembalikan <= diterima <= wajib` juga di tingkat database.
class DepositSchema {
  DepositSchema._();

  static const columns = [
    'deposit_wajib INTEGER NOT NULL DEFAULT 0 '
        'CHECK (deposit_wajib BETWEEN 0 AND 1000000000)',
    'deposit_diterima INTEGER NOT NULL DEFAULT 0 '
        'CHECK (deposit_diterima BETWEEN 0 AND deposit_wajib)',
    'deposit_dikembalikan INTEGER NOT NULL DEFAULT 0 '
        'CHECK (deposit_dikembalikan BETWEEN 0 AND deposit_diterima)',
    'deposit_catatan TEXT NULL '
        'CHECK (deposit_catatan IS NULL OR length(deposit_catatan) <= 300)',
  ];
}
