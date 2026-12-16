# Handoff A4 — Detail Kos, peta dan kontak

Anggota Saya / `dekadii01`, 15 Desember 2026.
Branch `codex/saya/a4-detail-peta-kontak` berantai dari A3 (`a415dac`), A7, A1, A2.
Status **Berjalan — menunggu R1/R2/R3/R5/R7, A5 dan form B1** untuk integrasi produksi.

## Hasil mandiri

- Detail publik mengikuti hierarki UI referensi: header/hero/statistik, deskripsi,
  fasilitas, tanggal/durasi, kamar tersedia dan biaya, galeri, lingkungan/lokasi,
  pengelola, ulasan, FAQ dan kos lain. Footer WhatsApp tetap ada tanpa bottom nav.
- A3 membuka DetailKosPage secara default, membawa kosId/startDate/months.
  Callback detailBuilder A3 masih bisa dioverride bila dibutuhkan. Perubahan periode
  memuat ulang detail dan kos lain pada periode yang sama; respons lama tidak
  boleh menimpa hasil baru. Menelusuri kos lain juga mempertahankan periode.
- Biaya kamar disajikan dari snapshot: sewa dasar x durasi, deposit sekali,
  listrik/air termasuk/terpisah/konfirmasi. Utilitas variabel tidak ditambahkan
  ke total dasar. Tidak ada kalkulator anggaran lama, pembayaran/refund otomatis,
  atau tagihan/deposit persisten baru dalam A4.
- Gallery referensi maksimum tiga foto, termasuk foto utama persisten dan foto
  ilustrasi aset yang telah ada; label ilustrasi tetap jelas. Tidak membuat
  fitur galeri unggahan banyak foto.
- KosLocationMap memakai flutter_map, pin koordinat, attribution OpenStreetMap,
  user agent com.kresna.koswata, dan keterangan internet/fallback Google Maps.
  Koordinat tidak valid tidak membangun peta. MapPicker/form titik tetap paket R2.
- Kontak WhatsApp menampilkan draf pesan sebelum membuka aplikasi; untuk kamar,
  nomor/harga dan periode ikut dalam draf. Tidak mengirim pesan atau booking
  otomatis. Maps memakai koordinat dari detail. Kegagalan launcher ditampilkan
  sebagai pesan; URL/nomor invalid tidak dibuka.
- Helper PhotoStorage.save/deleteIfOwned dari referensi tersedia untuk R2:
  salin foto picker ke dokumen aplikasi/kos_photos, cleanup hanya file milik
  folder itu. Guard aktor/kepemilikan dan urutan commit DB tetap milik R2.
- InfoRow pusat A2 membatasi lebar label agar teks panjang membungkus tanpa
  menggeser nilai keluar layar. Statistik dan grid fasilitas A4 menyesuaikan
  ukuran teks. Seluruh pemakai diuji lewat suite target, tanpa salinan widget lokal.

Sumber adaptasi dalam snapshot: pages/pencari/detail_kos_page.dart dan
contact_sheet.dart, bagian baca Kos/Kamar/Ulasan dan BiayaSewa, bagian display
widgets/map_widgets.dart, utils/photo_storage.dart, serta URL helper actions.dart.
Review editor/DAO A5 dan pengajuan_sheet Bima tidak disalin menjadi fitur A4.
Snapshot dan aset sumber tidak diubah atau diimpor saat runtime.

## Kontrak baca R2/R3/R5

`DetailRepository.publicDetail(kosId, {required start, required end})` menghasilkan
DetailListing? atau null jika tidak tersedia. Adapter harus memanggil
KosDao.publicDetail pada **AppDatabase yang sama**, dengan periode identik.
Tidak ada schema/seed/database detail kedua. Model `models/detail.dart` hanya
proyeksi baca yang memperluas DTO pencarian A3:

| Proyeksi | Pemetaan dari domain |
| --- | --- |
| DetailKos | data SearchKos + ownerId, noWa, latitude, longitude, deskripsi |
| DetailRoom | id/kosId/nomor/tipe/harga/fasilitas + DetailCosts(deposit,listrik,air) |
| DetailListing | kos, emptyRooms, isPublic, ownerNama, totalRooms, ratingAvg, reviewCount |
| DetailReview | proyeksi ulasan publik A5: id/userId/kosId/rating/komentar/dibuatPada/userNama |

DTO biaya tidak memiliki default nol palsu: adapter wajib memetakan nilai dari
kamar/skema R3. Field kamar hanya list yang tersedia pada periode dari R5; tidak
ada bool status fisik/reservasi kedua yang dihitung A4. Detail publik dengan nol
kamar tetap dapat dilihat untuk memilih periode lain atau menghubungi pengelola.

DetailServices menolak listing nonpublik, null, ID kos yang tidak cocok, atau
kamar milik kos lain. Adapter R2 tetap wajib memeriksa verifikasi/status pemilik
serta aturan baca publik melalui ID langsung. Petakan penolakan publik yang
relevan ke null/DetailUnavailable; jangan menampilkan raw error SQL ke UI.
Validasi/penyimpanan koordinat Bali dan nomor tetap domain R2/R7.

