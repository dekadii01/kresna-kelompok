# Kontrak Modul dan Urutan Dependensi

Dokumen ini adalah kesepakatan integrasi awal, bukan implementasi fitur. Detail bentuk data/aturan diambil dari `referensi/koswata/flutter_app/lib/` dan revisi terbaru README referensi. Perubahan kontrak lintas anggota harus disepakati dan dicatat sebelum digunakan.

## Identitas, tipe dan sumber data

| Data | Aturan |
| --- | --- |
| Role | `pencari`, `pemilik`, `admin`; penghuni adalah relasi aktif akun pencari, bukan role keempat. |
| Aktif akun | `aktif` / `nonaktif`; terpisah dari verifikasi pemilik. |
| Verifikasi | `pending` / `approved` / `rejected`; non-pemilik tidak diberi status verifikasi pemilik. |
| ID | Integer stabil dari SQLite; jangan memakai nama/nomor kamar sebagai foreign key. |
| Tanggal | Teks `YYYY-MM-DD`, periode pembayaran `YYYY-MM`; semua mengikuti WITA. |
| Uang | Integer Rupiah. Harga, deposit dan aturan utilitas disalin sebagai snapshot pada kesepakatan terkait. |
| Akhir sewa | Eksklusif; tanggal tersebut menjadi batas check-out. Ulang bulan memakai helper bersama. |
| Utilitas | `termasuk`, `terpisah`, `konfirmasi`; utilitas variabel tidak masuk total sewa dasar. |
| Penyimpanan | SQLite untuk bisnis; preferences hanya sesi/preferensi kecil. Tidak ada database pencarian kedua. |

Referensi schema akhir ada pada `referensi/koswata/flutter_app/lib/database/db_helper.dart`. Target baru boleh membuat schema final langsung, tanpa mengulang migrasi v1–v5. R1 mengintegrasikan DDL seluruh domain; Bima tetap menulis DAO/model/transaksi domain miliknya pada commit sendiri.

## Batas file dan API

| Penanggung jawab | API/komponen bersama yang disediakan | Pemakai |
| --- | --- | --- |
| Saya / A2 | `AppColors`, helper tipografi `T`, tema, gutter, tombol/field/sheet, loading/error/empty state, ikon, `DataLoader` | Semua UI |
| Saya / A1–A2 | `AppUser`, `Role`, `AppState`, `AppScope.read/of`, `bump()`, status sesi dan routing | Semua halaman/DAO berotorisasi |
| Rezya / R7 | `Clock.today/currentMonth/addMonths`, validator bersama, exception domain/database | Form dan aturan data semua anggota |
| Rezya / R1 | `AppDatabase.open/instance/isOpen`, FK/constraint/seed, registrasi DAO, `requireActor(...)` dengan `DatabaseExecutor` | Seluruh domain |
| Rezya / R2–R3 | `Kos`, `Kamar`, `BiayaSewa`, `KosListing`; `KosDao.searchable(start, end)`, `publicDetail(id, start, end)`, operasi owned kos/kamar | UI pencari dan reservasi |
| Rezya / R4 | `Penghuni`, `TenancyDetail`; `activeTenancy`, `tenancyDetail`, `getOwned`, `checkoutIn(txn, actorId, id, actualDate)` | Kos Saya, barang, check-in/check-out, keuangan |
| Rezya / R5 | `Availability.validate/ensureIn`, pemeriksaan irisan dan args query; pengecualian ID reservasi/penghuni sesuai referensi | Pencarian, reservasi, perpanjangan |
| Bima / B1–B2 | `Pengajuan`, status/input pengajuan, `create`, `mine`, `listForOwner`, `accept`, `checkIn`, `cancel`, `cancelByOwner` | Detail kos, Kos Saya, dashboard pemilik |
| Bima / B3–B5 | Model/DAO pembayaran, tagihan, deposit; list sesuai aktor/kos/periode dan mutasi berotorisasi | Halaman bersama dan dashboard |
| Bima / B6–B7 | Pengajuan perpanjangan/keluar, status, penawaran harga/periode, `requestRenewal`, `requestExit`, `decide`, `cancel`, `confirmCheckout` | Kelanjutan Sewa dan hunian |

Nama dan parameter lengkap mengikuti referensi. Jika perlu merapikan pemisahan file, pertahankan perilaku dan dokumentasikan perubahan signature. Jangan mengimpor implementasi langsung dari folder referensi atau menggandakan logic lintas DAO agar cepat compile.

## Kontrak B1 yang sudah tersedia (branch `codex/bima/b1-reservasi`)

