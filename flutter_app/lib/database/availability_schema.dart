/// Trigger pengaman irisan reservasi (R5) pada tabel `pengajuan` (B1).
///
/// Lapis kedua di bawah `Availability.ensureIn`: walau ada jalur DAO yang
/// lolos, database menolak dua reservasi terbuka (`diterima` tanpa
/// penghuni) yang beririsan pada kamar yang sama. Akhir periode eksklusif,
/// jadi reservasi berurutan (akhir A = mulai B) diperbolehkan.
///
/// Hunian aktif tidak diperiksa di trigger karena aturannya bergantung pada
/// "hari ini" WITA dan rencana keluar; itu tugas `Availability.ensureIn`.
///
/// Didaftarkan R1 sebagai `SchemaPart` **setelah** `PengajuanSchema` B1.
/// Setara `guard_reservasi_*` pada referensi v5.
class AvailabilitySchema {
  AvailabilitySchema._();

  static String _guard(String event) =>
      '''
CREATE TRIGGER guard_reservasi_${event.toLowerCase()}
BEFORE $event ON pengajuan
WHEN NEW.status = 'diterima' AND NEW.penghuni_id IS NULL
BEGIN
  SELECT RAISE(ABORT, 'Periode reservasi bertabrakan')
  WHERE NEW.akhir_sewa IS NULL OR NEW.akhir_sewa <= NEW.rencana_masuk
    OR EXISTS (SELECT 1 FROM pengajuan pj WHERE pj.id <> NEW.id
      AND pj.kamar_id = NEW.kamar_id
      AND pj.status = 'diterima' AND pj.penghuni_id IS NULL
      AND pj.rencana_masuk < NEW.akhir_sewa
      AND pj.akhir_sewa > NEW.rencana_masuk);
END''';

  static final statements = [_guard('INSERT'), _guard('UPDATE')];
}
