# Aturan Agent — Vibe Coding Kelompok Koswata

Diperbarui **5 Desember 2026**. Anggota: **Saya, Rezya, Bima**.

Dokumen ini adalah aturan kerja coding agent untuk membangun ulang dan merevisi Koswata bersama kelompok. Terapkan pada setiap tugas implementasi, perbaikan, pengujian, dokumentasi, dan integrasi. Instruksi terbaru pengguna menentukan perubahan scope; aturan platform dan izin lingkungan tetap berlaku.

## 1. Tujuan dan konfigurasi awal

Target: **UI dan fitur sama dengan aplikasi Koswata Flutter yang menjadi referensi saat ini**. Selesaikan paket sesuai [PEMBAGIAN_TUGAS_KELOMPOK.md](PEMBAGIAN_TUGAS_KELOMPOK.md), termasuk UI, operasi data, validasi, tes relevan, dan dokumentasi.

| Pengaturan | Nilai / aturan |
| --- | --- |
| Aplikasi target | `flutter_app/`, kecuali pengguna menentukan lokasi lain. |
| Anggota aktif | Harus diketahui dari instruksi pengguna atau konfigurasi lokal yang sudah disepakati. `Saya` pada pembagian adalah anggota pertama, bukan identitas generik setiap orang. |
| Identitas commit | Nama dan email Git milik anggota aktif; gunakan akun GitHub anggota tersebut. |
| Remote kelompok | `origin` pada repository tujuan yang telah diverifikasi sebagai repository kelompok. URL terverifikasi: `https://github.com/dekadii01/kresna-kelompok.git`. |
| Branch integrasi | `main`, kecuali kelompok menetapkan nama lain. |
| Branch kerja | `codex/<anggota>/<id-paket>-<ringkasan>`, misalnya `codex/rezya/r3-kamar-biaya`. |
| Referensi bersama | `referensi/koswata/` (snapshot lengkap; baca saja). Target implementasi baru tetap `flutter_app/`. |

Pengguna menetapkan **repository kelompok** `https://github.com/dekadii01/kresna-kelompok.git`. Repository `https://github.com/dekadii01/koskoo-pemmob.git` tetap acuan historis. Jangan push pekerjaan kelompok ke repository acuan. Setup awal adalah kontribusi persiapan anggota pertama, bukan penyelesaian paket A/R/B. Semua paket masih belum dimulai setelah bootstrap.

### Persiapan satu kali pada setiap komputer

1. Pastikan anggota aktif, URL repository kelompok, branch integrasi, serta lokasi referensi bersama diketahui. Jika hanya informasi Git yang belum ada, lanjutkan pekerjaan implementasi yang tidak bergantung padanya dan tandai tahap Git belum dapat dilanjutkan. Ajukan satu pertanyaan ringkas untuk informasi yang benar-benar belum tersedia.
2. Periksa `git remote -v`, branch aktif, `git config user.name`, dan `git config user.email`. Jangan mengganti identitas yang sudah benar atau menggunakan nama anggota lain.
3. Nama/email disetel **lokal pada clone masing-masing**, bukan global pada semua proyek. Contoh berikut diisi oleh pemilik akun, bukan disalin dengan identitas contoh:

   ```text
   git config --local user.name "NAMA LENGKAP ANGGOTA AKTIF"
   git config --local user.email "EMAIL GIT ANGGOTA AKTIF"
   ```

4. Lengkapi pemetaan identitas pada README kelompok. Contoh tabel konfigurasi:

   | Anggota | Nama lengkap | Username GitHub | Paket |
   | --- | --- | --- | --- |
   | Saya | Isi nama anggota pertama | Isi akun sendiri | A1–A8 |
   | Rezya | Isi nama lengkap | Isi akun sendiri | R1–R7 |
   | Bima | Isi nama lengkap | Isi akun sendiri | B1–B8 |

5. Buat baseline proyek secara transparan. Jika membangun ulang dari awal, pisahkan referensi dari target implementasi. Jangan menghapus proyek referensi, menulis ulang riwayatnya, atau memindahkan seluruh implementasi selesai menjadi kontribusi baru satu anggota.

## 2. Urutan membaca acuan

Sebelum mengubah kode, baca secukupnya dengan urutan:

1. Instruksi tugas terbaru pengguna, anggota aktif, dan ID paket.
2. Dokumen ini dan [pembagian tugas](PEMBAGIAN_TUGAS_KELOMPOK.md).
3. [README referensi aplikasi](referensi/koswata/flutter_app/README.md), terutama revisi terbaru dan batas scope.
4. Source Flutter referensi untuk halaman dan DAO yang akan dikerjakan.
5. [design.md](referensi/koswata/design.md), lalu [prd.md](referensi/koswata/prd.md) bagian aturan bisnis/revisi penutup.
6. [index.html](referensi/koswata/index.html) dan [assets/sources.md](referensi/koswata/assets/sources.md) sebagai referensi visual/aset pendukung.
7. [handoff.md](referensi/koswata/handoff.md) untuk riwayat dan dependensi, bukan untuk menganggap pekerjaan lama otomatis selesai di repository baru.

Path referensi di atas menunjuk snapshot `referensi/koswata/` pada repository ini. README target baru ada di `flutter_app/README.md`. Jangan memakai source target yang masih kosong sebagai definisi fitur final. Jika snapshot ditempatkan pada folder/repository lain saat rebuild, gunakan pemetaan nyata yang dicatat pada README kelompok. Jangan menebak isi acuan yang belum tersedia. Ketiadaan HTML untuk fitur baru tidak membatalkan fitur yang sudah ada pada Flutter referensi.

Jika dokumen lama bertentangan, gunakan revisi terbaru dan source referensi yang disepakati. Metadata satu anggota, larangan commit/push lama, larangan pemeriksaan otomatis lama, serta catatan sebelum fitur reservasi/tagihan dibuat merupakan riwayat; ketentuan kerja kelompok terbaru pada dokumen ini menggantikannya.

## 3. Batas scope dan pembagian kerja

- Saya mengerjakan A1–A8, Rezya R1–R7, Bima B1–B8, masing-masing estimasi **32 poin**. Poin adalah perkiraan beban, bukan jumlah commit atau jaminan nilai.
- Kerjakan paket anggota aktif. Perubahan kecil lintas modul yang diperlukan agar fitur terhubung boleh dikerjakan dan dijelaskan pada PR. Perpindahan tanggung jawab paket yang besar harus dicatat sebagai kesepakatan pengguna/kelompok; jangan mengambil alih seluruh paket anggota lain diam-diam.
- Setiap paket menghasilkan UI berfungsi, model/DAO, validasi dan pembatasan akses, pembaruan state, tes aturan berisiko, serta dokumentasi.
- Satu fitur selesai harus membaca/menulis sumber SQLite yang sama. Tombol toast tanpa operasi data, halaman statis, dan data contoh di memori tidak memenuhi definisi selesai.
- Jangan menambahkan backend/sinkronisasi, payment gateway, chat, notifikasi, ekspor laporan, promo/AI, survei, kerusakan, galeri unggahan baru, atau layanan lain tanpa perubahan scope dari pengguna.
- Repository baru boleh langsung memakai skema akhir yang setara dengan referensi DB v5. Tidak wajib mengulang seluruh migrasi historis. Setelah ada data yang harus dipertahankan, perubahan skema memerlukan versi/migrasi yang sesuai.

## 4. Kontrak UI yang wajib konsisten

### Fondasi visual

- Flutter native Android; jangan menjadikan HTML/WebView sebagai UI utama.
- Monokrom: putih/abu-abu sebagai permukaan, hitam sebagai penekanan. Gunakan token `AppColors` dan tema yang sudah disepakati; jangan menambah palet aksen atau font baru.
- Font **DM Sans**, dengan hierarki ukuran/bobot mengikuti `theme.dart` dan `design.md`.
- Padding konten **16 px**. Bottom bar pencari tanpa padding horizontal; pemilik/admin **8 px**. Pengecualian hero/stack mengikuti halaman referensi.
- Kartu bersudut membulat, tombol pil, SVG/ikon outline, sheet beradius besar, dan gaya field yang sama. Gunakan widget bersama, jangan membuat versi lokal yang tampak berbeda untuk kebutuhan identik.
- Bahasa UI Indonesia, istilah status konsisten, nominal Rupiah, tanggal ditampilkan dengan format yang sama.
- Jangan menambahkan status bar iPhone palsu atau membatasi aplikasi Android menjadi bingkai HTML 430 px. Hormati safe area, keyboard, teks panjang, dan reduced motion.