Dicatat 10 Desember 2026 oleh Bima. Belum di `main`; signature dapat dipakai untuk merancang UI/DAO.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `PengajuanStatus.menunggu/diterima/ditolak/dibatalkan` (+ turunan `check_in`, `tidak_datang`), `label`, `derive`, `isOpen` | `lib/models/pengajuan.dart` | Kolom `status` hanya menyimpan empat nilai; check-in = `diterima` + `penghuni_id`, tidak datang = `tidak_datang = 1`. |
| `SnapshotSewa(hargaBulanan, deposit, listrik, air)`, `sewaDasar`, `totalAwal`, `Utilitas` | `lib/models/pengajuan.dart` | Snapshot pada baris `pengajuan` (`harga_sewa`, `deposit`, `listrik`, `air`). R3 cukup menyediakan nilai kamar terkini; B1 membandingkan dan membekukannya. |
| `Pengajuan.fromMap`, `cekBolehDiterima/Ditolak/DibatalkanPencari` | `lib/models/pengajuan.dart` | Kolom gabungan opsional: `kos_id`, `kos_nama`, `kamar_nomor`, `user_email`, `kamar_terisi`. |
| `PengajuanInput(nama, noHp, asal, rencanaMasuk, durasiBulan, catatan, biayaDilihat)`, `errors/firstError`, `akhirSewa`, `toRow`, `cekPengajuanTerbuka` | `lib/models/pengajuan_input.dart` | A4 meneruskan kamar, tanggal masuk, durasi dan `SnapshotSewa` yang ditampilkan ke form. |
| `KalenderSewa` (`today`, `addDays`, `addMonths`, `isDate`) | `lib/models/kalender_sewa.dart` | Kontrak sementara; implementasi produksi = adapter ke `Clock` R7, bukan aturan tanggal kedua. |
| `PengajuanSchema.statements` | `lib/database/pengajuan_schema.dart` | R1 menjalankannya setelah `users`, `kamar`, `penghuni`. Trigger irisan reservasi tetap milik R5. |
| `PengajuanRepository` | `lib/database/pengajuan_repository.dart` | Signature `create/mine/cancel/listForOwner/pendingCount/accept/reject`; `checkIn`/`cancelByOwner` menyusul di B2. `cancel` mewajibkan alasan. |

## Kontrak B4 yang sudah tersedia (branch `codex/bima/b4-tagihan`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B1; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `Tagihan` (`sisa`, `isLunas`, `penghuniAktif`, `statusPada(today)`, `cekTotalPembayaran`), `TagihanStatus` | `lib/models/tagihan.dart` | Status tidak disimpan. Kolom gabungan: `dibayar`, `pembayaran_id`, `nama`, `kos_id`, `kos_nama`, `tanggal_keluar`. B3 memakai `cekTotalPembayaran` sebelum menyimpan total pembayaran. |
| `RingkasanTagihan.untukKos/belumLunas/totalSisa/belumBayar` | `lib/models/tagihan.dart` | Dashboard pemilik (B8) dan Belum Bayar memakai perhitungan yang sama. |
| `JadwalTagihan.kontrak/bulanan/cekBentrok/dihapusSaatCheckout`, `PeriodeTagihan.toRow` | `lib/models/jadwal_tagihan.dart` | B2/B6 memanggil `kontrak` di dalam transaksinya; `checkoutIn` R4 memakai `dihapusSaatCheckout` untuk menyelaraskan tagihan tanpa menghapus yang sudah dibayar. |
| `TagihanSchema.statements` | `lib/database/tagihan_schema.dart` | R1 menjalankannya setelah `penghuni`. `penghuni` tidak dapat dihapus selama punya tagihan (`ON DELETE RESTRICT`). |
| `TagihanRepository.list/belumBayar` | `lib/database/tagihan_repository.dart` | `belumBayar` mengembalikan `List<Tagihan>` bulan berjalan, bukan `Penghuni`. |

## Kontrak B3 yang sudah tersedia (branch `codex/bima/b3-pembayaran`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B4; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `Pembayaran.fromMap` | `lib/models/pembayaran.dart` | Kolom gabungan: `penghuni_nama`, `penghuni_keluar` (tanggal keluar atau null), `kos_id`, `kos_nama`. |
| `PembayaranInput(penghuniId, bulan, jumlah, tanggalBayar)`, `errors/firstError(kalender, tagihan:)`, `cekDuplikat`, `snapshotKamar`, `toRow` | `lib/models/pembayaran.dart` | DAO membaca tagihan `(penghuni_id, bulan)` dalam transaksi yang sama lalu memvalidasi; cicilan = ubah total. |
| `DaftarPembayaran.filter/total` | `lib/models/pembayaran.dart` | Total halaman Pembayaran dan dashboard B8 mengikuti filter aktif; deposit tidak termasuk. |
| `PembayaranSchema.statements` | `lib/database/pembayaran_schema.dart` | R1 menjalankannya setelah `penghuni`. |
| `PembayaranRepository` | `lib/database/pembayaran_repository.dart` | Hanya pemilik; Belum Bayar ada di `TagihanRepository.belumBayar` (B4). |

## Kontrak B5 yang sudah tersedia (branch `codex/bima/b5-deposit`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B3; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `DepositSchema.columns` | `lib/database/deposit_schema.dart` | **Permintaan ke R4/R1:** sisipkan empat kolom ini ke `CREATE TABLE penghuni` (default 0/null, CHECK `0 ≤ dikembalikan ≤ diterima ≤ wajib`). |
| `DepositRecord.fromMap`, `status`, `dipegang`, `kolomCheckIn(SnapshotSewa)` | `lib/models/deposit.dart` | Kolom gabungan: `nama`, `kos_nama`, `kamar_nomor` atau `nomor`, `tanggal_keluar`. B2 memasukkan `kolomCheckIn` ke baris penghuni baru. |
| `DepositInput(diterima, dikembalikan, catatan)`, `errors(wajib)`, `toUpdate` | `lib/models/deposit.dart` | Nilai kumulatif; tidak mengubah `deposit_wajib`. |
| `RingkasanDeposit.daftar/totalDipegang` | `lib/models/deposit.dart` | Dashboard B8 menampilkan deposit terpisah dari pendapatan sewa. |
| `DepositRepository.list/update` | `lib/database/deposit_repository.dart` | Pencari baca saja; pemilik hanya hunian pada kos miliknya. |

