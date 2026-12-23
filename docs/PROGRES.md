# Progres Implementasi Target Kelompok

Baseline: **5 Desember 2026**. Setup repository/scaffold/referensi adalah persiapan bersama oleh anggota pertama. Tidak ada paket fitur di bawah yang selesai hanya karena referensinya tersedia.

Status yang dipakai: **Belum dimulai**, **Berjalan**, **Berjalan — menunggu <ID>**, **Siap review**, **Selesai**. Status Selesai memerlukan implementasi terhubung, pemeriksaan sesuai AGENTS, dan review. Push branch saja belum berarti sudah masuk main.

| ID | Anggota | Fitur | Status | Branch / PR | Bukti validasi / commit |
| --- | --- | --- | --- | --- | --- |
| A1 | Saya | Auth dan sesi | Berjalan — menunggu R1, R7 | `codex/saya/a1-auth` (berantai dari A2, belum PR) | 14 Desember: DAO SQLite dan UI auth/sesi diuji; analyze bersih, 33 tes target lulus; lihat HANDOFF_A1.md. |
| A2 | Saya | Fondasi UI/state bersama | Siap review | `codex/saya/a2-fondasi-ui` (belum PR) | 14 Desember 2026: tema/widget/state/DataLoader terpasang; analyze bersih, 18 tes lulus; lihat HANDOFF_A2.md. |
| A3 | Saya | Beranda dan pencarian | Berjalan — menunggu R1/R2/R3/R5/R7, A4/A5 | `codex/saya/a3-beranda-pencarian` (berantai A7, belum PR) | UI/filter/kontrak baca teruji; analyze bersih, 53 tes target lulus, APK debug; HANDOFF_A3.md. |
| A4 | Saya | Detail kos dan kontak | Belum dimulai | — | — |
| A5 | Saya | Favorit, ulasan, moderasi | Belum dimulai | — | — |
| A6 | Saya | Barang penghuni | Belum dimulai | — | — |
| A7 | Saya | Profil dan navigasi | Berjalan — menunggu R1 dan integrasi halaman/data | `codex/saya/a7-profil-navigasi` (berantai A1/A2, belum PR) | Shell/profil tersedia; analyze bersih, 41 tes target lulus, APK debug berhasil; lihat HANDOFF_A7.md. |
| A8 | Saya | Admin kelola user | Belum dimulai | — | — |
| R1 | Rezya | Database/schema/seed | Berjalan — menunggu merge R7 dan schema domain B1–B7/A5/A6 | `codex/rezya/r1-database-seed` (berantai R7, belum PR) | 23 Desember 2026: AppDatabase, schema inti, seed sekali, requireActor, model dasar; analyze bersih, 93 tes lulus, APK debug berhasil; lihat HANDOFF_R1.md. |
| R2 | Rezya | Kelola kos | Berjalan — menunggu A4 (detail/MapPin), R6 (admin); tab Kamar kini R3 | `codex/rezya/r2-kelola-kos` (berantai R5 ← R1 ← R7, belum PR) | 23 Desember 2026: KosDao, adapter pencarian A3, Daftar/Form/Ringkasan/Hapus Kos; analyze bersih, 122 tes lulus; APK + review emulator; lihat HANDOFF_R2.md. |
| R3 | Rezya | Kamar dan biaya | Berjalan — menunggu B1/B2 memakai penawaran, B8 Dashboard, merge rantai | `codex/rezya/r3-kamar-biaya` (berantai R2 ← R5 ← R1 ← R7, belum PR) | 23 Desember 2026: KamarDao, Daftar/Form/Rincian Kamar, tab Kamar; analyze bersih, 132 tes lulus; APK + review emulator; lihat HANDOFF_R3.md. |
| R4 | Rezya | Penghuni dan checkout aktual | Berjalan — menunggu B2/B4/B7 memakai checkoutIn/hook, B8/A6 memakai tenancyDetail | `codex/rezya/r4-penghuni` (berantai R3 ← R2 ← R5 ← R1 ← R7, belum PR) | 23 Desember 2026: PenghuniDao + checkoutIn bersama, Daftar/Form Penghuni, tab Penghuni; analyze bersih, 146 tes lulus; APK + review emulator; lihat HANDOFF_R4.md. |
| R5 | Rezya | Ketersediaan periode | Berjalan — menunggu B1/B6 masuk main, R2/R3 memasang | `codex/rezya/r5-ketersediaan` (berantai R1 ← R7, belum PR) | 23 Desember 2026: Availability, trigger, status/hitungan, penjelasan jadwal; analyze bersih, 111 tes lulus (18 R5); lihat HANDOFF_R5.md. |
| R6 | Rezya | Admin dashboard/verifikasi/kos | Berjalan — menunggu A5 (moderasi ulasan), A8 (tab User), merge rantai | `codex/rezya/r6-admin` (berantai R4 ← R3 ← R2 ← R5 ← R1 ← R7, belum PR) | 23 Desember 2026: AdminDao, Dashboard/Verifikasi/Kelola Kos admin; analyze bersih, 153 tes lulus; APK + review emulator; lihat HANDOFF_R6.md. |
| R7 | Rezya | Waktu/validator/exception bersama | Siap review | `codex/rezya/r7-validasi-waktu` (base main, belum PR) | 23 Desember 2026: Clock WITA, WitaCalendar, validator, exception; analyze bersih, 75 tes lulus (22 tes R7); lihat HANDOFF_R7.md. |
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

