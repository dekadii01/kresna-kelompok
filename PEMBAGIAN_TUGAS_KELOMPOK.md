# Pembagian Tugas Kelompok — Koswata

Repository kelompok: **https://github.com/dekadii01/kresna-kelompok**.

Tanggal penyusunan: **5 Desember 2026**. Anggota: **Saya, Rezya, dan Bima**.

Dokumen ini menjadi rencana pembangunan ulang Koswata oleh tiga anggota. Sebutan **Saya** diganti dengan nama lengkap dan akun GitHub kamu saat dokumen dimasukkan ke repository kelompok.

Aturan coding agent, UI, validasi, dan commit/push otomatis ada di [AGENTS.md](AGENTS.md). Gunakan sebagai instruksi awal setiap sesi vibe coding; identitas masing-masing anggota dan repository tujuan diverifikasi sekali pada clone yang benar.

## 1. Target dan batas proyek

Gunakan **UI dan fitur aplikasi Flutter yang tersedia sekarang** sebagai target. Pertahankan nama Koswata, desain monokrom, DM Sans, kartu membulat, tombol pil, bahasa Indonesia, dan lima menu pada setiap role. Tidak perlu melakukan redesign.

Acuan kerja:

| Acuan | Kegunaan |
| --- | --- |
| [flutter_app/lib](referensi/koswata/flutter_app/lib/) | Referensi implementasi, tampilan native, dan alur terbaru. |
| [flutter_app/README.md](referensi/koswata/flutter_app/README.md) | Inventaris fitur dan revisi terbaru, termasuk periode sewa, deposit, pembatalan, serta hasil validasi sebelumnya. |
| [design.md](referensi/koswata/design.md) | Token warna, tipografi, jarak, komponen, dan navigasi. |
| [index.html](referensi/koswata/index.html) | Referensi visual awal. Bagian yang belum mengikuti pembaruan Flutter mengacu ke aplikasi Flutter. |
| [prd.md](referensi/koswata/prd.md) | Aturan bisnis; bagian revisi penutup menjadi acuan perilaku terbaru. |

Catatan satu anggota pada metadata PRD lama merupakan riwayat proyek sebelumnya. Untuk pembangunan ulang kelompok, pembagian pelaksana mengikuti dokumen ini.

Scope tetap **Flutter native Android + SQLite lokal**, dengan role Pencari/Penghuni, Pemilik, dan Super Admin. Pemilik dan pencari menggunakan akun bergantian di perangkat yang sama. Tidak menambahkan backend, sinkronisasi antar-HP, chat internal, pembayaran online, notifikasi otomatis, ekspor laporan, promo/AI, jadwal survei, laporan kerusakan, atau galeri unggahan banyak foto.

Database v5 pada proyek sekarang menjadi referensi **skema dan perilaku akhir**. Repository baru boleh langsung membuat skema final; tidak perlu membangun ulang seluruh riwayat migrasi v1–v5. Selama pengembangan kelompok, perubahan skema tetap diberi versi dan migrasi jika sudah ada data yang perlu dipertahankan.

## 2. Cara menyeimbangkan kontribusi

Setiap anggota mengerjakan fitur secara lengkap: **UI → model/DAO → validasi dan akses → pengujian → dokumentasi fitur**. Menyelesaikan halaman statis saja belum menuntaskan satu paket.

Estimasi menggunakan poin relatif berdasarkan kerumitan UI, aturan data, dan integrasi. Angka ini adalah alat pembagian beban, bukan rumus nilai atau jumlah commit yang wajib dibuat.

| Anggota | Fokus | Total estimasi |
| --- | --- | ---: |
| Saya | Akun, fondasi UI, pencarian/detail kos, favorit/ulasan, barang, profil, dan kelola user | **32 poin** |
| Rezya | Database awal, data kos/kamar/penghuni, ketersediaan periode, admin kos/verifikasi, dan validasi bersama | **32 poin** |
| Bima | Reservasi, check-in, pembayaran/tagihan/deposit, perpanjangan, pengajuan keluar, dan dashboard pemilik | **32 poin** |
| **Total** | Seluruh scope saat ini | **96 poin** |

Setiap checkpoint, bandingkan hasil yang sudah berjalan, kesulitan aktual, commit, dan PR. Jika satu paket ternyata jauh lebih berat, pindahkan **paket yang belum dikerjakan** atau pekerjaan integrasi berikutnya kepada anggota yang lebih ringan bebannya. Jangan hanya menyamakan jumlah commit. Nilai akhir tetap mengikuti rubrik dosen dan kontribusi yang benar-benar dibuat; pembagian ini tidak menjamin nilai identik.

