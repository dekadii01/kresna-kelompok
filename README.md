# Koswata — Proyek Kelompok Kresna

Repository: **https://github.com/dekadii01/kresna-kelompok**.

Pembangunan ulang aplikasi pencarian dan pengelolaan kos Bali oleh **anggota pertama (dekadii01), Rezya, dan Bima**. Nama aplikasi tetap **Koswata**. UI dan fitur akhir mengikuti snapshot Koswata yang disediakan, memakai Flutter native Android dan SQLite lokal satu perangkat.

## Status awal — 5 Desember 2026

Repository ini berisi **setup bersama**, bukan aplikasi Koswata yang seluruh fiturnya sudah dikerjakan oleh kelompok. Target baru hanya menampilkan layar penanda setup dan mempunyai satu smoke test. Semua paket A/R/B masih **belum dimulai** pada baseline ini.

Source lengkap pada `referensi/koswata/` adalah karya/acuan sebelum rebuild. Commit yang mengimpor snapshot tidak dihitung sebagai penyelesaian seluruh fitur kelompok. Pemakaian ulang/adaptasi per fitur dicatat pada PR masing-masing penulis.

## Struktur folder

```text
AGENTS.md                          aturan coding agent, UI, validasi, auto commit/push
CLAUDE.md                          pintu masuk Claude ke aturan yang sama
PEMBAGIAN_TUGAS_KELOMPOK.md         paket fitur dan estimasi 32 poin per anggota
PROMPT_ANGGOTA.md                  prompt mulai dan melanjutkan pekerjaan setiap anggota
docs/
  KONTRAK_MODUL.md                 batas modul, tipe data, metode dan dependensi
  PROGRES.md                       status/bukti paket target baru
  VALIDASI_SETUP.md                hasil pemeriksaan setup aktual
flutter_app/                      TARGET implementasi baru
  lib/main.dart                   hanya layar bootstrap
  test/bootstrap_test.dart         satu smoke test bootstrap
  assets/images/                  aset foto bersama dari referensi
referensi/
  AGENTS.md                       aturan baca saja
  koswata/
    design.md, prd.md, handoff.md, index.html
    assets/sources.md
    flutter_app/lib/, test/, assets/, README.md, pubspec.*
    SNAPSHOT.json                 asal snapshot dan hash SHA-256 setiap file
.github/
  workflows/flutter.yml           CI hanya untuk target flutter_app
  pull_request_template.md
  copilot-instructions.md
scripts/verify_reference.py        pemeriksaan hash referensi tanpa menjalankan aplikasinya
```

Jangan mengedit snapshot, mengimpor source dari `referensi/` langsung ke target, atau menjalankan tes referensi sebagai bukti fitur target sudah selesai. Ikuti perilaku dan tampilan referensi saat mengimplementasikan/adaptasi paket masing-masing.

## Mulai bekerja

1. Clone repository ini ke komputer masing-masing dan buka **root `kresna-kelompok`** pada coding agent. Hindari tiga orang mengerjakan working directory yang sama bersamaan.
2. Baca [AGENTS.md](AGENTS.md), [pembagian tugas](PEMBAGIAN_TUGAS_KELOMPOK.md), [kontrak modul](docs/KONTRAK_MODUL.md), dan [progres](docs/PROGRES.md).
3. Pemilik repository menambahkan akun GitHub Rezya dan Bima sebagai collaborator. Akun mereka belum diberikan pada saat setup; akses tidak otomatis tersedia hanya karena namanya tercantum pada dokumen.
4. Setel nama/email Git lokal dan autentikasi GitHub milik masing-masing. Jangan memakai identitas `dekadii01` untuk pekerjaan Rezya/Bima.
5. Salin prompt sesuai anggota dari [PROMPT_ANGGOTA.md](PROMPT_ANGGOTA.md). Mulai dari paket prioritas yang tertulis, bukan langsung mengerjakan seluruh role.

```text
git clone https://github.com/dekadii01/kresna-kelompok.git
cd kresna-kelompok
git config --local user.name "NAMA ANDA"
git config --local user.email "EMAIL GIT ANDA"
```

## SDK dan menjalankan target

Versi yang diverifikasi pada setup: **Flutter 3.47.2 stable / Dart 3.13.2**. Dependensi dan lockfile awal diselaraskan dengan referensi agar semua anggota memakai fondasi sama. Jangan mengganti SDK/dependensi tanpa kebutuhan dan koordinasi.

```text
cd flutter_app
flutter pub get
flutter analyze
flutter test
flutter run
```

Saat ini `flutter run` hanya membuka layar bootstrap. Login, database bisnis, lima menu, dan fitur lain baru tersedia setelah paket terkait diimplementasikan. Akun demo pada README referensi belum dapat digunakan pada target bootstrap.

Android application ID kelompok adalah `com.kresna.koswata`, sehingga instalasi dan database target terpisah dari aplikasi referensi lama. Package Dart tetap `temu_kos`; nama aplikasi/UI tetap Koswata.

## Kolaborasi dan kontribusi

| Anggota | Identitas GitHub | Paket | Mulai dari |
| --- | --- | --- | --- |
| Anggota pertama / Saya | `dekadii01`; nama lengkap diisi oleh pemilik | A1–A8 | A2: fondasi UI/state bersama |
| Rezya | Diisi Rezya memakai akun sendiri | R1–R7 | R7: waktu/validator, lalu R1: database/schema/seed |
| Bima | Diisi Bima memakai akun sendiri | B1–B8 | Bagian mandiri B1: model/status/input reservasi dan kontrak transaksi |

