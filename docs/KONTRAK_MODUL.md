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