## 3. Tugas Saya — 32 poin

| ID | Paket fitur | UI yang dikerjakan | Logika/data yang dikerjakan | Poin |
| --- | --- | --- | --- | ---: |
| A1 | Autentikasi dan sesi | Splash, login, registrasi pencari/pemilik, mode tamu, error/retry, tampil/sembunyi password | Hash dan salt, email unik/normalisasi, validasi login, simpan/pulihkan sesi, logout, cek akun aktif saat startup/resume, routing sesuai role | 7 |
| A2 | Fondasi UI bersama | Tema, tipografi, tombol, ikon, field, sheet, toast, loading/error/empty state | Komponen reusable, safe area, reduced motion, `AppState`/`AppScope`, pembaruan data melalui `bump()`, pemuatan data yang aman saat filter berubah | 4 |
| A3 | Beranda dan pencarian | Stack kartu, pemilih lokasi, daftar kos, filter nama/alamat, wilayah, jenis kos, harga, fasilitas, tanggal masuk, durasi, dan pengurutan | Memanggil data Rezya, mencocokkan harga/fasilitas pada kamar yang sama, membawa periode pencarian ke detail dan form sewa, reset/filter kosong | 4 |
| A4 | Detail kos dan kontak | Hero, statistik, fasilitas, pilihan kamar, galeri referensi, peta, pengelola, FAQ, kos lain, rincian biaya, tombol WhatsApp/Maps | Membaca detail publik, memilih ulang periode, menampilkan biaya dari kamar, membuka tautan eksternal, meneruskan kamar dan periode ke pengajuan Bima | 4 |
| A5 | Favorit, ulasan, dan moderasi ulasan | Daftar favorit, tombol hati, tulis/ubah/hapus ulasan, daftar ulasan untuk admin | Favorit per akun; satu ulasan per akun/kos; rating terhitung; akses pencari; admin menghapus ulasan dan rating ikut diperbarui | 4 |
| A6 | Barang penghuni | Daftar, detail, tambah/ubah barang, pencarian, kategori, kondisi, jumlah barang/unit | CRUD barang melalui penghuni aktif sendiri, validasi jumlah/tanggal, penolakan akses barang penghuni lain | 4 |
| A7 | Profil dan navigasi seluruh role | Profil, bantuan, tentang aplikasi, ringkasan akun, status verifikasi, menu lima kolom, shell pencari/pemilik/admin | Menyambungkan halaman semua anggota, menjaga state tab, akses menu sesuai sesi, tautan Kos Saya/riwayat/logout | 3 |
| A8 | Admin: kelola user | Daftar, pencarian/filter, detail, aktif/nonaktif, konfirmasi hapus | Operasi admin pada user, perlindungan Super Admin, guard pemilik yang masih memiliki kos, melepas relasi akun pencari tanpa menghapus riwayat hunian | 2 |
| | **Total** | | | **32** |

**File acuan utama:**

- `lib/main.dart`, `lib/app/`, `lib/widgets/`.
- `lib/pages/auth/`, `lib/pages/pencari/`, kecuali form/proses pengajuan sewa milik Bima.
- `lib/pages/penghuni/barang_*`, `lib/pages/shared/profil_page.dart`, dan shell navigasi semua role.
- `lib/database/user_dao.dart` untuk auth dan kelola user; `favorit_dao.dart`, `ulasan_dao.dart`, `barang_dao.dart` beserta modelnya.
- `lib/utils/session.dart`, `password.dart`, `photo_storage.dart`, `formatters.dart`.
- UI moderasi ulasan berada pada bagian Kelola Kos milik Rezya; A5 menyediakan komponen dan operasi moderasinya, Rezya memasang titik masuknya.

**Bukti selesai:** sesi bertahan setelah restart; akun nonaktif ditolak; filter periode diteruskan; ulasan/favorit/barang tersimpan dan terisolasi; semua role memiliki navigasi yang benar; hasil lama tidak muncul sebagai hasil periode baru ketika data masih dimuat.

## 4. Tugas Rezya — 32 poin