### 23 Desember 2026 — Rezya / R7 (waktu, validator, exception bersama)

- Branch `codex/rezya/r7-validasi-waktu` dari main `a2701e1`. Identitas commit
  akun GitHub Rezya (`Zyaasat`), bukan dekadii01.
- `utils/clock.dart`: Clock WITA (UTC+8 dari jam UTC, bukan zona perangkat),
  ulang bulan/akhir bulan, offset hari/bulan, parsing ketat tanggal/bulan, serta
  `WitaCalendar` — satu adapter produksi kontrak kalender bersama
  (`today/addDays/addMonths/isDate`). Dipasang di `main()` untuk pencarian A3.
- `utils/validators.dart`: `Ref` (wilayah Bali, tipe kos, fasilitas, utilitas,
  batas Rupiah/durasi/koordinat) dan `V` (tanggal, tanggal mulai ≤ 90 hari,
  durasi 1–12, bulan, Rupiah >0 dan ≥0, telepon, titik Bali, teks, rating).
  Nama/email/password mendelegasikan `AuthRules` A1, tanpa aturan kedua.
- `database/app_exception.dart`: DataException, AccessDenied, SessionInvalid,
  NotFound, `friendlyDbError` (UNIQUE/FK/CHECK/NOT NULL) dan `errorMessage` untuk UI.
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **75 tes lulus** (53 baseline + 22 R7: batas hari WITA,
  akhir bulan/kabisat, parsing ketat, adapter A3, nominal/telepon/koordinat,
  pesan constraint SQLite nyata via sqflite_common_ffi). File Dart R7 diformat.
- Catatan tooling: `flutter analyze` crash (FormatException LSP) bila path clone
  berisi karakter non-ASCII; dijalankan dari drive `subst` ASCII. Bukan isu kode.
- Tidak ada perubahan UI/Android/dependensi; build APK dan review HP tidak relevan
  untuk paket utilitas ini. Setelah B1 masuk main, `WitaCalendar` ditambah
  `implements KalenderSewa` (satu baris) — belum dilakukan karena B1 belum di main.
- Reviewer: Saya (rotasi Rezya → Saya). R1 dilanjutkan di branch berantai R7.

### 23 Desember 2026 — Rezya / R1 (database, schema inti, seed)

- Branch `codex/rezya/r1-database-seed` **berantai dari R7** (`34f5e98`), belum di main.
  Urutan review/integrasi: R7 → R1. Identitas commit `Zyaasat` (akun Rezya).
- `database/app_database.dart`: `AppDatabase.open/instance/isOpen/close`, satu file
  `koswata.db`, `PRAGMA foreign_keys = ON`, open bersamaan berbagi satu proses, gagal
  open dapat diulang (Splash A1 retry), downgrade ditolak tanpa menghapus data,
  registry `users` = `UserDao(db, today: Clock.today)`, serta `requireActor(executor,
  actorId, {roles})` yang bekerja di dalam transaksi.
