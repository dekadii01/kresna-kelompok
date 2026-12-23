# Koswata — Aplikasi Flutter Kelompok

Aplikasi pencarian dan pengelolaan kos berbasis SQLite lokal untuk tiga role: pencari, pemilik,
dan admin. Seluruh alur A1–A8, R1–R7 dan B1–B8 tersambung di branch
`codex/saya/b1-b8-integrasi`; rinciannya di
[handoff integrasi alur sewa](../docs/HANDOFF_INTEGRASI_B1_B8.md).

## Menjalankan dan akun demo

Jalankan `flutter pub get` lalu `flutter run`. Password semua akun demo: `temukos123`.

| Role | Email | Keadaan |
| --- | --- | --- |
| Pencari | `dimas@temukos.id` | Belum punya kos; cocok untuk mencoba Ajukan sewa |
| Pencari | `nadia@temukos.id` | Punya pengajuan yang menunggu |
| Penghuni | `alya@temukos.id` | Tinggal di Kos Teduh kamar A5 |
| Pemilik | `rani@temukos.id` | Terverifikasi, mengelola beberapa kos |
| Pemilik | `kadek@temukos.id` | Menunggu verifikasi admin |
| Admin | `admin@temukos.id` | Verifikasi, user, dan kos |

Urutan demo: Dimas mengajukan sewa → Rani menerima dan check-in → Rani mencatat pembayaran →
Dimas melihat Kos Saya lalu mengajukan keluar → Rani mengonfirmasi check-out.

Keterbatasan: data hanya di satu perangkat, pembayaran dan deposit dicatat manual, peta
membutuhkan internet, dan build rilis masih memakai kunci debug.

Bagian per paket di bawah adalah riwayat; catatan "menunggu" di dalamnya sudah terpenuhi.

- Aturan: [AGENTS.md](../AGENTS.md).
- Pembagian: [PEMBAGIAN_TUGAS_KELOMPOK.md](../PEMBAGIAN_TUGAS_KELOMPOK.md).
- Status: [docs/PROGRES.md](../docs/PROGRES.md).
- Kontrak: [docs/KONTRAK_MODUL.md](../docs/KONTRAK_MODUL.md).
- UI/fitur/source lengkap acuan: [referensi/koswata/flutter_app](../referensi/koswata/flutter_app/).

Gunakan Flutter **3.47.2 stable / Dart 3.13.2**. Package Dart `temu_kos` tetap agar pola import referensi dapat dipakai. Nama aplikasi tetap Koswata. Target kelompok memakai Android application ID/namespace **`com.kresna.koswata`** agar dapat dipasang berdampingan dengan aplikasi referensi `com.temukos.temu_kos`, tanpa mencampur database instalasi lama.

```text
flutter pub get
flutter analyze
flutter test
flutter run
```

## A2 — Fondasi bersama tersedia

Pada branch `codex/saya/a2-fondasi-ui`, tema DM Sans lokal/monokrom, komponen UI,
AppState/AppScope dan DataLoader sudah terpasang pada bootstrap. Baca
[handoff A2](../docs/HANDOFF_A2.md) untuk signature, contoh integrasi, kontrak
SessionGateway A1 dan batas dependensi. Login/database bisnis tetap menunggu
paket terkait. A2 belum otomatis masuk main; lihat PROGRES untuk validasi/review.

## A1 — Autentikasi dan sesi

Branch `codex/saya/a1-auth` berantai dari A2 menyediakan DAO auth, login/registrasi,
mode tamu, splash, sesi persisten dan routing ke shell melalui callback. Baca
[handoff A1](../docs/HANDOFF_A1.md) sebelum mengintegrasikan R1/R7/A7.

**Status produksi masih menunggu R1/R7:** tanpa callback database bersama,
`flutter run` saat ini menampilkan error/retry splash. Tes memakai SQLite file
sementara untuk membuktikan operasi auth; aplikasi tidak menyimpan akun bisnis
palsu di memori atau membuat database auth terpisah. Akun demo menunggu seed R1.

## A7 — Profil dan navigasi