| ID | Paket fitur | UI yang dikerjakan | Logika/data yang dikerjakan | Poin |
| --- | --- | --- | --- | ---: |
| R1 | Database awal dan data demo | Penanganan error database dihubungkan ke Splash A1 | Koneksi SQLite, FK, schema/index/constraint, integrasi migrasi, seed sekali, akun/data demo, rancangan relasi seluruh fitur | 5 |
| R2 | Pengelolaan kos | Daftar, detail/ringkasan, tambah/ubah/hapus kos, foto kamera/galeri, pemilih titik peta | CRUD kos milik sendiri, validasi wilayah Bali/WhatsApp, penyimpanan foto memakai helper A2/A4, guard hapus kos yang masih memiliki kamar | 5 |
| R3 | Kamar dan aturan biaya | Daftar/filter/status, tambah/ubah/hapus kamar, harga, fasilitas, deposit sekali, aturan listrik/air | Nomor unik per kos, status terhitung, validasi biaya, snapshot biaya untuk dibaca Bima, guard hapus kamar yang pernah dipakai atau masih direservasi | 4 |
| R4 | Penghuni dan check-out aktual | Daftar aktif/keluar, detail, form, penautan akun, pindah kamar yang diizinkan, Penghuni Keluar | Satu penghuni aktif per kamar/akun, kepemilikan, aturan pindah/ubah/hapus, tanggal masuk/keluar, proses check-out bersama yang dipakai Bima, mempertahankan riwayat | 5 |
| R5 | Ketersediaan kamar per periode | Status kamar dan penjelasan ketersediaan sesuai jadwal; A3/A4 memasang pemilih tanggal pada sisi pencari | Pemeriksaan irisan tanggal, reservasi berurutan, jadwal keluar disetujui, trigger SQLite, query pencarian/detail, pemeriksaan untuk perpanjangan, hitungan kamar tanpa duplikasi | 5 |
| R6 | Admin: dashboard, verifikasi pemilik, kelola kos | Statistik admin, daftar/detail verifikasi, keputusan setuju/tolak dengan catatan, daftar/detail/status tampil kos, penghapusan kos | Query statistik, status aktif terpisah dari verifikasi, keputusan verifikasi, visibilitas kos, guard hapus admin; memasang moderasi ulasan dari A5 | 5 |
| R7 | Validasi domain dan waktu bersama | Pesan validasi Indonesia yang dipakai form seluruh anggota | Validator tanggal/nominal/telepon/koordinat, waktu WITA, perhitungan ulang bulan/akhir bulan, enum/status bersama, exception database yang ramah | 3 |
| | **Total** | | | **32** |

**File acuan utama:**

- `lib/database/db_helper.dart`, `seed_data.dart`, `app_exception.dart`, `availability.dart`.
- `lib/database/kos_dao.dart`, `kamar_dao.dart`, `penghuni_dao.dart` dan model terkait, termasuk `biaya_sewa.dart`.
- `lib/pages/pemilik/kos_*`, `kamar_*`, `penghuni_*`, `owner_common.dart`.
- `lib/pages/admin/admin_dashboard_page.dart`, `verifikasi_page.dart`, `kelola_kos_page.dart`.
- Operasi statistik/verifikasi di `user_dao.dart` dikoordinasikan dengan pemilik file A1/A8.
- `lib/utils/validators.dart`, `clock.dart`.

**Bukti selesai:** data demo tidak digandakan saat startup; pemilik tidak dapat mengakses kos orang lain; nomor kamar ganda dan penghuni ganda ditolak; periode bertabrakan ditolak; jadwal keluar belum dianggap check-out; hitungan kamar tidak negatif atau terduplikasi; verifikasi mengubah visibilitas kos dengan benar.

## 5. Tugas Bima — 32 poin