- `database/schema.dart`: `SchemaPart(name, statements, since)` + `SchemaPlan(version,
  parts)`; onCreate menjalankan semua part lalu seed, onUpgrade hanya part `since >
  oldVersion`. `AppSchema.current` v1 = users (A1) + `CoreSchema` (R1).
- `database/core_schema.dart`: `kos`, `kamar` (harga/deposit/listrik/air), `penghuni`
  (akhir_sewa, kontrak_mulai, tagihan_mulai, harga_sewa, kolom deposit B5) setara v5,
  CHECK wilayah/jenis/titik Bali/WA/tanggal/nominal, UNIQUE nomor kamar per kos tanpa
  beda kapital, satu hunian aktif per kamar/akun, FK RESTRICT/SET NULL, index.
- `database/seed_data.dart`: seed sekali di onCreate (13 akun, 6 kos, 21 kamar, 12
  hunian: 10 aktif + 2 riwayat), tanggal relatif WITA, password hash+salt,
  `SeedRefs` untuk seed domain berikutnya. Data pembayaran/barang/ulasan/favorit/
  pengajuan referensi menyusul bersama tabel domainnya.
- `models/kos.dart`, `kamar.dart`, `biaya_sewa.dart`, `penghuni.dart`: model dasar
  (fromMap). KosListing/OwnedKos/AdminKos/Tenancy tetap R2/R4/R6.
- `main()` kini membuka AppDatabase untuk auth/sesi: splash → login nyata dengan akun
  demo. Tab bisnis lain tetap menampilkan slot belum tersedia/error-retry sampai paketnya.
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **93 tes lulus** (75 sebelumnya + 18 R1: schema/FK/versi,
  open bersamaan, retry, upgrade tanpa seed ulang, downgrade ditolak, seed sekali
  setelah restart dan penghapusan, konsistensi seed, login demo/nonaktif, register
  tanggal WITA persisten, requireActor role/nonaktif/transaksi, nomor kamar unik,
  hunian ganda, guard hapus kos/kamar/pemilik, FK, CHECK, deposit, users).
- Ulang validasi dari clone path ASCII `C:\Pak kresna Klompok\kresna-kelompok`
  (salinan 317 file identik, HEAD `737a758`): analyze **No issues found** tanpa `subst`,
  **93 tes lulus**, dan `flutter build apk --debug --no-pub` **berhasil**
  (`build/app/outputs/flutter-apk/app-debug.apk`, ±158 MB, tidak masuk Git).
  Kendala lingkungan sebelumnya, bukan isu kode: (1) JDK 21 gagal membuat pipe
  loopback karena TEMP memakai nama pendek 8.3 — diatasi dengan
  `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\jtmp`; (2) folder salinan dari
  OneDrive membawa atribut `ReadOnly` yang ikut disalin Gradle ke `build/` sehingga
  tidak dapat dihapus — atribut folder lokal dibersihkan (tidak dilacak Git).
  R1 tidak mengubah Android/dependensi.
- Review emulator Android (AVD Pixel_9_Pro, Android 17, 1280x2856) dengan APK debug di
  atas; screenshot di [docs/bukti/r1](bukti/r1/):
  1. Splash → Login: database `koswata.db` dibuat di perangkat, schema + seed sekali.
  2. `yoga@temukos.id` ditolak "Akun ini sedang dinonaktifkan. Hubungi admin Koswata."
  3. `rani@temukos.id` masuk ke shell pemilik lima menu; Profil membaca seed (pemilik,
     aktif, "Disetujui 26 Jul 2026" = hari ini WITA − 150 hari).
  4. Force-stop lalu buka ulang: sesi bertahan langsung ke Dashboard.
  5. Salinan DB dari perangkat setelah 4× buka aplikasi: user_version 1, users 13, kos 6,
     kamar 21, penghuni 12 (10 aktif), email duplikat 0 — seed tidak berulang.
  6. Logout berkonfirmasi lalu `alya@temukos.id` masuk ke shell pencari.
  Batas yang terlihat dan sesuai status paket lain: tab Dashboard/Kamar pemilik
  "Halaman belum tersedia" (B8/R2–R4), Beranda pencari error/retry karena adapter
  KosDao R2/R5 belum ada. Ini bukan klaim UI fitur bisnis selesai. HP fisik belum diuji.