## Kontrak B6 yang sudah tersedia (branch `codex/bima/b6-perpanjangan`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B5; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `SewaLanjutan` (jenis `perpanjangan`/`keluar`, status `menunggu/disetujui/ditolak/dibatalkan/selesai`, `isOpen`, `statusLabel`, `cekPengajuanTerbuka`, `cekBolehDibatalkan`) | `lib/models/sewa_lanjutan.dart` | Dipakai B6/B7 dan R5: rencana keluar yang membuka jadwal berikutnya = jenis `keluar` berstatus `disetujui`. |
| `PenawaranPerpanjangan.dari`, `PerpanjanganInput`, `KeputusanPerpanjangan.cek/tagihanTambahan` | `lib/models/perpanjangan.dart` | Penawaran dihitung dari `penghuni.akhir_sewa` dan harga kamar terbaru (R3/R4). Persetujuan: cek → `Availability.ensureIn(... exceptResident)` → tagihan tambahan → `akhir_sewa = selesai`, semua dalam satu transaksi. |
| `SewaLanjutanSchema.statements` | `lib/database/sewa_lanjutan_schema.dart` | R1 menjalankannya setelah `users` dan `penghuni`. |
| `SewaLanjutanRepository.requestRenewal/list/cancel/decide` | `lib/database/sewa_lanjutan_repository.dart` | `requestExit/confirmCheckout` ditambahkan di B7. |

## Kontrak B7 yang sudah tersedia (branch `codex/bima/b7-keluar`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B6; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `PengajuanKeluarInput(rencanaKeluar, catatan)`, `errors(kalender, akhirKontrak:)`, `toRow` | `lib/models/pengajuan_keluar.dart` | `akhirKontrak` = `penghuni.akhir_sewa` (R4). |
| `RencanaKeluar.cekBolehDitarik(item, kamarId:, userId:, reservasi:)` | `lib/models/pengajuan_keluar.dart` | DAO mengirim reservasi `diterima` sebelum check-in pada kamar hunian atau milik akun penghuni. |
| `RencanaKeluar.barisKeputusan`, `cekKonfirmasiCheckout` | `lib/models/pengajuan_keluar.dart` | Persetujuan rencana tidak menyentuh `penghuni`. |
| `RencanaKeluar.penutupanSaatCheckout(milikHunian, tanggalAktual:, today:)` | `lib/models/pengajuan_keluar.dart` | **Permintaan ke R4:** `checkoutIn` menerapkan map ini ke `sewa_lanjutan` dan `JadwalTagihan.dihapusSaatCheckout` (B4) ke `tagihan`, di transaksi yang sama. |
| `SewaLanjutanRepository.requestExit/confirmCheckout` | `lib/database/sewa_lanjutan_repository.dart` | `confirmCheckout` memanggil `checkoutIn` tanpa transaksi bersarang. |

## Kontrak B2 yang sudah tersedia (branch `codex/bima/b2-checkin`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B7; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `CheckIn.cek(item, today:, akunPunyaHunianAktif:)` | `lib/models/check_in.dart` | `item.kamarTerisi` diisi query DAO dari hunian aktif pada kamar. |
| `CheckIn.barisPenghuni(item, today:)` | `lib/models/check_in.dart` | **Permintaan ke R4:** tabel `penghuni` memiliki kolom `akhir_sewa`, `harga_sewa`, `kontrak_mulai` dan `DepositSchema.columns` selain kolom dasar. |
| `CheckIn.tagihanAwal(item, kalender)` | `lib/models/check_in.dart` | Disimpan dengan `PeriodeTagihan.toRow(penghuniId)` di transaksi check-in yang sama. |
| `Pembatalan.cekOlehPemilik`, `Pembatalan.baris` | `lib/models/check_in.dart` | `baris` juga dipakai pembatalan oleh pencari (B1) dengan `tidakDatang: false`. |
| `PengajuanRepository.checkIn/cancelByOwner` | `lib/database/pengajuan_repository.dart` | `cancelByOwner` mewajibkan alasan. |

## Kontrak B8 yang sudah tersedia (branch `codex/bima/b8-kos-saya-dashboard`)

Dicatat 10 Desember 2026 oleh Bima. Branch berantai dari B2; belum di `main`.

| API | Lokasi | Catatan untuk pemakai |
| --- | --- | --- |
| `DashboardPemilik.hitung(...)`, `emptyRooms`, `occupancyRate`, `unpaidLabel` | `lib/models/dashboard_pemilik.dart` | DAO menyediakan `kosCount`, `totalRooms`, `activeResidents` (R2–R4) dan `reservedRooms` (R5) dari kos milik pemilik. |
| `KosSaya.tentukan/pengajuanTampil/pesanKosong`, `KosSayaMode` | `lib/models/kos_saya.dart` | A7 memasang tab Kos Saya untuk semua akun pencari; `punyaHunianAktif` dari `activeTenancy` R4. |
| `RingkasanHunian.hitung(...)` | `lib/models/kos_saya.dart` | `jumlahBarang` dari modul barang A6. |
| `DashboardRepository.dashboard` | `lib/database/dashboard_repository.dart` | Hanya pemilik. |

## Transaksi yang harus dijaga

