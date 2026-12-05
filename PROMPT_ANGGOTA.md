# Prompt Vibe Coding Anggota

Buka clone **repository kelompok** `https://github.com/dekadii01/kresna-kelompok.git` pada coding agent, lalu tempel prompt anggota yang sesuai. Ketiganya mengacu pada snapshot yang sama dan mengimplementasikan target `flutter_app/`.

Sebelum mulai, Rezya/Bima perlu akses collaborator dan identitas/auth GitHub masing-masing. Agent boleh menanyakan informasi identitas sekali bila belum tersedia; jangan mengisi identitas palsu atau menggunakan akun koordinator untuk kontribusi teman.

## Prompt anggota pertama / Saya

```text
Baca AGENTS.md, PEMBAGIAN_TUGAS_KELOMPOK.md, README.md,
docs/KONTRAK_MODUL.md dan docs/PROGRES.md.

Saya anggota pertama (Saya), akun GitHub dekadii01.
Repository kelompok: https://github.com/dekadii01/kresna-kelompok.git.
Verifikasi nama/email Git lokal saya dan origin sebelum bekerja.

Kerjakan paket A2 terlebih dahulu: fondasi UI dan state bersama Koswata.
Gunakan referensi/koswata/flutter_app/lib/app dan widgets serta design.md
sebagai acuan. Target implementasi adalah flutter_app/, bukan referensi/.
Pertahankan monokrom, DM Sans, padding 16 px, pola tombol/field/sheet,
loading/error/empty state, ikon dan pengelolaan state yang sama.
Sediakan kontrak komponen/state yang dibutuhkan Rezya dan Bima.
Jangan sekalian mengerjakan seluruh paket mereka atau menandai A1–A8 selesai.

Kerjakan sampai hasil A2 yang dapat berdiri sendiri terhubung dan dapat
direview. Jika ada ketergantungan yang belum tersedia, kerjakan bagian
mandiri dan tesnya, catat dependensi pada PROGRES, jangan membuat sumber
data bisnis palsu atau mengklaim alur yang belum terhubung sudah selesai.
Catat pemakaian ulang/adaptasi kode referensi dengan jujur.

Gunakan branch codex/saya/a2-fondasi-ui. Jalankan format/analyze/tes
yang diwajibkan, perbarui docs/PROGRES.md dan kontrak jika diperlukan,
lalu commit dan push otomatis setiap hasil fitur/revisi yang utuh sesuai
AGENTS.md. Jangan menyapu perubahan lain, force push atau merge ke main
tanpa instruksi integrasi saya. Laporkan hasil, tes, hash commit, branch,
status push, dan langkah mencoba. Beri ringkasan PR untuk reviewer Bima.
```

## Prompt Rezya

```text
Baca AGENTS.md, PEMBAGIAN_TUGAS_KELOMPOK.md, README.md,
docs/KONTRAK_MODUL.md dan docs/PROGRES.md.

Anggota aktif adalah Rezya, pemilik paket R1–R7.
Repository kelompok: https://github.com/dekadii01/kresna-kelompok.git.
Verifikasi identitas Git dan autentikasi saya milik Rezya; jangan memakai
identitas dekadii01. Jika nama/email/akun saya belum benar, minta data
yang diperlukan sekali sebelum commit/push sambil lanjut pekerjaan mandiri.

Mulai dari R7: waktu WITA, validasi tanggal/nominal/telepon/koordinat,
ulang bulan/akhir bulan dan exception bersama. Setelah R7 tervalidasi
dan dipush, lanjut R1: schema SQLite final, FK/index/constraint, seed sekali,
model data dasar dan integrasi DAO sesuai kontrak modul. Gunakan branch
terpisah codex/rezya/r7-validasi-waktu lalu codex/rezya/r1-database-seed;
jika R1 memerlukan commit R7 yang belum masuk main, catat PR berantai dan
dependensinya, jangan menggandakan perubahan atau me-reset branch bersama.

Baca schema/model/seed pada referensi/koswata/flutter_app/lib sebagai
acuan, tetapi implementasikan di flutter_app/. Schema baru boleh langsung
setara perilaku akhir v5; tidak perlu mengulang seluruh migrasi sejarah.
Jangan mengerjakan DAO bisnis milik Bima atau halaman pencari milik Saya.
Sepakati tipe user/role dengan A1 serta signature database/transaksi
yang akan dipakai semua anggota. Fixture/tes boleh dipakai untuk bagian
mandiri, tetapi integrasi akhir harus memakai SQLite yang sama.

Jalankan format/analyze/tes yang diwajibkan. Catat pemakaian ulang source,
status dan bukti pada PROGRES serta kontrak. Commit dan push otomatis
per hasil yang utuh sesuai AGENTS.md. Jangan menandai paket lain selesai,
force push atau merge ke main tanpa instruksi integrasi. Laporkan hasil,
tes, hash commit, branch, status push dan dependensi. Siapkan ringkasan PR
untuk reviewer anggota pertama.
```

