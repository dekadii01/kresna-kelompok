# Handoff integrasi B1–B8 (alur sewa) ke aplikasi

Anggota Saya / `dekadii01`, 23 Desember 2026. Branch `codex/saya/b1-b8-integrasi`, dikerjakan
atas permintaan pengguna. Aturan domain, model dan kontrak B1–B8 adalah karya Bima (digabung
dengan commit aslinya dari Draft PR #5–#12); DAO SQLite, halaman dan pemasangannya dibuat di sini.
Branch Bima dan Rezya tidak diubah.

## Yang tersambung

- Pencari: Ajukan sewa dari Detail Kos → status di Kos Saya → batalkan; setelah check-in:
  hunian aktif, Barang Saya, tagihan, deposit, perpanjangan dan pengajuan keluar.
- Pemilik: Dashboard, Pengajuan Sewa (terima, tolak, check-in, batal, tidak datang), Daftar/Catat
  Pembayaran, Belum Bayar, Tagihan, Deposit, Kelanjutan Sewa sampai check-out aktual.
- Pintu sementara Barang Saya di Profil diganti tombol Lihat Kos Saya.

## Lapisan data

- Schema v3 menambah tabel B1/B3/B4/B6–B7 (`since: 3`). Perangkat v1/v2 mendapat tabel kosong;
  pembayaran dan pengajuan demo hanya ada pada instalasi baru.
- `AppDatabase` memuat `pengajuan`, `tagihan`, `pembayaran`, `deposit`, `sewaLanjutan`,
  `dashboard`. `TagihanDao.registerHooks()` mengisi hook check-out dan pindah kamar milik R4.
- `koswataApp()` di `lib/main.dart` memasang `rentalFormBuilder` dan halaman B.

## Tampilan

- Ikon peluncur Koswata (rumah Splash) menggantikan logo Flutter, termasuk ikon adaptif.
- Ikon kalender, label Hubungi WhatsApp yang terpotong, dan keyboard yang muncul lagi setelah
  memilih tanggal sudah diperbaiki.

## Validasi

Analyze bersih, 408 tes lulus, APK debug berhasil. `test/integrasi/alur_sewa_test.dart` menguji
data; `alur_sewa_ui_test.dart` menjalankan `koswataApp()` dari pengajuan sampai check-out aktual,
barang dan perpanjangan, serta pembayaran sebagian/ubah/hapus. Di emulator Android 15 dicoba:
tamu, Ajukan sewa, terima, check-in, semua tab ketiga role, dan pembaruan APK tanpa kehilangan
data. Pembayaran, perpanjangan dan check-out di emulator belum dicoba manual, hanya lewat tes.
Tangkapan layar: `docs/bukti/integrasi-b1-b8/`.

## Batasan

- Rilis masih ditandatangani kunci debug; cukup untuk demo, belum untuk Play Store.
- Peta butuh internet; saat offline petak peta kosong tetapi halaman tetap berjalan.
- Belum dicoba di HP fisik.