1. `accept` mengonfirmasi reservasi dan menahan periode; **belum** membuat penghuni/tagihan.
2. `checkIn` memeriksa ketersediaan aktual, membuat hunian tertaut dan tagihan awal serta kewajiban deposit dalam satu transaksi.
3. Perpanjangan memeriksa konflik saat permintaan dan persetujuan, lalu memperbarui akhir kontrak dan membuat tagihan tambahan atomik; tagihan lama tetap.
4. Persetujuan rencana keluar belum melepas kamar. `confirmCheckout` memanggil `checkoutIn` pada transaksi yang sama, bukan membuat transaksi bersarang.
5. Check-out menyimpan tanggal aktual, menutup pengajuan aktif yang sesuai dan menyelaraskan tagihan; riwayat uang yang sudah diterima tidak dihapus.
6. Ketersediaan masa depan bagi hunian aktif memerlukan jadwal keluar disetujui. Check-in hari ini tetap menolak kamar yang belum kosong aktual.
7. Pembatalan/no-show menyimpan alasan dan melepas periode. Deposit tetap catatan manual terpisah; tidak ada transfer/refund otomatis.

## Urutan yang membuka pekerjaan anggota lain

| Fondasi | Pemilik | Membuka pekerjaan |
| --- | --- | --- |
| Tema/widget/state minimal dan tipe user | Saya | UI semua anggota dan pola perubahan data |
| Waktu/validator + schema/models dasar + fixture/seed | Rezya | DAO dan integrasi auth, reservasi serta pembayaran |
| Kos/kamar/penghuni + guard aktor | Rezya | Data pencarian, form sewa, tagihan dan barang |
| Kontrak/model/input/status reservasi | Bima | Tombol pengajuan pada Detail Kos dan pencatatan domain pada schema |
| Mesin availability + proses checkout bersama | Rezya | Pengajuan per periode, perpanjangan dan keluar lengkap |
| Tagihan/pembayaran + kelanjutan | Bima | Dashboard, riwayat dan demo integrasi akhir |

## Saat dependensi belum tersedia

- Kerjakan model/status, komponen UI mandiri dengan callback, validator domain, fixture serta tes milik paket sendiri.
- Gunakan fixture/injeksi sementara pada tes atau komponen terisolasi; jangan menambahkan sumber data bisnis palsu permanen.
- Commit hasil mandiri yang benar-benar selesai dan lulus validasi. Catat paket masih **Berjalan — menunggu <ID>** bila alur lengkap belum terhubung.
- Jangan menyalin seluruh paket anggota lain untuk membuka dependensi. Setelah PR dependensi masuk main, perbarui baseline yang bersih lalu sambungkan ke SQLite dan jalankan tes integrasi.
- Semua paket tetap memerlukan alur end-to-end dan bukti validasi sebelum status **Selesai**.

## Handoff fondasi A2 — 14 Desember 2026

Implementasi tersedia di branch `codex/saya/a2-fondasi-ui`, belum masuk main.
Kontrak lengkap dan perubahan terhadap signature referensi dicatat pada
[HANDOFF_A2.md](HANDOFF_A2.md). Gunakan `AppScope.read/of`, `AppState.bump`,
`DataLoader(deps, load, builder, errorBuilder)`. A1 menyediakan implementasi
SessionGateway; R7 tetap memasok Clock/exception/validasi. DateField menerima
DateTime value/batas dari caller, tanpa menghitung waktu/aturan domain sendiri.

## A1 — Kontrak autentikasi yang tersedia (14 Desember 2026)

Branch `codex/saya/a1-auth` berantai dari A2. Status alur produksi **menunggu R1/R7**.
Lihat [handoff A1](HANDOFF_A1.md) untuk implementasi dan contoh penyambungan.

| Pemilik | API / kewajiban | Pemakai |
| --- | --- | --- |
| A1 | `AuthSchema.createUsers` (DDL saja), `UserDao(Database db, {required String Function() today})` | R1 memasang pada koneksi/registry DB bersama dan memakai Clock.today R7 |
| A1 | `AuthRepository.findById/login/register`, `AuthRules`, `AuthFailure.message` | Form auth, SessionGateway; aturan admin/link penghuni masih A8/R4 |
| A1 | `AuthServices(openAuth: callback)` implements SessionGateway; `SessionStore` hanya ID | AppState A2, Splash A1, main |
| A1 | `KoswataBootstrapApp(openAuth:, destinations:)` dan RootGate key per role/akun | R1 memasok DAO; A7 memasok WidgetBuilder shell menurut Role |

Jangan membuat database auth terpisah. `findById` untuk internal sesi, bukan API
publik profil user. Otorisasi DAO Bima/Rezya tetap wajib walau user sudah login.
AuthRules hanya input auth; R7 tidak perlu membuat salinan aturan yang berbeda.
Saat ini main entrypoint default belum memiliki callback R1: error/retry splash
adalah batas integrasi nyata, bukan login palsu/seed ulang.

## A7 — Titik sambungan profil dan shell

Branch `codex/saya/a7-profil-navigasi` berantai dari A1/A2. RootGate sekarang
memakai shell lima menu A7 secara default. `KoswataBootstrapApp(featureBuilders:,
pencariSummary:)` menerima body halaman dari pemilik paket, dengan key `AppPage`
pada `app/feature_pages.dart`. Baca [HANDOFF_A7.md](HANDOFF_A7.md) untuk contoh B8/B3,
aturan body tab, guard role, guest, ringkasan profil dan route pushed.