- Dependensi terbuka: schema B1 pengajuan, B4 tagihan, B3 pembayaran, B6/B7 sewa
  lanjutan, A5 favorit/ulasan, A6 barang didaftarkan ke `AppSchema.current` saat PR
  masing-masing masuk main (versi naik + `since`). Trigger irisan reservasi = R5.

### 23 Desember 2026 — Rezya / R5 (ketersediaan kamar per periode)

- Branch `codex/rezya/r5-ketersediaan` **berantai R1 ← R7** (`7995428`), belum di main.
  Urutan integrasi: R7 → R1 → R5.
- `database/availability.dart` — satu aturan irisan untuk semua anggota:
  `Availability.predicate/args/validate/isFree/ensureIn/freeRoomIds` (periode
  `[mulai, selesai)`, reservasi = `diterima` tanpa penghuni, hunian aktif menahan
  sampai rencana keluar **disetujui** ≤ mulai dan mulai > hari ini WITA,
  `exceptRequest`/`exceptResident` untuk keputusan reservasi dan perpanjangan);
  status aktual `sqlVacantNow/sqlReserved/sqlRoomIsEmpty/statusColumns`,
  `ensureVacantNow` (check-in menunggu check-out aktual), `ensureRoomUnreserved`,
  `countRooms` (terisi > direservasi > kosong, tanpa duplikasi, per pemilik/kos)
  dan `holds` (jadwal yang menahan kamar).
- `database/availability_schema.dart`: trigger `guard_reservasi_insert/update`
  pada `pengajuan` (lapis kedua, akhir eksklusif), setara referensi v5.
- `pages/shared/ketersediaan_kamar.dart`: `KetersediaanKamar`, `roomStatusLabel`,
  `describeHolds` — status + penjelasan jadwal berbahasa Indonesia memakai komponen A2.
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **111 tes lulus** (93 sebelumnya + 18 R5: validasi periode,
  kamar kosong, hunian tanpa/dengan rencana keluar menunggu/disetujui, mulai hari
  ini menunggu check-out aktual, perpanjangan exceptResident + konflik reservasi,
  akhir eksklusif/berurutan, irisan sebagian/di dalam/menutupi/sama, exceptRequest,
  status non-reservasi tidak menahan, ensureIn/NotFound, trigger insert/update,
  ensureRoomUnreserved, freeRoomIds tanpa duplikasi, countRooms per pemilik,
  statusColumns → Kamar.fromMap, holds/penjelasan, widget).
- Tes memakai fixture DDL ringkas `pengajuan`/`sewa_lanjutan` yang meniru kontrak
  B1/B6 (hanya `test/availability/fixture.dart`) dan dipasang lewat `SchemaPlan`
  v2 + `since` — jalur yang sama dengan integrasi nanti. Runtime tidak memakai salinan.
- **Belum terhubung runtime**: tabel `pengajuan`/`sewa_lanjutan` milik Bima belum di main,
  sehingga part `AvailabilitySchema` belum didaftarkan ke `AppSchema.current` dan
  belum ada pemanggil produksi. Saat B1/B6 masuk: daftarkan PengajuanSchema →
  SewaLanjutanSchema → AvailabilitySchema (versi naik), B1/B2/B6 memanggil `ensureIn`,
  R2 memakai `freeRoomIds` untuk `KosDao.searchable/publicDetail`, R3 memakai
  `statusColumns` + `KetersediaanKamar`, B8 memakai `countRooms`.
- Tidak ada perubahan Android/dependensi/jalur runtime; APK dan review emulator tidak
  diulang untuk paket ini.

### 23 Desember 2026 — Rezya / R2 (pengelolaan kos)

