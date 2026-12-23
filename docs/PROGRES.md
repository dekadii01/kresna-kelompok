# Progres Implementasi Target Kelompok

Baseline: **5 Desember 2026**. Setup repository/scaffold/referensi adalah persiapan bersama oleh anggota pertama. Tidak ada paket fitur di bawah yang selesai hanya karena referensinya tersedia.

Status yang dipakai: **Belum dimulai**, **Berjalan**, **Berjalan — menunggu <ID>**, **Siap review**, **Sudah merge — menunggu uji HP**, **Selesai**. Status Selesai memerlukan implementasi terhubung, pemeriksaan sesuai AGENTS, dan review. Push branch saja belum berarti sudah masuk main.

| ID | Anggota | Fitur | Status | Branch / PR | Bukti validasi / commit |
| --- | --- | --- | --- | --- | --- |
| A1 | Saya | Auth dan sesi | Sudah merge — menunggu uji HP | [PR #2](https://github.com/dekadii01/kresna-kelompok/pull/2), merged ke main | 14 Desember: DAO SQLite dan UI auth/sesi diuji; analyze bersih, 33 tes target lulus; lihat HANDOFF_A1.md. |
| A2 | Saya | Fondasi UI/state bersama | Sudah merge — menunggu uji HP | [PR #1](https://github.com/dekadii01/kresna-kelompok/pull/1), merged ke main | 14 Desember 2026: tema/widget/state/DataLoader terpasang; analyze bersih, 18 tes lulus; lihat HANDOFF_A2.md. |
| A3 | Saya | Beranda dan pencarian | Sudah merge — menunggu uji HP | [PR #4](https://github.com/dekadii01/kresna-kelompok/pull/4), merged ke main | UI/filter/kontrak baca teruji; analyze bersih, 53 tes target lulus, APK debug; HANDOFF_A3.md. |
| A4 | Saya | Detail kos dan kontak | Sudah merge — menunggu uji HP | [PR #13](https://github.com/dekadii01/kresna-kelompok/pull/13), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit 1c6fadc; validasi branch A4: 71 tes/analyze/APK. Terhubung ke AppDatabase R1 di `codex/saya/integrasi-data-a4-a8`. |
| A5 | Saya | Favorit, ulasan, moderasi | Sudah merge — menunggu uji HP | [PR #14](https://github.com/dekadii01/kresna-kelompok/pull/14) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit fa6b67b; validasi branch A5: 86 tes/analyze/APK. Terhubung ke AppDatabase R1 di `codex/saya/integrasi-data-a4-a8`. |
| A6 | Saya | Barang penghuni | Sudah merge — menunggu uji HP | Masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 18 Desember: DAO SQLite dan UI daftar/form/detail; analyze bersih, 74 tes target lulus, APK debug; HANDOFF_A6.md. Terhubung ke AppDatabase R1 di `codex/saya/integrasi-data-a4-a8`. |
| A7 | Saya | Profil dan navigasi | Sudah merge — menunggu uji HP | [PR #3](https://github.com/dekadii01/kresna-kelompok/pull/3), merged ke main | Shell/profil tersedia; analyze bersih, 41 tes target lulus, APK debug berhasil; lihat HANDOFF_A7.md. |
| A8 | Saya | Admin kelola user | Sudah merge — menunggu uji HP | Masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 18 Desember: DAO/UI admin; analyze bersih, 97 tes target lulus, APK debug; HANDOFF_A8.md. Terhubung ke AppDatabase R1 di `codex/saya/integrasi-data-a4-a8`. |
| R1 | Rezya | Database/schema/seed | Sudah merge — menunggu uji HP | [PR #17](https://github.com/dekadii01/kresna-kelompok/pull/17) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: AppDatabase, schema inti, seed sekali, requireActor, model dasar; analyze bersih, 93 tes lulus, APK debug berhasil; lihat HANDOFF_R1.md. |
| R2 | Rezya | Kelola kos | Sudah merge — menunggu uji HP | [PR #19](https://github.com/dekadii01/kresna-kelompok/pull/19) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: KosDao, adapter pencarian A3, Daftar/Form/Ringkasan/Hapus Kos; analyze bersih, 122 tes lulus; APK + review emulator; lihat HANDOFF_R2.md. |
| R3 | Rezya | Kamar dan biaya | Sudah merge — menunggu uji HP | [PR #20](https://github.com/dekadii01/kresna-kelompok/pull/20) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: KamarDao, Daftar/Form/Rincian Kamar, tab Kamar; analyze bersih, 132 tes lulus; APK + review emulator; lihat HANDOFF_R3.md. |
| R4 | Rezya | Penghuni dan checkout aktual | Sudah merge — menunggu uji HP | [PR #21](https://github.com/dekadii01/kresna-kelompok/pull/21) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: PenghuniDao + checkoutIn bersama, Daftar/Form Penghuni, tab Penghuni; analyze bersih, 146 tes lulus; APK + review emulator; lihat HANDOFF_R4.md. |
| R5 | Rezya | Ketersediaan periode | Sudah merge — menunggu uji HP | [PR #18](https://github.com/dekadii01/kresna-kelompok/pull/18) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: Availability, trigger, status/hitungan, penjelasan jadwal; analyze bersih, 111 tes lulus (18 R5); lihat HANDOFF_R5.md. |
| R6 | Rezya | Admin dashboard/verifikasi/kos | Sudah merge — menunggu uji HP | [PR #22](https://github.com/dekadii01/kresna-kelompok/pull/22) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: AdminDao, Dashboard/Verifikasi/Kelola Kos admin; analyze bersih, 153 tes lulus; APK + review emulator; lihat HANDOFF_R6.md. |
| R7 | Rezya | Waktu/validator/exception bersama | Sudah merge — menunggu uji HP | [PR #16](https://github.com/dekadii01/kresna-kelompok/pull/16), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 23 Desember 2026: Clock WITA, WitaCalendar, validator, exception; analyze bersih, 75 tes lulus (22 tes R7); lihat HANDOFF_R7.md. |
| B1 | Bima | Pengajuan sewa dan reservasi | Sudah merge — menunggu uji HP | [PR #5](https://github.com/dekadii01/kresna-kelompok/pull/5), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B2 | Bima | Check-in/pembatalan/no-show | Sudah merge — menunggu uji HP | [PR #11](https://github.com/dekadii01/kresna-kelompok/pull/11) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B3 | Bima | Pembayaran | Sudah merge — menunggu uji HP | [PR #7](https://github.com/dekadii01/kresna-kelompok/pull/7) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B4 | Bima | Tagihan dan Belum Bayar | Sudah merge — menunggu uji HP | [PR #6](https://github.com/dekadii01/kresna-kelompok/pull/6) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B5 | Bima | Deposit manual | Sudah merge — menunggu uji HP | [PR #8](https://github.com/dekadii01/kresna-kelompok/pull/8) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B6 | Bima | Perpanjangan | Sudah merge — menunggu uji HP | [PR #9](https://github.com/dekadii01/kresna-kelompok/pull/9) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B7 | Bima | Pengajuan keluar | Sudah merge — menunggu uji HP | [PR #10](https://github.com/dekadii01/kresna-kelompok/pull/10) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |
| B8 | Bima | Kos Saya/dashboard pemilik | Sudah merge — menunggu uji HP | [PR #12](https://github.com/dekadii01/kresna-kelompok/pull/12) (ditutup), masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Kontrak domain oleh Bima; DAO/halaman/pemasangan oleh Saya di `codex/saya/b1-b8-integrasi` (23 Desember); lihat HANDOFF_INTEGRASI_B1_B8.md. |

## Catatan integrasi

- 23 Desember 2026: seluruh paket A1–A8, R1–R7 dan B1–B8 sudah masuk main lewat PR #24
  (merge commit `c0967d2`). Yang tersisa: uji HP fisik. Rinciannya di catatan paling bawah.
- 16 Desember 2026: PR #1–#4 sudah di-approve Bima dan merged berurutan ke main.
- Catatan bertanggal sebelum 16 Desember di bawah adalah riwayat; tabel dan catatan integrasi terbaru menjadi status sekarang.
- Semua anggota memakai identitas sendiri dan branch paket sesuai AGENTS.
- Simpan keputusan perubahan kontrak di KONTRAK_MODUL; catatan pengerjaan nyata dapat ditambahkan di bawah dengan tanggal, anggota, ID, hasil dan dependensi.
- 23 Desember 2026 (Rezya, atas permintaan pengguna, branch `codex/rezya/izin-internet`
  dari main): `android/app/src/main/AndroidManifest.xml` kini memiliki
  `android.permission.INTERNET` agar tile peta OpenStreetMap (form kos R2, detail A4)
  dan foto fallback termuat di build release, bukan hanya debug/profile. Bukti:
  `flutter build apk --release --no-pub` berhasil (52,7 MB) dan `aapt dump permissions`
  menampilkan `uses-permission: android.permission.INTERNET`. Tidak ada perubahan Dart;
  data bisnis tetap SQLite lokal. Peta baru terlihat setelah R2/A4 masuk main.
  Ditambah `<queries>` intent `android.intent.action.VIEW` skema `https` untuk
  `url_launcher` (package visibility Android 11+): tombol WhatsApp `https://wa.me/...`
  dan Maps `https://www.google.com/maps/...` pada detail A4. Diverifikasi lewat
  `aapt dump xmltree` APK release (queries memuat PROCESS_TEXT dan VIEW https).
  Uji tombol di perangkat menunggu A4 masuk main.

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

### 23 Desember 2026 — Saya / integrasi A4–A8 ke database bersama

- Branch `codex/saya/integrasi-data-a4-a8`: basis `codex/saya/r3-r4-perbaikan-review` (rantai R1–R7
  + perbaikan), digabung dengan `codex/saya/a5-a8-penyatuan`. Branch anggota lain tidak diubah.
- Schema v2: tabel `favorit`, `ulasan` (A5) dan `barang` (A6) didaftarkan ke `AppSchema`.
  Perangkat dengan database v1 menerima tabel kosong tanpa seed ulang; seed demo
  ulasan/favorit/barang referensi hanya masuk pada database baru.
- `main()` memasang detail A4 (`KosDetailRepository`), favorit/ulasan/moderasi A5, barang A6
  dan tab User A8 lewat `ConnectedServices` setelah Splash membuka database.
- Profil pencari memuat ringkasan favorit/ulasan/hunian dan pintu sementara Barang Saya
  sampai Kos Saya B8 masuk. Picker lokasi R2 memakai `MapPin` A4.
- `deleteUser` A8 melewati tabel domain yang belum terdaftar (`pengajuan` B1).
- Helper tes auth A1 memberi waktu nyata tambahan selama spinner berjalan; sebelumnya
  sesekali gagal `pumpAndSettle timed out` saat mesin sibuk.
- Validasi: analyze bersih, 244 tes lulus, APK debug berhasil. Belum direview di
  HP/emulator karena tidak ada perangkat terhubung.
- Dependensi: form pengajuan B1, tagihan/pembayaran B3–B7 dan Kos Saya/dashboard B8 belum
  terpasang. Schema Bima berikutnya memakai `version: 3` dan `since: 3`.

### 23 Desember 2026 — Saya / integrasi B1–B8 (alur sewa lengkap)

- Branch `codex/saya/b1-b8-integrasi`: basis integrasi A4–A8, digabung dengan branch B1–B8 Bima
  (commit asli dipertahankan) dan `codex/rezya/izin-internet`. Dikerjakan atas permintaan
  pengguna; branch anggota lain tidak diubah.
- Schema v3, enam DAO alur sewa, dan semua halaman pencari/pemilik terpasang di `koswataApp()`.
  Tidak ada lagi menu yang menampilkan "belum tersedia" pada aplikasi utuh.
- Tampilan: ikon peluncur Koswata, ikon kalender, label Hubungi WhatsApp tidak terpotong,
  keyboard tidak muncul lagi setelah memilih tanggal.
- Tes: helper tunggu memakai jawaban isolate SQLite, bukan jeda tetap, agar stabil di mesin sibuk.
- Validasi: analyze bersih, 408 tes lulus, APK debug berhasil. Di emulator Android 15:
  tamu, pencari (ajukan sewa), pemilik (terima, check-in), admin, dan pembaruan APK tanpa
  kehilangan data/sesi. Bukti: `docs/bukti/integrasi-b1-b8/`. Belum dicoba di HP fisik.
- Merge ke main: lihat catatan berikutnya.

### 23 Desember 2026 — Saya / merge ke main

- PR #24 di-merge ke main atas keputusan ketua kelompok (merge commit `c0967d2`, bukan squash),
  sehingga commit setiap anggota tetap tercatat atas nama masing-masing. PR ini tidak melalui
  review tertulis dari anggota lain di GitHub.
- Semua branch anggota sudah termasuk di main; tidak ada commit yang tertinggal. PR #5, #13,
  #15, #16 dan #23 tercatat merged. PR #6–#12, #14 dan #17–#22 ditutup karena isinya sudah
  masuk lewat PR #24, bukan karena ditolak. Branch tidak dihapus.
- CI main lulus: format, analyze dan seluruh tes.
- Belum: uji di HP fisik, peta dengan internet, serta pembayaran, perpanjangan dan check-out
  secara manual (baru lewat tes otomatis). Status menjadi Selesai setelah itu lulus.

### 23 Desember 2026 — Saya / uji manual alur sewa di emulator

- Emulator Android 15 (AVD Koskoo_API35) dengan internet, APK debug dengan kode yang sama dengan
  main. Pencari Dimas dan pemilik Rani, Kos Lumbung kamar D1.
- Peta: petak OpenStreetMap dan pin tampil; Buka di Google Maps membuka Google Maps; Buka
  WhatsApp membuka tautan wa.me di Chrome (WhatsApp tidak terpasang, tidak ada pesan terkirim).
- Pembayaran: nominal di atas tagihan ditolak; Rp 400.000 dari Rp 950.000 menjadi Dibayar
  sebagian, sisa Rp 550.000; setelah dilunasi hilang dari Belum lunas dan pencari melihat Lunas.
- Perpanjangan 1 bulan: akhir kontrak 23 Jan menjadi 23 Feb 2027, tagihan tambahan dibuat, tagihan
  lama tetap Lunas. Selama satu pengajuan masih terbuka, pengajuan lain terkunci.
- Keluar: setelah rencana disetujui kamar tetap terisi (6 aktif). Setelah check-out aktual kamar
  kosong 3 menjadi 4 dan terisi 6 menjadi 5, tagihan mendatang yang belum dibayar batal, riwayat
  lama tetap terbaca oleh Dimas.
- Tidak ada crash atau galat aplikasi di log. Bukti: `docs/bukti/integrasi-b1-b8/uji-*.png`.
- Catatan: setelah check-out, kartu pengajuan lama di Kos Saya masih bertuliskan "Sudah check-in".
  Teksnya sama dengan referensi, jadi tidak diubah.
- Belum dicoba manual: deposit bernominal, pembatalan reservasi, tidak datang, dan HP fisik.

### 23 Desember 2026 — Saya / penyesuaian ketentuan dosen

- Menu bawah semua role memakai `BottomNavigationBar`; ukuran dan posisi ikon/teks sama dengan sebelumnya (diukur lewat tes widget, dan tangkapan layar menu pencari di emulator identik).
- Ulasan, koordinat kos, alasan penolakan pengajuan, catatan penolakan verifikasi, dan filter harga memakai `Form` + `TextFormField` dengan validator. Kolom pencarian daftar tetap `TextField` karena bukan form.
- Pesan error ulasan kini tampil di bawah kolom komentar; koordinat yang bukan angka mendapat pesan sendiri.
- Pemeriksaan: 409 tes lulus setelah perubahan kode aplikasi; tes navigasi, ulasan, dan kos yang ditambah sesudahnya lulus; build APK release berhasil.
- Di emulator sudah dilihat: menu pencari, filter harga, dan validasi ulasan. Form koordinat, kedua form penolakan, serta menu pemilik/admin belum dilihat di emulator.

### 23 Desember 2026 — Saya / uji seluruh fitur dan perbaikan hasil uji

- Emulator Android 15 (AVD Koskoo_API35), APK release. Semua paket A1–A8, R1–R7, dan B1–B8
  dijalankan dari UI sambil direkam (video disimpan di luar repo).
- Menutup butir yang sebelumnya belum dicoba: deposit Rp 500.000 diterima saat check-in dan
  dikembalikan setelah check-out; pembatalan oleh pencari dan oleh pemilik dengan alasan;
  tidak datang. Status dan alasan tampil di daftar pengajuan.
- Perbaikan 1: kalender tanpa pilihan kini terbuka di hari ini (dibatasi rentang), bukan di
  tanggal terakhir. Dua tes yang memakai perilaku lama disesuaikan dengan jam tes tetap.
- Perbaikan 2: kembali dari Maps/WhatsApp tidak lagi memuat ulang halaman bila akun dan hari
  tidak berubah, sehingga posisi gulir Detail Kos bertahan. Ada tes baru di `app_state_test.dart`.
- Kedua perilaku lama itu juga ada di referensi; ini penyimpangan yang disengaja.
- Belum dicoba: HP fisik dan mengambil foto dengan kamera (foto galeri berhasil).
- Validasi: format dan analyze bersih, 409 tes lulus. Setelah APK rekaman dibuat, sumber tanggal
  kalender diganti dari jam perangkat ke Clock WITA; bagian ini hanya diperiksa lewat tes.