### Navigasi dan perilaku

| Role | Lima menu utama |
| --- | --- |
| Pencari/Penghuni | Beranda / Cari / Kos Saya / Favorit / Profil |
| Pemilik | Dashboard / Kamar / Penghuni / Pembayaran / Profil |
| Super Admin | Dashboard / Verifikasi / User / Kos / Profil |

- Menu ketiga berada di tengah; jarak pusat ikon seragam. Dashboard/Beranda memakai ikon rumah.
- Kos Saya tetap tersedia ketika belum menjadi penghuni; tampilkan empty state dan pengajuan/riwayat yang sesuai.
- Stack Beranda berpindah saat kartu diketuk, panah membuka detail, hati untuk favorit, pemilih lokasi membuka sheet.
- Detail Kos mempertahankan hierarki foto/informasi, peta, ulasan, kamar, WhatsApp dan Maps. Rincian biaya sewa/deposit/utilitas terbaru wajib ada; jangan mengembalikan kalkulator anggaran lama yang sudah dihapus.
- Form/detail dengan footer aksi mengikuti referensi; jangan memasang bottom navigation pada setiap halaman secara seragam.
- Tampilkan loading, data kosong, error/retry, validasi inline, status menyimpan, dan konfirmasi untuk tindakan yang memerlukannya. Cegah pengiriman ganda.
- Saat periode/filter berubah, hasil dari periode lama tidak boleh tampak sebagai hasil baru. Respons async yang terlambat tidak boleh menimpa data terbaru.

Sebelum membuat komponen baru, cari padanannya di `widgets/`. Jika pola bersama harus berubah, perbarui komponen pusat dan periksa seluruh pemakainya. Referensi UI yang sudah disetujui dipertahankan sampai pengguna meminta revisi visual.

## 5. Fitur dan aturan bisnis yang tidak boleh hilang

| Area | Perilaku target |
| --- | --- |
| Auth/sesi | Splash, login, registrasi pencari/pemilik, tamu, password hash+salt, email unik, sesi persisten, logout, akun nonaktif ditolak, routing sesuai role. Pemilik pending/rejected masih dapat login dengan status jelas. |
| Pencarian/detail | Nama/alamat, wilayah Bali, jenis kos, harga, fasilitas, urutan, tanggal masuk/durasi, biaya, kamar, galeri referensi, peta, WhatsApp, Maps, FAQ, ulasan dan kos lain. Harga/fasilitas harus cocok pada kamar yang sama. |
| Kos/kamar | CRUD sesuai kepemilikan, foto persisten, titik Bali, nomor kamar unik per kos tanpa beda kapital, harga/fasilitas/deposit/utilitas, guard hapus dan status terhitung. |
| Penghuni/barang | Satu hunian aktif per kamar dan akun, penautan akun, pindah kamar hanya jika diizinkan, keluar aktual, riwayat tetap; barang hanya untuk relasi aktif sendiri dengan kategori/kondisi/jumlah/tanggal. |
| Reservasi | Tanggal mulai hingga 90 hari ke depan, durasi 1–12 bulan, akhir otomatis, biaya sebelum kirim, satu pengajuan/reservasi terbuka per akun. Persetujuan hanya reservasi; check-in membuat hunian, tagihan dan kewajiban deposit. |
| Ketersediaan | Interval akhir eksklusif; irisan ditolak, reservasi berurutan diperiksa. Hunian aktif perlu jadwal keluar disetujui agar dapat dipesan untuk masa depan. Check-in tetap menunggu kamar kosong aktual. Perpanjangan wajib memeriksa konflik ulang. |
| Pembayaran/tagihan | Satu catatan total pembayaran per penghuni/periode, snapshot, nominal/tanggal valid, sisa terhitung, cicilan dengan mengubah total, filter, Belum Bayar, dashboard, dan riwayat setelah keluar. Pembayaran sebagian tidak dianggap lunas. |
| Biaya/deposit | Sewa dasar, deposit sekali, listrik/air termasuk/terpisah/konfirmasi. Snapshot saat pengajuan; penawaran berubah ketika form terbuka wajib dimuat ulang. Deposit terpisah dari tagihan, dicatat manual setelah check-in; kembali tidak boleh melebihi diterima dan diterima tidak melebihi kesepakatan. Tidak ada refund otomatis. |
| Perpanjangan | Tambahan 1–12 bulan, harga dikunci saat pengajuan, akhir kontrak dan tagihan tambahan berubah atomik setelah disetujui; tagihan lama tetap dan deposit tidak digandakan. Hunian bulanan lama dapat mengajukan kontrak mulai bulan depan sesuai referensi. |
| Pengajuan keluar | Rencana berbeda dari aktual; persetujuan rencana belum melepas kamar. Rencana tidak boleh ditarik jika mengganggu reservasi yang bergantung padanya. Check-out menutup hunian/pengajuan terkait, mempertahankan riwayat dan menyelaraskan tagihan. |
| Pembatalan/no-show | Alasan tercatat; hanya sebelum check-in. Pemilik menandai tidak datang pada/sesudah tanggal mulai. Melepas periode tanpa denda atau transfer/refund otomatis. |
| Favorit/ulasan/admin | Favorit milik akun; satu ulasan per akun/kos; rating terhitung; admin dapat moderasi ulasan, verifikasi pemilik, kelola user/kos, dan melihat statistik. Super Admin dilindungi. |