| ID | Paket fitur | UI yang dikerjakan | Logika/data yang dikerjakan | Poin |
| --- | --- | --- | --- | ---: |
| B1 | Pengajuan sewa dan reservasi | Form pengajuan pencari, status/riwayat, daftar/detail pengajuan pemilik, konfirmasi/tolak | Tanggal mulai, durasi 1–12 bulan, akhir otomatis, snapshot harga/biaya, satu pengajuan terbuka per akun, pemeriksaan ketersediaan memakai R5, persetujuan menjadi reservasi | 5 |
| B2 | Check-in, pembatalan, dan tidak datang | Konfirmasi kedatangan, alasan pembatalan kedua pihak, Catat tidak datang, pesan hasil | Transaksi check-in membuat penghuni tertaut dan tagihan, guard kamar benar-benar kosong, pembatalan melepas periode, no-show mulai tanggal masuk, alasan/status tersimpan | 4 |
| B3 | Pembayaran sewa | Daftar/filter kos-bulan-nama, tambah/ubah/hapus, total, konfirmasi | Satu catatan total pembayaran per penghuni/periode, tanggal/nominal, snapshot kamar, cicilan melalui pembaruan total, guard duplikasi/kepemilikan | 5 |
| B4 | Tagihan dan Belum Bayar | Tagihan pencari/pemilik, periode, jatuh tempo, status lunas/sebagian/terlambat, filter belum lunas, daftar Belum Bayar | Tagihan per periode, harga historis, sisa pembayaran, sinkronisasi hunian bulanan lama, pembaruan setelah pembayaran diubah/dihapus, riwayat setelah keluar | 4 |
| B5 | Deposit manual | Daftar deposit per hunian, form penerimaan/pengembalian, catatan pemilik, tampilan baca untuk penghuni | Deposit terpisah dari tagihan sewa, snapshot saat check-in, total kumulatif diterima/dikembalikan, batas nominal, akses pemilik/penghuni, riwayat setelah keluar | 3 |
| B6 | Perpanjangan sewa | Form tambahan durasi/harga/periode, daftar/riwayat, keputusan pemilik dengan alasan | Harga dikunci saat pengajuan, persetujuan menambah akhir kontrak dan tagihan secara atomik, memakai R5 untuk cek konflik ulang, tidak mengubah tagihan lama atau menagih deposit kedua kali | 5 |
| B7 | Pengajuan keluar | Pilih rencana keluar, catatan, persetujuan/penolakan, pembatalan, konfirmasi tanggal aktual | Rencana terpisah dari aktual, satu pengajuan kelanjutan terbuka, guard pembatalan terhadap reservasi berikutnya, memanggil proses check-out R4, penutupan status dan riwayat | 4 |
| B8 | Kos Saya dan dashboard pemilik | Kos/kamar aktif, empty state, ringkasan barang, akses tagihan/deposit/kelanjutan sewa; statistik kos/kamar/penghuni/pembayaran pemilik | Menggabungkan data modul semua anggota, angka dan sisa tagihan bulan berjalan, akses berdasarkan relasi hunian aktif, tautan ke halaman fitur | 2 |
| | **Total** | | | **32** |

**File acuan utama:**

- `lib/database/pengajuan_dao.dart`, `pembayaran_dao.dart`, `tagihan_dao.dart`, `deposit_dao.dart`, `sewa_lanjutan_dao.dart` dan model terkait.
- `lib/pages/pencari/pengajuan_sheet.dart`, `lib/pages/pemilik/pengajuan_page.dart`.
- `lib/pages/pemilik/pembayaran_*`, `belum_bayar_page.dart`, `dashboard_pemilik_page.dart`.
- `lib/pages/shared/tagihan_page.dart`, `deposit_page.dart`, `sewa_lanjutan_page.dart`, `cancellation_sheet.dart`.
- `lib/pages/penghuni/kos_saya_page.dart`.

**Bukti selesai:** persetujuan tidak langsung membuat penghuni; check-in tidak ganda; pembayaran sebagian tetap belum lunas; tagihan lama tidak berubah saat harga diperbarui; perpanjangan berkonflik ditolak; rencana keluar tidak mengosongkan kamar; pembatalan/no-show melepaskan periode tanpa refund otomatis; deposit tidak dihitung sebagai pendapatan sewa.

## 6. Kesepakatan antarmodul sebelum coding

Selesaikan kontrak data/metode berikut bersama di awal agar setiap anggota dapat mengerjakan bagiannya tanpa menunggu seluruh halaman selesai.

| Hubungan | Pemilik implementasi | Kesepakatan yang diperlukan |
| --- | --- | --- |
| Auth dan routing | Saya | Identitas user, role, status aktif, verifikasi, sesi, serta cara membaca `AppScope`. |
| Kos/kamar untuk pencarian | Rezya → Saya | Bentuk `KosListing`/`Kamar`, filter periode, fasilitas, harga dan biaya. Saya tidak membuat database pencarian kedua. |
| Periode yang dipilih | Saya → Bima | ID kos/kamar, tanggal masuk, durasi, harga dan biaya yang ditampilkan harus diteruskan sampai form pengajuan. |
| Pengecekan ketersediaan | Rezya → Bima | Satu fungsi pemeriksaan periode, dipakai saat pengajuan, keputusan reservasi, dan perpanjangan. Bima tidak membuat aturan irisan sendiri. |
| Penghuni dari check-in | Bima → Rezya | Persetujuan hanya reservasi; check-in membuat penghuni dan menautkan akun dalam transaksi yang sama dengan tagihan awal. |
| Check-out aktual | Rezya ↔ Bima | Satu proses bersama, misalnya `checkoutIn(...)`, yang dapat dipanggil dalam transaksi. Tidak membuka transaksi bersarang. Proses ini juga menutup pengajuan aktif dan menyelaraskan tagihan. |
| Perubahan data | Semua → Saya | Setiap mutasi memicu pembaruan data; menu lain tidak menyimpan salinan data bisnis yang berbeda. |
| Moderasi ulasan | Saya → Rezya | Saya menyediakan operasi/komponen ulasan admin; Rezya memasangnya di halaman Kelola Kos. |
| Migrasi/schema | Semua → Rezya | Tiap anggota menulis definisi data/migrasi domainnya pada commit sendiri. Rezya mengintegrasikan urutan versi dan seed, bukan mengambil alih penulisan semua DAO. |

