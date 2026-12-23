# Handoff R4 — Penghuni dan check-out aktual

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r4-penghuni`
berantai **R3 ← R2 ← R5 ← R1 ← R7**. Reviewer: Saya; Bima wajib ikut review `checkoutIn`.

## Hasil

| Bagian | File |
| --- | --- |
| Model | `lib/models/penghuni.dart` (`Penghuni`, `TenancyDetail`) |
| Data | `lib/database/penghuni_dao.dart`, registry `AppDatabase.penghuni` |
| UI | `lib/pages/pemilik/penghuni_list_page.dart`, `penghuni_form_page.dart`; tab Penghuni di `main.dart` |

## Aturan

- Satu penghuni aktif per kamar dan per akun (UNIQUE parsial R1 + cek DAO).
- Tambah manual hanya ke kamar kosong aktual dan tidak direservasi (R5); harga/deposit
  disalin dari kamar (R3 `offerIn`); hunian manual bulanan tanpa akhir kontrak.
- Pindah kamar hanya dalam kos yang sama ke kamar kosong; hunian berkontrak (dari check-in
  B2) tidak bisa dipindah dan tanggal check-in-nya terkunci.
- Riwayat keluar: hanya nama/HP/asal/tanggal masuk (≤ tanggal keluar) yang bisa diubah.
- Pengajuan kelanjutan terbuka mengunci perubahan kamar/akun/tanggal masuk.
- Hapus hanya untuk data tanpa riwayat (pembayaran, barang, tagihan, pengajuan
  kelanjutan, deposit); selain itu gunakan Penghuni Keluar.
- Akun yang bisa ditautkan: pencari aktif, tanpa hunian aktif lain, tanpa reservasi.

## Revisi review (23 Desember 2026, Saya, branch `codex/saya/r3-r4-perbaikan-review`)

- Pindah kamar menyalin tarif kamar baru ke `harga_sewa`. `deposit_wajib` ikut kamar baru
  hanya bila belum ada deposit yang dicatat diterima. Tagihan yang sudah terbit tetap.
- `PenghuniDao.roomMoveHooks` berjalan sebelum tarif diganti. **B4 wajib mendaftarkan**
  penerbitan tagihan sampai bulan berjalan dengan tarif dan kamar lama.
- Penghuni baru dan koreksi tanggal masuk ditolak bila beririsan dengan penghuni lain di
  kamar itu. Keluar dan masuk pada hari yang sama tetap boleh.
- `linkableSeekers` diganti `findLinkable(actorId, email)`: pemilik mencari lewat email
  lengkap lalu mengonfirmasi, tanpa menerima daftar akun.
- Belum dikerjakan: koreksi tanggal masuk belum menyesuaikan tagihan yang sudah terbit
  (perlu tabel dan sinkronisasi B4).

## Untuk Bima

```dart
// B4 — sekali saat integrasi (mis. di AppDatabase atau TagihanDao):
PenghuniDao.checkoutHooks.add((txn, penghuni, tanggalKeluar) async {
  // hapus tagihan masa depan yang belum dibayar memakai JadwalTagihan.dihapusSaatCheckout
});

// B7 — confirmCheckout di transaksi milik B7:
await db.transaction((txn) async {
  // ... validasi RencanaKeluar.cekKonfirmasiCheckout
  await PenghuniDao.checkoutIn(txn, actorId, penghuniId, tanggalAktual);
});
```

`checkoutIn` sudah menutup `sewa_lanjutan` keluar terbuka (`selesai`, `keluar_aktual`) dan
membatalkan perpanjangan menunggu, sesuai referensi. Bila `RencanaKeluar.penutupanSaatCheckout`
B7 menghasilkan kolom tambahan, sesuaikan di sini atau lewat hook — jangan duplikasi.

## Sumber adaptasi

`referensi/.../database/penghuni_dao.dart`, `pages/pemilik/penghuni_list_page.dart`,
`penghuni_form_page.dart`, `models/penghuni.dart`, `UserDao.linkableSeekers`. Perbedaan:
`linkableSeekers` dipindah ke PenghuniDao (domain penautan R4, tidak menyentuh user_dao A1);
`TagihanDao.syncIn` referensi diganti `checkoutHooks`; hitungan riwayat dan pesan hapus
mencakup tagihan/pengajuan/deposit; tabel domain lain dibaca via `DbTables`; tombol halaman
B1/B6–B7 belum dipasang.

## Validasi

Analyze bersih; 146 tes lulus (14 R4 di `test/penghuni/`). APK debug + review emulator
(screenshot `docs/bukti/r4/`). HP fisik belum diuji.