Aturan teknis lintas fitur:

- SQLite adalah sumber data utama; preferences hanya untuk sesi/preferensi kecil. Tidak ada backend tersembunyi.
- Periksa aktor/role/kepemilikan di DAO, termasuk ID langsung. Jangan mengandalkan tombol tersembunyi sebagai otorisasi.
- Gunakan transaksi untuk mutasi berelasi, FK/constraint/index yang sesuai, dan parameter SQL untuk masukan pengguna.
- Waktu mengikuti WITA. Perhitungan bulan/akhir bulan memakai helper bersama dan aturan snapshot yang sama.
- Status kamar dihitung dari hunian/reservasi; jangan membuat sumber status kedua yang dapat berbeda.
- Seed hanya pada database baru. Jangan menghapus/reset database pengguna atau mengulang seed untuk memaksa tes lulus.
- Check-out aktual memiliki satu proses bersama yang dapat dipanggil dari transaksi; jangan membuat transaksi bersarang antar-DAO.
- Penghapusan akun pencari tidak otomatis mengosongkan kamar atau menghapus riwayat pembayaran/barang/deposit.
- Setelah mutasi, invalidasi/muat ulang data terkait. Jangan menjaga salinan bisnis terpisah yang tidak ikut berubah.
- Pertahankan aset sumber dan catat asal aset yang dipakai. Tidak mengunduh dependensi/aset baru tanpa kebutuhan fitur yang jelas.

## 6. Siklus pengerjaan setiap fitur atau revisi

1. **Identifikasi:** catat anggota, ID paket, issue jika ada, tujuan dan acceptance criteria. Baca status Git, acuan dan modul terkait. Jangan meminta konfirmasi ulang untuk tindakan rutin yang sudah diotorisasi dokumen ini.
2. **Baseline:** catat perubahan yang sudah ada sebelum tugas. Pastikan branch kerja milik anggota/tugas ini; jangan berganti branch dengan perubahan anggota lain yang belum diamankan.
3. **Implementasi:** kerjakan satu perubahan yang utuh dan terukur, gunakan pola UI/data bersama, selesaikan dependensi antarmodul yang diperlukan. Jangan merapikan modul tak terkait sekadar memperluas diff.
4. **Validasi:** jalankan pemeriksaan pada bagian 7; perbaiki kegagalan yang disebabkan perubahan ini. Tinjau hasil UI bila perangkat tersedia.
5. **Dokumentasi:** perbarui README bila perilaku/setup berubah, ringkasan handoff bila ada keputusan/dependensi penting, serta baris rekap paket pada dokumen pembagian. Tulis hasil uji yang benar-benar dijalankan.
6. **Tinjau diff:** pastikan hanya perubahan tugas aktif yang masuk commit dan tidak ada regresi/scope tambahan.
7. **Commit dan push otomatis:** ikuti bagian 8, lalu verifikasi hasil Git. Jika permintaan berisi beberapa fitur mandiri, ulangi siklus ini per fitur sebelum melanjutkan fitur berikutnya.
8. **Laporan:** sebutkan hasil, pemeriksaan, commit, branch, status push, dan batas yang masih ada. Jangan berhenti pada rencana ketika implementasi yang diminta belum selesai.