**Aturan tanggal dan uang yang harus sama:**

- Tanggal mengikuti WITA; akhir sewa merupakan batas check-out eksklusif. Check-out dan check-in berikutnya boleh pada tanggal sama jika kamar telah benar-benar kosong.
- Akhir kontrak tidak otomatis mengakhiri hunian. Ketersediaan masa depan bagi kamar berpenghuni memerlukan rencana keluar yang disetujui.
- Nominal memakai bilangan bulat Rupiah. Pembayaran adalah total uang yang diterima per periode; sisa dihitung dari tagihan.
- Harga/biaya yang telah disepakati disimpan sebagai snapshot. Deposit hanya sekali dan terpisah dari sewa bulanan.
- Pembatalan/no-show tidak memindahkan uang. Pengembalian deposit dicatat manual, tanpa denda/refund otomatis.
- Penolakan akses harus ada di DAO, termasuk akses melalui ID langsung; menyembunyikan tombol tidak cukup.

## 7. Pembagian file bersama agar tidak konflik

| File/area bersama | Penanggung jawab utama | Cara anggota lain berkontribusi |
| --- | --- | --- |
| `main.dart`, `app/`, tema, komponen dan shell navigasi | Saya | Menyediakan halaman publik/constructor yang disepakati; perubahan fondasi dikirim lewat PR kecil. |
| `db_helper.dart`, urutan migrasi, seed | Rezya | Mengirim SQL/model/migrasi fitur dalam file domain masing-masing. Perubahan pendaftaran migrasi dikoordinasikan sebelum edit. |
| `user_dao.dart` | Saya | Rezya mengerjakan metode statistik/verifikasi pada waktu/branch yang disepakati, atau memisahkan DAO admin saat rebuild. |
| `penghuni_dao.dart` | Rezya | Bima memanggil proses hunian/check-out bersama; perubahan integrasi dikerjakan dalam PR yang direview keduanya. |
| `kelola_kos_page.dart` | Rezya | Saya menyediakan komponen moderasi ulasan terpisah agar tidak mengedit bagian halaman yang sama bersamaan. |
| Test gabungan lama | Sesuai domain | Pada rebuild, pisahkan test auth, kos, kamar, penghuni, periode, reservasi, pembayaran, deposit, dan kelanjutan agar kontribusi jelas. |

Nama file di atas adalah acuan dari `flutter_app` sekarang. Struktur internal boleh dirapikan untuk mengurangi konflik selama UI dan perilaku tetap sama.

## 8. Cara bekerja dan bukti kontribusi GitHub

### Identitas dan baseline

1. Isi nama lengkap dan username GitHub ketiga anggota pada README repository kelompok. Gunakan identitas Git dan email masing-masing yang terhubung dengan akun GitHub pribadi.
2. Jika membangun ulang, mulai di repository/folder kelompok yang disepakati; proyek sekarang tetap menjadi referensi. Tidak perlu menghapus atau menulis ulang riwayat repository yang sudah ada.
3. Catat bahwa UI dan spesifikasi berasal dari proyek Koswata saat ini. Jika ada kode yang dipakai ulang, jelaskan pada PR. Commit mencatat implementasi/adaptasi/integrasi yang benar-benar dikerjakan oleh penulisnya.
4. Baseline proyek cukup mencakup kerangka Flutter, dependensi dan kontrak awal. Hindari memasukkan seluruh aplikasi selesai dalam satu commit seseorang jika tujuan tim adalah menunjukkan proses pembangunan ulang per fitur.

### Issue, branch, commit, dan PR