- Branch `codex/rezya/r2-kelola-kos` **berantai R5 ← R1 ← R7** (`20c86a5`), belum di main.
- `database/kos_dao.dart`: `KosInput` (validasi R7 diulang di DAO, normalisasi WA),
  `KosDao.listListings/searchable/publicDetail` (kos publik = pemilik aktif +
  disetujui; kamar tersedia sekarang atau per periode lewat R5), `listOwned`
  (hitungan terisi/direservasi/kosong tanpa duplikasi), `getOwned/ownedIn`
  (scope pemilik, akses ID langsung ditolak), `roomsOwned`, `create/update`
  (foto lama dikembalikan untuk dibersihkan), `delete` + `deleteGuarded` (ditolak
  bila masih berkamar; favorit/ulasan ikut dihapus bila tabelnya ada), `photoUsage`.
  Registry `AppDatabase.instance.kos`.
- `database/kos_search_repository.dart`: adapter produksi `SearchRepository` A3 →
  `KosDao.searchable`, dipasang di `main()`. **Beranda/Cari pencari kini memuat kos
  dari SQLite** (sebelumnya error/retry).
- `DbTables` (R1, `schema.dart`): daftar tabel nyata dari `sqlite_master` saat open.
  Query R2/R5 memperlakukan tabel domain yang belum diintegrasikan (`pengajuan`,
  `sewa_lanjutan`, `ulasan`, `favorit`) sebagai tabel kosong, bukan error; setelah
  schema domain didaftarkan, query lengkap otomatis aktif (diuji dua mode).
- UI `pages/pemilik/`: `KosListPage` (statistik, cari, urut, kartu, ringkasan kamar,
  hapus berkonfirmasi), `KosFormPage` (foto galeri/kamera → `PhotoStorage`, tipe,
  WA, deskripsi, luas, wilayah Bali, alamat, `KosMapPicker` + koordinat manual,
  validasi inline, cegah simpan ganda), `KosMapPicker`. `utils/photo_storage.dart`
  **byte-identik** dengan versi A4 (merge add/add bersih, satu file).
- **Sementara:** tab Kamar pemilik memuat Daftar Kos sampai halaman Kamar R3 dibuat
  (referensi: Daftar Kos dibuka dari Dashboard B8/halaman Kamar). Tombol "Lihat
  kamar" referensi diganti "Ringkasan" sampai R3. Pin peta digambar lokal sampai
  `MapPin` A4 masuk main. Operasi admin kos = R6.
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **122 tes lulus** (111 + 11 R2: pencarian publik/urutan
  harga, periode/validasi, detail publik & pemilik pending/nonaktif, daftar milik
  sendiri + isolasi/role/nonaktif, create validasi/normalisasi/WITA/persisten,
  update + foto lama, delete guard/milik orang lain/sukses, adapter A3, schema
  lengkap dengan reservasi; widget: Daftar Kos pemilik + cari + form validasi,
  Beranda pencari dari SQLite).
- `flutter build apk --debug --no-pub` berhasil. Review emulator Pixel_9_Pro
  (Android 17), screenshot [docs/bukti/r2](bukti/r2/): Beranda pencari menampilkan
  4 kos seed (Kos Lumbung, 2 kamar kosong, Rp 900.000); Daftar Kos Rani 3 kos/9
  kamar/4 kosong; ringkasan + konfirmasi lalu hapus Kos Bukit Asri; Kos Teduh tombol
  hapus nonaktif "masih memiliki 5 kamar"; form tambah kos dengan peta OSM monokrom
  dan pin mengikuti koordinat manual; kos baru tersimpan dan tetap ada setelah
  restart. Salinan DB perangkat: WA `0812 9988 7766` → `081299887766`, tanggal
  2026-12-23, pemilik Rani. Pilih/ambil foto belum diuji di emulator (galeri kosong).
- Temuan lintas modul: `AndroidManifest.xml` utama belum memiliki izin INTERNET
  (hanya debug), sehingga peta OSM tidak termuat di build release. Perlu keputusan
  pemilik konfigurasi Android/A4; tidak diubah oleh R2.

