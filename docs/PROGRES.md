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
