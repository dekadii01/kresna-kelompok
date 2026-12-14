# Handoff A3 — Beranda dan pencarian Koswata

Anggota Saya / `dekadii01`, 14 Desember 2026.
Branch `codex/saya/a3-beranda-pencarian` berantai dari A7 (`71a682a`), A1 dan A2.
Status **Berjalan — menunggu R1/R2/R3/R5/R7 dan integrasi A4/A5**.

## Implementasi mandiri A3

- Beranda mengikuti snapshot: sapaan/profil, stack foto, ketuk/geser kartu untuk
  berpindah, panah detail, hati favorit, indikator kartu, pemilih lokasi yang
  membawa kos termurah di kota tersebut ke depan, daftar pilihan dan checklist.
- Cari mengikuti snapshot: nama/alamat tanpa beda kapital, wilayah Bali, jenis,
  harga minimum/maksimum, fasilitas, pengurutan rekomendasi/harga/rating,
  tanggal masuk hari ini hingga 90 hari, durasi 1–12 bulan dan akhir eksklusif.
- Harga dan fasilitas harus cocok pada kamar yang sama. Harga kartu dan urutan
  memakai kamar hasil filter, bukan kamar termurah lain yang tidak cocok.
- Reset mengosongkan teks/filter/periode dan mengembalikan urutan rekomendasi.
  Empty/loading/error/retry memakai widget A2. Pemuatan menangkap filter, actor
  dan services sebelum await; deps periode/actor/adapter menjaga respons lama
  tidak muncul sebagai hasil periode/sesi terbaru.
- Shell A7 memakai BerandaPage/CariKosPage secara default; `featureBuilders`
  tetap dapat mengganti body. Tidak ada bottom navigation kedua pada halaman A3.

Adaptasi per paket dari source snapshot: pages/pencari/beranda_page.dart,
cari_kos_page.dart, card_deck.dart, widgets/kos_cards.dart serta bagian format
Rupiah/rating. `SearchKos.cardTitle/locationLabel` mengikuti bentuk judul/area
referensi. Snapshot tidak dimodifikasi/diimpor saat runtime. Metadata deck bisa
membungkus saat sempit. Reduced motion tetap mengikuti media query.

## Kontrak untuk Rezya (tidak ada database pencarian kedua)

`app/search_services.dart` mendefinisikan:

```dart
abstract interface class SearchRepository {
  Future<List<SearchListing>> searchable({String? start, String? end});
}
```

Implementasi produksi **harus** memanggil `AppDatabase.instance.kos.searchable`
R2/R3/R5 dengan start/end yang sama, lalu memetakan hasil KosListing ke proyeksi
baca A3. `models/search.dart` hanya DTO presentasi, bukan model persisten, cache
bisnis, seed atau mesin ketersediaan baru. Tidak ada CREATE TABLE atau database
baru dalam A3. Pemetaan:

| Dari R2/R3/R5 | Ke proyeksi A3 |
| --- | --- |
| KosListing.kos id/nama/alamat/kota/jenis/fotoPath/luasKamar | SearchKos dengan field yang sama |
| KosListing.emptyRooms yang sudah tersedia pada periode query | SearchRoom(id, harga, fasilitas) |
| KosListing.isPublic/ratingAvg/reviewCount | SearchListing field yang sama |

A3 mengabaikan kos nonpublik atau tanpa kamar tersedia, tetapi R2/R5 tetap
menentukan verifikasi pemilik, akun aktif, hunian/reservasi dan irisan periode.
Jangan memetakan semua kamar lalu menganggapnya kosong. Interval akhir eksklusif,
hunian aktif tanpa rencana keluar disetujui, konflik dan check-in aktual tetap
milik R5/Bima; A3 tidak menghitung status kedua dari tanggal atau angka ringkasan.

R7 menyediakan adapter `SearchCalendar.today/addDays/addMonths/isDate`, dengan
Clock WITA yang sama dengan kalender Bima. Tidak ada implementasi Clock produksi
atau algoritme ulang bulan baru dalam A3. Kalender Dart pada `test/search/fixture`
hanya fixture tes. Batas dan tanggal picker diberikan caller lewat adapter ini.

## Sambungan A4, A5 dan Bima

Pasang services pada root setelah modul produksi tersedia:

```dart
KoswataBootstrapApp(
  openAuth: openSharedAuthDatabase, // callback R1 seperti handoff A1
  searchServices: SearchServices(
    repository: kosSearchAdapter, // satu sumber KosDao R2/R5
    calendar: clockSearchAdapter, // R7, WITA
    favorites: favoriteAdapter,  // A5, actor di DAO wajib diperiksa
    detailBuilder: (context, id, start, months) => DetailKosPage(
      kosId: id, startDate: start, months: months,
    ),
  ),
);
```

`detailBuilder` adalah sambungan A4: id/tanggal/durasi dari hasil pencarian
**tidak dibuang**. A4 kemudian meneruskan periode dan snapshot biaya yang benar
ke form reservasi Bima. Beranda membuka detail tanpa filter periode (null, 1 bulan)
sesuai referensi. A3 tidak membuat form reservasi atau biaya/deposit domain.

`SearchFavorites.kosIds(actorId)` dan `toggle(actorId,kosId)` adalah port A5.
Tamu diarahkan ke sheet login; role selain pencari tidak dapat toggle. Ada guard
pengiriman ganda per akun/kos dan bump setelah mutasi berhasil. Tidak ada favorit
permanen dalam memori. Bila port A5 belum terpasang, tidak ada penulisan palsu;
aksi menampilkan bahwa favorit belum tersedia. Sumber favorit asli tetap DAO A5.
Port harus memeriksa aktor/kepemilikan, serta diintegrasikan dengan exception
akses/sesi R7 saat modul itu tersedia.

## Batas saat ini dan review

R1/R2/R3/R5/R7 belum ada di remote ketika A3 dikerjakan. `SearchServices()` tanpa
repository menampilkan error/retry, **bukan** daftar kosong palsu. Tanpa kalender,
filter periode belum dapat dibuka. Tanpa detailBuilder, route detail hanya
menampilkan bahwa Detail Kos belum tersedia; A4 belum dianggap selesai.
Tanpa callback R1, default flutter run masih berada pada error/retry splash A1.
Fixture hanya ada di test; tidak dipakai sebagai source data aplikasi.

Tes A3 membuktikan aturan filter/UI dan kontrak adapter dengan fixture. Ini belum
bukti query SQLite gabungan, availability atau seed/migrasi milik Rezya benar.
Setelah dependency tersedia, sambungkan adapter ke DB yang sama, jalankan tes
integrasi pencarian → detail A4 → pengajuan Bima, dan cek UI di Android.

Review Bima: diff A3 terhadap A7. Urutan integrasi A2 → A1 → A7 → A3, tanpa merge
main otomatis. Pertahankan progres/commit semua anggota ketika integrasi docs.
Hasil analyze/tes/build dan batas review perangkat dicatat di PROGRES.