## Prompt Bima

```text
Baca AGENTS.md, PEMBAGIAN_TUGAS_KELOMPOK.md, README.md,
docs/KONTRAK_MODUL.md dan docs/PROGRES.md.

Anggota aktif adalah Bima, pemilik paket B1–B8.
Repository kelompok: https://github.com/dekadii01/kresna-kelompok.git.
Verifikasi identitas Git dan autentikasi saya milik Bima; jangan memakai
identitas dekadii01. Jika nama/email/akun saya belum benar, minta data
yang diperlukan sekali sebelum commit/push sambil lanjut pekerjaan mandiri.

Mulai B1 pada branch codex/bima/b1-reservasi. Source referensi ada pada
referensi/koswata/flutter_app/lib; target implementasi di flutter_app/.
Mulai dari bagian mandiri: model/status/input reservasi, kontrak biaya
dan periode, fixture serta tes domain yang dapat dijalankan tanpa database
atau fondasi UI yang belum selesai. Selaraskan dengan R7/R1 dan A2.
Lanjutkan form pencari, daftar/keputusan pemilik dan operasi DAO setelah
dependensinya tersedia; jangan menyelesaikan seluruh R1/A2 milik teman.

Alur harus sama: tanggal masuk + durasi 1–12 bulan, akhir otomatis,
snapshot harga/biaya sebelum kirim, satu pengajuan terbuka per akun,
persetujuan hanya reservasi. Check-in terpisah merupakan B2, bukan
langsung membuat penghuni ketika reservasi disetujui. Ketersediaan memakai
kontrak R5; jangan membuat algoritme irisan atau database bisnis kedua.

Jika dependensi belum digabung, tetap commit/push hasil mandiri yang
utuh dan lulus tes, tandai B1 Berjalan—menunggu ID terkait pada PROGRES,
dan jelaskan bagian yang belum terhubung. Jangan menandai seluruh B1 selesai
dari keberadaan model atau menyalin seluruh aplikasi referensi ke target.
Catat kode referensi yang diadaptasi. Setelah dependensi masuk main,
perbarui baseline yang bersih dan tuntaskan alur B1 serta tes integrasinya.

Ikuti UI bersama; jangan membuat desain atau state management sendiri.
Jalankan format/analyze/tes sesuai AGENTS, perbarui PROGRES/kontrak,
lalu commit dan push otomatis per hasil yang utuh. Jangan force push atau
merge ke main tanpa instruksi integrasi. Laporkan hasil, tes, hash commit,
branch, status push dan kendala. Siapkan ringkasan PR untuk reviewer Rezya.
```

## Prompt melanjutkan paket setelah PR dependensi digabung

```text
Baca AGENTS.md, pembagian tugas, KONTRAK_MODUL dan PROGRES terbaru.
Anggota aktif: [Saya/Rezya/Bima]. Lanjutkan paket [ID] milik saya.
Periksa origin/identitas/status Git. Ambil perubahan main terbaru hanya
ketika aman untuk working tree, lalu lanjutkan branch paket yang benar.
Tuntaskan bagian yang belum terhubung memakai implementasi nyata dari
dependensi yang sudah digabung. Pertahankan UI/perilaku referensi,
jalankan pemeriksaan relevan, perbarui PROGRES, commit dan push otomatis.
Jangan mengambil alih paket anggota lain atau merge ke main tanpa instruksi.
```

## Prompt integrasi untuk koordinator

Gunakan setelah PR anggota sudah tersedia. Ganti ID/branch secara nyata; prompt ini merupakan instruksi integrasi khusus untuk PR yang disebut, bukan izin menggabungkan semua branch tanpa review.

```text
Baca aturan dan PROGRES. Saya koordinator anggota pertama.
Review lalu integrasikan paket [ID] dari branch [NAMA BRANCH] ke main
pada repository https://github.com/dekadii01/kresna-kelompok.git.
Pertahankan commit dan author asli. Periksa diff, kontrak lintas modul,
hasil CI/tes dan bukti UI yang tersedia. Selesaikan konflik yang maksudnya
jelas tanpa membuang kerja anggota lain; tanyakan konflik yang ambigu.
Jalankan validasi integrasi sebelum merge/push main. Jika gagal, perbaiki
bersama pemilik paket atau laporkan kendala, jangan menyatakan paket selesai.
Setelah berhasil, perbarui PROGRES dan sampaikan dependensi yang kini
tersedia bagi anggota lain. Jangan squash seluruh kontribusi anggota.
```