Slot belum diisi adalah halaman belum tersedia, bukan fitur selesai/data kosong.
Ringkasan favorit/ulasan/hunian menunggu data A5/R4; A7 tidak mengarang hitungan.
R1/R7 masih diperlukan agar bootstrap produksi membuka sesi dan database bersama.

## A3 — Proyeksi baca pencarian dan sambungan detail

Branch `codex/saya/a3-beranda-pencarian` berantai A7. Beranda/Cari menjadi default
slot pencari A7. [HANDOFF_A3.md](HANDOFF_A3.md) memetakan KosListing milik Rezya
ke SearchListing/SearchKos/SearchRoom (DTO baca saja), SearchRepository.searchable,
SearchCalendar R7, SearchFavorites A5, dan detailBuilder A4.

Proyeksi bukan model/tabel bisnis baru. Adapter wajib memanggil KosDao yang sama,
meneruskan start/end, dan hanya memakai kamar yang tersedia dari R5. Filter
harga/fasilitas cocok pada kamar yang sama; periode dan durasi diteruskan ke A4.
Tanpa adapter, tampil error/retry, bukan data demo permanen atau hasil kosong palsu.
A3 masih menunggu R1/R2/R3/R5/R7 dan sambungan A4/A5.

## R7 — Waktu, validator dan exception bersama (23 Desember 2026)

Branch `codex/rezya/r7-validasi-waktu` (base main). Rincian di [HANDOFF_R7.md](HANDOFF_R7.md).

| API | Lokasi | Catatan pemakai |
| --- | --- | --- |
| `Clock.today/currentMonth/addMonths/dayOffset/monthOffset/monthOf/daysBetween/parseDate/parseMonth/isDate/isMonth`, `nowProvider`, `useSystemTime` | `lib/utils/clock.dart` | Semua tanggal WITA. `addMonths` = akhir eksklusif dengan pembulatan akhir bulan dari tanggal asal. Tes mengganti `nowProvider` lalu memanggil `useSystemTime()`. |
| `WitaCalendar` (`today/addDays/addMonths/isDate`) | `lib/utils/clock.dart` | Adapter produksi tunggal kontrak kalender. Kini `implements SearchCalendar`; ditambah `KalenderSewa` saat B1 masuk main. |
| `Ref.*`, `V.*` | `lib/utils/validators.dart` | Mengembalikan pesan Indonesia atau null; DAO memanggil ulang validator yang sama. `V.startDate` dan `V.months` memakai pesan yang sama dengan filter A3. |
| `DataException`, `AccessDenied`, `SessionInvalid`, `NotFound`, `friendlyDbError`, `errorMessage` | `lib/database/app_exception.dart` | DAO melempar DataException; UI menampilkan `errorMessage(e)`. Error SQL mentah tidak ditampilkan. |

## R1 — Database bersama (23 Desember 2026)

Branch `codex/rezya/r1-database-seed` (berantai R7). Rincian di [HANDOFF_R1.md](HANDOFF_R1.md).

| API | Lokasi | Catatan pemakai |
| --- | --- | --- |
| `AppDatabase.open({factory, path, seed, schema})`, `instance`, `isOpen`, `close`, `db`, `users` | `lib/database/app_database.dart` | Satu koneksi untuk semua DAO. DAO domain baru ditambahkan sebagai field registry saat PR-nya masuk main. Tes memakai `databaseFactoryFfi` + path sementara. |
| `requireActor(DatabaseExecutor, actorId, {roles})` | `lib/database/app_database.dart` | Panggil dengan `db` atau `txn` yang sama; melempar `SessionInvalid`/`AccessDenied` R7. Kepemilikan tetap diperiksa DAO. |
| `SchemaPart(name, statements, since)`, `SchemaPlan`, `AppSchema.current` | `lib/database/schema.dart` | Pemilik domain menulis `XxxSchema.statements`; R1 mendaftarkan sesuai urutan FK. Setelah ada data perangkat: naikkan versi dan beri `since` baru. |
| `CoreSchema` (`kos`, `kamar`, `penghuni`) | `lib/database/core_schema.dart` | `penghuni` sudah memuat `akhir_sewa`, `kontrak_mulai`, `tagihan_mulai`, `harga_sewa` dan kolom `DepositSchema.columns` (permintaan B2/B5). |
| `SeedData.run(executor) → SeedRefs`, `SeedData.demoPassword` | `lib/database/seed_data.dart` | Seed hanya di onCreate. Seed domain lain memakai `SeedRefs` (email/nama kos/nomor kamar/nama penghuni). |
| `Kos`, `Kamar`, `BiayaSewa`, `Penghuni` | `lib/models/` | Model dasar; proyeksi gabungan R2–R6 dibangun di atasnya. |

## R5 — Ketersediaan kamar per periode (23 Desember 2026)

Branch `codex/rezya/r5-ketersediaan` (berantai R1). Rincian di [HANDOFF_R5.md](HANDOFF_R5.md).

