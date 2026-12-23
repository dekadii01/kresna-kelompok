# Ringkasan PR — Paket Rezya (R1–R7) dan konfigurasi Android

23 Desember 2026 · Rezya (GitHub `Zyaasat`) · Repository `dekadii01/kresna-kelompok`

Ketujuh branch paket (PR 1–7) **berantai**. Buka PR dengan base sesuai tabel agar diff tiap
PR hanya berisi paketnya sendiri, lalu review dan merge berurutan. Setelah satu PR masuk
`main`, ubah base PR berikutnya ke `main` (GitHub menyesuaikan diff otomatis). Gunakan merge
commit (bukan squash) agar author dan riwayat tetap utuh.

PR 8 (konfigurasi Android) **berdiri sendiri** dari `main` dan boleh di-merge kapan saja;
sudah dicek tanpa konflik terhadap rantai R6 dan branch A4.

| Urutan | PR | Paket | Head → Base | Commit | Reviewer |
| --- | --- | --- | --- | --- | --- |
| 1 | [#16](https://github.com/dekadii01/kresna-kelompok/pull/16) | R7 Waktu, validator, exception | `codex/rezya/r7-validasi-waktu` → `main` | `34f5e98` | Saya |
| 2 | [#17](https://github.com/dekadii01/kresna-kelompok/pull/17) | R1 Database, schema, seed | `codex/rezya/r1-database-seed` → `codex/rezya/r7-validasi-waktu` | `737a758`, `07e13f7`, `7995428` | Saya |
| 3 | [#18](https://github.com/dekadii01/kresna-kelompok/pull/18) | R5 Ketersediaan periode | `codex/rezya/r5-ketersediaan` → `codex/rezya/r1-database-seed` | `20c86a5` | Saya + Bima |
| 4 | [#19](https://github.com/dekadii01/kresna-kelompok/pull/19) | R2 Kelola kos | `codex/rezya/r2-kelola-kos` → `codex/rezya/r5-ketersediaan` | `e175310` | Saya |
| 5 | [#20](https://github.com/dekadii01/kresna-kelompok/pull/20) | R3 Kamar dan biaya | `codex/rezya/r3-kamar-biaya` → `codex/rezya/r2-kelola-kos` | `26b2bd6` | Saya + Bima |
| 6 | [#21](https://github.com/dekadii01/kresna-kelompok/pull/21) | R4 Penghuni dan check-out | `codex/rezya/r4-penghuni` → `codex/rezya/r3-kamar-biaya` | `c0ff3da` | Saya + Bima |
| 7 | [#22](https://github.com/dekadii01/kresna-kelompok/pull/22) | R6 Admin | `codex/rezya/r6-admin` → `codex/rezya/r4-penghuni` | `53e54ac` | Saya |
| 8 (bebas) | [#23](https://github.com/dekadii01/kresna-kelompok/pull/23) | Izin INTERNET + queries url_launcher | `codex/rezya/izin-internet` → `main` | `86acd6c`, `1e104f6` | Saya |

Cara uji umum (dari folder `flutter_app/`, Flutter 3.47.2):

```text
flutter pub get
flutter analyze --no-pub --fatal-infos
flutter test --no-pub
flutter build apk --debug --no-pub
```

Jika build Windows gagal `Unable to establish loopback connection`, set
`JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\jtmp`. Clone di path non-ASCII bisa membuat
analyzer crash; gunakan path ASCII.

Di bawah ini, teks di dalam setiap blok siap ditempel sebagai deskripsi PR.

---

## PR 1 — R7 · [#16](https://github.com/dekadii01/kresna-kelompok/pull/16)

**Judul:** `feat(validasi): Clock WITA, validator dan exception bersama (R7)`

````markdown
## Ringkasan
Paket **R7** (Rezya): utilitas bersama yang dipakai form dan DAO semua anggota.

- `lib/utils/clock.dart` — `Clock` WITA (UTC+8 dari jam UTC, bukan zona perangkat): `today`, `currentMonth`, `addMonths` (akhir eksklusif, 31 Jan + 1 bulan = akhir Feb), `dayOffset`, `monthOffset`, `daysBetween`, parsing ketat tanggal/bulan. `WitaCalendar` = satu-satunya adapter kontrak kalender bersama (`today/addDays/addMonths/isDate`, kesepakatan 16 Des).
- `lib/utils/validators.dart` — `Ref` (wilayah Bali, tipe kos, fasilitas, utilitas, batas Rupiah/durasi/koordinat) dan `V` (tanggal, tanggal mulai ≤ 90 hari, durasi 1–12, bulan, Rupiah > 0 dan ≥ 0, telepon 10–14 digit, titik Bali, teks, rating). Nama/email/password mendelegasikan `AuthRules` A1.
- `lib/database/app_exception.dart` — `DataException`, `AccessDenied`, `SessionInvalid`, `NotFound`, `friendlyDbError` (UNIQUE/FK/CHECK/NOT NULL), `errorMessage` untuk UI.
- `main()` memasang `WitaCalendar` pada pencarian A3.

## Validasi
- `flutter analyze --no-pub --fatal-infos`: No issues found
- `flutter test --no-pub`: 75 tes lulus (53 baseline + 22 R7: batas hari WITA, akhir bulan/kabisat, parsing ketat, adapter A3, nominal/telepon/koordinat, pesan constraint SQLite nyata)
- Tidak ada perubahan UI/Android/dependensi.

## Catatan review
- Fokus: aturan `addMonths` dan batas WITA (`test/shared/clock_test.dart`).
- Setelah B1 masuk main, tambahkan `implements KalenderSewa` pada `WitaCalendar` (satu baris).
- Rincian: `docs/HANDOFF_R7.md`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 2 — R1 · [#17](https://github.com/dekadii01/kresna-kelompok/pull/17)

**Judul:** `feat(database): AppDatabase, schema inti dan seed sekali (R1)`

````markdown
## Ringkasan
Paket **R1** (Rezya), berantai dari R7. Database SQLite bersama yang membuat aplikasi benar-benar bisa login.

- `lib/database/app_database.dart` — `AppDatabase.open/instance/isOpen/close`, satu file `koswata.db`, FK aktif, open bersamaan digabung, gagal open bisa di-retry dari Splash A1, downgrade ditolak tanpa menghapus data; registry `users` (UserDao A1) dan `requireActor(executor, actorId, {roles})` untuk semua DAO (berfungsi di dalam transaksi).
- `lib/database/schema.dart` — `SchemaPart(name, statements, since)` + `SchemaPlan`; onCreate menjalankan semua part lalu seed, onUpgrade hanya part baru. `AppSchema.current` v1 = users (A1) + kos/kamar/penghuni (R1).
- `lib/database/core_schema.dart` — `kos`, `kamar` (harga, deposit, listrik/air), `penghuni` (akhir_sewa, kontrak_mulai, tagihan_mulai, harga_sewa, kolom deposit B5) setara v5; CHECK wilayah/titik Bali/WA/tanggal/nominal, nomor kamar unik per kos tanpa beda kapital, satu hunian aktif per kamar/akun.
- `lib/database/seed_data.dart` — seed demo **sekali** (13 akun, 6 kos, 21 kamar, 12 hunian), tanggal relatif WITA, password hash+salt, `SeedRefs` untuk seed domain berikutnya.
- Model dasar `Kos`, `Kamar`, `BiayaSewa`, `Penghuni`.
- `main()` membuka AppDatabase untuk auth/sesi. Akun demo (password `temukos123`): `admin@`, `rani@`, `kadek@` (pending), `alya@` (penghuni), `yoga@` (nonaktif) `temukos.id`.

## Validasi
- Analyze bersih; `flutter test`: 93 tes lulus (+18 R1: schema/FK/versi, retry, upgrade tanpa seed ulang, seed sekali setelah restart/penghapusan, login demo, requireActor, nomor kamar unik, hunian ganda, guard hapus, CHECK, deposit)
- APK debug berhasil
- Emulator Pixel_9_Pro (Android 17): splash → login, akun nonaktif ditolak, login pemilik/pencari, sesi bertahan setelah restart, DB perangkat setelah 4× buka = jumlah seed (`docs/bukti/r1/`)

## Catatan review
- Tabel domain lain (B1/B3/B4/B6/B7, A5/A6) didaftarkan ke `AppSchema.current` saat PR-nya masuk main (versi naik + `since`).
- Rincian dan akun demo lengkap: `docs/HANDOFF_R1.md`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 3 — R5 · [#18](https://github.com/dekadii01/kresna-kelompok/pull/18)

**Judul:** `feat(ketersediaan): mesin ketersediaan kamar per periode (R5)`

````markdown
## Ringkasan
Paket **R5** (Rezya), berantai dari R1. Satu aturan irisan periode untuk pencarian, pengajuan, check-in, perpanjangan dan rencana keluar.

- `lib/database/availability.dart` — `Availability.predicate/args/validate/isFree/ensureIn/freeRoomIds`:
  - periode `[mulai, selesai)` (akhir eksklusif, reservasi berurutan boleh);
  - reservasi = `pengajuan` `diterima` tanpa penghuni; menunggu/ditolak/dibatalkan/tidak datang tidak menahan;
  - hunian aktif menahan kamar sampai rencana keluar **disetujui** ≤ mulai dan mulai > hari ini WITA;
  - `exceptRequest` (keputusan reservasi) dan `exceptResident` (perpanjangan).
  Ditambah `ensureVacantNow` (check-in menunggu check-out aktual), `ensureRoomUnreserved`, `statusColumns`, `countRooms` (terisi > direservasi > kosong, tanpa duplikasi), `holds`.
- `lib/database/availability_schema.dart` — trigger `guard_reservasi_insert/update` pada `pengajuan` (lapis kedua).
- `lib/pages/shared/ketersediaan_kamar.dart` — widget penjelasan status/jadwal kamar.

## Validasi
- Analyze bersih; `flutter test`: 111 tes lulus (+18 R5: irisan sebagian/di dalam/menutupi, berurutan, rencana keluar menunggu vs disetujui, mulai hari ini, perpanjangan, trigger, hitungan tanpa duplikasi, widget)
- Tes memakai fixture DDL ringkas `pengajuan`/`sewa_lanjutan` sesuai kontrak B1/B6, dipasang lewat `SchemaPlan` (runtime tidak memakai salinan ini).

## Catatan review
- **Bima:** mohon cek kontrak `ensureIn(txn, kamarId, start, end, {exceptRequest, exceptResident})` untuk B1 create/accept, B2 checkIn, B6 requestRenewal/decide.
- Trigger didaftarkan R1 setelah `PengajuanSchema` masuk main. Rincian: `docs/HANDOFF_R5.md`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 4 — R2 · [#19](https://github.com/dekadii01/kresna-kelompok/pull/19)

**Judul:** `feat(kos): pengelolaan kos dan data pencarian SQLite (R2)`

````markdown
## Ringkasan
Paket **R2** (Rezya), berantai dari R5. **Beranda/Cari pencari kini memuat kos nyata dari SQLite.**

- `lib/database/kos_dao.dart` — `KosInput` (validasi R7 diulang di DAO, normalisasi WA); `searchable/listListings/publicDetail` (publik = pemilik aktif + disetujui, kamar tersedia sekarang atau per periode R5); `listOwned` (hitungan kamar); `getOwned/ownedIn` (scope pemilik); `create/update/delete` (hapus ditolak bila masih berkamar; favorit/ulasan ikut dihapus bila tabelnya ada); `deleteGuarded` untuk R6.
- `lib/database/kos_search_repository.dart` — adapter `SearchRepository` A3 → KosDao, dipasang di `main()`.
- `DbTables` (R1) — tabel domain yang belum diintegrasikan diperlakukan kosong, bukan error; query lengkap otomatis aktif setelah didaftarkan.
- UI `pages/pemilik/`: Daftar Kos (statistik, cari, urut, ringkasan kamar, hapus berkonfirmasi), form kos (foto galeri/kamera → `PhotoStorage`, tipe, WA, deskripsi, luas, wilayah Bali, alamat, pemilih titik peta + koordinat manual), `KosMapPicker`.
- `lib/utils/photo_storage.dart` **byte-identik** dengan branch A4 (merge add/add bersih).

## Validasi
- Analyze bersih; `flutter test`: 122 tes lulus (+11 R2, termasuk mode tanpa/dengan tabel B1)
- APK debug berhasil
- Emulator: Beranda 4 kos seed; Daftar Kos Rani; hapus kos tanpa kamar; guard kos berkamar; tambah kos dengan peta OSM, tersimpan setelah restart, WA ternormalisasi (`docs/bukti/r2/`)

## Catatan review
- Pin peta digambar lokal sampai `MapPin` A4 masuk main; detail kos (tap kartu) menunggu A4.
- Manifest utama belum punya izin INTERNET → peta tidak termuat di build release (perlu keputusan kelompok).
- Rincian: `docs/HANDOFF_R2.md`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 5 — R3 · [#20](https://github.com/dekadii01/kresna-kelompok/pull/20)

**Judul:** `feat(kamar): kamar dan aturan biaya (R3)`

````markdown
## Ringkasan
Paket **R3** (Rezya), berantai dari R2. Tab **Kamar** pemilik sesuai referensi.

- `lib/database/kamar_dao.dart` — `KamarInput` (harga > 0, deposit ≥ 0, listrik/air, fasilitas valid); `listForOwner({kosId})` (urut nomor alami, status terhitung R5); `create/update` (nomor unik per kos tanpa beda kapital/spasi, kos terkunci saat ubah); `delete` (ditolak bila pernah dihuni atau direservasi); `emptyRooms` untuk R4; `holdsOwned`; **`offerIn(txn, kamarId)`** = harga + biaya terkini untuk dibekukan B1/B6; `ownedKosOfRoom` untuk R4.
- UI: Daftar Kamar (pemilih kos, statistik, cari, filter Semua/Direservasi/Kosong/Terisi), rincian kamar (biaya + jadwal R5 + hapus terjaga), form kamar (error nomor duplikat di field). `owner_common.dart`: `KosPicker`, `kosFilterOptions`, `ownerBack`, `KosUnavailable`.
- Tab Kamar = `KamarListPage(asTab: true)`; kartu kos kembali memakai "Lihat kamar". `KosDao.roomsOwned` R2 diganti KamarDao.

## Validasi
- Analyze bersih; `flutter test`: 132 tes lulus (+10 R3, termasuk harga kamar baru tidak mengubah `harga_sewa` hunian lama)
- APK debug berhasil
- Emulator: Daftar Kamar Rani, rincian kamar terisi, tambah kamar U1 lalu kos muncul di Cari pencari (`docs/bukti/r3/`)

## Catatan review
- **Bima:** pemakaian `KamarDao.offerIn` untuk `SnapshotSewa` (contoh di `docs/HANDOFF_R3.md`).
- Tombol "Daftar Kos" di tab Kamar = pintu sementara sampai Dashboard B8.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 6 — R4 · [#21](https://github.com/dekadii01/kresna-kelompok/pull/21)

**Judul:** `feat(penghuni): penghuni dan check-out aktual bersama (R4)`

````markdown
## Ringkasan
Paket **R4** (Rezya), berantai dari R3. Tab **Penghuni** pemilik dan proses check-out bersama.

- `lib/database/penghuni_dao.dart`:
  - `create` ke kamar kosong aktual + tidak direservasi; snapshot `harga_sewa`/`deposit_wajib` dari `offerIn`; hunian manual = bulanan.
  - `update`: pindah kamar hanya ke kamar kosong di kos sama; hunian berkontrak terkunci (kamar + tanggal check-in); riwayat keluar hanya data pribadi; pengajuan kelanjutan terbuka mengunci perubahan struktural.
  - **`checkoutIn(txn, actorId, penghuniId, tanggalKeluar)`** tanpa transaksi bersarang: validasi tanggal, `tanggal_keluar`, pengajuan keluar terbuka → `selesai` + `keluar_aktual`, perpanjangan menunggu → `dibatalkan`, lalu `checkoutHooks` domain lain; gagal = rollback.
  - `delete` hanya tanpa riwayat (pembayaran, barang, tagihan, pengajuan, deposit); `linkableSeekers`; `activeTenancy/tenancyDetail` untuk B8/A6; `forKos` untuk B3.
- Model `Penghuni` (+ harga berlaku, riwayat) dan `TenancyDetail`.
- UI Daftar Penghuni (ringkasan, filter Aktif/Sudah Keluar, Penghuni Keluar via sheet tanggal, hapus terjaga) dan form penghuni.

## Validasi
- Analyze bersih; `flutter test`: 146 tes lulus (+14 R4, termasuk `checkoutIn` di transaksi pemanggil + hook + rollback)
- APK debug berhasil
- Emulator: tambah penghuni + tautan akun (akun yang tidak sah tidak muncul), check-out ke Sudah Keluar (`docs/bukti/r4/`)

## Catatan review
- **Bima (wajib):** B4 mendaftarkan `PenghuniDao.checkoutHooks` untuk penyelarasan tagihan; B7 `confirmCheckout` memanggil `checkoutIn` di transaksinya. Contoh di `docs/HANDOFF_R4.md`.
- `linkableSeekers` ditempatkan di PenghuniDao agar tidak mengubah `user_dao.dart` A1/A8.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 7 — R6 · [#22](https://github.com/dekadii01/kresna-kelompok/pull/22)

**Judul:** `feat(admin): dashboard, verifikasi pemilik dan kelola kos (R6)`

````markdown
## Ringkasan
Paket **R6** (Rezya), berantai dari R4. Tab Dashboard, Verifikasi dan Kos Super Admin.

- `lib/database/admin_dao.dart` (terpisah dari `UserDao` A1/A8): `stats`, `owners`, `decideOwner` (hanya pending, catatan ≤ 240, tanggal WITA, status aktif tidak berubah), `listKos` (status tampil + alasan), `deleteKos` (guard kamar R2). Model `AdminStats`, `AdminKos`.
- **Verifikasi langsung mengubah visibilitas:** pemilik disetujui → kosnya tampil di pencarian/detail publik.
- UI: Dashboard admin, Verifikasi Pemilik (cari, filter, detail, keputusan berkonfirmasi, cegah kirim ganda), Kelola Kos (cari, filter wilayah, status tampil, detail, hapus terjaga).
- Moderasi ulasan A5: titik pasang `KelolaKosPage(moderateReviews: ...)`; tombol hanya tampil bila A5 memasoknya.

## Validasi
- Analyze bersih; `flutter test`: 153 tes lulus (+7 R6)
- APK debug berhasil
- Emulator: dashboard 13 akun/6 kos/1 menunggu, setujui Kadek → antrean kosong → Kos Pesisir "Tampil di pencarian" → pencari melihat 6 kos (`docs/bukti/r6/`)

## Catatan review
- Tab User tetap A8. A5 memasang moderasi ulasan (contoh di `docs/HANDOFF_R6.md`).

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## PR 8 — Konfigurasi Android (berdiri sendiri) · [#23](https://github.com/dekadii01/kresna-kelompok/pull/23)

**Judul:** `fix(android): izin INTERNET dan queries url_launcher`

**Head → Base:** `codex/rezya/izin-internet` → `main`

````markdown
## Ringkasan
Konfigurasi Android untuk fitur yang memakai jaringan dan aplikasi eksternal:
- `android.permission.INTERNET` di manifest utama — tile peta OpenStreetMap (form kos R2, detail A4) dan foto fallback termuat di build release, bukan hanya debug/profile.
- `<queries>` `ACTION_VIEW` skema `https` untuk `url_launcher` (package visibility Android 11+) — tombol WhatsApp `https://wa.me/...` dan Maps `https://www.google.com/maps/...` di detail kos A4.

Tidak ada perubahan Dart; data bisnis tetap SQLite lokal.

## Validasi
- `flutter build apk --release --no-pub` berhasil (52,7 MB)
- `aapt dump permissions` → `android.permission.INTERNET`
- `aapt dump xmltree … AndroidManifest.xml` → queries memuat `PROCESS_TEXT` dan `VIEW` + `https`
- Tidak konflik dengan rantai `codex/rezya/r*` maupun `codex/saya/a4-detail-peta-kontak`
- Uji tombol WhatsApp/Maps di perangkat menunggu A4 masuk main

## Catatan review
- Build debug tidak membuktikan perubahan ini karena manifest debug sudah memiliki INTERNET; bukti memakai APK release.
- Hanya skema `https` yang ditambahkan karena A4 menolak skema lain (`tel:`, `geo:` tidak dipakai).

🤖 Generated with [Claude Code](https://claude.com/claude-code)
````

---

## Setelah semua merge

1. Integrasikan schema domain Bima/Saya ke `AppSchema.current` (urutan FK di `docs/HANDOFF_R1.md`) beserta trigger R5.
2. B4 mendaftarkan hook tagihan ke `checkoutIn`; B1/B2/B6 memanggil `Availability.ensureIn` dan `KamarDao.offerIn`.
3. A4 memasang `detailBuilder` dan `MapPin`; A5 memasang moderasi ulasan; A8 mengisi tab User.
4. Setelah PR 8 dan A4 masuk main, uji tombol WhatsApp/Maps dan peta di APK release pada perangkat.