Shell lima menu per role dan profil tersedia di branch berantai A7, berikut
parameter `featureBuilders` untuk memasang halaman Bima/Rezya/Saya. Lihat
[handoff A7](../docs/HANDOFF_A7.md). Profil membaca sesi A1; ringkasan bisnis
menunggu callback data A5/R4. Slot kosong menampilkan halaman belum tersedia.
Default aplikasi masih menunggu koneksi database R1/R7 di splash; ini belum
aplikasi dengan seluruh menu bisnis selesai. Main belum digabung otomatis.

## A3 — Beranda dan pencarian

Beranda/Cari mengikuti UI referensi dan terpasang pada shell A7 di branch
`codex/saya/a3-beranda-pencarian`. Filter nama/alamat, Bali, jenis, harga/fasilitas,
urutan dan periode tersedia dengan kontrak data. Baca [handoff A3](../docs/HANDOFF_A3.md).
Produksi tetap menunggu adapter KosDao/Clock Rezya serta detail/favorit A4/A5.
Tidak ada database pencarian atau seed kedua; fixture uji tidak ikut runtime.

## R7/R1 — Waktu, validator dan database bersama

Branch Rezya `codex/rezya/r7-validasi-waktu` (Clock WITA, validator, exception) dan
`codex/rezya/r1-database-seed` (berantai R7). Dengan R1, `flutter run` membuka SQLite
`koswata.db`, membuat schema dan seed demo **sekali**, lalu splash menuju login nyata.
Akun demo (password `temukos123`): `admin@temukos.id`, `rani@temukos.id`,
`kadek@temukos.id` (pending), `alya@temukos.id` (penghuni), `yoga@temukos.id`
(nonaktif). Daftar lengkap dan kontrak ada di [HANDOFF_R1](../docs/HANDOFF_R1.md)
dan [HANDOFF_R7](../docs/HANDOFF_R7.md).

## A4 — Detail Kos, peta dan kontak

Detail Kos terhubung sebagai tujuan default A3 pada branch A4: hero/statistik,
kamar/periode/biaya, galeri referensi, ulasan, FAQ, peta native dan kontak draf
WhatsApp/Maps. Lihat [handoff A4](../docs/HANDOFF_A4.md) untuk adapter DetailServices,
proyeksi publik R2/R3/R5 dan RentalSelection ke form Bima. PhotoStorage tersedia
untuk R2. Produksi masih menunggu DB/Clock/adapter Rezya serta B1/A5; tidak ada
pembuatan data bisnis palsu atau database detail kedua. Belum merge main otomatis.

## A5 — Favorit dan ulasan

Branch `codex/saya/a5-favorit-ulasan` berantai A4 menyediakan DAO SQLite favorit/ulasan,
UI favorit, editor dan komponen moderasi admin. Baca [handoff A5](../docs/HANDOFF_A5.md)
untuk DDL bersama, wiring SocialServices, query rating dan titik masuk R6.
Produksi masih menunggu R1/R2/R7 dan pemasangan R6; tidak ada DB bisnis kedua.

## A6 — Barang penghuni

Branch `codex/saya/a6-barang-penghuni` menyediakan model/DDL/DAO SQLite barang
dan daftar/form/detail sesuai referensi. Baca [handoff A6](../docs/HANDOFF_A6.md)
untuk wiring BarangDao/BarangScope dan tombol Barang Saya pada Kos Saya B8.
Produksi menunggu R1/R4/R7 dan pemasangan B8; tidak ada database/hunian kedua.

## A8 — Admin kelola user

Branch `codex/saya/a8-admin-user` berantai A6 menyediakan operasi admin pada
UserDao A1 serta UI daftar/filter/detail/aktif/nonaktif/hapus pada tab User A7.
Baca [handoff A8](../docs/HANDOFF_A8.md) untuk wiring adminUsers ke DB bersama dan aturan
preservasi riwayat. Produksi menunggu R1/R4/schema bersama; tidak ada DB kedua.

## Integrasi A4–A8

Dengan branch integrasi, `flutter run` memakai data SQLite nyata untuk detail kos, favorit,
ulasan dan moderasi, Barang Saya (sementara lewat Profil), serta tab User admin. Database
v1 pada perangkat penguji naik ke v2 tanpa kehilangan data; ulasan/favorit/barang demo hanya
ada pada instalasi baru. Catatan "Produksi menunggu R1…" pada bagian A4–A8 di atas adalah
riwayat. Lihat [handoff integrasi](../docs/HANDOFF_INTEGRASI_A4_A8.md).