- Buat **satu issue per paket A/R/B**. Isi penanggung jawab, hasil yang diharapkan, dependensi, acceptance checklist dan bukti uji.
- Gunakan branch per paket, misalnya `codex/saya/a1-auth`, `codex/rezya/r3-kamar`, dan `codex/bima/b1-reservasi`.
- Buat commit saat ada hasil kerja yang masuk akal untuk direview: UI siap ditinjau, operasi data berfungsi, aturan bisnis selesai, atau tes/perbaikan selesai. Paket besar wajar memiliki lebih banyak commit.
- Patokan awal **2–4 commit bermakna per paket** membantu menjaga ritme. Ini bukan kuota nilai: jangan menambah commit kosmetik atau memecah perubahan tanpa alasan hanya untuk menyamakan angka.
- Pemilik fitur membuka PR sendiri. PR menjelaskan perilaku akhir, halaman yang berubah, bukti UI dan hasil pengujian. Sertakan ID issue.
- Coding agent membuat commit dan push otomatis setelah satu fitur/revisi selesai dan pemeriksaan yang diwajibkan lulus, sesuai AGENTS.md. Push menuju branch paket anggota; merge ke branch integrasi mengikuti kesepakatan review. Template PR tersedia di `.github/pull_request_template.md`.
- Jika dosen menilai commit individu, sepakati metode merge yang mempertahankan commit tersebut. Jangan menggabungkan seluruh pekerjaan semua anggota menjadi satu commit atas nama koordinator.
- Gunakan co-author hanya jika bagian tersebut memang dikerjakan bersama. Review, integrasi, dokumentasi, dan perbaikan bug juga dicatat sebagai kontribusi nyata.
- Jangan melakukan force push atau mengganti identitas/riwayat branch bersama untuk meratakan statistik.

Contoh commit berdasarkan pekerjaan nyata:

```text
feat(auth): tambahkan login dan registrasi pencari-pemilik
feat(search): teruskan periode pencarian ke detail kos
test(barang): tolak akses barang penghuni lain

feat(kos): simpan foto dan lokasi kos milik pemilik
feat(kamar): tambahkan deposit dan aturan utilitas
test(availability): tolak reservasi dengan periode beririsan

feat(reservasi): pisahkan konfirmasi reservasi dan check-in
feat(tagihan): hitung sisa pembayaran per periode
fix(checkout): pertahankan tagihan mendatang yang sudah dibayar
```

### Review dan integrasi dibagi rata

| Penulis PR | Reviewer utama |
| --- | --- |
| Saya | Bima |
| Rezya | Saya |
| Bima | Rezya |

Untuk perubahan yang melintasi dua domain, tambahkan anggota pemilik domain terkait sebagai reviewer. Integrator akhir bergantian **Saya → Rezya → Bima**, lalu berulang. Orang yang merge tidak mengambil alih identitas penulis commit fitur.

## 9. Urutan implementasi

Gunakan milestone, bukan tanggal tenggat baru. Sesuaikan jadwal dengan waktu kelompok.

| Tahap | Saya | Rezya | Bima | Hasil yang harus terhubung |
| --- | --- | --- | --- | --- |
| 0. Sepakati fondasi | Desain/komponen dan sesi | Schema, ID, enum, validator/waktu | Kontrak reservasi, tagihan dan status kelanjutan | Struktur data, signature metode, ownership file dan issue disepakati; setiap anggota memiliki commit fondasi nyata. |
| 1. Alur dasar | Auth, shell, beranda/pencarian | Database/seed, kos, kamar, penghuni | Model/DAO reservasi dan pembayaran memakai fixture uji yang disepakati | Login per role dan data dasar dapat dipakai antarmodul. |
| 2. Sewa dan pencarian | Detail/peta/kontak, filter periode | Mesin ketersediaan dan check-out bersama | Reservasi, check-in, pembayaran, tagihan | Cari → ajukan → setujui → check-in → tagihan/pembayaran berjalan. |
| 3. Kelengkapan scope | Favorit/ulasan, barang, profil, kelola user | Dashboard admin, verifikasi, kelola kos | Deposit, perpanjangan, pengajuan keluar, Kos Saya, dashboard pemilik | Seluruh fitur target tersedia dengan akses yang benar. |
| 4. Integrasi dan review HP | Uji alur Rezya dan perbaiki domain sendiri | Uji alur Bima dan perbaiki domain sendiri | Uji alur Saya dan perbaiki domain sendiri | Analyze/test/build berhasil; hasil review HP, dokumentasi dan kontribusi tiap anggota lengkap. |

Fixture atau stub boleh dipakai selama pengembangan agar pekerjaan bisa paralel, tetapi harus diganti dengan sumber SQLite yang sama sebelum fitur dinyatakan selesai.

## 10. Pengujian dan definisi selesai

**Setiap pemilik paket bertanggung jawab atas tes dan review manual paketnya.** Proyek referensi pernah lulus 50 tes dan build debug; itu bukan bukti otomatis bahwa hasil rebuild juga lulus. Pertahankan cakupan aturan penting, bukan sekadar menyalin jumlah tes.