### 23 Desember 2026 — Rezya / R3 (kamar dan aturan biaya)

- Branch `codex/rezya/r3-kamar-biaya` **berantai R2 ← R5 ← R1 ← R7** (`e175310`), belum di main.
- `database/kamar_dao.dart`: `KamarInput` (nomor/tipe, harga Rupiah > 0, deposit ≥ 0,
  listrik/air `termasuk/terpisah/konfirmasi`, fasilitas dari `Ref.roomFacilities`,
  validasi R7 diulang di DAO), `KamarDao.listForOwner({kosId})` (urut kos lalu nomor
  alami, status terhitung R5), `getOwned`, `create/update` (nomor unik per kos tanpa beda
  kapital/spasi, kos terkunci saat ubah), `delete` (ditolak bila pernah dihuni atau
  direservasi), `emptyRooms({includeKamarId})` untuk R4, `holdsOwned` (jadwal R5),
  `KamarDao.offerIn(txn, kamarId) → PenawaranKamar` (harga + `BiayaSewa` terkini untuk
  dibekukan B1/B6), `ownedKosOfRoom` untuk R4. Registry `AppDatabase.instance.kamar`.
  `KosDao.roomsOwned` R2 dihapus; ringkasan kos memakai `listForOwner(kosId:)`.
- UI `pages/pemilik/`: `KamarListPage` (pemilih kos, statistik, cari nomor/tipe dengan
  "AC" persis, filter Semua/Direservasi/Kosong/Terisi, reset, kartu kamar + deposit),
  `showRoomInfo` (harga, deposit, listrik/air, `KetersediaanKamar` R5, fasilitas, hapus
  dengan konfirmasi/guard), `KamarFormPage` (kos, nomor, tipe, harga + pratinjau Rupiah,
  deposit, listrik, air, fasilitas, catatan status otomatis; error nomor duplikat tampil
  di field), `owner_common.dart` (`KosPicker`, `kosFilterOptions`, `ownerBack`,
  `KosUnavailable`).
- Tab Kamar pemilik kini `KamarListPage(asTab: true)` sesuai referensi; Daftar Kos R2
  dibuka dari tombol "Daftar Kos" (sementara sampai Dashboard B8) dan kartu kos kembali
  memakai "Lihat kamar" seperti referensi.
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **132 tes lulus** (122 + 10 R3: daftar/urut alami/status/scope,
  nomor unik kapital-spasi + beda kos, validasi harga/deposit/utilitas/fasilitas, ubah
  tanpa mengubah snapshot `harga_sewa` hunian, hapus pernah dihuni/milik orang lain/sukses,
  emptyRooms + kamar saat ini, offerIn/NotFound/holds, urutan alami, kamar direservasi
  pada schema lengkap; widget: tab Kamar → filter → Daftar Kos → Lihat kamar → nomor
  duplikat ditolak di field → kamar A6 tersimpan).
- `flutter build apk --debug --no-pub` berhasil. Review emulator Pixel_9_Pro Android 17,
  screenshot [docs/bukti/r3](bukti/r3/): Daftar Kamar Rani (9 kamar, 4 kosong, 5 terisi,
  chip filter); rincian D2 dengan biaya, penjelasan "Ditempati Luh Sekar sejak 01 Sep
  2026…", hapus nonaktif; form kamar U1 di Kos Uji Emulator (Rp 950.000, deposit Rp
  300.000, listrik ditagih terpisah, AC/Wi-Fi/Kasur) tersimpan → 10 kamar; akun pencari
  Cari menampilkan "5 kos · 10 kamar tersedia" termasuk Kos Uji Emulator.
- Dependensi: B1/B6 memakai `KamarDao.offerIn` untuk snapshot; B8 Dashboard menjadi pintu
  Daftar Kos; label "Lihat Pengajuan Sewa" referensi pada kamar direservasi menunggu B1.

### 23 Desember 2026 — Rezya / R4 (penghuni dan check-out aktual)

