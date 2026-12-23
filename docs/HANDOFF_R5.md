# Handoff R5 — Ketersediaan kamar per periode

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r5-ketersediaan`
berantai **R1 ← R7**. Reviewer: Saya; tambahkan Bima karena B1/B2/B6/B7 memakai API ini.

## Aturan

| Kasus | Hasil |
| --- | --- |
| Periode | `[mulai, selesai)`; `selesai > mulai`, tanggal valid (R7). |
| Reservasi lain | Menahan bila `diterima`, `penghuni_id IS NULL`, dan `rencana_masuk < selesai` serta `akhir_sewa > mulai`. Berurutan (akhir A = mulai B) boleh. |
| Pengajuan menunggu/ditolak/dibatalkan/tidak datang, reservasi sudah check-in | Tidak menahan. |
| Hunian aktif | Menahan semua periode, termasuk setelah akhir kontrak, **kecuali** ada `sewa_lanjutan` `keluar` `disetujui` dengan `mulai ≤ mulai periode` dan mulai periode > hari ini WITA. |
| Check-in / penghuni baru hari ini | `ensureVacantNow`: kamar harus kosong aktual; rencana keluar tidak cukup. |
| Perpanjangan | `ensureIn(..., exceptResident: id)`: hunian sendiri dikecualikan, reservasi berikutnya tetap dicek. |
| Database | Trigger `guard_reservasi_*` menolak dua reservasi terbuka beririsan walau DAO terlewati. |
| Hitungan | `countRooms`: tiap kamar satu kategori, terisi > direservasi > kosong. |

## Sumber adaptasi

`referensi/koswata/flutter_app/lib/database/availability.dart`, `db_helper.dart`
(`sqlRoomIsEmpty`, `ensureRoomUnreserved`, trigger v5). Perbedaan:

- "Hari ini" menjadi argumen SQL (bukan string yang disisipkan), dapat diganti pada tes.
- Ditambah `isFree`, `freeRoomIds`, `ensureVacantNow`, `statusColumns`, `countRooms`,
  `holds`/`RoomHold` dan widget `KetersediaanKamar` untuk penjelasan status.
- `ensureIn` membedakan kamar tidak ada (`NotFound`) dari kamar tidak tersedia.

## Integrasi yang masih wajib

1. Setelah PR B1 dan B6/B7 masuk main, R1 menambah part (versi naik, `since`):
   `PengajuanSchema` → `SewaLanjutanSchema` → `AvailabilitySchema`.
2. B1 `create/accept`, B2 `checkIn` (+ `ensureVacantNow`), B6 `requestRenewal/decide`
   memanggil `Availability.ensureIn` di transaksinya; jangan menulis irisan sendiri.
3. R2 membangun `KosDao.searchable/publicDetail` dengan `freeRoomIds`/`predicate`;
   R3 memakai `statusColumns` dan `KetersediaanKamar`; B8 memakai `countRooms`.
4. Seed pengajuan/rencana keluar demo menyusul bersama tabel Bima.

Sampai langkah 1, fungsi R5 belum dipanggil runtime (tabel belum ada di DB produksi).

## Validasi

`flutter analyze --no-pub --fatal-infos` bersih; `flutter test --no-pub` 111 tes lulus,
18 di `test/availability/`. Fixture DDL `pengajuan`/`sewa_lanjutan` di tes adalah salinan
ringkas kontrak Bima khusus pengujian, bukan schema runtime.