Fitur baru, bug fix, revisi UI, perubahan test, dokumentasi, dan integrasi semuanya mengikuti siklus ini. Satu commit boleh memuat beberapa file yang diperlukan untuk satu hasil; tidak perlu commit untuk setiap penyimpanan file atau perubahan satu baris.

## 7. Pemeriksaan otomatis yang diizinkan dan diwajibkan

Pengguna telah mengotorisasi pemeriksaan otomatis untuk workflow kelompok. Larangan lama pada dokumen riwayat tidak berlaku untuk workflow ini.

| Jenis perubahan | Pemeriksaan sebelum commit selesai |
| --- | --- |
| Kode Dart/UI | Format hanya file Dart yang berubah; jalankan `flutter analyze` dan tes relevan. |
| DAO/schema/reservasi/keuangan/sesi/akses | Analyze, tes domain yang berubah, serta tes integrasi lintas fitur yang terdampak. Uji migrasi bila ada data lama yang harus dipertahankan. |
| Fitur selesai yang terhubung atau revisi lintas modul | Jalankan seluruh `flutter test`. Build debug untuk milestone integrasi atau perubahan Android/dependensi, bukan setiap edit kecil. |
| UI | Bandingkan dengan source/referensi. Jika HP/emulator tersedia, jalankan alur dan simpan screenshot/video hasilnya. Jika tidak tersedia, laporkan belum direview langsung di perangkat; hasil compile bukan bukti layout sempurna. |
| Dokumentasi saja | Periksa isi, path/link, konsistensi ID, aturan dan angka; tidak perlu menjalankan seluruh tes Flutter. |

Jalankan perintah Flutter dari folder aplikasi yang benar. Setup dependensi dilakukan bila diperlukan. Jangan membuat tes yang hanya mengulang implementasi untuk perubahan kecil; prioritaskan aturan berisiko: otorisasi, irisan periode, tanggal akhir bulan, nominal, snapshot, transaksi, migrasi dan pembaruan state.

Jika pemeriksaan gagal karena perubahan ini, perbaiki sebelum menandai selesai dan menjalankan auto-commit. Jika gagal karena baseline lama atau SDK/izin/layanan eksternal, jelaskan penyebab dan hasil yang masih belum terverifikasi; lanjutkan pekerjaan yang tidak bergantung padanya. Gunakan mekanisme persetujuan lingkungan bila akses SDK/cache diperlukan, jangan menyiasati izin.

Jangan menyebut tes lulus, APK berhasil, UI sesuai, atau migrasi aman tanpa bukti yang cocok. Jangan menonaktifkan tes, menghapus guard, atau mengubah ekspektasi bisnis hanya agar pemeriksaan hijau. Commit WIP dengan pemeriksaan gagal hanya bila pengguna secara eksplisit memintanya, dengan status kegagalan tercatat.

## 8. Otorisasi commit dan push otomatis

### Berlaku tanpa konfirmasi berulang

**Setelah satu fitur atau revisi selesai dan pemeriksaan yang diwajibkan lulus, agent wajib membuat commit lalu push otomatis ke branch kerja anggota.** Ini adalah otorisasi tetap dari pengguna untuk workflow kelompok. Tidak perlu bertanya “boleh commit/push?” setiap kali.

Otorisasi berlaku pada perubahan tugas aktif di repository kelompok yang sudah terverifikasi. Tidak mencakup menyapu backlog repository referensi atau memasukkan perubahan anggota lain ke commit anggota aktif. Pembuatan aturan pada repository acuan tidak otomatis menjadikannya tujuan push proyek kelompok.

### Langkah Git

