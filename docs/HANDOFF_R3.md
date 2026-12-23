# Handoff R3 — Kamar dan aturan biaya

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r3-kamar-biaya`
berantai **R2 ← R5 ← R1 ← R7**. Reviewer: Saya; tambahkan Bima untuk `offerIn`.

## Hasil

| Bagian | File |
| --- | --- |
| Data | `lib/database/kamar_dao.dart` (`KamarInput`, `PenawaranKamar`, `KamarDao`), registry `AppDatabase.kamar` |
| UI | `lib/pages/pemilik/kamar_list_page.dart` (daftar + `showRoomInfo`), `kamar_form_page.dart`, `owner_common.dart` |
| Integrasi | `lib/main.dart` tab Kamar; `kos_list_page.dart` "Lihat kamar" + ringkasan memakai KamarDao |

## Sumber adaptasi

`referensi/.../database/kamar_dao.dart`, `pages/pemilik/kamar_list_page.dart`,
`kamar_form_page.dart`, `owner_common.dart`, `KosPicker` dari `widgets/form_fields.dart`.
Perbedaan:

- Status kamar memakai `Availability.statusColumns` R5 (satu sumber status).
- Hapus kamar juga ditolak bila direservasi (pesan berbeda dari "pernah dihuni").
- Validasi biaya memakai `V.rupiahOrZero`/`V.utility` R7; fasilitas disimpan berurutan `Ref`.
- `runAction` belum ada di target → `errorMessage` + toast; error nomor duplikat di field.
- Ditambah `offerIn`, `holdsOwned`, `ownedKosOfRoom`; rincian kamar menampilkan biaya
  dan jadwal R5. `KosPicker` di `owner_common.dart` (bukan widgets A2).
- Tombol "Daftar Kos" di tab Kamar adalah pintu sementara sampai Dashboard B8.

## Untuk Bima (B1/B6)

```dart
final offer = await KamarDao.offerIn(txn, kamarId);
// bandingkan dengan biaya yang dilihat pencari, lalu simpan snapshot:
// harga_sewa = offer.harga, deposit/listrik/air = offer.biaya
await Availability.ensureIn(txn, kamarId, start, end);
```

Mengubah harga/biaya kamar tidak mengubah `pengajuan`/`penghuni.harga_sewa` yang sudah ada (diuji).

## Validasi

Analyze bersih; 132 tes lulus (10 R3 di `test/kamar/`). APK debug + review emulator
(screenshot `docs/bukti/r3/`). HP fisik belum diuji.

## Revisi review (23 Desember 2026, Saya)

`KamarDao.delete` juga ditolak selama ada pengajuan `menunggu` untuk kamar itu. Tanpa guard
ini, FK `ON DELETE CASCADE` pada tabel B1 menghapus pengajuan pencari tanpa peringatan.