| API | Pemakai | Catatan |
| --- | --- | --- |
| `Availability.ensureIn(txn, kamarId, start, end, {exceptRequest, exceptResident})` | B1 create/accept, B2 checkIn, B6 requestRenewal/decide | Dalam transaksi pemanggil; melempar `DataException`/`NotFound`. `exceptRequest` = ID reservasi yang diputus; `exceptResident` = hunian yang diperpanjang. |
| `Availability.isFree`, `freeRoomIds(db, start, end, {kosIds})`, `predicate` + `args` | R2 `KosDao.searchable/publicDetail` (A3/A4) | Satu baris per kamar (EXISTS). Tanpa periode, pakai `sqlRoomIsEmpty`. |
| `ensureVacantNow(txn, kamarId, {exceptResident})` | B2 checkIn, R4 penghuni baru/pindah | Rencana keluar disetujui belum cukup; tunggu check-out aktual. |
| `ensureRoomUnreserved(txn, kamarId, {exceptRequest})` | R4 penghuni manual/pindah | Kamar yang ditahan reservasi ditolak. |
| `statusColumns`, `sqlVacantNow`, `sqlReserved`, `sqlRoomIsEmpty` | R3 daftar kamar, R2/R6 ringkasan | Kolom untuk `Kamar.fromMap`; status tidak disimpan. |
| `countRooms(db, {ownerId, kosIds}) → RoomCounts` | B8 dashboard, R6 statistik | Terisi > direservasi > kosong; pemanggil memeriksa aktor. |
| `holds(db, kamarId) → List<RoomHold>`, `KetersediaanKamar`, `describeHolds` | R3 detail kamar, A4 bila perlu | Penjelasan jadwal; selesai eksklusif tampil sebagai tanggal check-out. |
| `AvailabilitySchema.statements` | R1 | Trigger pada `pengajuan`; didaftarkan setelah `PengajuanSchema` B1. |

## R2 — Kos publik dan milik pemilik (23 Desember 2026)

Branch `codex/rezya/r2-kelola-kos` (berantai R5). Rincian di [HANDOFF_R2.md](HANDOFF_R2.md).

| API | Pemakai | Catatan |
| --- | --- | --- |
| `KosDao.searchable({start, end})`, `listListings`, `publicDetail(kosId, {start, end})` → `KosListing` | A3 (lewat `KosSearchRepository`), A4 detail, B1 form | Publik = pemilik aktif + disetujui. `emptyRooms` = kamar tersedia (R5). Detail kos pemilik belum disetujui → `AccessDenied`, hilang → `NotFound`. |
| `KosSearchRepository(() => AppDatabase.instance.kos)` | `main()` / A3 | Memetakan ke `SearchListing/SearchKos/SearchRoom` sesuai HANDOFF_A3. |
| `KosDao.listOwned/getOwned/roomsOwned/create/update/delete/photoUsage`, `KosInput` | UI pemilik R2, R3, B8 | Semua memanggil `requireActor(pemilik)` + scope `owner_id`. |
| `KosDao.ownedIn(txn, ownerId, kosId)` | R3 KamarDao, R4 PenghuniDao | Cek kepemilikan di dalam transaksi pemanggil. |
| `KosDao.deleteGuarded(txn, kos)` | R6 hapus kos admin | Tolak bila berkamar; hapus favorit/ulasan bila tabelnya ada. |
| `DbTables.has(table)` | Query bersama lintas domain | Tabel domain yang belum diintegrasikan diperlakukan kosong. |
| `PhotoStorage.save/deleteIfOwned` | R2, A4 | File identik dengan branch A4. |

## R3 — Kamar dan aturan biaya (23 Desember 2026)

Branch `codex/rezya/r3-kamar-biaya` (berantai R2). Rincian di [HANDOFF_R3.md](HANDOFF_R3.md).

| API | Pemakai | Catatan |
| --- | --- | --- |
| `KamarDao.listForOwner(actorId, {kosId})`, `getOwned`, `create/update/delete`, `KamarInput` | UI pemilik R2/R3, B8 | `requireActor(pemilik)` + scope pemilik. Nomor unik per kos (trim, tanpa beda kapital). Hapus ditolak bila pernah dihuni atau direservasi. |
| `KamarDao.emptyRooms(actorId, kosId, {includeKamarId})` | R4 form penghuni | Kosong = tanpa hunian aktif dan tanpa reservasi (R5). |
| `KamarDao.offerIn(txn, kamarId) → PenawaranKamar(harga, biaya)` | B1 create, B6 requestRenewal | Nilai terkini kamar; pemanggil membekukannya sebagai `SnapshotSewa`. Tidak memeriksa aktor. |
| `KamarDao.ownedKosOfRoom(txn, ownerId, kamarId)` | R4 | Cek kepemilikan kamar di transaksi pemanggil. |
| `KamarDao.holdsOwned(actorId, kamarId)` | R3 rincian kamar | Jadwal R5 untuk `KetersediaanKamar`. |
| `KosPicker`, `kosFilterOptions`, `ownerBack`, `KosUnavailable` | Halaman pemilik R2–R4, B3 | `lib/pages/pemilik/owner_common.dart`. |
| `KamarListPage({kosId, asTab, initialStatus})`, `KamarFormPage({kosId, kamarId})` | B8 tautan Dashboard | Tab Kamar = `KamarListPage(asTab: true)`. |

## R4 — Penghuni dan check-out aktual (23 Desember 2026)

Branch `codex/rezya/r4-penghuni` (berantai R3). Rincian di [HANDOFF_R4.md](HANDOFF_R4.md).