Branch fitur: `codex/<anggota>/<paket>-<ringkasan>`. Agent melakukan commit dan push otomatis setelah satu hasil yang terukur selesai dan validasi sesuai aturan lulus. Update `docs/PROGRES.md` pada commit yang sama; hash bisa dicatat sesudah tersedia tanpa membuat rangkaian commit hanya untuk memperbarui hash sendiri.

Push branch fitur belum menggabungkan kode ke `main`. Reviewer mengikuti rotasi **Saya → Bima, Rezya → Saya, Bima → Rezya**. Koordinator menggabungkan PR setelah review/CI sesuai instruksi integrasi. Sesudah dependensi masuk `main`, anggota lain memperbarui baseline yang bersih lalu melanjutkan paketnya.

Bootstrap awal di `main` diotorisasi sebagai setup repository baru. Setelah baseline tersebut, pekerjaan fitur mengikuti branch paket. Tidak ada author palsu, commit kosong untuk meratakan statistik, force push, atau penandaan paket selesai berdasarkan source referensi.

## CI

GitHub Actions memeriksa `flutter_app/` pada push `main`, push branch `codex/**`, dan PR ke `main`:

- Format source/test target.
- Verifikasi hash snapshot referensi.
- `flutter analyze --fatal-infos`.
- `flutter test` target.

Versi Flutter dipin dan action dipin pada commit yang diverifikasi ketika setup. CI tidak menjalankan source referensi. CI bukan bukti bahwa semua fitur telah dibuat atau UI telah direview di HP. Hasil lokal dan batas validasi tercatat pada [VALIDASI_SETUP.md](docs/VALIDASI_SETUP.md); hasil cloud dapat dilihat pada tab Actions repository.

## Batas scope

Pertahankan fitur akhir referensi: auth/role, pencarian per periode, detail/peta/kontak, kos/kamar/penghuni/barang, favorit/ulasan/admin, reservasi/check-in, tagihan/pembayaran/deposit, perpanjangan, pengajuan keluar, pembatalan dan tidak datang. Tidak menambah backend, pembayaran online, chat, notifikasi, ekspor, promo/AI, atau modul lain pada rebuild ini.

## Fondasi A2

Branch `codex/saya/a2-fondasi-ui` memasang tema, komponen bersama dan state
pada bootstrap. Kontrak dan cara melanjutkan ada di [handoff A2](docs/HANDOFF_A2.md).
Pernyataan semua paket belum dimulai di atas menjelaskan baseline 5 Desember;
status terbaru per branch ada di PROGRES. Main menunggu review/instruksi integrasi.

## Progres A1 — 14 Desember 2026

Autentikasi/sesi tersedia pada branch berantai `codex/saya/a1-auth`.
Status **Berjalan — menunggu R1/R7** untuk wiring produksi ke satu AppDatabase
bersama dan Clock WITA. Tanpa callback tersebut, entrypoint default menampilkan
error/retry splash; akun demo belum tersedia. Implementasi SQLite dan alur UI
diuji dengan fixture terisolasi. [Handoff A1](docs/HANDOFF_A1.md) menjelaskan
kontrak untuk Rezya/Bima dan pemasangan shell A7. A1/A2 belum masuk main.

## Progres A7

Profil/shell role dan kontrak penyambungan halaman tersedia pada branch
`codex/saya/a7-profil-navigasi` (berantai A1/A2). Baca
[handoff A7](docs/HANDOFF_A7.md). Penyambungan halaman bisnis serta bootstrap
R1/R7 masih menunggu paket pemiliknya; slot kosong tidak dianggap fitur selesai.

## Progres A3

Branch `codex/saya/a3-beranda-pencarian` menyediakan UI Beranda/pencarian dan
kontrak data untuk KosDao/Clock serta detail/favorit. [Handoff A3](docs/HANDOFF_A3.md)
menjelaskan adapter dan periode yang diteruskan ke A4/Bima. Runtime penuh masih
menunggu dependency kelompok; tidak ada fitur bisnis palsu atau merge main otomatis.

## Progres A4

Branch `codex/saya/a4-detail-peta-kontak` berantai A3 menyediakan Detail Kos,
peta/kontak dan callback pilihan kamar/periode/biaya ke form B1. Baca
[handoff A4](docs/HANDOFF_A4.md) untuk wiring detail publik R2/R5, ulasan A5,
kalender, helper foto R2 dan batas validasi produksi. Dependency kelompok tetap
harus dihubungkan sebelum alur produksi dianggap selesai.

## Progres A5

Branch `codex/saya/a5-favorit-ulasan` berantai A4 menyediakan DAO SQLite favorit/ulasan,
UI favorit, editor dan komponen moderasi admin. Baca [handoff A5](docs/HANDOFF_A5.md)
untuk DDL bersama, wiring SocialServices, query rating dan titik masuk R6.
Produksi masih menunggu R1/R2/R7 dan pemasangan R6; tidak ada DB bisnis kedua.

## Progres A6

Branch `codex/saya/a6-barang-penghuni` menyediakan model/DDL/DAO SQLite barang
dan daftar/form/detail sesuai referensi. Baca [handoff A6](docs/HANDOFF_A6.md)
untuk wiring BarangDao/BarangScope dan tombol Barang Saya pada Kos Saya B8.
Produksi menunggu R1/R4/R7 dan pemasangan B8; tidak ada database/hunian kedua.

## Progres A8

Branch `codex/saya/a8-admin-user` berantai A6 menyediakan operasi admin pada
UserDao A1 serta UI daftar/filter/detail/aktif/nonaktif/hapus pada tab User A7.
Baca [handoff A8](docs/HANDOFF_A8.md) untuk wiring adminUsers ke DB bersama dan aturan
preservasi riwayat. Produksi menunggu R1/R4/schema bersama; tidak ada DB kedua.