- Branch `codex/rezya/r4-penghuni` **berantai R3 ← R2 ← R5 ← R1 ← R7** (`26b2bd6`), belum di main.
- `models/penghuni.dart`: `Penghuni` (+ harga berlaku, hitungan riwayat pembayaran/
  barang/tagihan/pengajuan/deposit, `hasHistory`, `historyParts`, `hasFixedContract`)
  dan `TenancyDetail`.
- `database/penghuni_dao.dart`: `PenghuniInput`; `PenghuniDao.listForOwner({kosId})`,
  `getOwned`, `ownedIn`, `forKos` (B3), `create` (kamar kosong aktual + tidak direservasi,
  snapshot `harga_sewa`/`deposit_wajib` dari `KamarDao.offerIn`, hunian bulanan tanpa
  akhir kontrak), `update` (pindah kamar hanya ke kamar kosong di kos sama; hunian
  berkontrak terkunci kamar/tanggal check-in; riwayat keluar hanya data pribadi;
  pengajuan kelanjutan terbuka mengunci perubahan struktural), `checkout` +
  **`checkoutIn(txn, actorId, id, tanggalKeluar)`** bersama (tanggal keluar aktual
  divalidasi, pengajuan keluar terbuka → `selesai` + `keluar_aktual`, perpanjangan
  menunggu → `dibatalkan`, lalu `checkoutHooks` domain lain di transaksi yang sama),
  `delete` (ditolak bila ada riwayat), `linkableSeekers` (penautan akun pencari aktif
  tanpa hunian aktif/reservasi), `activeTenancy`, `tenancyDetail`. Registry
  `AppDatabase.instance.penghuni`. Tabel domain lain dibaca lewat `DbTables`.
- UI `pages/pemilik/`: `PenghuniListPage` (pemilih kos, ringkasan aktif/keluar, cari,
  filter Aktif/Sudah Keluar, kartu dengan harga/akhir kontrak/akun, Penghuni Keluar
  via sheet tanggal, hapus terjaga dengan penjelasan riwayat) dan `PenghuniFormPage`
  (data pribadi, tanggal masuk, kos, kamar kosong/saat ini, tautan akun). Tab Penghuni
  pemilik terpasang di `main()`.
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **146 tes lulus** (132 + 14 R4: daftar/harga/scope, tambah ke
  kamar terisi ditolak + snapshot, validasi input & penautan akun, pindah kamar,
  kontrak terkunci, riwayat keluar, check-out tanggal/kamar kosong/akun bisa ditaut ulang,
  `checkoutIn` di transaksi pemanggil + hook + rollback, hapus dengan deposit,
  relasi aktif; schema lengkap: check-out menutup pengajuan keluar/membatalkan
  perpanjangan, pengajuan terbuka mengunci perubahan, kamar/akun reservasi ditolak;
  widget: ringkasan, filter, check-out via sheet, validasi form). Fixture tes
  `sewa_lanjutan` dilengkapi kolom kontrak `alasan/diputuskan_pada/keluar_aktual`.
- `flutter build apk --debug --no-pub` berhasil. Review emulator Pixel_9_Pro Android 17,
  screenshot [docs/bukti/r4](bukti/r4/): Daftar Penghuni Rani (5 aktif, 1 keluar);
  tambah Nadia ke Kamar U1 Kos Uji Emulator dengan akun Nadia (pilihan akun tidak memuat
  Alya/Gede yang sudah aktif, Yoga nonaktif, pemilik/admin) → 6 aktif; check-out Nadia
  lewat sheet → Sudah Keluar 2 dengan tanggal keluar 23 Des 2026.
- Catatan UI lintas modul: setelah sheet `SelectField` A2 ditutup, fokus kembali ke
  kolom teks terakhir sehingga keyboard muncul lagi (perilaku pemulihan fokus Flutter).
- Dependensi: B4 mendaftarkan `PenghuniDao.checkoutHooks` untuk
  `JadwalTagihan.dihapusSaatCheckout`; B7 `confirmCheckout` memanggil `checkoutIn` di
  transaksinya; B2 check-in membuat baris penghuni berkontrak sendiri; B8/A6 memakai
  `activeTenancy/tenancyDetail`. Tombol "Lihat pengajuan sewa" dan "Perpanjangan &
  pengajuan keluar" referensi menunggu halaman B1/B6–B7.

