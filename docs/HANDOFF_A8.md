# Handoff A8 — Admin kelola user

Anggota **Saya / dekadii01**, 18 Desember 2026. Branch
`codex/saya/a8-admin-user`, berantai dari A6 `68a6541` (fondasi A2/A1/A7/A3 dan
catatan integrasi PR #15). A4/A5 masih pada branch terpisah; jangan menyamakan
angka tes atau status integrasinya dengan branch ini.
Status **Berjalan — menunggu R1/R4 dan schema bersama untuk produksi**.

## Perilaku dan acuan UI

Adaptasi `pages/admin/kelola_user_page.dart` dan metode kelola user pada
`database/user_dao.dart` snapshot Koswata. Tidak mengimpor source referensi langsung.

- Tab User A7 membuka Kelola User secara default, body tanpa bar navigasi kedua.
  Daftar/kartu, statistik total/aktif/nonaktif, cari nama/email, dropdown role/
  status, reset/hasil kosong dan footnote mengikuti hierarki referensi.
- Detail berupa sheet: nama/email, role/status/tanggal daftar, verifikasi/jumlah
  kos untuk pemilik, dan tautan penghuni aktif untuk pencari.
- Super Admin menampilkan penjelasan akun dilindungi. Tombol hapus pemilik berkos
  dinonaktifkan dengan alasan. DAO memeriksa lagi, termasuk bila kos ditambahkan
  sesudah sheet dibuka.
- Aktif/nonaktif dan hapus memakai konfirmasi referensi. Operasi ganda dikunci
  per aktor/target sejak sebelum penutupan detail sampai konfirmasi/mutasi selesai.
- Detail dimuat ulang lewat summaryForAdmin, bukan semata snapshot kartu lama.
  expectedActive menolak perubahan status yang sudah berubah saat konfirmasi.
- Tidak ada palette/font/aset/dependensi baru. Memakai InfoRow pusat dari A6/A4
  yang aman untuk label panjang. Dropdown tetap satu baris dan elipsis pada ruang
  sempit, dengan label lengkap pada semantics/teks sumber.

## API dan penyambungan R1/A7

`UserDao` yang sudah menyediakan AuthRepository A1 kini juga mengimplementasikan
`AdminUserRepository`. Tidak membuka koneksi/seed/database kedua atau mengganti
metode auth. Model UserSummary yang sudah ada dipakai kembali.

```dart
final users = UserDao(db, today: clock.today); // koneksi DB R1 dan WITA R7
KoswataBootstrapApp(
  openAuth: () async => users,
  adminUsers: users,
  // Pertahankan barangDao A6 dan wiring A3/A4/A5/Bima lainnya saat integrasi.
);
```

Root memasang AdminUserScope di atas Navigator. KelolaUserPage default pada
AppPage.user memakai scope tersebut; featureBuilders[AppPage.user] eksplisit
caller tetap diprioritaskan. Tanpa repository tampil error/retry, bukan daftar
kosong palsu. Entry default tetap menunggu openAuth/bootstrap R1/R7 di splash.

Signature A8 pada UserDao:

```dart
Future<List<UserSummary>> listForAdmin(int actorId);
Future<UserSummary> summaryForAdmin(int actorId, int userId);
Future<void> setActive(int actorId, int userId, bool active, {bool? expectedActive});
Future<void> deleteUser(int actorId, int userId);
```

ActorId wajib berasal sesi admin caller. Semua read privat/mutasi menjalankan
_requireAdmin pada transaksi yang sama; role/status diambil dari SQLite setiap
kali, bukan dipercaya dari UI/preferences. Target hilang ditolak. Ringkasan dan
detail hanya memilih kolom metadata, tidak memuat hash/salt ke hasil admin.
AdminUserFailure.message aman untuk toast; kegagalan SQL lain diberi pesan umum.
Tidak menambahkan adminStats/decideOwner atau linkableSeekers milik R6/R4.

## Penghapusan dan kontrak schema bersama

A8 tidak menambah/mengubah schema atau migrasi. R1 tetap mengintegrasikan tabel
final dan menyalakan FK. Query membutuhkan kos.owner_id, penghuni.user_id serta
tanggal_keluar, dan tabel favorit/ulasan/pengajuan dengan user_id. Metode ini
memerlukan schema bersama lengkap, bukan hanya tabel auth. Tabel yang belum
tersedia menyebabkan mutasi rollback, tidak dilewati diam-diam.

Dalam satu transaksi deleteUser:

1. Periksa admin aktif dan target terbaru. Tolak seluruh akun role admin
   (termasuk diri sendiri), lalu tolak akun yang masih memiliki kos.
2. Set user_id seluruh relasi penghuni target menjadi null. Tidak mengubah
   kamar_id, tanggal keluar/masuk, nama snapshot atau nilai deposit.
3. Hapus favorit, ulasan dan pengajuan target sesuai DAO/skema referensi.
4. Hapus akun. FK sewa_lanjutan.user_id ON DELETE SET NULL mempertahankan baris
   dan snapshot pemohon. Tabel keuangan/barang tetap tertaut penghuni yang sama.

Tidak memanggil checkout, mengosongkan kamar aktual, membuat refund, menghapus
penghuni/pembayaran/tagihan/barang, atau menggandakan algoritme ketersediaan.
Pengajuan sewa target dihapus mengikuti referensi (termasuk komitmen reservasi
belum check-in); penghapusan akun adalah aksi admin, bukan alur pembatalan/no-show
Bima. Efek ini dijelaskan dalam konfirmasi supaya tidak tersembunyi.
Rating mengikuti AVG/COUNT tabel ulasan R2/A5; setelah ulasan target terhapus,
agregat dihitung ulang saat data terkait dimuat ulang. AppState.bump dipanggil
setelah mutasi berhasil. Auth A1 akan menolak login dan memutus sesi lama pada
refresh/resume untuk target nonaktif/hilang; tidak ada sinkronisasi antarperangkat.

R1 harus mempertahankan FK penghuni.user_id SET NULL, pembayaran/barang/tagihan
ke penghuni RESTRICT, favorit/ulasan/pengajuan ke users CASCADE, dan kelanjutan
user_id SET NULL sebagaimana referensi. Tes menggunakan kontrak minimum di DB
sementara, bukan implementasi/seed R1/R4/Bima yang dipindahkan ke kontribusi A8.

## Validasi dan batas

Analyze bersih; seluruh **97 tes target lulus** (74 baseline A6 + 13 tes
SQLite/domain + 10 UI/integrasi A8). Build APK debug berhasil. Format sembilan
file Dart berubah bersih; 106 hash referensi cocok. Perangkat tersedia hanya
Windows/Chrome/Edge, tanpa Android/emulator. Hasil rinci di docs/PROGRES.md.
Tes berfokus otorisasi, perlindungan admin, pemilik berkos, status/verifikasi,
rollback, preservasi riwayat/deposit, akses barang A6, sesi A1, persistensi,
filter/konfirmasi/root A7, detail terbaru dan layout teks besar/keyboard.
Belum mengklaim review perangkat Android, migrasi atau integrasi produksi R1/R4.
