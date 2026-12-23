# Handoff R2 — Pengelolaan kos

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r2-kelola-kos`
berantai **R5 ← R1 ← R7**. Reviewer: Saya (A3/A4 memakai data ini).

## Hasil

| Bagian | File |
| --- | --- |
| Data | `lib/database/kos_dao.dart`, `lib/models/kos.dart` (`KosListing`, `OwnedKos`), registry `AppDatabase.kos` |
| Pencarian A3 | `lib/database/kos_search_repository.dart`, dipasang di `lib/main.dart` |
| UI pemilik | `lib/pages/pemilik/kos_list_page.dart`, `kos_form_page.dart`, `kos_map_picker.dart` |
| Foto | `lib/utils/photo_storage.dart` (byte-identik dengan A4) |
| Tabel opsional | `DbTables` di `lib/database/schema.dart`; Availability R5 memakainya |

## Sumber adaptasi

`referensi/.../database/kos_dao.dart`, `pages/pemilik/kos_list_page.dart`,
`kos_form_page.dart`, `owner_common.dart` (ringkasan/hapus), `widgets/map_widgets.dart`
(`MapPicker`), `utils/photo_storage.dart`. Perbedaan:

- `runAction` referensi belum ada di target; error ditampilkan via `errorMessage` R7 + toast.
- `deniedBuilder` referensi → `errorBuilder` DataLoader A2 yang membedakan `AccessDenied`.
- Detail publik membedakan `NotFound` dan `AccessDenied`.
- Admin (`listForAdmin/adminDelete`) dipindah ke R6; guard hapus bersama = `deleteGuarded`.
- Rating/favorit/ulasan dan reservasi dibaca hanya bila tabelnya ada (`DbTables`).

## Sementara / dependensi

1. **Tab Kamar** pemilik memuat `KosListPage(asTab: true)` sampai halaman Kamar R3;
   setelah R3, tab Kamar kembali ke daftar kamar dan Daftar Kos dibuka dari sana / dari
   Dashboard B8 (`KosListPage()` pushed memakai `OwnerPushedScaffold`).
2. Tombol "Lihat kamar" referensi → "Ringkasan" sampai R3 tersedia.
3. Pin peta lokal di `kos_map_picker.dart`; ganti ke `MapPin` setelah A4 masuk main.
4. Detail kos (tap kartu Beranda) tetap menunggu `detailBuilder` A4.
5. Manifest utama belum punya izin INTERNET → peta tidak termuat di build release.

## Validasi

Analyze bersih; 122 tes lulus (11 R2 di `test/kos/`). APK debug + review emulator
Pixel_9_Pro Android 17 (screenshot `docs/bukti/r2/`). Pilih/ambil foto belum diuji di
emulator; HP fisik belum diuji.