| Anggota | Cakupan uji utama |
| --- | --- |
| Saya | Auth/sesi/role, akun nonaktif, favorit/ulasan, isolasi barang, kelola user, navigasi, filter dan tampilan hasil saat periode berubah. |
| Rezya | Seed/migrasi/FK, isolasi pemilik, nomor kamar unik, kamar/penghuni aktif, guard hapus, irisan periode, jadwal keluar, verifikasi/visibilitas, tanggal/nominal. |
| Bima | Reservasi/check-in ganda, snapshot biaya, pembayaran ganda/sebagian, sisa tagihan, deposit/refund manual, konflik perpanjangan, pembatalan/no-show, rencana vs check-out aktual. |

Checklist selesai untuk setiap paket:

- [ ] UI mengikuti aplikasi Koswata sekarang dan menangani loading, kosong, error serta konfirmasi yang diperlukan.
- [ ] Data tersimpan di SQLite dan tetap benar setelah aplikasi dibuka ulang.
- [ ] Operasi domain memeriksa role, kepemilikan dan validasi di DAO.
- [ ] Perubahan memperbarui daftar/detail/dashboard terkait.
- [ ] Tes aturan berisiko dan langkah review manual disertakan.
- [ ] Analyze dan tes yang relevan dijalankan; hasil nyata ditulis pada PR.
- [ ] Screenshot/video halaman di HP disertakan untuk pekerjaan UI.
- [ ] PR direview, perubahan dimengerti pemilik fitur, dan dokumentasi diperbarui.

Skenario demo integrasi yang harus dibuktikan bersama:

1. Pencari memilih tanggal/durasi, melihat biaya, dan mengajukan kamar.
2. Pemilik menyetujui reservasi; pengguna belum menjadi penghuni sebelum check-in.
3. Check-in membuka Kos Saya dan Barang Saya, membuat tagihan serta kewajiban deposit.
4. Pembayaran sebagian menyisakan tagihan; pembayaran penuh mengubah status lunas. Deposit tetap terpisah.
5. Perpanjangan mengubah akhir kontrak dan menambah tagihan tanpa mengubah tagihan lama.
6. Rencana keluar disetujui membuka jadwal berikutnya; kamar belum dianggap kosong aktual.
7. Reservasi bertabrakan ditolak. Check-in berikutnya menunggu check-out aktual penghuni sebelumnya.
8. Pembatalan/no-show menyimpan alasan dan melepas periode. Riwayat/tagihan/deposit tetap dapat ditinjau setelah keluar sesuai akses.
9. Admin memverifikasi pemilik, mengelola user/kos dan memoderasi ulasan; pemilik lain/penghuni lain tidak dapat mengakses data di luar haknya.

## 11. Rekap kontribusi untuk penilaian

Isi satu baris per paket saat pekerjaan berjalan. Tautkan bukti GitHub yang nyata, bukan hanya mencantumkan nama anggota di laporan.

