# Progres Implementasi Target Kelompok

Baseline: **5 Desember 2026**. Setup repository/scaffold/referensi adalah persiapan bersama oleh anggota pertama. Tidak ada paket fitur di bawah yang selesai hanya karena referensinya tersedia.

Status yang dipakai: **Belum dimulai**, **Berjalan**, **Berjalan — menunggu <ID>**, **Siap review**, **Selesai**. Status Selesai memerlukan implementasi terhubung, pemeriksaan sesuai AGENTS, dan review. Push branch saja belum berarti sudah masuk main.

| ID | Anggota | Fitur | Status | Branch / PR | Bukti validasi / commit |
| --- | --- | --- | --- | --- | --- |
| A1 | Saya | Auth dan sesi | Belum dimulai | — | — |
| A2 | Saya | Fondasi UI/state bersama | Belum dimulai | — | — |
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
| B1 | Bima | Pengajuan sewa dan reservasi | Berjalan — menunggu R7, R1, R3, R5, A1, A2 | `codex/bima/b1-reservasi` (belum PR) | Bagian mandiri: model/status/input/snapshot, DDL dan kontrak DAO; commit `00e2c3c`; 29 tes domain; CI [run 48501535670](https://github.com/dekadii01/kresna-kelompok/actions/runs/48501535670) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B2 | Bima | Check-in/pembatalan/no-show | Berjalan — menunggu R1, R4, R5, R7, A2 | `codex/bima/b2-checkin` (berantai dari B7, belum PR) | Bagian mandiri: syarat check-in, baris penghuni dari snapshot, tagihan awal kontrak, pembatalan pemilik dan tidak datang dengan alasan; commit `33ac7a5`; 12 tes domain; CI [run 48508410849](https://github.com/dekadii01/kresna-kelompok/actions/runs/48508410849) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B3 | Bima | Pembayaran | Berjalan — menunggu R1, R4, R7, A2 | `codex/bima/b3-pembayaran` (berantai dari B4, belum PR) | Bagian mandiri: model/input pembayaran, satu catatan total per periode, batas terhadap tagihan B4, filter/total, DDL dan kontrak DAO; commit `4e139c4`; 18 tes domain; CI [run 48504307695](https://github.com/dekadii01/kresna-kelompok/actions/runs/48504307695) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B4 | Bima | Tagihan dan Belum Bayar | Berjalan — menunggu R1, R4, R7, B2, B3, A2 | `codex/bima/b4-tagihan` (berantai dari B1, belum PR) | Bagian mandiri: model/status tagihan, jadwal tagihan kontrak/bulanan/check-out, DDL dan kontrak DAO; commit `00798e4`; 24 tes domain; CI [run 48503505637](https://github.com/dekadii01/kresna-kelompok/actions/runs/48503505637) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B5 | Bima | Deposit manual | Berjalan — menunggu R1, R4, R7, B2, A2 | `codex/bima/b5-deposit` (berantai dari B3, belum PR) | Bagian mandiri: model/status deposit, batas kumulatif diterima/dikembalikan, kolom check-in dari snapshot, kolom schema untuk `penghuni` dan kontrak DAO; commit `b5fe6e3`; 13 tes domain; CI [run 48506136941](https://github.com/dekadii01/kresna-kelompok/actions/runs/48506136941) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B6 | Bima | Perpanjangan | Berjalan — menunggu R1, R4, R5, R7, A2 | `codex/bima/b6-perpanjangan` (berantai dari B5, belum PR) | Bagian mandiri: model `SewaLanjutan` bersama B6/B7, penawaran/input perpanjangan dengan harga terkunci, keputusan pemilik, tagihan tambahan tanpa mengubah tagihan lama, DDL dan kontrak DAO; commit `d460116`; 19 tes domain; CI [run 48507156882](https://github.com/dekadii01/kresna-kelompok/actions/runs/48507156882) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B7 | Bima | Pengajuan keluar | Berjalan — menunggu R1, R4, R5, R7, A2 | `codex/bima/b7-keluar` (berantai dari B6, belum PR) | Bagian mandiri: input rencana keluar, guard penarikan terhadap reservasi berikutnya, keputusan tanpa mengosongkan kamar, konfirmasi check-out aktual dan penutupan pengajuan untuk `checkoutIn`; commit `5945e98`; 14 tes domain; CI [run 48507820501](https://github.com/dekadii01/kresna-kelompok/actions/runs/48507820501) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |
| B8 | Bima | Kos Saya/dashboard pemilik | Berjalan — menunggu R1–R5, A1, A2, A7 | `codex/bima/b8-kos-saya-dashboard` (berantai dari B2, belum PR) | Bagian mandiri: ringkasan dashboard pemilik dari model B1–B7, mode dan empty state Kos Saya, ringkasan hunian aktif; commit `53cf3a5`; 11 tes domain; CI [run 48515561708](https://github.com/dekadii01/kresna-kelompok/actions/runs/48515561708) lulus (format, `flutter analyze --fatal-infos`, `flutter test`). |

## Catatan integrasi

- Belum ada PR fitur yang digabung setelah bootstrap.
- Semua anggota memakai identitas sendiri dan branch paket sesuai AGENTS.
- Simpan keputusan perubahan kontrak di KONTRAK_MODUL; catatan pengerjaan nyata dapat ditambahkan di bawah dengan tanggal, anggota, ID, hasil dan dependensi.

### 10 Desember 2026 — Bima / B1 (bagian mandiri)

Selesai pada branch `codex/bima/b1-reservasi` (belum digabung ke `main`):

- `lib/models/pengajuan.dart`: `PengajuanStatus` (empat status tersimpan; `check_in`/`tidak_datang` diturunkan), `Utilitas`, `SnapshotSewa` (harga/deposit/listrik/air yang dibekukan), `AlasanPengajuan`, model `Pengajuan` dengan guard murni konfirmasi/tolak/batal.
- `lib/models/pengajuan_input.dart`: input form, validasi inline per kolom, tanggal masuk hari ini s.d. 90 hari, durasi 1–12 bulan, akhir sewa otomatis (eksklusif), penolakan bila biaya berubah saat form terbuka, satu pengajuan terbuka per akun, baris insert dengan snapshot.
- `lib/models/kalender_sewa.dart`: kontrak sementara tanggal; akan diarahkan ke `Clock` R7.
- `lib/database/pengajuan_schema.dart`: DDL final tabel `pengajuan` + index untuk diintegrasikan R1 (tanpa trigger irisan R5).
- `lib/database/pengajuan_repository.dart`: signature operasi B1 untuk DAO/UI.
- Tes: `test/reservasi/` (fixture `KalenderUji` hanya untuk tes).

Adaptasi referensi: `models/pengajuan.dart` dan `PengajuanInput`/aturan `PengajuanDao` dari `referensi/koswata/flutter_app/lib`, ditulis ulang tanpa import dari referensi.

Validasi yang benar-benar dijalankan: Flutter SDK belum terpasang di laptop Bima, jadi tes dijalankan dengan harness Dart murni offline (`package:test` menggantikan `flutter_test`) → 29 tes lulus; `dart analyze --fatal-infos` tanpa isu (tanpa set `flutter_lints` karena paketnya tidak tersedia offline); `dart format --set-exit-if-changed lib test` bersih; DDL diuji dengan `sqlite3` 3.51 memakai tabel induk tiruan (unique pengajuan terbuka per akun, CHECK durasi/akhir/status/utilitas, FK). Commit `00e2c3c` lalu lulus CI GitHub Actions [run 48501535670](https://github.com/dekadii01/kresna-kelompok/actions/runs/48501535670): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B1 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| `PengajuanDao` SQLite (`create/mine/cancel/listForOwner/pendingCount/accept/reject`) | R1 (`AppDatabase`, `requireActor`, registrasi DDL), R7 (`Clock`, `DataException`/`AccessDenied`), R5 (`Availability.ensureIn`) |
| `SnapshotSewa` dari data kamar terkini | R3 (`Kamar`/`BiayaSewa`) |
| Form pengajuan pencari, status/riwayat, daftar/keputusan pemilik | A2 (widget/tema/`AppScope`), A1 (sesi/role), A4 (tombol ajukan + periode dari Detail Kos) |
| Ganti `KalenderUji`/validator lokal dengan `Clock`/`V` | R7 |

### 10 Desember 2026 — Bima / B4 (bagian mandiri)

Branch `codex/bima/b4-tagihan` dibuat **berantai dari `codex/bima/b1-reservasi`** karena memakai kontrak `KalenderSewa` B1 untuk ulang bulan. Gabungkan PR B1 lebih dulu; setelah itu PR B4 hanya berisi commit B4.

- `lib/models/tagihan.dart`: `Tagihan` (sisa tidak negatif, status Lunas/Terlambat/Dibayar sebagian/Belum dibayar dihitung terhadap `today` WITA), `cekTotalPembayaran` untuk B3 (cicilan = ubah total, tidak melebihi tagihan), `RingkasanTagihan` (filter kos, belum lunas, total sisa, Belum Bayar bulan berjalan untuk penghuni aktif).
- `lib/models/jadwal_tagihan.dart`: `JadwalTagihan.kontrak` (satu periode per bulan dari tanggal mulai, harga snapshot, tidak bergeser setelah akhir bulan pendek; dipakai check-in B2 dan perpanjangan B6), `bulanan` (hunian bulanan lama tanpa akhir kontrak, mulai dari bulan pencatatan), `cekBentrok` (perpanjangan tidak menimpa tagihan lama), `dihapusSaatCheckout` (hanya periode mendatang yang belum dibayar).
- `lib/database/tagihan_schema.dart`: DDL final tabel `tagihan` + index bulan untuk diintegrasikan R1.
- `lib/database/tagihan_repository.dart`: signature `list` dan `belumBayar`.
- Tes: `test/tagihan/` (memakai fixture `KalenderUji` dari B1).

Adaptasi referensi: `models/tagihan.dart`, `TagihanDao.syncIn`, pembuatan tagihan pada `PengajuanDao.checkIn`/`SewaLanjutanDao`, dan query `unpaid` di `PembayaranDao`, ditulis ulang tanpa import dari referensi. Perbedaan: Belum Bayar mengembalikan `Tagihan`, bukan `Penghuni` dengan kolom `harga` berisi sisa.

Validasi lokal: 53 tes domain (29 B1 + 24 B4) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih; DDL `tagihan` diuji dengan `sqlite3` (unique penghuni/bulan, CHECK bulan/periode/nominal, FK dan `ON DELETE RESTRICT`). Commit `00798e4` lulus CI GitHub Actions [run 48503505637](https://github.com/dekadii01/kresna-kelompok/actions/runs/48503505637): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B4 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| `TagihanDao` SQLite (`list`, `belumBayar`, sinkronisasi hunian bulanan lama) | R1 (database/`requireActor`), R4 (`penghuni`), R7 (`Clock`), B3 (tabel `pembayaran` untuk kolom `dibayar`) |
| Pembuatan tagihan saat check-in / perpanjangan / check-out | B2, B6, B7 dan `checkoutIn` R4 |
| Halaman Tagihan Sewa (pencari/pemilik) dan Belum Bayar | A2 (widget/tema/`AppScope`), A7 (navigasi) |

### 10 Desember 2026 — Bima / B3 (bagian mandiri)

Branch `codex/bima/b3-pembayaran` dibuat **berantai dari `codex/bima/b4-tagihan`** karena pembayaran divalidasi terhadap model `Tagihan`. Urutan gabung: B1 → B4 → B3.

- `lib/models/pembayaran.dart`: `Pembayaran` (snapshot nomor kamar, tanda penghuni sudah keluar), `PembayaranInput` (bulan 2000-01…2100-12, nominal Rp 1…1.000.000.000, tanggal bayar tidak di masa depan, wajib ada tagihan untuk penghuni/periode yang sama, total tidak melebihi tagihan, satu catatan per penghuni/periode, snapshot kamar dipertahankan saat ubah total), `DaftarPembayaran` (filter bulan/kos/nama tanpa beda kapital, urutan, total).
- `lib/database/pembayaran_schema.dart`: DDL final tabel `pembayaran` + index bulan untuk R1.
- `lib/database/pembayaran_repository.dart`: signature `listForOwner/getOwned/create/update/delete/exists`.
- Tes: `test/pembayaran/` termasuk alur cicilan bersama tagihan B4 (sebagian → ubah total → lunas → hapus mengembalikan sisa).

Adaptasi referensi: `models/pembayaran.dart` dan `PembayaranInput`/aturan `PembayaranDao`, ditulis ulang tanpa import dari referensi. Deposit tidak masuk tabel pembayaran (B5 terpisah).

Validasi lokal: 71 tes domain (B1 29 + B4 24 + B3 18) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih; DDL `pembayaran` diuji dengan `sqlite3` (unique penghuni/bulan, ubah total, CHECK nominal/bulan, `ON DELETE RESTRICT`). Commit `4e139c4` lulus CI GitHub Actions [run 48504307695](https://github.com/dekadii01/kresna-kelompok/actions/runs/48504307695): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B3 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| `PembayaranDao` SQLite dengan guard kepemilikan pemilik | R1 (database/`requireActor`), R4 (`penghuni`/kos milik), R7 (`Clock`, `DataException`/`AccessDenied`) |
| Halaman Pembayaran (daftar/filter/total) dan form catat/ubah/hapus dengan konfirmasi | A2 (widget/tema/`AppScope`), A7 (navigasi pemilik) |

### 10 Desember 2026 — Bima / B5 (bagian mandiri)

Branch `codex/bima/b5-deposit` dibuat **berantai dari `codex/bima/b3-pembayaran`** (memakai `SnapshotSewa` B1 dan menjaga satu urutan gabung B1 → B4 → B3 → B5).

- `lib/models/deposit.dart`: `DepositRecord` (disepakati/diterima/dikembalikan kumulatif, sisa dipegang, kekurangan, status, riwayat setelah keluar), `kolomCheckIn` dari snapshot pengajuan untuk B2, `DepositInput` (0 ≤ dikembalikan ≤ diterima ≤ disepakati, catatan ≤ 300, pembaruan tidak mengubah kesepakatan), `RingkasanDeposit` (hanya hunian dengan deposit, total dipegang terpisah dari pembayaran sewa).
- `lib/database/deposit_schema.dart`: definisi kolom `deposit_*` untuk dimasukkan R4/R1 ke `CREATE TABLE penghuni`; B5 tidak mengedit tabel milik R4.
- `lib/database/deposit_repository.dart`: signature `list/update`.
- Tes: `test/deposit/`.

Adaptasi referensi: `DepositRecord`/`DepositDao` dan `pages/shared/deposit_page.dart`, ditulis ulang tanpa import dari referensi. Tidak ada transfer, potongan atau refund otomatis.

Validasi lokal: 84 tes domain (B1 29 + B4 24 + B3 18 + B5 13) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih; kolom deposit diuji dengan `sqlite3` pada tabel `penghuni` tiruan (diterima ≤ disepakati, dikembalikan ≤ diterima, catatan ≤ 300). Commit `b5fe6e3` lulus CI GitHub Actions [run 48506136941](https://github.com/dekadii01/kresna-kelompok/actions/runs/48506136941): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B5 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| Kolom `deposit_*` pada tabel `penghuni` | R4/R1 memasukkan `DepositSchema.columns` |
| `DepositDao` SQLite (akses pemilik/penghuni, update dalam transaksi) | R1 (database/`requireActor`), R4, R7 (exception domain) |
| Pengisian `deposit_wajib` saat check-in | B2 |
| Halaman Deposit (daftar, form pemilik, tampilan baca penghuni) | A2 (widget/tema/`AppScope`) |

### 10 Desember 2026 — Bima / B6 (bagian mandiri)

Branch `codex/bima/b6-perpanjangan` dibuat **berantai dari `codex/bima/b5-deposit`** (memakai `KalenderSewa` B1 dan `JadwalTagihan` B4). Urutan gabung: B1 → B4 → B3 → B5 → B6.

- `lib/models/sewa_lanjutan.dart`: model bersama perpanjangan (B6) dan keluar (B7): jenis/status, label, pengajuan terbuka, satu pengajuan terbuka per hunian, pembatalan hanya untuk yang terbuka (perpanjangan disetujui sudah menjadi kontrak), validasi catatan/alasan keputusan.
- `lib/models/perpanjangan.dart`: `PenawaranPerpanjangan` (mulai tepat pada akhir kontrak; hunian bulanan lama mulai tanggal 1 bulan depan; harga kamar terbaru), `PerpanjanganInput` (1–12 bulan, catatan ≤ 300, kontrak berakhir ditolak, penawaran berubah ditolak, baris dengan harga terkunci), `KeputusanPerpanjangan` (alasan wajib saat menolak, tidak diputuskan dua kali, kontrak berubah ditolak, tagihan tambahan memakai `JadwalTagihan` dan ditolak bila bentrok dengan tagihan lama).
- `lib/database/sewa_lanjutan_schema.dart`: DDL final tabel `sewa_lanjutan` (bersama B6/B7) + index untuk R1.
- `lib/database/sewa_lanjutan_repository.dart`: signature `requestRenewal/list/cancel/decide`; `requestExit/confirmCheckout` menyusul di B7.
- Tes: `test/sewa_lanjutan/`.

Adaptasi referensi: `models/sewa_lanjutan.dart` dan `SewaLanjutanDao.renewalStart/requestRenewal/cancel/decide`, ditulis ulang tanpa import dari referensi. Pemeriksaan konflik periode tambahan tetap memakai `Availability.ensureIn` R5 di DAO; deposit tidak ditagih ulang.

Validasi lokal: 103 tes domain (B1 29 + B4 24 + B3 18 + B5 13 + B6 19) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih; DDL `sewa_lanjutan` diuji dengan `sqlite3` (satu pengajuan terbuka per hunian, CHECK jenis/durasi/harga dan status selesai, `user_id` menjadi null saat akun dihapus). Commit `d460116` lulus CI GitHub Actions [run 48507156882](https://github.com/dekadii01/kresna-kelompok/actions/runs/48507156882): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B6 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| `SewaLanjutanDao` SQLite (`requestRenewal/list/cancel/decide`) dan transaksi persetujuan (akhir kontrak + tagihan tambahan) | R1 (database/`requireActor`), R4 (hunian), R5 (`Availability.ensureIn` dengan `exceptResident`), R7 (`Clock`, exception domain) |
| Halaman Kelanjutan Sewa (form, riwayat, keputusan pemilik) | A2 (widget/tema/`AppScope`), B8 (tautan dari Kos Saya) |

### 10 Desember 2026 — Bima / B7 (bagian mandiri)

Branch `codex/bima/b7-keluar` dibuat **berantai dari `codex/bima/b6-perpanjangan`** (memakai `SewaLanjutan` B6 dan `Pengajuan` B1). Urutan gabung: B1 → B4 → B3 → B5 → B6 → B7. Tidak ada tabel baru; B7 memakai `sewa_lanjutan` dari B6.

- `lib/models/pengajuan_keluar.dart`: `PengajuanKeluarInput` (rencana hari ini s.d. 365 hari, tidak melewati akhir kontrak yang masih berjalan, catatan ≤ 300, baris jenis keluar tanpa periode/harga), `RencanaKeluar.cekBolehDitarik` (rencana disetujui tidak dapat ditarik bila kamar atau akun penghuni sudah memiliki reservasi sebelum check-in yang berakhir setelah rencana), `barisKeputusan` (persetujuan hanya mengubah status, tidak mengisi `tanggal_keluar`), `cekKonfirmasiCheckout` (hanya rencana disetujui, tanggal aktual antara tanggal masuk dan hari ini), `penutupanSaatCheckout` (keluar terbuka → selesai dengan tanggal aktual, perpanjangan menunggu → dibatalkan, riwayat lain tetap).
- `lib/database/sewa_lanjutan_repository.dart`: ditambah `requestExit` dan `confirmCheckout`.
- Tes: `test/sewa_lanjutan/pengajuan_keluar_test.dart`.

Adaptasi referensi: `SewaLanjutanDao.validateExitDate/requestExit/cancel/confirmCheckout` dan bagian penutupan pada `PenghuniDao.checkoutIn`, ditulis ulang tanpa import dari referensi. Proses `checkoutIn` sendiri tetap milik R4; B7 menyediakan perubahan status pengajuan yang dipanggil di dalamnya.

Validasi lokal: 117 tes domain (B1 29 + B4 24 + B3 18 + B5 13 + B6 19 + B7 14) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih. Commit `5945e98` lulus CI GitHub Actions [run 48507820501](https://github.com/dekadii01/kresna-kelompok/actions/runs/48507820501): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B7 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| `requestExit/cancel/confirmCheckout` di `SewaLanjutanDao` | R1 (database/`requireActor`), R4 (`checkoutIn` yang menerapkan `penutupanSaatCheckout` dan `JadwalTagihan.dihapusSaatCheckout`), R7 (`Clock`, exception domain) |
| Rencana keluar disetujui membuka jadwal berikutnya | R5 (`Availability`) |
| Form keluar, daftar/keputusan pemilik, konfirmasi check-out | A2 (widget/tema/`AppScope`), B8 (tautan dari Kos Saya) |

### 10 Desember 2026 — Bima / B2 (bagian mandiri)

Branch `codex/bima/b2-checkin` dibuat **berantai dari `codex/bima/b7-keluar`** (memakai `Pengajuan` B1, `JadwalTagihan` B4 dan `DepositRecord` B5). Urutan gabung: B1 → B4 → B3 → B5 → B6 → B7 → B2.

- `lib/models/check_in.dart`: `CheckIn.cek` (hanya reservasi sebelum check-in, mulai tanggal masuk sampai sebelum akhir sewa, kamar harus kosong aktual, akun belum punya hunian aktif), `CheckIn.barisPenghuni` (tanggal masuk aktual, kontrak/harga/deposit dari snapshot), `CheckIn.tagihanAwal` (tagihan mengikuti kontrak meski check-in terlambat, harga snapshot), `Pembatalan.cekOlehPemilik` (alasan wajib ≤ 240, hanya reservasi sebelum check-in, tidak datang mulai tanggal masuk), `Pembatalan.baris` (status dibatalkan, alasan, tanda tidak datang; periode terlepas karena tidak lagi berstatus reservasi).
- `lib/database/pengajuan_repository.dart`: ditambah `checkIn` dan `cancelByOwner`.
- Tes: `test/reservasi/check_in_test.dart`.

Adaptasi referensi: `PengajuanDao.checkIn/cancelByOwner` dan `pages/shared/cancellation_sheet.dart`, ditulis ulang tanpa import dari referensi. Tidak ada denda, transfer atau refund otomatis.

Validasi lokal: 129 tes domain (B1 29 + B4 24 + B3 18 + B5 13 + B6 19 + B7 14 + B2 12) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih. Commit `33ac7a5` lulus CI GitHub Actions [run 48508410849](https://github.com/dekadii01/kresna-kelompok/actions/runs/48508410849): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B2 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| Transaksi `checkIn` (penghuni + `penghuni_id` + tagihan awal) dan `cancelByOwner` di `PengajuanDao` | R1 (database/`requireActor`), R4 (tabel `penghuni` dengan kolom `akhir_sewa`, `harga_sewa`, `kontrak_mulai`, `deposit_*`), R5 (`Availability.ensureIn`), R7 (`Clock`, exception domain) |
| Tombol check-in, Catat tidak datang dan sheet alasan pembatalan | A2 (widget/sheet/tema/`AppScope`) |

### 10 Desember 2026 — Bima / B8 (bagian mandiri)

Branch `codex/bima/b8-kos-saya-dashboard` dibuat **berantai dari `codex/bima/b2-checkin`** karena menggabungkan model B1–B7. Urutan gabung: B1 → B4 → B3 → B5 → B6 → B7 → B2 → B8.

- `lib/models/dashboard_pemilik.dart`: `DashboardPemilik.hitung` (pembayaran diterima hanya periode bulan berjalan, Belum Bayar dari `RingkasanTagihan.belumBayar` dengan penghuni dihitung sekali, pengajuan menunggu, kelanjutan terbuka, deposit dipegang terpisah dari pendapatan sewa; kamar kosong tidak pernah negatif, tingkat hunian).
- `lib/models/kos_saya.dart`: `KosSaya.tentukan` (tamu, hunian aktif, menunggu check-in, menunggu keputusan, belum terhubung; tab tetap tersedia tanpa hunian), `pengajuanTampil` (yang terbuka + tiga riwayat terakhir), `pesanKosong`, `RingkasanHunian.hitung` (total sisa, tagihan berikut, jumlah terlambat, deposit, kelanjutan terbuka, jumlah barang).
- `lib/database/dashboard_repository.dart`: signature `dashboard`.
- Tes: `test/kos_saya/`.

Adaptasi referensi: `OwnerDashboard`, `PembayaranDao.dashboard`, `pages/pemilik/dashboard_pemilik_page.dart` dan `pages/penghuni/kos_saya_page.dart`, ditulis ulang tanpa import dari referensi.

Validasi lokal: 140 tes domain (B1 29 + B4 24 + B3 18 + B5 13 + B6 19 + B7 14 + B2 12 + B8 11) lulus di harness Dart offline; `dart analyze --fatal-infos` pada file domain tanpa isu; `dart format --set-exit-if-changed lib test` bersih. Commit `53cf3a5` lulus CI GitHub Actions [run 48515561708](https://github.com/dekadii01/kresna-kelompok/actions/runs/48515561708): format, verifikasi referensi, `flutter analyze --fatal-infos`, dan `flutter test` (Flutter 3.47.2).

Belum terhubung (B8 belum selesai):

| Bagian | Menunggu |
| --- | --- |
| Jumlah kos/kamar/penghuni aktif/kamar direservasi untuk dashboard | R2, R3, R4, R5 |
| `tenancyDetail` hunian aktif dan jumlah barang untuk Kos Saya | R4, A6 |
| Halaman Kos Saya dan Dashboard pemilik, tautan ke Tagihan/Deposit/Kelanjutan/Barang | A1 (sesi), A2 (widget/tema/`AppScope`), A7 (shell/navigasi) |
