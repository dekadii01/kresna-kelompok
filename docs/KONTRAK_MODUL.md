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