| API | Pemakai | Catatan |
| --- | --- | --- |
| `PenghuniDao.checkoutIn(txn, actorId, penghuniId, tanggalKeluar)` | B7 `confirmCheckout`, R4 UI | Tanpa transaksi bersarang. Validasi tanggal (≥ masuk, ≤ hari ini WITA), set `tanggal_keluar`, `sewa_lanjutan` keluar terbuka → `selesai` + `keluar_aktual`, perpanjangan menunggu → `dibatalkan`, lalu `checkoutHooks`. Gagal di mana pun = rollback. |
| `PenghuniDao.checkoutHooks` (`CheckoutHook(txn, penghuni, tanggalKeluar)`) | B4 | Daftarkan penyelarasan tagihan (`JadwalTagihan.dihapusSaatCheckout`) sekali saat integrasi. |
| `PenghuniDao.roomMoveHooks` (`RoomMoveHook(txn, penghuni)`) | B4 | Berjalan sebelum tarif/kamar diganti saat pindah kamar; terbitkan tagihan sampai bulan berjalan dengan tarif lama. |
| `PenghuniDao.activeTenancy(userId)`, `tenancyDetail(userId) → TenancyDetail` | B8 Kos Saya, A6 Barang, A7 profil | Null bila akun bukan pencari atau belum terhubung. |
| `PenghuniDao.listForOwner/getOwned/forKos`, `PenghuniDao.ownedIn(txn, ownerId, id)` | UI R4, B3 form pembayaran, B5 deposit | Scope pemilik; `Penghuni.harga` = harga berlaku. |
| `PenghuniDao.create/update/delete`, `PenghuniInput`, `findLinkable(actorId, email, {exceptPenghuniId})` | UI R4 | Hunian manual = bulanan (tanpa `akhir_sewa`). Check-in reservasi tetap B2. |
| `Penghuni.hasHistory/historyParts/hasFixedContract`, `TenancyDetail` | Semua | Model di `lib/models/penghuni.dart`. |

## R6 — Admin: statistik, verifikasi, kelola kos (23 Desember 2026)

Branch `codex/rezya/r6-admin` (berantai R4). Rincian di [HANDOFF_R6.md](HANDOFF_R6.md).

| API | Pemakai | Catatan |
| --- | --- | --- |
| `AdminDao.stats(actorId) → AdminStats` | Dashboard admin | `requireActor(admin)`. |
| `AdminDao.owners(actorId) → List<UserSummary>`, `decideOwner(actorId, ownerId, {approve, note})` | Verifikasi | Hanya status pending; tidak mengubah `status_aktif`. Persetujuan langsung memengaruhi `KosDao.searchable/publicDetail`. |
| `AdminDao.listKos(actorId) → List<AdminKos>`, `deleteKos(actorId, kosId)` | Kelola Kos | Status tampil = pemilik aktif + disetujui + ada kamar kosong. Hapus memakai guard kamar R2. |
| `KelolaKosPage({moderateReviews})`, `typedef ReviewModeration(BuildContext, AdminKos)` | A5 | A5 memasok sheet/operasi moderasi ulasan; R6 hanya memasang titik masuknya. |
| `AdminStats`, `AdminKos` | Admin | `lib/models/admin.dart`. |

## A4 — Detail publik, peta, kontak dan sambungan B1

Branch `codex/saya/a4-detail-peta-kontak` berantai A3. OpenSearchDetail kini membuka
DetailKosPage secara default; periode dipertahankan hingga pilihan kamar dan
callback form B1. [HANDOFF_A4.md](HANDOFF_A4.md) menjelaskan DetailRepository,
DTO biaya/kamar publik, DetailReviews A5, RentalSelection, URL native, helper foto
R2 dan wiring DetailServices pada root. Tidak ada DB/availability/mutasi B1 kedua.

Adapter R2 memakai KosDao.publicDetail pada DB yang sama; R5 menyediakan kamar
tersedia sesuai start/end. A4 memakai kalender A3, tanpa interface waktu baru.
Form Bima mengubah RentalSelection ke PengajuanInput dengan SnapshotSewa biayaDilihat,
lalu memeriksa ulang penawaran/konflik di DAO sebelum create. A5 tetap memiliki
mutasi ulasan/favorit. Runtime produksi masih menunggu dependency yang disebutkan.

## A5 — Favorit, ulasan dan moderasi (15 Desember 2026)

[HANDOFF_A5.md](HANDOFF_A5.md) memuat DDL SocialSchema untuk R1 pada koneksi
bersama, FavoritDao implements SearchFavorites, UlasanDao implements DetailReviews,
serta SocialServices.listings untuk adapter R2. Root memasang callback A3/A4 dan
body Favorit A7 secara default bila socialServices diberikan. R6 memasang
showReviewModeration(context,kosId,kosNama) pada Kelola Kos. Rating berasal dari
AVG/COUNT ulasan, bukan state kedua. Semua baca privat/mutasi memeriksa aktor.
Paket masih menunggu registry/bootstrap R1, listing/agregat R2, Clock R7 dan R6.

## Koordinasi kalender — 16 Desember 2026 (disepakati)

Pengguna menyampaikan di chat bahwa Rezya menyetujui usulan satu kontrak kalender
bersama. Persetujuan ini dicatat berdasarkan laporan pengguna; bukan hasil akses
ke chat pribadi Rezya. Kesepakatan desain sudah tercapai, implementasi masih
perlu disambungkan pada branch masing-masing.

Kontrak bersama menggunakan `KalenderSewa` di
`flutter_app/lib/models/kalender_sewa.dart`, yang sudah ditulis Bima pada B1.
Pertahankan kontribusi/commit Bima saat integrasi; jangan membuat deklarasi
interface kedua di lokasi lain. Signature tetap:

```dart
String today();
String addDays(String date, int days);
String addMonths(String date, int months);
bool isDate(String? value);
```

