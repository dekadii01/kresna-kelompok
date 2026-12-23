# Handoff A5 — Favorit, ulasan dan moderasi

Anggota **Saya / dekadii01**, 15 Desember 2026. Branch
`codex/saya/a5-favorit-ulasan`, berantai dari A4 `1c6fadc` (A3/A7/A1/A2).
Status **Berjalan — menunggu R1/R2/R7 dan pemasangan R6**. Tidak merge main.

## Implementasi dan acuan

- FavoritPage diadaptasi dari snapshot Flutter: judul, empty state tamu/akun,
  kartu tersimpan, catatan kos penuh/tersembunyi, tombol Cari dan detail A4.
- ReviewEditor diekstrak/adaptasi dari detail referensi: bintang 1–5,
  komentar 5–600 karakter, edit prefilled, validasi inline, busy dan retry.
- ReviewModeration diadaptasi dari kelola_kos_page referensi, sebagai komponen
  terpisah milik A5. R6 memasang titik masuknya tanpa menyalin seluruh halaman.
- Token monokrom/DM Sans, KosCard, sheet, tombol, fieldDecoration dan DataLoader
  bersama dipakai. Tidak ada aset/dependensi baru atau salinan source runtime
  dari folder referensi. Foto sumber tetap mengikuti assets/sources.md referensi.

## SQLite dan registrasi R1/R7

R1 memasang `SocialSchema.favorit` dan `SocialSchema.ulasan` di database bersama,
setelah users/kos. DDL mengikuti tabel referensi: FK cascade, unique user/kos,
CHECK rating dan panjang komentar. Tidak dipanggil dari UI, tidak open/seed/reset
DB baru. Bila tabel sudah ada, jangan create ulang; R1 menentukan migrasi/version
berdasarkan database aktual. Tes A5 membuat DB sementara baru, bukan bukti migrasi
aplikasi lama karena bootstrap R1 belum tersedia.

```dart
final favorites = FavoritDao(db);
final reviews = UlasanDao(db, today: clock.today); // WITA dari R7
final social = SocialServices(
  favorites: favorites,
  reviews: reviews,
  listings: (ids) async {
    // Adaptasi hasil KosDao R2 pada koneksi db yang sama ke SearchListing A3.
    // Panggil listListings(onlyPublic:false, ids:ids).
    // Jangan membatasi ke searchable: kos tersembunyi/penuh tetap tersimpan.
    return adapter.listListings(onlyPublic: false, ids: ids);
  },
);
KoswataBootstrapApp(
  openAuth: () async => users,
  socialServices: social,
  searchServices: SearchServices(repository: searchAdapter, calendar: calendar),
  detailServices: DetailServices(repository: detailAdapter),
);
```

Potongan `adapter/clock/users` adalah contoh wiring, bukan implementasi tersembunyi.
Jika IDs kosong, tidak melakukan query listing; adapter hilang dengan favorit
tersimpan memberi error/retry, bukan daftar kosong palsu. SearchListing adalah
proyeksi baca saja. Visibilitas detail tetap diperiksa DetailRepository A4.

Root memasang SocialScope dan otomatis memakai DAO favorit pada SearchServices,
ulasan pada DetailServices, serta ReviewEditor sebagai editor default. Callback
A3/A4 yang secara eksplisit diberikan caller tetap diprioritaskan. Favorit menjadi
body tab default A7 (tanpa bottom navigation kedua). Jangan menghubungkan query
ke database lain. Runtime default tetap menunggu bootstrap R1/R7 di splash.

## Signature dan otorisasi

- `FavoritDao(Database)` implements SearchFavorites:
  `kosIds(actorId) -> Set<int>`, `toggle(actorId,kosId) -> void`.
  Sesuai kontrak A3, toggle tidak mengembalikan bool seperti DAO referensi.
- `UlasanDao(Database,{required today})` implements DetailReviews:
  `forKos(kosId)`, `deleteOwn(actorId,kosId)`.
- Tambahan `mine(actorId)`, `save(actorId,kosId,rating,comment) -> bool`
  (true buat, false ubah), `forAdmin(actorId,kosId)`, `adminDelete(actorId,id)`.
- DTO baca memakai DetailReview A4; tidak ada model/tabel ulasan kedua.
- Semua baca privat/mutasi memeriksa aktor/role/status aktif langsung di SQLite,
  pada transaksi yang sama. ID actor harus berasal dari sesi caller, bukan ID
  target dari input pengguna. Tidak ada API baca favorit pengguna lain.
- Save melakukan upsert milik aktor per kos, menolak kos hilang/kos sendiri,
  mempertahankan ID saat edit. Komentar di-trim, tanggal disuplai R7.
- deleteOwn hanya menyentuh pasangan actor/kos; adminDelete memakai ID ulasan
  dan role admin. Moderasi tidak tersedia bagi pemilik biasa.
- `requireSocialActor` adalah guard lokal domain A5 yang menerima executor,
  tanpa koneksi/sesi baru. R1 dapat menyatukan dengan requireActor ketika API
  tersedia. Tidak membuat transaksi bersarang antar-DAO.
- `forKos` adalah baca publik yang setara referensi. A4 memeriksa visibilitas
  detail sebelum menampilkan ulasan. Layar moderasi menggunakan forAdmin.
- SocialFailure.message aman untuk validasi UI. Error SQLite lain ditampilkan
  generik, tidak membocorkan SQL/path. Bintang/komentar terkunci selama simpan.

## Rating, refresh, dan sambungan R6

AVG/COUNT ulasan dihitung langsung dari tabel oleh query listing/detail R2,
bukan cache rating baru. Setelah mutasi UI memanggil AppState.bump sehingga
DataLoader daftar/detail yang terpasang memuat ulang, termasuk setelah kembali
ke tab yang sudah dibuka. DAO sendiri tidak memiliki BuildContext.

```dart
// Tombol Kelola ulasan pada detail Kelola Kos R6:
showReviewModeration(context, kos.id, kos.nama);
```

Sheet memeriksa admin, memuat ulasan lewat forAdmin, meminta konfirmasi hapus,
mencegah aksi ganda, lalu bump agar daftar/rating dimuat ulang. Tidak mengambil
alih Kelola Kos R6. R6 tetap bertanggung jawab query agregat setelah invalidasi.
A7 `pencariSummary` tetap hook gabungan A5/R4; R4 belum tersedia, tidak mengganti
ringkasan hunian dengan hitungan palsu.

## Pemeriksaan dan batas integrasi

Analyze bersih, seluruh 86 tes lulus (15 tes A5 baru), format file berubah bersih,
dan 106 hash referensi tetap utuh. Build APK debug berhasil. Tidak ada Android terhubung, belum review HP.
Hasil validasi akhir dicatat pada docs/PROGRES.md. Tes A5 mencakup SQLite file
sementara, isolasi aktor, validasi, unique/FK, perubahan AVG, data setelah buka
ulang, favorit tersembunyi, editor dan konfirmasi moderasi. Fixture R1/R2 hanya
untuk tes. Tidak ada akun demo/database bisnis kedua dalam runtime.

Belum selesai end-to-end produksi: R1 schema/registry/bootstrap, R2 adapter
listing dan agregat rating, R7 tanggal WITA, R6 titik masuk moderasi.
Urutan review/integrasi: A2 → A1 → A7 → A3 → A4 → A5. Jangan merge main otomatis.
