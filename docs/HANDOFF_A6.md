# Handoff A6 — Barang penghuni

Anggota **Saya / dekadii01**, 18 Desember 2026. Branch
`codex/saya/a6-barang-penghuni`, berbasis `97c73b8` pada branch dokumentasi
integrasi fondasi (PR #15). Source fondasi A2/A1/A7/A3 sudah berada di main.
Tidak bergantung source A4/A5 yang masih draft terpisah.
Status produksi **Berjalan — menunggu R1/R4/R7 dan pemasangan titik masuk B8**.

## UI dan reuse referensi

Adaptasi terbatas dari snapshot Koswata: models/barang.dart,
database/barang_dao.dart dan pages/penghuni/barang_{list,form,detail}_page.dart.
Folder referensi hanya dibaca, tanpa import runtime langsung.

- Daftar: ringkasan N barang (M unit), lokasi/kamar, tambah barang, pencarian nama,
  dropdown kategori, chip kondisi, reset/filter kosong, kartu barang dan footnote.
- Form: nama, kategori, jumlah, kondisi, tanggal beli, validasi inline dan footer
  Batal/Simpan. Field/button terkunci saat menyimpan; back menunggu transaksi.
- Detail: kartu barang/jumlah/kondisi, tanggal/lokasi, ubah dan konfirmasi hapus.
- Bahasa Indonesia, DM Sans/monokrom, token AppColors dan widget bersama sama.
  Daftar memakai bar pencari aktif Kos Saya; detail/form memakai footer aksi.
- Kartu daftar menata metadata ke bawah nama pada ruang sempit/teks besar;
  nama kartu dipotong dua baris, nama lengkap tetap tampil pada detail. Badge
  kondisi dapat membungkus dan angka besar menyesuaikan ruang.
- InfoRow bersama memakai pembatas lebar label yang sama persis dengan revisi
  A4; seluruh pemakainya diperiksa lewat suite target. Tidak membuat versi lokal
  yang berbeda untuk baris label/nilai.
- Tidak menambahkan menu utama/shortcut profil baru. B8 menempatkan titik masuk
  Barang Saya pada Kos Saya sesuai referensi. Tidak menyalin seluruh B8/R4.

## Satu database dan schema R1

R1 membuat `BarangSchema.create` dan `BarangSchema.index` setelah tabel
users/kos/kamar/penghuni, pada koneksi SQLite yang sama. A6 tidak membuka/seed/reset
DB dan tidak membuat tabel hunian kedua. Jika tabel sudah ada, R1 menentukan
version/migrasi yang mempertahankan data, bukan menjalankan DDL ulang dari UI.
DDL setara referensi: FK barang.penghuni_id RESTRICT, batas nama/kategori/kondisi,
jumlah positif dan format tanggal. Index penghuni mempercepat pembacaan privat.
Tidak ada kebutuhan migrasi pengguna target yang dibuktikan pada bootstrap ini;
tes menggunakan database file baru sementara, bukan bukti migrasi instalasi lama.

Bentuk read join yang dibutuhkan dari R4:

```text
users: id, role, status_aktif
penghuni: id, user_id, kamar_id, tanggal_keluar
kamar: id, kos_id, nomor
kos: id, nama
```

`BarangResidence(penghuniId,kosNama,kamarNomor)` hanya proyeksi baca A6 dari tabel
itu, bukan model/transaksi penghuni baru. Semua hak didasarkan relasi aktif
`tanggal_keluar IS NULL`, tidak berdasarkan flag frontend atau reservasi B1.
Jika hunian aktif ganda terdeteksi, DAO menolak akses untuk pemeriksaan pemilik.

## Wiring A7/B8/R7

```dart
final barang = BarangDao(db, calendar: searchCalendarAdapter);
KoswataBootstrapApp(
  openAuth: () async => users,
  barangDao: barang,
  searchServices: SearchServices(calendar: searchCalendarAdapter, repository: kosAdapter),
);
// Pada kartu hunian aktif Kos Saya milik B8:
const BarangEntryButton();
// Atau callback aksi yang setara:
openBarang(context);
```

`BarangScope` dipasang root, termasuk di atas Navigator sehingga semua route
form/detail mendapat koneksi yang sama. Tanpa koneksi muncul error/retry, bukan
inventaris kosong palsu. Root default tetap menunggu bootstrap R1/R7 pada splash.
Fixture/hunian/item contoh hanya berada di test, tidak masuk runtime.
Saat integrasi A4/A5, pertahankan parameter barangDao dan BarangScope bersama
DetailScope/ExternalLinks/SocialScope serta callback lainnya di main.dart.
Penambahan A6 tidak mengganti wiring source A4/A5 yang masih pada branch terpisah.

Kalender memakai kontrak SearchCalendar A3 yang ada pada baseline saat ini.
Tidak memperkenalkan interface/algoritme waktu ketiga. Setelah kontrak B1 masuk
baseline, SearchCalendar mengikuti rencana alias KalenderSewa pada KONTRAK_MODUL;
A6 meneruskan adapter WITA R7 yang sama. DateField A2 memakai DateTime untuk UI;
nilai tersimpan tetap YYYY-MM-DD, validasi kalender dilakukan DAO saat mutasi.

## API, aturan dan refresh

- `BarangDao(Database,{required SearchCalendar calendar})`
- `residence(actorId)` -> proyeksi aktif atau null bagi pencari belum tertaut.
- `snapshot(actorId)` -> BarangData(tenancy,items), snapshot transaksi untuk daftar.
- `editor(actorId,itemId?)` -> (BarangResidence?,Barang?), snapshot transaksi untuk
  form/detail, tanpa pembacaan hunian dan barang yang bisa berbeda waktunya.
- `list(actorId)`, `get(actorId,id)`, `create(actorId,input,{expectedPenghuniId})`,
  `update(actorId,id,input,{expectedPenghuniId})`, `delete(actorId,id)`.
- BarangInput: nama/kategori/jumlah/kondisi/tanggalBeli; proyeksi Barang tetap
  mengikuti referensi. list/get/CRUD hanya untuk aktor pencari aktif sendiri.

Setiap read/write privat memeriksa akun/status/role dan relasi hunian pada
transaksi yang sama. Query parameterized, update/delete selalu menyertakan
penghuni_id aktor. Pemilik/admin tidak memiliki akses barang penghuni dari A6.
Guard lokal domain dapat disatukan dengan requireActor R1 saat kontraknya ada,
tanpa transaksi bersarang. actorId harus berasal sesi caller, bukan input target.

Nama di-trim, wajib 1–80 karakter. Kategori Elektronik/Pakaian/Alat Makan/Lainnya;
kondisi Baik/Rusak. Jumlah 1–100000 mengikuti validator UI referensi dan juga
ditegakkan DAO (referensi DAO lama hanya batas bawah). Tanggal valid ketat dari
kalender, tidak melebihi hari ini WITA dan batas picker mulai 1900-01-01.

Form mengirim expectedPenghuniId dari snapshot. Jika selama form terbuka relasi
berakhir atau akun check-in ke hunian baru, create/update ditolak, bukan menaruh
barang ke hunian baru secara diam-diam. Item hunian lama tidak terbaca dari hunian
baru. Melepas/menghapus akun atau checkout tidak menghapus barang historis.
FK RESTRICT tetap menjaga riwayat dari penghapusan relasi penghuni.

UI memanggil AppState.bump setelah mutasi berhasil agar daftar/detail/Kos Saya
yang mendengarkan versi dimuat ulang. B8 dapat memakai list(actorId).length untuk
RingkasanHunian.jumlahBarang (jumlah jenis/catatan, bukan total unit). Session
change memakai guard A1/A7 dan DataLoader deps actor/item/koneksi untuk membuang
hasil lama. Error penyimpanan generik tidak membocorkan SQL/path database.

## Validasi dan batas

Analyze bersih, seluruh 74 tes target lulus (53 baseline + 21 A6), format
13 file berubah bersih, serta 106 hash referensi cocok. Build APK debug berhasil. Hasil rinci dicatat pada
docs/PROGRES.md. Pengujian SQLite memakai koneksi file sementara terisolasi;
bootstrap/seed R1 dan migrasi produksi belum tersedia pada baseline ini.
Tidak mengklaim review Android atau integrasi SQLite produksi sebelum perangkat
serta schema/registry R1/R4/R7 dan halaman B8 tersedia.