Semua nilai tanggal berupa YYYY-MM-DD dalam WITA. addMonths mempertahankan aturan
akhir bulan referensi, dan hasil akhir kontrak dipakai eksklusif. Validator ketat
menolak tanggal yang tidak benar-benar ada. Tidak membuat algoritme kalender baru.

Pembagian penyesuaian:
- Bima mempertahankan satu deklarasi KalenderSewa dari B1 dan menyesuaikan
  dokumentasi/import pemakainya sesuai keputusan bersama. Tidak menambahkan
  implementasi produksi sendiri atau mengambil alih Clock R7.
- Saya menyesuaikan SearchCalendar A3 menjadi alias ke KalenderSewa saat kontrak
  B1 tersedia pada baseline integrasi, agar pemakai A3/A4 tidak memakai interface
  duplikat. Penyesuaian alias ini belum diimplementasikan oleh commit dokumentasi.
- Rezya menyediakan satu adapter produksi ke Clock WITA R7 yang memenuhi
  KalenderSewa. Pencarian, detail dan reservasi menerima adapter yang sama.
- Setelah branch terkait tersedia, jalankan analyze, tes periode/tanggal akhir
  bulan dan integrasi pencarian ke pengajuan. Fixture tes boleh terpisah, tetapi
  seluruhnya mengimplementasikan kontrak yang sama.

Persetujuan bukan bukti implementasi selesai. Commit dokumentasi ini tidak
mengubah source B1/A3/R7; registry DB dan Clock produksi masih dependensi terbuka.

## A6 — Barang penghuni (18 Desember 2026)

[HANDOFF_A6.md](HANDOFF_A6.md) memuat DDL BarangSchema untuk R1, query join hunian
R4 dan signature BarangDao. Root menerima barangDao pada koneksi bersama;
B8 memasang BarangEntryButton/openBarang pada hunian aktif Kos Saya. Snapshot
form menyertakan expectedPenghuniId agar hunian berubah tidak memindahkan
barang diam-diam. Checkout menutup akses dan mempertahankan riwayat. Kalender
memakai adapter A3/R7 yang sama tanpa interface waktu baru. Produksi masih
menunggu R1/R4/R7 dan pemasangan titik masuk B8.

## A8 — Admin kelola user (18 Desember 2026)

[HANDOFF_A8.md](HANDOFF_A8.md) mendokumentasikan AdminUserRepository pada UserDao
A1: listForAdmin, summaryForAdmin, setActive(expectedActive opsional), deleteUser.
Root menerima adminUsers yang sama dengan openAuth; tab User A7 memakai halaman
A8 secara default. Read/mutasi privat memeriksa role/status aktor pada transaksi.
Super Admin dan pemilik berkos dilindungi; penghapusan pencari melepas tautan
penghuni dan mempertahankan riwayat uang/barang/deposit, tanpa checkout.
Pengajuan/favorit/ulasan dihapus mengikuti referensi; schema R1 lengkap dengan FK
kelanjutan SET NULL dibutuhkan. Metode R4/R6 tidak diambil alih oleh A8.

## Integrasi A4–A8 pada AppDatabase (23 Desember 2026)

| Nama | Pemakai | Kontrak |
| --- | --- | --- |
| `AppSchema.current` v2 | Semua | v1 + `favorit`/`ulasan`/`barang` (`since: 2`). Domain berikutnya: naikkan ke 3, `since: 3`. |
| `AppDatabase.favorit/ulasan` | A5, B8 | DAO pada koneksi bersama. |
| `ConnectedServices.fromDatabase` | Root | Layanan A5/A6/A8 yang butuh DB terbuka; dibuat lewat `connect` setelah `openAuth`. |
| `KosDetailRepository` | A4 | Adapter `KosDao.publicDetail`; tidak ada/nonpublik menjadi null. |
| `koswataApp()` | main, tes | Rangkaian produksi utuh; Bima memasang `rentalFormBuilder` dan halaman B di sini. |
| `RingkasanProfilPencari` | A7 | Isi `pencariSummary`; pintu Barang Saya sementara sampai B8. |

Rincian di [HANDOFF_INTEGRASI_A4_A8.md](HANDOFF_INTEGRASI_A4_A8.md).

## Integrasi B1–B8 pada AppDatabase (23 Desember 2026)

Menggantikan catatan "v2" dan pintu Barang Saya sementara di bagian sebelumnya.

| Nama | Pemakai | Kontrak |
| --- | --- | --- |
| `AppSchema.current` v3 | Semua | v2 + `pengajuan`, `tagihan`, `pembayaran`, `sewa_lanjutan` (`since: 3`). Berikutnya: 4. |
| `AppDatabase.pengajuan/tagihan/pembayaran/deposit/sewaLanjutan/dashboard` | Halaman B, Kos Saya | DAO pada koneksi bersama; semua metode memeriksa aktor dan kepemilikan. |
| `TagihanDao.registerHooks()` | `AppDatabase` | Memasang hook check-out dan pindah kamar `PenghuniDao` (R4). |
| `WitaCalendar` | A3, B1–B7 | Kini `implements SearchCalendar, KalenderSewa`. |
| `runAction`, `TanggalField`, `pickMonth` | Halaman B | Aksi dengan pesan error ramah; field tanggal `YYYY-MM-DD`. |
| `settleDb`, `reachable` (`test/support/settle.dart`) | Tes widget | Menunggu SQLite selesai dan tombol bisa disentuh. |