1. Periksa branch, remote tujuan, identitas author dan status working tree. Jika salah/belum diketahui, selesaikan informasi tersebut sebelum commit/push; jangan menebak identitas atau URL.
2. Jika berada di branch integrasi dan working tree bersih, fetch lalu perbarui baseline dengan fast-forward yang sesuai sebelum membuat branch `codex/<anggota>/<paket>-<ringkasan>`. Jika sudah berada pada branch tugas yang benar, lanjutkan branch itu. Jangan menarik perubahan ke working tree yang berisi pekerjaan tak terkait.
3. Stage **path atau hunk tugas ini secara eksplisit**. Jangan memakai `git add .` / `git add -A` ketika ada perubahan campuran. Untuk file yang sudah kotor sebelum tugas, stage hanya hunk yang dapat dipisahkan dengan yakin; jika bercampur dan tidak bisa dipastikan, selesaikan pemisahannya bersama pemilik perubahan sebelum commit file itu.
4. Periksa `git diff --cached`, `git diff --cached --check`, dan daftar file staged. Jangan ikutkan `.env`, token, konfigurasi SDK/perangkat lokal, signing key, database pengguna, APK, folder `build/`, `.dart_tool/`, atau cache. Password/data seed demo yang memang menjadi bagian acuan diperlakukan sesuai dokumentasi proyek, bukan diubah diam-diam.
5. Buat commit dengan identitas anggota aktif. Gunakan pola `feat(scope): ...`, `fix(scope): ...`, `test(scope): ...`, `docs(scope): ...`, atau `refactor(scope): ...`. Sertakan ID paket/issue di body bila relevan.
6. Push ke branch yang sama pada remote kelompok. Push pertama menetapkan upstream branch itu; berikutnya gunakan upstream yang telah diverifikasi. Contoh alur, setelah nama branch nyata diketahui:

   ```text
   git add -- PATH_TUGAS_1 PATH_TUGAS_2
   git diff --cached --check
   git diff --cached
   git commit -m "feat(reservasi): tambahkan pengajuan sewa per periode"
   git push --set-upstream origin codex/bima/b1-reservasi
   ```

7. Periksa hasil push dan bandingkan HEAD lokal dengan ref branch remote yang telah diperbarui. Tulis hash commit dan status push pada laporan. Commit lokal berhasil tidak sama dengan push berhasil.

### Batas branch dan penanganan kegagalan

- Default push adalah **branch fitur anggota**, bukan `main` atau branch integrasi. PR direview dengan rotasi pada dokumen pembagian. Merge ke branch integrasi memerlukan instruksi integrasi yang jelas; tidak otomatis hanya karena push berhasil.
- Jangan force push, mengganti author/tanggal untuk meratakan statistik, menghapus remote branch, atau mereset pekerjaan bersama. Co-author hanya untuk kerja bersama yang benar-benar dilakukan.
- Jika push ditolak karena branch remote lebih maju, fetch dan tinjau perbedaannya. Pada working tree bersih dan branch tugas yang tepat, integrasikan commit remote dengan merge biasa yang mempertahankan riwayat, selesaikan konflik yang dapat dipastikan, jalankan ulang tes terdampak, lalu push. Jika maksud perubahan anggota lain tidak jelas, minta klarifikasi khusus konflik tersebut.
- Jika auth/koneksi/izin menghalangi push, pertahankan commit lokal dan laporkan penyebab serta branch/commit yang belum terkirim. Jangan meminta atau menulis token ke source, dan jangan menyatakan push selesai.
- Batas sandbox/persetujuan platform tetap berlaku. Bila persetujuan lingkungan diperlukan, jelaskan tindakan dan alasan konkret; otorisasi workflow bukan alasan melewati mekanisme izin.
- Commit mencerminkan pekerjaan nyata. Jangan membuat commit kosong/kosmetik atau menyalin seluruh fitur selesai hanya untuk mengejar kesamaan jumlah commit. Pantau keseimbangan paket, poin dan review selain jumlah commit.

## 9. Koordinasi file bersama