| Anggota | ID paket | Issue | Branch / PR | Commit utama | Bukti UI / uji | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Saya | A2 | — | [PR #1](https://github.com/dekadii01/kresna-kelompok/pull/1) merged main | Commit A2 pada branch tersebut | Analyze bersih, 18 tes lulus; HANDOFF_A2.md | Sudah merge — menunggu uji HP |
| Saya | A1 | — | [PR #2](https://github.com/dekadii01/kresna-kelompok/pull/2) merged main | Commit A1 pada branch tersebut | Analyze bersih; 33 tes target lulus; HANDOFF_A1.md | Sudah merge — menunggu uji HP |
| Saya | A7 | — | [PR #3](https://github.com/dekadii01/kresna-kelompok/pull/3) merged main | Commit A7 pada branch tersebut | Analyze bersih, 41 tes target, APK debug; HANDOFF_A7.md | Sudah merge — menunggu uji HP |
| Saya | A3 | — | [PR #4](https://github.com/dekadii01/kresna-kelompok/pull/4) merged main | Commit A3 pada branch tersebut | Analyze bersih, 53 tes target, APK debug; HANDOFF_A3.md | Sudah merge — menunggu uji HP |
| Saya | A4 | — | [PR #13](https://github.com/dekadii01/kresna-kelompok/pull/13); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | 1c6fadc | Validasi branch: 71 tes/analyze/APK | Sudah merge — menunggu uji HP |
| Saya | A5 | — | [PR #14](https://github.com/dekadii01/kresna-kelompok/pull/14) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | fa6b67b | Validasi branch: 86 tes/analyze/APK | Sudah merge — menunggu uji HP |
| Saya | A6 | — | `codex/saya/a6-barang-penghuni`; masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit A6 pada branch tersebut | Analyze bersih, 74 tes target, APK debug; HANDOFF_A6.md | Sudah merge — menunggu uji HP |
| Saya | A8 | — | `codex/saya/a8-admin-user`; masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit A8 pada branch tersebut | Analyze bersih, 97 tes target, APK debug; HANDOFF_A8.md | Sudah merge — menunggu uji HP |
| Rezya | R7 | — | `codex/rezya/r7-validasi-waktu`, [PR #16](https://github.com/dekadii01/kresna-kelompok/pull/16); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R7 pada branch tersebut | Analyze bersih, 75 tes lulus; HANDOFF_R7.md | Sudah merge — menunggu uji HP |
| Rezya | R1 | — | `codex/rezya/r1-database-seed`, [PR #17](https://github.com/dekadii01/kresna-kelompok/pull/17) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R1 pada branch tersebut | Analyze bersih, 93 tes lulus, APK debug, review emulator; HANDOFF_R1.md | Sudah merge — menunggu uji HP |
| Rezya | R5 | — | `codex/rezya/r5-ketersediaan`, [PR #18](https://github.com/dekadii01/kresna-kelompok/pull/18) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R5 pada branch tersebut | Analyze bersih, 111 tes lulus; HANDOFF_R5.md | Sudah merge — menunggu uji HP |
| Rezya | R2 | — | `codex/rezya/r2-kelola-kos`, [PR #19](https://github.com/dekadii01/kresna-kelompok/pull/19) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R2 pada branch tersebut | Analyze bersih, 122 tes, APK debug, review emulator; HANDOFF_R2.md | Sudah merge — menunggu uji HP |
| Rezya | R3 | — | `codex/rezya/r3-kamar-biaya`, [PR #20](https://github.com/dekadii01/kresna-kelompok/pull/20) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R3 pada branch tersebut | Analyze bersih, 132 tes, APK debug, review emulator; HANDOFF_R3.md | Sudah merge — menunggu uji HP |
| Rezya | R4 | — | `codex/rezya/r4-penghuni`, [PR #21](https://github.com/dekadii01/kresna-kelompok/pull/21) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R4 pada branch tersebut | Analyze bersih, 146 tes, APK debug, review emulator; HANDOFF_R4.md | Sudah merge — menunggu uji HP |
| Rezya | R6 | — | `codex/rezya/r6-admin`, [PR #22](https://github.com/dekadii01/kresna-kelompok/pull/22) (ditutup); masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit R6 pada branch tersebut | Analyze bersih, 153 tes, APK debug, review emulator; HANDOFF_R6.md | Sudah merge — menunggu uji HP |
| Saya | R3/R4/R7 (perbaikan review) | — | `codex/saya/r3-r4-perbaikan-review`; masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit perbaikan pada branch tersebut | Analyze bersih, 157 tes, APK debug; HANDOFF_R4.md | Sudah merge — menunggu uji HP |
| Saya | A4–A8 (integrasi database) | — | `codex/saya/integrasi-data-a4-a8`; masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit integrasi pada branch tersebut | Analyze bersih, 244 tes, APK debug; HANDOFF_INTEGRASI_A4_A8.md | Sudah merge — menunggu uji HP |
| Bima | B1–B8 | — | PR #5–#12; masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit asli Bima pada tiap PR | Model, aturan bisnis dan kontrak domain beserta tesnya; rincian docs/PROGRES.md | Sudah merge — menunggu uji HP |
| Saya | B1–B8 (DAO, halaman, integrasi) | — | `codex/saya/b1-b8-integrasi`; masuk main lewat [PR #24](https://github.com/dekadii01/kresna-kelompok/pull/24) | Commit integrasi pada branch tersebut | Analyze bersih, 408 tes, APK debug, review emulator; HANDOFF_INTEGRASI_B1_B8.md | Sudah merge — menunggu uji HP |

A1, A2, A3 dan A7 masuk main pada 16 Desember 2026; paket lainnya pada 23 Desember 2026 (merge commit `c0967d2`). PR yang ditutup bukan ditolak; isinya sudah termasuk di PR #24. Status menjadi Selesai setelah uji HP fisik lulus.

Saat menyiapkan presentasi, setiap anggota mendemokan dan menjelaskan fitur miliknya, menunjukkan commit/PR, serta menjelaskan aturan database dan pengujiannya. Dokumentasi akhir memuat kontribusi ketiganya beserta pekerjaan integrasi yang benar-benar dilakukan.


Status aktual dan bukti per paket dicatat pada [docs/PROGRES.md](docs/PROGRES.md). Setup awal tidak menyelesaikan paket fitur anggota.
