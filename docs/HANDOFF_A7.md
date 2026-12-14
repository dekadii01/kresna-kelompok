# Handoff A7 — Profil dan navigasi seluruh role

Anggota Saya (`dekadii01`), 14 Desember 2026.
Branch `codex/saya/a7-profil-navigasi` berantai dari A1 (`17899a4`) dan A2.
Shell/profil mandiri tersedia; penyambungan seluruh halaman/data bisnis masih
menunggu paket pemiliknya. Tidak ada merge main atau pengambilalihan paket teman.

## Yang tersedia

- Pencari/tamu: Beranda / Cari / Kos Saya / Favorit / Profil.
- Pemilik: Dashboard / Kamar / Penghuni / Pembayaran / Profil.
- Admin: Dashboard / Verifikasi / User / Kos / Profil.
- `RoleBottomNav`: lima kolom seragam, ikon rumah untuk Beranda/Dashboard,
  menu ketiga di tengah; pencari 0 px, pemilik/admin 8 px. Label dapat membungkus
  dua baris saat teks diperbesar; semantics mempertahankan label lengkap.
- Shell membuat body tab saat pertama dikunjungi, mempertahankan state/scroll,
  mematikan ticker/fokus tab tersembunyi. Back di tab selain pertama kembali ke
  tab pertama. `AppState.goTab(0..4)` menutup route pushed sebelum beralih tab.
  Key RootGate per role/akun membuang state akun lama saat login berubah.
- Profil: nama/email/inisial/role/status aktif dari AppState sesi A1 yang membaca
  SQLite, status verifikasi pemilik (pending/rejected/approved), catatan penolakan,
  tautan Kos Saya dan riwayat/Favorit, guest login/registrasi, bantuan dan tentang,
  konfirmasi logout (Batal/dismiss tidak menghapus sesi), serta error penyimpanan.
- `OwnerStatusCard` dapat dipakai dashboard pemilik; tanggal verifikasi ditampilkan
  lewat Fmt.date (`dd MMM yyyy`, Indonesia). Ini format presentasi, bukan Clock R7.
- Guard role pada shell, FeaturePage dan OwnerPushedScaffold berlaku juga saat
  widget dituju langsung. Ini guard UI tambahan; DAO tetap wajib otorisasi aktor.

Sumber adaptasi: file shell tiap role, widgets/bottom_nav.dart dan
pages/shared/profil_page.dart pada snapshot `referensi/koswata/flutter_app/lib`.
A7 mempertahankan token tema/widget A2. Snapshot tidak diubah atau diimpor runtime.

## Menyambungkan halaman Bima/Rezya/Saya

`KoswataBootstrapApp` sekarang menerima `featureBuilders` dan `pencariSummary`.
RootGate memakai shell A7 secara default. Parameter `destinations` A1 tetap
tersedia untuk integrasi khusus/tes, tetapi tidak diperlukan untuk shell normal.

```dart
KoswataBootstrapApp(
  openAuth: () async {
    await AppDatabase.open(); // implementasi R1 setelah tersedia
    return AppDatabase.instance.users;
  },
  featureBuilders: {
    AppPage.kosSaya: (_) => const KosSayaPage(),             // B8
    AppPage.dashboardPemilik: (_) => const DashboardPemilikPage(), // B8
    AppPage.pembayaran: (_) => const PembayaranListPage(asTab: true), // B3
    // AppPage.kamar/penghuni: Rezya; AppPage.beranda/cari/favorit: Saya.
  },
  pencariSummary: (_) => const RingkasanProfilPencari(),
);
```

Nama halaman pada contoh mengikuti referensi; file bisnis tersebut belum ada
pada branch ini. Jangan menyalin seluruh referensi untuk mengisi builder.

Seluruh key tab (lihat `app/feature_pages.dart`): beranda, cari, kosSaya, favorit,
dashboardPemilik, kamar, penghuni, pembayaran, dashboardAdmin, verifikasi, user, kos.
Profil adalah tab kelima bawaan dan tidak perlu builder. Feature builder menerima
BuildContext dengan AppScope/AuthScope; baca actor melalui `AppScope.read(context).user`.
Body tab tidak memasang bottom bar kedua. FeaturePage memeriksa role sebelum
memanggil builder, termasuk akses lewat route langsung. Halaman pencari harus
menangani guest; Kos Saya tetap tersedia walau guest/belum punya hunian, Favorit
meminta login sebelum operasi akun. DataLoader memakai actor/filter pada deps dan
memuat ulang SQLite setelah bump. Jangan menaruh data bisnis permanen dalam registry.

`pencariSummary` adalah hook body ringkasan favorit/ulasan/hunian A5/R4. Implementasi
riil harus membaca SQLite yang sama, menggunakan DataLoader dan isolasi actor;
A7 tidak menampilkan angka 0/hunian kosong jika query belum tersedia. Hook yang
belum dipasang tidak dirender. Tautan Kos Saya/riwayat tetap mengarah tab tengah;
B8 menampilkan pengajuan/hunian/riwayat miliknya di sana.

Untuk route milik Bima (tagihan/deposit/kelanjutan/dll), push halaman biasa dari
body masing-masing. Form/detail yang memakai footer aksi tidak diberi nav otomatis.
`OwnerPushedScaffold(current:, child:)` hanya untuk halaman pushed pemilik yang
memang memiliki bottom navigation pada referensi. Tombol nav wrapper kembali
ke shell lewat goTab. Jangan memakainya sebagai guard data menggantikan DAO.

## Batas integrasi yang masih nyata

- Di remote saat mulai A7, R1/R7 serta halaman A3/A5, R2–R6, B3/B8 belum tersedia.
  Slot belum terpasang menampilkan 'Halaman belum tersedia', bukan klaim data kosong
  atau fitur bisnis selesai. Tidak ada implementasi DAO/tabel baru di A7.
- Default `flutter run` masih error/retry splash sampai callback R1 dipasang,
  sama seperti batas A1. UI shell/profil dibuktikan dengan fixture pengujian;
  tes alur A1 yang memakai SQLite sungguhan sekarang melewati shell/profil A7.
- Status paket: **Berjalan — menunggu R1 dan halaman/data paket terkait**,
  walau fondasi shell/profil sudah siap direview Bima dan dipakai untuk integrasi.
- Urutan review/integrasi: A2 → A1 → A7. Jangan merge main tanpa instruksi.
  Pertahankan seluruh commit dan catatan Bima/Rezya ketika menyelesaikan konflik.

Bukti analyze/tes/build/review perangkat yang benar-benar dijalankan ada pada
PROGRES. Build bukan bukti layout sempurna di Android.
