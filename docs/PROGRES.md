# Progres Implementasi Target Kelompok

Baseline: **5 Desember 2026**. Setup repository/scaffold/referensi adalah persiapan bersama oleh anggota pertama. Tidak ada paket fitur di bawah yang selesai hanya karena referensinya tersedia.

Status yang dipakai: **Belum dimulai**, **Berjalan**, **Berjalan — menunggu <ID>**, **Siap review**, **Selesai**. Status Selesai memerlukan implementasi terhubung, pemeriksaan sesuai AGENTS, dan review. Push branch saja belum berarti sudah masuk main.

| ID | Anggota | Fitur | Status | Branch / PR | Bukti validasi / commit |
| --- | --- | --- | --- | --- | --- |
| A1 | Saya | Auth dan sesi | Berjalan — menunggu R1, R7 | [PR #2](https://github.com/dekadii01/kresna-kelompok/pull/2), merged ke main | 14 Desember: DAO SQLite dan UI auth/sesi diuji; analyze bersih, 33 tes target lulus; lihat HANDOFF_A1.md. |
| A2 | Saya | Fondasi UI/state bersama | Berjalan — menunggu review HP | [PR #1](https://github.com/dekadii01/kresna-kelompok/pull/1), merged ke main | 14 Desember 2026: tema/widget/state/DataLoader terpasang; analyze bersih, 18 tes lulus; lihat HANDOFF_A2.md. |
| A3 | Saya | Beranda dan pencarian | Berjalan — menunggu R1/R2/R3/R5/R7, A4/A5 | [PR #4](https://github.com/dekadii01/kresna-kelompok/pull/4), merged ke main | UI/filter/kontrak baca teruji; analyze bersih, 53 tes target lulus, APK debug; HANDOFF_A3.md. |
| A4 | Saya | Detail kos dan kontak | Berjalan — menunggu data/R7/A5/B1 dan review | [Draft PR #13](https://github.com/dekadii01/kresna-kelompok/pull/13), base main | Commit 1c6fadc; validasi branch A4: 71 tes/analyze/APK. Belum masuk main. |
| A5 | Saya | Favorit, ulasan, moderasi | Berjalan — menunggu R1/R2/R7/R6 dan review | [Draft PR #14](https://github.com/dekadii01/kresna-kelompok/pull/14), base A4 | Commit fa6b67b; validasi branch A5: 86 tes/analyze/APK. Belum masuk main. |
| A6 | Saya | Barang penghuni | Berjalan — menunggu R1/R4/R7 dan pemasangan B8 | `codex/saya/a6-barang-penghuni` (basis PR #15, belum PR) | 18 Desember: DAO SQLite dan UI daftar/form/detail; analyze bersih, 74 tes target lulus, APK debug; HANDOFF_A6.md. |
| A7 | Saya | Profil dan navigasi | Berjalan — menunggu R1 dan integrasi halaman/data | [PR #3](https://github.com/dekadii01/kresna-kelompok/pull/3), merged ke main | Shell/profil tersedia; analyze bersih, 41 tes target lulus, APK debug berhasil; lihat HANDOFF_A7.md. |
| A8 | Saya | Admin kelola user | Berjalan — menunggu R1/R4 dan schema bersama | `codex/saya/a8-admin-user` (berantai A6, belum PR) | 18 Desember: DAO/UI admin; analyze bersih, 97 tes target lulus, APK debug; HANDOFF_A8.md. |
| R1 | Rezya | Database/schema/seed | Belum dimulai | — | — |
| R2 | Rezya | Kelola kos | Belum dimulai | — | — |
| R3 | Rezya | Kamar dan biaya | Belum dimulai | — | — |
| R4 | Rezya | Penghuni dan checkout aktual | Belum dimulai | — | — |
| R5 | Rezya | Ketersediaan periode | Belum dimulai | — | — |
| R6 | Rezya | Admin dashboard/verifikasi/kos | Belum dimulai | — | — |
| R7 | Rezya | Waktu/validator/exception bersama | Belum dimulai | — | — |
| B1 | Bima | Pengajuan sewa dan reservasi | Berjalan — menunggu dependensi/review | [Draft PR #5](https://github.com/dekadii01/kresna-kelompok/pull/5) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B2 | Bima | Check-in/pembatalan/no-show | Berjalan — menunggu dependensi/review | [Draft PR #11](https://github.com/dekadii01/kresna-kelompok/pull/11) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B3 | Bima | Pembayaran | Berjalan — menunggu dependensi/review | [Draft PR #7](https://github.com/dekadii01/kresna-kelompok/pull/7) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B4 | Bima | Tagihan dan Belum Bayar | Berjalan — menunggu dependensi/review | [Draft PR #6](https://github.com/dekadii01/kresna-kelompok/pull/6) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B5 | Bima | Deposit manual | Berjalan — menunggu dependensi/review | [Draft PR #8](https://github.com/dekadii01/kresna-kelompok/pull/8) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B6 | Bima | Perpanjangan | Berjalan — menunggu dependensi/review | [Draft PR #9](https://github.com/dekadii01/kresna-kelompok/pull/9) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B7 | Bima | Pengajuan keluar | Berjalan — menunggu dependensi/review | [Draft PR #10](https://github.com/dekadii01/kresna-kelompok/pull/10) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |
| B8 | Bima | Kos Saya/dashboard pemilik | Berjalan — menunggu dependensi/review | [Draft PR #12](https://github.com/dekadii01/kresna-kelompok/pull/12) | Keberadaan PR diverifikasi 16 Desember; belum merge, bukan bukti alur SQLite selesai. |

## Catatan integrasi

- 16 Desember 2026: PR #1–#4 sudah di-approve Bima dan merged berurutan ke main.
- Catatan bertanggal sebelum 16 Desember di bawah adalah riwayat; tabel dan catatan integrasi terbaru menjadi status sekarang.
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

## Integrasi fondasi — 16 Desember 2026

Integrator Saya/dekadii01, mengikuti persetujuan pengguna. Semua PR diperiksa
melalui GitHub API: reviewer Bmntr77 memberi APPROVED pada SHA head yang sama,
semua CI validate sukses, tidak ada thread review belum terselesaikan. PR ditandai
Ready for review lalu di-merge menggunakan merge commit; base PR berikutnya
secara berurutan dipindahkan ke main. Tidak squash/rebase/force push/hapus branch.

| Paket | PR | Commit fitur | Merge commit |
| --- | --- | --- | --- |
| A2 | #1 | ba1c815 | a5fb99e |
| A1 | #2 | 17899a4 | 11ee9d0 |
| A7 | #3 | 71a682a | c9ed258 |
| A3 | #4 | a415dac | a2701e1 |

Main terverifikasi pada `a2701e1e7a965fe5e947b600d459834aa6d8ec51`;
tree sama dengan A3 yang direview. Validasi ulang main: analyze --fatal-infos
bersih, **53 tes lulus**, build APK debug berhasil. Angka 71/86 tes milik branch
A4/A5 dan tidak diklaim sebagai tes main. Review HP belum dilakukan.
Default runtime masih menunggu koneksi DB R1/R7; komponen A2 dan shell A7 kini
bisa dipakai Bima dari main, tetapi DAO produksi B1–B8 tetap menunggu Rezya.

Draft PR A4 #13 (base main) dan A5 #14 (base A4) dibuka untuk review Bima.
Handoff A4/A5 tersedia pada branch masing-masing; belum disalin ke main.
PR Bima #5–#12 masih draft/open pada pemeriksaan ini. Belum ada branch Rezya
terlihat di origin; ini bukan pernyataan tentang pekerjaan lokal Rezya.

Catatan review Bima non-blocking tetap terbuka untuk revisi terpisah:
- A1/A7: pemulihan/logout ketika preferences gagal dihapus, serta penanganan
  tombol tamu ketika penghapusan sesi masih berjalan.
- A2/A7/A3: Fmt.month, parsing tanggal ketat, helper konversi tanggal bersama,
  dan semantics DateField yang membacakan nilai terpilih.
- A3/B1/R7: pengguna mengonfirmasi persetujuan Rezya lewat chat pada 16 Desember.
  Desain satu kontrak disepakati; penyesuaian source/adapter belum dikerjakan.
  Rincian signature dan tanggung jawab ada di KONTRAK_MODUL.md.
- Saat integrasi PR Bima, pertahankan baris kontribusi/handoff B1–B8 pada konflik
  dokumen dan identitas author aslinya.

### Pembaruan kesepakatan kalender — 16 Desember 2026

Pengguna menyampaikan persetujuan Rezya lewat chat. Penghambat kesepakatan desain
A3/B1/R7 sudah terangkat. Gunakan satu KalenderSewa milik B1 sebagai kontrak
bersama; SearchCalendar A3 diarahkan menjadi alias pada penyesuaian berikutnya,
dan implementasi produksi tetap adapter Clock WITA R7 milik Rezya.
Perubahan ini hanya dokumentasi: tidak mengubah branch Bima atau mengklaim
adapter/DB produksi sudah terhubung. Bima dapat melanjutkan penyesuaian kontrak
pada branch miliknya sesuai pembagian di KONTRAK_MODUL.md.

## Progres A6 — 18 Desember 2026

Anggota Saya/dekadii01 pada branch `codex/saya/a6-barang-penghuni`, berbasis
`97c73b8` (dokumentasi integrasi PR #15 di atas fondasi main). Paket ini tidak
memuat source A4/A5 yang masih pada PR terpisah. Model/DDL/DAO dan tiga halaman
barang diadaptasi dari snapshot Koswata, dengan reuse widget/theme pusat.
Tidak mengambil alih R1/R4/R7 atau Kos Saya B8. Detail di [HANDOFF_A6.md](HANDOFF_A6.md).

Daftar menampilkan jumlah barang/unit, nama kos/kamar, pencarian nama, kategori,
kondisi dan reset. Form/detail melakukan create/update/delete SQLite, validasi,
konfirmasi hapus, busy/cegah kirim ganda serta invalidasi AppState setelah mutasi.
DAO memeriksa aktor pencari aktif, relasi hunian dan kepemilikan ID langsung pada
transaksi yang sama. Snapshot expectedPenghuniId menolak form hunian lama setelah
checkout/check-in baru. Barang historis tetap tersimpan setelah checkout atau
pelepasan akun. DDL domain disediakan untuk registry DB R1, bukan DB/seed kedua.

Tes akhir: `flutter analyze --no-pub --fatal-infos` bersih; seluruh
`flutter test --no-pub` **74 tes lulus** pada branch A6 (53 baseline + 11 domain/
SQLite + 10 UI/integrasi A6). Termasuk isolasi akun/role, checkout, relasi berubah,
FK/constraint, persistensi buka ulang, CRUD dari UI, filter, pergantian sesi,
pengiriman ganda, entry root/B8, error/retry serta teks besar/keyboard/nama panjang.
Angka ini tidak mengklaim suite A4/A5 sudah terintegrasi ke branch A6.

`flutter build apk --debug --no-pub` berhasil (assembleDebug 129,5 detik).
Format 13 file Dart berubah bersih (0 perubahan), 106 hash snapshot referensi cocok.
Perbaikan InfoRow bersama sama persis dengan A4, mencegah overflow label pada
teks besar. Kartu barang menata metadata secara responsif tanpa palet/font baru.
Tidak ada Android/emulator terhubung (hanya Windows/Chrome/Edge), belum review HP.

Status **Berjalan — menunggu R1/R4/R7 dan pemasangan B8**. Root menerima barangDao,
B8 memasang BarangEntryButton/openBarang pada kartu hunian aktif. Runtime default
masih membutuhkan bootstrap DB/Clock R1/R7. Tidak ada menu utama/shortcut profil
baru, transaksi/halaman penghuni kedua, atau merge main otomatis.

## Progres A8 — 18 Desember 2026

Saya/dekadii01 mengerjakan admin kelola user pada branch
`codex/saya/a8-admin-user`, berantai dari A6 `68a6541`. Adaptasi source referensi
terbatas Kelola User dan operasi A8 pada UserDao; auth A1, BarangScope A6 dan
kontrak A7 dipertahankan. A4/A5 tetap terpisah pada branch/PR masing-masing.

Tab User A7 kini membuka daftar/filter/detail, aktif/nonaktif dan konfirmasi
hapus. Detail dibaca ulang dari database, status stale ditolak, aksi ganda
terkunci. Pemeriksaan admin aktif berlaku pada query/mutasi DAO, termasuk akses
ID langsung. Seluruh Super Admin dilindungi; pemilik berkos tidak bisa dihapus.
Penghapusan pencari melepas tautan akun dan menghapus favorit/ulasan/pengajuan
sesuai referensi; tidak checkout atau menghapus riwayat uang/barang/deposit.
Operasi atomik, termasuk rollback bila tahap akhir gagal. Tidak ada DB/seed kedua.

Validasi akhir: `flutter analyze --no-pub --fatal-infos` bersih; seluruh
`flutter test --no-pub` **97 tes lulus** (74 baseline A6 + 13 domain/SQLite +
10 UI/integrasi A8). Tes membuktikan perlindungan admin, guard kos, perubahan
status/verifikasi, rollback, persistensi, preservasi hunian/uang/deposit/barang/
kelanjutan, sesi A1, penutupan akses barang A6, filter/konfirmasi/retry, detail
terbaru, default tab root A7, kirim ganda dan layout teks besar/keyboard.
`flutter build apk --debug --no-pub` berhasil (assembleDebug 38,3 detik).
Format sembilan file Dart berubah bersih (0 perubahan); 106 hash referensi cocok.
Tidak ada Android/emulator terhubung (hanya Windows/Chrome/Edge), belum review HP.

Status **Berjalan — menunggu R1/R4 dan schema bersama**. Root menerima adminUsers
berupa UserDao yang sama dengan openAuth; schema harus mencakup seluruh tabel
relasi beserta FK final, bukan tabel auth saja. R6 statistik/verifikasi serta
metode penautan R4 tidak diambil alih. Entry default tetap menunggu bootstrap
R1/R7 di splash. Kontrak lengkap pada [HANDOFF_A8.md](HANDOFF_A8.md).
Seluruh paket A1–A8 kini mempunyai implementasi mandiri; status produksi dan
review tiap paket tetap mengikuti dependensi/bukti masing-masing, bukan otomatis
Selesai hanya karena source telah dipush.

### 23 Desember 2026 — Saya / penyatuan A5 dan A8

- Branch `codex/saya/a5-a8-penyatuan`: basis `codex/saya/a8-admin-user` (`bfd194f`, sudah
  memuat A6 dan PR #15) digabung merge commit dengan `codex/saya/a5-favorit-ulasan`
  (`fa6b67b`, sudah memuat A4). Commit asli tetap utuh.
- Bentrok kode hanya di `main.dart` dan `app/feature_pages.dart`. Root kini menerima
  `detailServices`, `externalLauncher`, `socialServices`, `barangDao` dan `adminUsers`
  bersamaan; tab Favorit (A5) dan User (A8) sama-sama menjadi tujuan default.
- Fixture tes A8 memakai DDL `SocialSchema` A5 yang asli, bukan tabel tiruan.
- Validasi: analyze bersih, 132 tes lulus (termasuk 2 tes root gabungan di
  `test/integrasi/`), APK debug berhasil. Belum direview di HP/emulator.
- Masih menunggu: `SocialSchema` dan `BarangSchema` didaftarkan ke `AppSchema` R1 serta
  layanannya dipasang di `main()`. Sebelum itu hapus user A8 gagal pada DB R1 karena tabel
  `favorit`, `ulasan` dan `pengajuan` belum ada.
