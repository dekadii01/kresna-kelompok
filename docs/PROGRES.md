# Progres Implementasi Target Kelompok

Baseline: **5 Desember 2026**. Setup repository/scaffold/referensi adalah persiapan bersama oleh anggota pertama. Tidak ada paket fitur di bawah yang selesai hanya karena referensinya tersedia.

Status yang dipakai: **Belum dimulai**, **Berjalan**, **Berjalan — menunggu <ID>**, **Siap review**, **Selesai**. Status Selesai memerlukan implementasi terhubung, pemeriksaan sesuai AGENTS, dan review. Push branch saja belum berarti sudah masuk main.

| ID | Anggota | Fitur | Status | Branch / PR | Bukti validasi / commit |
| --- | --- | --- | --- | --- | --- |
| A1 | Saya | Auth dan sesi | Belum dimulai | — | — |
| A2 | Saya | Fondasi UI/state bersama | Siap review | `codex/saya/a2-fondasi-ui` (belum PR) | 14 Desember 2026: tema/widget/state/DataLoader terpasang; analyze bersih, 18 tes lulus; lihat HANDOFF_A2.md. |
| A3 | Saya | Beranda dan pencarian | Belum dimulai | — | — |
| A4 | Saya | Detail kos dan kontak | Belum dimulai | — | — |
| A5 | Saya | Favorit, ulasan, moderasi | Belum dimulai | — | — |
| A6 | Saya | Barang penghuni | Belum dimulai | — | — |
| A7 | Saya | Profil dan navigasi | Belum dimulai | — | — |
| A8 | Saya | Admin kelola user | Belum dimulai | — | — |
| R1 | Rezya | Database/schema/seed | Belum dimulai | — | — |
| R2 | Rezya | Kelola kos | Belum dimulai | — | — |
| R3 | Rezya | Kamar dan biaya | Belum dimulai | — | — |
| R4 | Rezya | Penghuni dan checkout aktual | Belum dimulai | — | — |
| R5 | Rezya | Ketersediaan periode | Belum dimulai | — | — |
| R6 | Rezya | Admin dashboard/verifikasi/kos | Belum dimulai | — | — |
| R7 | Rezya | Waktu/validator/exception bersama | Belum dimulai | — | — |
| B1 | Bima | Pengajuan sewa dan reservasi | Belum dimulai | — | — |
| B2 | Bima | Check-in/pembatalan/no-show | Belum dimulai | — | — |
| B3 | Bima | Pembayaran | Belum dimulai | — | — |
| B4 | Bima | Tagihan dan Belum Bayar | Belum dimulai | — | — |
| B5 | Bima | Deposit manual | Belum dimulai | — | — |
| B6 | Bima | Perpanjangan | Belum dimulai | — | — |
| B7 | Bima | Pengajuan keluar | Belum dimulai | — | — |
| B8 | Bima | Kos Saya/dashboard pemilik | Belum dimulai | — | — |

## Catatan integrasi

- Belum ada PR fitur yang digabung setelah bootstrap.
- Semua anggota memakai identitas sendiri dan branch paket sesuai AGENTS.
- Simpan keputusan perubahan kontrak di KONTRAK_MODUL; catatan pengerjaan nyata dapat ditambahkan di bawah dengan tanggal, anggota, ID, hasil dan dependensi.


### 14 Desember 2026 — Saya / A2

- Fondasi terhubung ke bootstrap: tema monokrom/DM Sans lokal, widget bersama,
  field/sheet/toast, AppUser/Role, AppState/AppScope dan DataLoader aman async.
- Adaptasi source A2 dan kontrak integrasi ada di [HANDOFF_A2.md](HANDOFF_A2.md).
  Tidak ada import runtime dari referensi, implementasi DAO Rezya/Bima, atau
  sumber data bisnis palsu. A1/SQLite dan shell A7 masih paket terpisah.
- Hasil akhir: `flutter analyze --no-pub --fatal-infos` tanpa isu;
  `flutter test --no-pub` **18 tes lulus** (bootstrap 1, state 7, loader 5,
  widget 5); file Dart A2 diformat. Verifikasi snapshot **106 hash sesuai**.
- `flutter devices`: hanya Windows/Chrome/Edge, tidak ada Android. Belum review
  langsung di HP/emulator atau build APK; perubahan tidak mengubah Android/dependensi
  paket dan belum milestone integrasi fitur bisnis.
- Status **Siap review**, reviewer Bima. Belum merge main. Bima tetap menunggu
  fondasi SQLite/availability/penghuni dari Rezya untuk DAO alur lengkap.
- Status paket Bima di main ini masih baseline; saat integrasi dengan branch
  Bima, pertahankan pembaruan B1–B8 miliknya dan tambahkan catatan A2 ini.
