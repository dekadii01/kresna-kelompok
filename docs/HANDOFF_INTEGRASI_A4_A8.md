# Handoff integrasi A4–A8 ke database bersama

Anggota Saya / `dekadii01`, 23 Desember 2026. Branch `codex/saya/integrasi-data-a4-a8`.

## Perilaku

- Detail kos, rating, favorit, ulasan, moderasi, barang dan kelola user membaca satu
  `AppDatabase` R1. Tidak ada koneksi, sesi atau seed kedua.
- Kos milik pemilik pending/nonaktif tidak dapat dibuka lewat ID. Favoritnya tetap
  tersimpan dan ditandai tidak tampil.
- Hapus akun pencari melepas tautan penghuni; kamar tetap terisi dan barang tidak dihapus.
- Upgrade v1 → v2 hanya membuat tabel baru, tanpa data demo.

## Urutan pembukaan

Splash menjalankan `openAuth` (membuka database), lalu root memanggil `connect` untuk membuat
`ConnectedServices`. Bila membuka database gagal, `connect` tidak dipanggil dan Splash
menampilkan coba lagi. Parameter `socialServices`, `barangDao` dan `adminUsers` tetap
diprioritaskan bila diberikan langsung, misalnya pada tes.

## Langkah Bima

1. Daftarkan schema B1/B3/B4/B6/B7 di `lib/database/schema.dart` dengan `version: 3`, `since: 3`.
2. Pasang `rentalFormBuilder` pada `DetailServices` dan halaman B lewat `featureBuilders` di
   `koswataApp()` (`lib/main.dart`). Sebelum itu, tombol ajukan sewa menampilkan
   "Pengajuan sewa belum tersedia."
3. Setelah Kos Saya B8 memasang `BarangEntryButton`, hapus tombol yang sama dari
   `lib/pages/pencari/ringkasan_profil.dart`.

## Validasi

Analyze bersih, 244 tes lulus dan APK debug berhasil. `test/integrasi/database_gabungan_test.dart`
menguji upgrade, seed sekali, layanan, dan `koswataApp()` untuk pencari serta admin. Belum
direview di HP/emulator.