- **Saya:** `main.dart`, `app/`, widget/tema, shell navigasi; `user_dao.dart` untuk auth/kelola user.
- **Rezya:** `db_helper.dart`, integrasi schema/seed/migrasi, kos/kamar/penghuni, availability, validator/waktu, admin kos/verifikasi.
- **Bima:** reservasi, pembayaran/tagihan/deposit, kelanjutan sewa, Kos Saya dan dashboard pemilik.
- Metode admin di `user_dao.dart`, moderasi ulasan pada Kelola Kos, dan check-out bersama memerlukan koordinasi dua pemilik domain sesuai pembagian. Pertahankan perubahan masing-masing penulis pada commitnya.
- Pecah file/tes domain jika diperlukan agar tidak sering mengedit blok yang sama. Jangan membuat salinan logic untuk menghindari koordinasi.
- Dokumentasikan signature metode, enum, nama kolom, batas transaksi dan keputusan UI yang dipakai lebih dari satu anggota. Stub sementara harus diganti dengan implementasi nyata sebelum paket dinyatakan selesai.

## 10. Format laporan akhir agent

Laporan singkat harus menyebutkan:

1. Anggota dan ID paket; perilaku yang selesai/berubah.
2. File/modul utama dan kesesuaian dengan acuan UI/fitur.
3. Analyze/tes/build/review perangkat yang benar-benar dilakukan beserta hasilnya.
4. Hash commit, branch, remote tujuan dan status push; URL PR jika sudah dibuat atas instruksi yang sesuai.
5. Kendala yang masih ada, jika ada, dengan langkah yang diperlukan untuk menyelesaikannya.

Jangan mengklaim pekerjaan anggota lain atau menyebut fitur selesai hanya dari keberadaan file. Perbarui rekap kontribusi sesuai implementasi dan bukti aktual.

## 11. Prompt awal yang bisa dipakai tiap anggota

Ganti nilai dalam kurung siku. Gunakan satu paket/hasil per permintaan agar progres dan commit mudah direview.

```text
Baca AGENTS.md dan PEMBAGIAN_TUGAS_KELOMPOK.md.
Anggota aktif: [Saya / Rezya / Bima; isi satu].
Nama/akun GitHub: [identitas sendiri yang sudah dikonfigurasi pada clone ini].
Repository kelompok: [URL yang disepakati].
Paket: [misalnya R3].
Tugas: [hasil spesifik dan revisi yang diminta].
Referensi Koswata: [path/repository snapshot yang dapat diakses].
Pertahankan UI dan fitur acuan. Kerjakan sampai terhubung,
jalankan pemeriksaan yang diwajibkan, perbarui dokumentasi,
lalu commit dan push otomatis ke branch paket saya sesuai AGENTS.md.
Jangan merge ke main tanpa instruksi integrasi.
```

Jika alat coding tidak membaca `AGENTS.md` otomatis, sertakan instruksi membaca file ini pada awal sesi. `CLAUDE.md` pada repository ini mengarahkan Claude ke aturan yang sama.


## 12. Konfigurasi repository kelompok ini

- Sebelum mulai, baca `README.md`, `docs/KONTRAK_MODUL.md`, `docs/PROGRES.md` dan `PROMPT_ANGGOTA.md`.
- `referensi/` hanya untuk dibaca. Jangan mengimpor source dari sana ke target atau menjalankan test referensi sebagai bukti fitur target selesai. Adaptasi kode per fitur boleh, dengan sumber reuse dijelaskan pada PR/rekap.
- Semua perubahan implementasi masuk `flutter_app/`; CI juga hanya memeriksa target ini. Setelah bootstrap, target hanya memiliki layar penanda setup dan satu smoke test, bukan fitur bisnis.
- Pemilik paket dapat mengerjakan bagian mandiri dengan fixture tes atau kontrak sementara. Jika dependensi belum digabung, catat status `Berjalan — menunggu <ID paket>`; jangan mengimplementasikan seluruh paket anggota lain atau mengklaim fitur selesai.
- Kontrak metode/status mengikuti `docs/KONTRAK_MODUL.md`. Perubahan kontrak lintas anggota dicatat sebelum dipakai.
- `docs/PROGRES.md` menyimpan status dan bukti per paket; pembagian tanggung jawab tetap pada dokumen pembagian. Jangan menandai paket selesai hanya karena source lengkap ada di referensi.
- Identitas commit setup yang tersedia adalah akun anggota pertama `dekadii01`. Rezya/Bima menggunakan nama, email, dan autentikasi GitHub masing-masing. Jangan otomatis menyalin identitas setup ke komputer teman.