## Wiring root dan A3

```dart
KoswataBootstrapApp(
  openAuth: openSharedAuthDatabase, // R1
  searchServices: SearchServices(
    repository: kosSearchAdapter, calendar: clockAdapter, favorites: favoriteAdapter,
  ),
  detailServices: DetailServices(
    repository: kosDetailAdapter,
    reviews: reviewsAdapter,
    reviewEditorBuilder: (context, kos, own, actorId) => reviewEditorForA5(kos, own, actorId),
    rentalFormBuilder: (context, selection) => rentalFormForB1(selection),
  ),
);
```

Nama adapter/widget di atas adalah titik integrasi, belum implementasi modul
anggota lain. Tanpa detail repository/calendar, detail menampilkan error/retry;
nonpublik menampilkan Kos tidak tersedia tanpa kamar/kontak. Tanpa adapter kos
lain/ulasan, UI menyebut data belum dapat dimuat, bukan membuat daftar kosong palsu.
Default flutter run tetap menunggu callback AppDatabase R1 di splash A1.

A4 memakai SearchCalendar A3 yang ada: tidak menambah interface kalender ketiga
atau algoritme akhir bulan produksi. Penyatuan SearchCalendar/KalenderSewa B1
masih menunggu kesepakatan kelompok/R7 seperti catatan PR A3.

## Sambungan pengajuan Bima (B1)

RentalFormBuilder menerima RentalSelection berisi DetailKos, DetailRoom,
start/end eksklusif dan months yang sama dengan tampilan. Tamu diminta login;
akun non-pencari/owner kos sendiri tidak membuka form. Kamar wajib masih bagian
list penawaran yang ditampilkan. Callback ini hanya membuka form, bukan langsung
membuat reservasi atau penghuni/tagihan.

Pemetaan ke kontrak B1 yang sudah dipush Bima:

```dart
final biayaDilihat = SnapshotSewa(
  hargaBulanan: selection.room.harga,
  deposit: selection.room.biaya.deposit,
  listrik: selection.room.biaya.listrik,
  air: selection.room.biaya.air,
);
// Form B1 mengisi nama, noHp, asal dan catatan.
final input = PengajuanInput(
  nama: nama, noHp: noHp, asal: asal,
  rencanaMasuk: selection.start, durasiBulan: selection.months,
  biayaDilihat: biayaDilihat,
);
// B1 memeriksa aktor, penawaran terbaru, satu pengajuan terbuka, availability
// dan transaksi sebelum repository.create(actorId, selection.room.id, input).
```

B1 wajib memuat ulang biaya/availability pada sumber SQLite saat form dibuka/
dikirim, menolak penawaran berubah dan mencegah submit ganda. Jangan mengganti
biayaDilihat diam-diam agar perubahan penawaran lolos. Setelah berhasil, bump()
memuat ulang data terkait. Persetujuan hanya reservasi; check-in tetap B2/R4.
A4 belum mengklaim alur pengajuan selesai karena form/DAO B1 belum terhubung.

## Sambungan A5 dan layanan native

DetailReviews.forKos membaca ulasan publik; deleteOwn dan reviewEditorBuilder
menjadi port A5. DAO A5 tetap memeriksa aktor/role/kepemilikan dan satu akun/satu
ulasan. Editor A5 harus bump setelah mutasi sukses. A4 tidak menyimpan review
atau favorit dalam memory/SQLite terpisah. Favorit memakai SearchFavorites A3/A5.

ExternalLinks memakai url_launcher externalApplication secara default; parameter
externalLauncher pada root hanya hook integrasi/pengujian. Tes menggunakan
launcher pencatat, tidak membuka aplikasi atau mengirim pesan sungguhan. Hook
DetailServices.mapBuilder dan KosLocationMap.tileProvider memungkinkan tes
marker/peta tanpa meminta tile jaringan; runtime normal tetap memakai peta native.

PhotoStorage hanya helper file. R2 memastikan kepemilikan di DAO, menyimpan path
permanen dan menghapus foto lama setelah perubahan DB berhasil. Jangan menghapus
file sumber picker/database pengguna untuk memaksa tes. Tes foto A4 memverifikasi
path provider menunjuk folder temp tes sebelum menulis, lalu membatasi cleanup
ke folder temp tersebut dan folder foto milik aplikasi.

## Bukti dan batas review

Pemeriksaan aktual ditulis di PROGRES: aturan biaya/URL/akses publik, alur A3 →
A4 → callback B1, guest/role, stale response, kontak, galeri, peta native, file foto
serta layout teks besar. Fixture detail/calendar hanya ada di test, bukan runtime.
Tes ini belum membuktikan DAO publik/availability/seed/migrasi Rezya atau mutasi
pengajuan/ulasan Bima/A5. Uji integrasi SQLite gabungan wajib setelah dependency ada.

Review Bima: diff A4 terhadap A3. Urutan integrasi A2 → A1 → A7 → A3 → A4.
Tidak merge main otomatis; pertahankan commit/catatan semua anggota. Tidak ada
klaim review layout di HP tanpa perangkat. Build APK bukan bukti layout sempurna.
