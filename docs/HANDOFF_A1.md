# Handoff A1 — Autentikasi dan sesi

14 Desember 2026. Anggota Saya / `dekadii01`.
Branch `codex/saya/a1-auth` **berantai dari A2** (`ba1c815`).
Status **Berjalan — menunggu R1, R7** untuk bootstrap database/tanggal produksi;
shell lengkap tetap A7. Tidak ada merge ke main.

## Bagian A1 yang tersedia

- `database/user_dao.dart`: login/registrasi/findById pada koneksi SQLite yang
  disuntikkan R1. Validasi dipanggil ulang di DAO; normalisasi email, UNIQUE,
  parameter SQL, transaksi registrasi, nama/password/batas role, pemilik pending,
  penolakan akun nonaktif dan pesan login salah yang seragam.
- `models/auth.dart`: AuthRepository/AuthFailure/AuthRules (input auth saja).
  Tidak ada implementasi validator tanggal, uang, lokasi atau exception DAO
  umum milik R7. R7 dapat mendelegasikan validasi nama/email/password yang sama
  ke AuthRules agar form dan DAO tidak memakai dua aturan berbeda.
- `utils/password.dart`: SHA-256 + salt acak dan perbandingan hash mengikuti
  referensi. Hash/salt hanya berada di SQLite, tidak ikut model AppUser/preferences.
- `utils/session.dart`: SessionStore hanya menyimpan ID akun pada key
  `temukos.session.user_id`. Kegagalan write/remove diteruskan, tidak dianggap sukses.
- `app/auth_services.dart`: implementasi SessionGateway A2, satu proses initialize
  dengan retry setelah gagal. Tidak membuka/seed database sendiri.
- `pages/auth/`: splash animasi rumah/wordmark, layout foto, login/registrasi,
  tampil/sembunyi password, validasi inline, error/retry, pencegahan submit ganda,
  mode tamu. UI diadaptasi dari file bernama sama di snapshot referensi.
- `app/root_gate.dart`: routing per role/akun, guest memakai tujuan pencari,
  key per akun, dan titik pemasangan shell A7. Default hanya halaman sesi minimal
  (status verifikasi, masuk/keluar), bukan halaman bisnis atau shell lima menu.
- `main.dart`: AuthScope + AppScope, inisialisasi di splash dan pemeriksaan sesi
  saat resume. Sesi invalid menutup route akun dan mengembalikan login; kegagalan
  pembacaan DB saat resume menutup akses akun. SignOut menghapus user dari memory
  sebelum menunggu preferences supaya akun invalid tidak tetap terlihat jika
  penyimpanan gagal. Kesalahan penyimpanan tetap dilaporkan.

## Integrasi R1/R7 yang masih wajib

R1 belum ada di remote ketika A1 dikerjakan. A1 tidak mengambil alih AppDatabase,
seed demo, tabel kos/kamar/penghuni, atau proses migrasi milik Rezya.
`database/auth_schema.dart` menyediakan DDL `users` setara referensi akhir
(termasuk perlindungan status aktif admin) untuk diikutkan R1 **sekali** pada
onCreate sebelum tabel yang mereferensikan akun. Jangan membuat tabel/DB kedua.
DAO tidak menjalankan DDL atau reset database pengguna. Setelah target mempunyai
user data, perubahan schema perlu versi/migrasi R1; tes A1 bukan bukti migrasi R1.

R1 memasang `UserDao(sharedDatabase, today: Clock.today)` pada registry users.
`today` adalah callback WITA R7 dan tidak memiliki default DateTime.now lokal.
Sesudah AppDatabase tersedia, entrypoint kelompok dihubungkan sebagai berikut
(nama AppDatabase mengikuti implementasi final R1):

```dart
runApp(KoswataBootstrapApp(
  openAuth: () async {
    await AppDatabase.open();
    return AppDatabase.instance.users;
  },
  destinations: {
    Role.pencari: (_) => const PencariShell(),
    Role.pemilik: (_) => const PemilikShell(),
    Role.admin: (_) => const AdminShell(),
  },
));
```

Map destinations disediakan A7; boleh belum dipasang saat integrasi R1 pertama.
Tidak menyalin shell/DAO bisnis dari snapshot ke A1. R1 seed akun admin memakai
PasswordHasher yang sama; registrasi publik tidak bisa membuat admin.
findById adalah pembacaan internal auth/sesi, bukan API profil publik berdasarkan ID.
DAO bisnis Bima/Rezya tetap harus memeriksa aktor/role/kepemilikan sendiri.
AuthFailure berisi pesan auth yang boleh ditampilkan; error SQL lain ditangani
form dengan pesan generik. Tidak ada raw SQL/token/password yang dicetak.

**`flutter run` default saat ini berhenti pada error/retry splash** karena callback
R1 belum terpasang. Ini batas integrasi yang nyata. Alur auth diuji dengan fixture
SQLite berbasis file pada direktori temporer, bukan database produksi palsu atau
seed permanen. Tidak ada akun demo target yang dapat dijanjikan sebelum R1 selesai.

## Sumber adaptasi dan perbedaan yang disengaja

Source acuan: user_dao.dart bagian Auth, models/user.dart (dari A2),
utils/password.dart/session.dart, app/app_state.dart/root_gate.dart,
pages/auth/*.dart dan schema users pada db_helper.dart dalam snapshot.
Tidak ada import runtime dari referensi dan snapshot tidak diubah.

Perbedaan teknis: dependency injection menggantikan singleton DB yang belum ada;
AuthRules/AuthFailure terbatas auth menghindari mengambil paket R7;
root route menerima shell dari A7; splash dapat discroll, loading tersembunyi
berhenti beranimasi, dan tautan form memakai Wrap agar teks besar tidak overflow.
Jika registrasi sudah tersimpan tetapi sesi gagal disimpan, UI mengarahkan masuk
kembali agar pengguna tidak mengulang pendaftaran akun yang sudah ada.

## Cara review dan melanjutkan

1. Review A2 dahulu, kemudian diff A1 terhadap `codex/saya/a2-fondasi-ui`.
2. Jalankan analyze/test pada `flutter_app/`. Fixture hanya di `test/auth/`;
   akun/data fixture tidak ikut aplikasi dan folder sementara dibersihkan terbatas.
3. Rezya sambungkan DDL/DAO ke AppDatabase dan Clock produksi, lalu uji seed sekali
   serta startup pada koneksi bersama. A1 tetap menunggu bagian ini.
4. Bima dapat memakai `AppScope.read(context).user`, Role dan bump di UI; gunakan
   actor ID ke DAO yang berotorisasi, tidak menjadikan state sebagai guard data.
5. Main belum menerima A2/A1. Penggabungan menunggu review/instruksi integrasi;
   pertahankan catatan/progres/commit semua anggota saat menyelesaikan konflik docs.

Bukti pemeriksaan aktual dicatat di PROGRES. Tidak ada klaim review layout di
Android tanpa perangkat, atau klaim alur produksi selesai sebelum R1/R7 terhubung.