### 23 Desember 2026 — Rezya / R6 (admin: dashboard, verifikasi, kelola kos)

- Branch `codex/rezya/r6-admin` **berantai R4 ← R3 ← R2 ← R5 ← R1 ← R7** (`c0ff3da`), belum di main.
- `database/admin_dao.dart` (dipisah dari `UserDao` A1/A8 sesuai pembagian):
  `AdminDao.stats` (akun per role, aktif, kos, pemilik disetujui/pending),
  `owners` (pemilik + jumlah kos), `decideOwner` (hanya pending; setuju/tolak +
  catatan ≤ 240, tanggal WITA, status aktif tidak berubah), `listKos` (pemilik,
  kamar total/kosong R5, rating bila tabel ulasan ada, status tampil), `deleteKos`
  (guard kamar `KosDao.deleteGuarded` R2). Registry `AppDatabase.instance.admin`.
  Model `lib/models/admin.dart` (`AdminStats`, `AdminKos` + `visible/visibilityReason`).
- UI `pages/admin/`: `AdminDashboardPage`, `VerifikasiPage` (ringkasan, cari, filter
  Menunggu/Disetujui/Ditolak, detail, keputusan dengan sheet konfirmasi dan catatan,
  cegah kirim ganda), `KelolaKosPage` (statistik, cari, filter wilayah, status tampil,
  detail, hapus terjaga). Tab Dashboard/Verifikasi/Kos admin dipasang di `main()`;
  tab User tetap A8.
- Moderasi ulasan A5: `KelolaKosPage(moderateReviews: ...)` adalah titik pasang;
  tombol "Kelola ulasan" hanya muncul bila A5 memasok komponennya (A5 belum di main).
- Validasi: `flutter analyze --no-pub --fatal-infos` **No issues found**;
  `flutter test --no-pub` **153 tes lulus** (146 + 7 R6: statistik dan guard aktor,
  daftar pemilik, persetujuan membuat Kos Pesisir tampil di pencarian/detail publik
  dan tidak bisa diulang, penolakan dengan catatan + validasi target/aktor + pemilik
  ditolak tetap bisa login, status tampil per alasan termasuk pemilik nonaktif,
  hapus kos admin terjaga; widget: dashboard → setujui Kadek → antrean kosong →
  Kelola Kos menunjukkan "Tampil di pencarian", tanpa tombol moderasi saat A5 absen).
- `flutter build apk --debug --no-pub` berhasil. Review emulator Pixel_9_Pro Android 17,
  screenshot [docs/bukti/r6](bukti/r6/): dashboard admin (13 akun: 8/4/1, 6 kos, 2
  terverifikasi, 1 menunggu); detail pengajuan Kadek → Setujui → antrean kosong;
  Kelola Kos: Kos Pesisir "Tampil di pencarian"; akun pencari: "6 kos · 12 kamar
  tersedia" termasuk Kos Pesisir (Rp 800.000).
- Dependensi: A5 memasang moderasi ulasan via `moderateReviews`; A8 mengisi tab User;
  statistik/verifikasi tidak menyentuh `user_dao.dart`.

### 23 Desember 2026 — Saya / perbaikan review R3, R4, R7

- Branch `codex/saya/r3-r4-perbaikan-review`, berantai `codex/rezya/r6-admin` (`8c50dab`),
  dikerjakan atas permintaan pengguna. Branch Rezya tidak diubah.
- R4: tarif/deposit mengikuti kamar baru saat pindah, irisan tanggal masuk dengan penghuni
  lain ditolak, penautan akun lewat email lengkap. R3: hapus kamar ditolak selama ada
  pengajuan menunggu. R7: nomor HP wajib berawalan 08 atau 62.
- Validasi: analyze bersih, 157 tes lulus (153 + 4), APK debug berhasil. Belum direview di
  HP/emulator karena tidak ada perangkat terhubung.
- Dependensi: B4 mendaftarkan `PenghuniDao.roomMoveHooks`; penyesuaian tagihan saat tanggal
  masuk dikoreksi menunggu B4.
