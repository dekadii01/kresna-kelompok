# Progres Implementasi Target Kelompok

Baseline: **5 Desember 2026**. Setup repository/scaffold/referensi adalah persiapan bersama oleh anggota pertama. Tidak ada paket fitur di bawah yang selesai hanya karena referensinya tersedia.

Status yang dipakai: **Belum dimulai**, **Berjalan**, **Berjalan — menunggu <ID>**, **Siap review**, **Selesai**. Status Selesai memerlukan implementasi terhubung, pemeriksaan sesuai AGENTS, dan review. Push branch saja belum berarti sudah masuk main.

| ID | Anggota | Fitur | Status | Branch / PR | Bukti validasi / commit |
| --- | --- | --- | --- | --- | --- |
| A1 | Saya | Auth dan sesi | Berjalan — menunggu R1, R7 | `codex/saya/a1-auth` ([PR #2](https://github.com/dekadii01/kresna-kelompok/pull/2); base A2) | 14 Desember: DAO SQLite dan UI auth/sesi diuji; analyze bersih, 33 tes target lulus; lihat HANDOFF_A1.md. |
| A2 | Saya | Fondasi UI/state bersama | Siap review | `codex/saya/a2-fondasi-ui` ([PR #1](https://github.com/dekadii01/kresna-kelompok/pull/1)) | 14 Desember 2026: tema/widget/state/DataLoader terpasang; analyze bersih, 18 tes lulus; lihat HANDOFF_A2.md. |
| A3 | Saya | Beranda dan pencarian | Berjalan — menunggu R1/R2/R3/R5/R7, A4/A5 | `codex/saya/a3-beranda-pencarian` ([PR #4](https://github.com/dekadii01/kresna-kelompok/pull/4); base A7) | UI/filter/kontrak baca teruji; analyze bersih, 53 tes target lulus, APK debug; HANDOFF_A3.md. |
| A4 | Saya | Detail kos dan kontak | Berjalan — menunggu R1/R2/R3/R5/R7, A5 dan B1 | `codex/saya/a4-detail-peta-kontak` (berantai A3, belum PR) | Detail/peta/kontak dan callback pengajuan teruji; analyze bersih, 71 tes target, APK debug; HANDOFF_A4.md. |
| A5 | Saya | Favorit, ulasan, moderasi | Berjalan — menunggu R1/R2/R7 dan pemasangan R6 | `codex/saya/a5-favorit-ulasan` (berantai A4, belum PR) | 15 Desember: DAO SQLite, tab favorit, editor A4 dan moderasi teruji; analyze bersih, 86 tes target lulus, APK debug; HANDOFF_A5.md. |
| A6 | Saya | Barang penghuni | Belum dimulai | — | — |
| A7 | Saya | Profil dan navigasi | Berjalan — menunggu R1 dan integrasi halaman/data | `codex/saya/a7-profil-navigasi` ([PR #3](https://github.com/dekadii01/kresna-kelompok/pull/3); base A1) | Shell/profil tersedia; analyze bersih, 41 tes target lulus, APK debug berhasil; lihat HANDOFF_A7.md. |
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

### 14 Desember 2026 — Saya / A1 (bagian mandiri teruji)

- Branch `codex/saya/a1-auth` berantai dari A2 (`ba1c815`), bukan merge main.
- Adaptasi UI auth, DAO login/registrasi SQLite, validasi input auth, hash+salt,
  SessionStore ID saja, gateway A2, splash/error/retry, mode tamu, routing per
  role dan refresh saat resume. Kontrak/source reuse: [HANDOFF_A1.md](HANDOFF_A1.md).
- Validasi akhir: analyze tanpa isu; **33 tes target lulus** (9 tes auth SQLite,
  6 tes alur auth, 17 tes fondasi A2 dan 1 bootstrap). Fixture SQLite file sementara
  membuktikan normalisasi/duplikat email, batas role, hash/salt, login invalid,
  status pemilik, reopen DB dan pemulihan/logout, sesi hilang/nonaktif, retry,
  routing, resume, teks besar/keyboard/reduced motion dan storage error.
- Snapshot referensi **106 file sesuai hash**. Format seluruh file target bersih.
- Tidak ada perangkat/emulator Android terhubung (hanya Windows/Chrome/Edge);
  belum review langsung di Android. APK debug adalah bukti compile, bukan bukti
  alur produksi atau layout sempurna di HP.
- Status **Berjalan — menunggu R1, R7**: tidak ada AppDatabase/schema/seed/Clock
  produksi dari Rezya di remote. DDL users hanya kontrak untuk R1; A1 tidak membuka
  database auth kedua. Default `flutter run` menampilkan error/retry splash sampai
  callback R1 terpasang. Shell lima menu tetap A7; tersedia callback tujuan role.
- Reviewer Bima: review diff A1 terhadap A2. Setelah instruksi integrasi,
  gabungkan A2 sebelum A1, pertahankan commit/progres seluruh anggota.
- Build final `flutter build apk --debug --no-pub` **berhasil**:
  `flutter_app/build/app/outputs/flutter-apk/app-debug.apk` (hasil lokal diabaikan Git).
  Gradle memberi peringatan native-access Java dan versi XML SDK; keduanya tidak
  menghalangi build. Tidak ada perubahan versi SDK/dependensi untuk membungkamnya.

### 14 Desember 2026 — Saya / A7 (shell/profil dan kontrak integrasi)

- Branch `codex/saya/a7-profil-navigasi` berantai A1/A2. Shell lima tab sesuai
  role, profil sesi, verifikasi pemilik, guest, bantuan/tentang, tautan Kos Saya/
  riwayat/Favorit, logout konfirmasi dan registry body halaman tersedia.
- Acuan/adaptasi, API `featureBuilders/pencariSummary`, pemetaan B8/B3 serta batas
  paket dijelaskan pada [HANDOFF_A7.md](HANDOFF_A7.md). Tidak ada DAO/seed/database
  baru atau data bisnis palsu. Ringkasan profil A5/R4 belum dipasang, tidak dianggap 0.
- Hasil akhir: `flutter analyze --no-pub --fatal-infos` tanpa isu;
  `flutter test --no-pub` **41 tes lulus** (33 tes target sebelumnya dengan alur
  auth disambungkan ke profil A7 + 8 tes navigasi). Test meliputi role/akses langsung,
  lazy tab/retensi state, goTab dari route, back ke beranda, pergantian akun,
  guest/Kos Saya, status pemilik, konfirmasi/logout persisten dan layar sempit/teks besar.
- Build `flutter build apk --debug --no-pub` berhasil. APK lokal di
  `flutter_app/build/app/outputs/flutter-apk/app-debug.apk`, tidak masuk Git.
  Peringatan native-access Java tidak menghalangi build.
- Snapshot 106 file sesuai hash. File Dart berubah diformat. Tidak ada perangkat/
  emulator Android terhubung (Windows/Chrome/Edge saja); belum review langsung di HP.
- **Berjalan — menunggu R1 dan integrasi halaman/data**: A3/A5, R2–R6, B3/B8
  belum menyediakan body tab bersama; ringkasan bisnis A5/R4 menunggu DAO/query.
  Default aplikasi tetap menunggu callback AppDatabase R1/Clock R7 di splash A1.
  Kos Saya tetap ada tanpa hunian, tetapi halaman bisnisnya milik B8, belum selesai A7.
- Review Bima memakai diff A7 terhadap A1. Main belum di-merge; urutan integrasi
  A2 → A1 → A7 dan pertahankan progres/commit seluruh anggota.

### 14 Desember 2026 — Saya / A3 (UI, filter dan kontrak baca)

- Branch `codex/saya/a3-beranda-pencarian` berantai A7 (`71a682a`), A1/A2.
  Beranda/Cari menjadi default shell pencari. Adaptasi stack, lokasi, daftar,
  filter, sort dan formatter referensi dijelaskan di [HANDOFF_A3.md](HANDOFF_A3.md).
- Nama/alamat, Bali, jenis, harga/fasilitas pada kamar yang sama, tanggal/durasi,
  akhir eksklusif, reset dan callback detail tersedia. Snapshot baca immutabel
  untuk kamar; DataLoader menjaga hasil lama saat periode/actor/adapter berubah.
- Validasi akhir: `flutter analyze --no-pub --fatal-infos` tanpa isu;
  `flutter test --no-pub` **53 tes lulus** (41 sebelumnya + 5 aturan A3 + 7 widget A3).
  Tes mencakup konflik filter antar-kamar, urutan harga kamar cocok, query/filter,
  batas tanggal/durasi, penerusan periode ke repository/detail, reset/empty,
  respons terlambat, error/retry, deck/lokasi dan layar sempit/keyboard/teks besar.
  Error state tanpa adapter juga lulus regresi teks besar A7 setelah dapat digulir.
- `flutter build apk --debug --no-pub` berhasil. APK lokal ada di
  `flutter_app/build/app/outputs/flutter-apk/app-debug.apk`, tidak masuk Git.
  Peringatan native-access Java tidak menghalangi build.
- Snapshot **106 file sesuai hash**; file Dart diformat. Review langsung Android
  belum dilakukan: perangkat Android/emulator belum tersedia pada pemeriksaan sesi ini.
- **Berjalan — menunggu R1/R2/R3/R5/R7 dan A4/A5.** Tidak membuat database/seed,
  model persisten kos/kamar, atau mesin availability kedua. Adapter produksi harus
  membaca KosDao yang sama. Kalender dan data fixture hanya untuk tes. Tanpa
  adapter tampil error/retry; default bootstrap masih menunggu database R1.
- A4 memasang detailBuilder dan meneruskan periode ke form Bima; A5 memasang port
  favorit. Sampai itu tersedia, tidak ada klaim alur cari → reservasi selesai.
  Review Bima memakai diff A3 terhadap A7; main belum digabung otomatis.

### 15 Desember 2026 — Saya / A4 (Detail Kos, peta, kontak)

- Branch `codex/saya/a4-detail-peta-kontak` berantai A3 (`a415dac`). Detail menjadi
  tujuan default pencarian, mempertahankan kos/kamar/periode dan snapshot biaya
  hingga callback form B1. Hero, fasilitas, kamar, galeri, lokasi, pengelola,
  ulasan publik, FAQ, kos lain dan footer kontak mengikuti source referensi.
- Adapter publik, DTO, hook A5/B1, shared kalender A3, URL native dan PhotoStorage
  R2 didokumentasikan di [HANDOFF_A4.md](HANDOFF_A4.md). Tidak ada DB/schema/seed,
  availability engine, mutasi review atau pengajuan kedua dalam A4.
- Hasil akhir: `flutter analyze --no-pub --fatal-infos` tanpa isu;
  `flutter test --no-pub` **71 tes lulus** (53 sebelumnya + 5 aturan A4,
  10 widget/integrasi A4, 2 peta native, 1 file foto). Tes mencakup detail
  nonpublik/ID/kamar asing, biaya, URL encode/failure, A3 → A4 dengan periode sama,
  pemilihan kamar/biaya ke form Bima, guard guest/role, stale response/retry,
  galeri, pin/attribution, foto persisten/cleanup terbatas dan teks besar/keyboard.
- Build `flutter build apk --debug --no-pub` berhasil. APK lokal di
  `flutter_app/build/app/outputs/flutter-apk/app-debug.apk`, tidak masuk Git.
  Peringatan Java native-access/XML SDK tidak menghalangi build.
- Fixture peta memakai asset tile dan launcher pengganti, tidak meminta tile
  jaringan atau membuka/mengirim WhatsApp nyata. Peta runtime tetap native.
  Tes foto memverifikasi path provider temp sebelum menulis dan cleanup terbatas.
- InfoRow pusat A2 dibatasi lebar label untuk mengatasi overflow kontak; seluruh
  pemakainya lulus suite target. Statistik/grid detail juga menyesuaikan teks.
- Snapshot **106 file sesuai hash**; file Dart berubah diformat. Pemeriksaan
  perangkat hanya menemukan Windows/Chrome/Edge; tidak ada HP/emulator Android,
  sehingga belum review langsung/screenshot UI Android. Build bukan bukti layout sempurna.
- **Berjalan — menunggu R1/R2/R3/R5/R7, A5 dan B1.** Default runtime tetap menunggu
  bootstrap R1. R2/R5 wajib menyediakan detail publik dan kamar tersedia dari
  SQLite yang sama; B1 memeriksa ulang biaya/availability saat form dikirim.
  A4 tidak menambah kontrak kalender baru; penyatuan A3/B1 masih koordinasi R7.
- PR A2/A1/A7/A3 yang telah dibuka dicantumkan pada baris rekap di atas; tidak ada
  klaim approve/review selesai. Review A4 oleh Bima memakai diff terhadap A3;
  urutan integrasi A2 → A1 → A7 → A3 → A4, tanpa merge main otomatis.

## Progres A5 — 15 Desember 2026

Saya/dekadii01 mengadaptasi FavoritPage, editor ulasan dan komponen moderasi dari
snapshot Koswata pada branch berantai A4. FavoritDao/UlasanDao memakai koneksi
SQLite caller yang sama; SocialSchema menyediakan DDL domain kepada R1.
Pemeriksaan role/akun aktif pada baca privat dan mutasi, satu ulasan per akun/kos,
validasi 1–5 bintang/komentar 5–600, hapus sendiri dan moderasi admin tersedia.
A7 tab Favorit serta callback A3/A4 terhubung melalui SocialServices root.

Validasi: `flutter analyze --no-pub --fatal-infos` bersih; seluruh `flutter test
--no-pub` **86 tes lulus** (15 tes A5 baru: 8 domain/SQLite + 7 UI/integrasi).
Mencakup persistensi buka ulang, FK/unique/CHECK, isolasi aktor, AVG setelah hapus,
root A7→Favorit→A4→simpan/hapus sendiri, moderasi batal/konfirmasi, keyboard/teks
besar dan error simpan. Format file Dart berubah diperiksa; snapshot 106 hash utuh.
`flutter build apk --debug --no-pub` berhasil. Perangkat tersedia hanya
Windows/Chrome/Edge, tidak ada Android; belum review HP.

Status **Berjalan — menunggu R1/R2/R7 dan pemasangan R6**. Runtime default masih
berhenti pada error/retry splash tanpa registry/bootstrap DB. R2 perlu menyediakan
listing favorit termasuk kos penuh/tersembunyi dan agregat rating langsung dari
tabel ulasan; R6 memasang pembuka moderasi. Tidak ada DB/seed palsu kedua dan
belum merge main/PR A5. Kontrak lengkap: [HANDOFF_A5.md](HANDOFF_A5.md).
