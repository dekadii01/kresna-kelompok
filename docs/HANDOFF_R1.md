# Handoff R1 — Database, schema inti dan seed

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r1-database-seed`
**berantai dari R7** (`codex/rezya/r7-validasi-waktu`, commit `34f5e98`). Reviewer: Saya.
Integrasi: R7 lebih dulu, lalu R1. Tidak ada merge ke main.

## Isi

| File | Isi |
| --- | --- |
| `lib/database/app_database.dart` | AppDatabase (open/instance/isOpen/close), registry `users`, `requireActor`. |
| `lib/database/schema.dart` | SchemaPart/SchemaPlan/AppSchema: onCreate semua part + seed, onUpgrade part baru saja. |
| `lib/database/core_schema.dart` | DDL final `kos`, `kamar`, `penghuni` dan index. |
| `lib/database/seed_data.dart` | Seed demo sekali + SeedRefs. |
| `lib/models/{kos,kamar,biaya_sewa,penghuni}.dart` | Model dasar. |
| `lib/main.dart` | `openAuth: () async => (await AppDatabase.open()).users`. |

## Akun demo (password `temukos123`)

| Email | Role / status |
| --- | --- |
| admin@temukos.id | Super Admin |
| rani@temukos.id, arif@temukos.id | Pemilik disetujui |
| kadek@temukos.id | Pemilik menunggu verifikasi (punya Kos Pesisir) |
| made@temukos.id | Pemilik ditolak (dengan catatan) |
| alya@temukos.id, gede@temukos.id | Pencari yang tertaut hunian aktif |
| nadia, dimas, ayu, rizky, sinta @temukos.id | Pencari tanpa hunian |
| yoga@temukos.id | Pencari nonaktif (login ditolak) |

Seed hanya berjalan saat file database baru dibuat. Untuk mengulang data demo di
perangkat penguji, hapus data aplikasi secara manual; aplikasi tidak pernah reset sendiri.

## Sumber adaptasi dan perbedaan

Acuan: `referensi/koswata/flutter_app/lib/database/db_helper.dart`, `seed_data.dart`,
`models/kos.dart`, `kamar.dart`, `biaya_sewa.dart`, `penghuni.dart`. Tidak ada import runtime.

- Schema langsung final v5 tanpa migrasi v1–v5; `users` memakai `AuthSchema` A1 (tidak diduplikasi).
- Tabel domain lain tidak ditulis ulang di R1: masing-masing pemilik sudah/akan menyediakan
  `XxxSchema.statements` (B1 pengajuan, B3 pembayaran, B4 tagihan, B6/B7 sewa_lanjutan,
  A5 favorit/ulasan, A6 barang). R1 mendaftarkannya ke `AppSchema.current` saat PR-nya
  masuk main — urutan FK: users → kos → kamar → penghuni → pengajuan → tagihan →
  pembayaran → sewa_lanjutan → favorit/ulasan/barang → trigger R5.
- Kolom deposit `penghuni` ditulis sama persis dengan `DepositSchema.columns` B5 karena
  B5 belum di main; saat integrasi boleh diganti menjadi referensi ke konstanta B5.
- Seed: hunian demo = hunian bulanan lama (`akhir_sewa` null, `harga_sewa` = harga kamar,
  `tagihan_mulai` = bulan berjalan), sama dengan hasil migrasi v3 referensi. Data
  pembayaran/barang/ulasan/favorit/pengajuan demo ditambahkan bersama tabelnya memakai SeedRefs.
- Nama file DB `koswata.db` (aplikasi target memakai application ID berbeda dari referensi).
- Open: proses bersamaan digabung, kegagalan tidak di-cache, downgrade ditolak tanpa hapus data.
- Tidak ada `sqlRoomIsEmpty`/`ensureRoomUnreserved`: itu logika ketersediaan R5.

## Langkah integrasi domain (contoh B1)

```dart
static final current = SchemaPlan(
  version: 3,
  parts: [
    const SchemaPart('users (A1)', [AuthSchema.createUsers]),
    SchemaPart('kos/kamar/penghuni (R1)', CoreSchema.statements),
    // v2 (favorit/ulasan/barang) sudah dipakai A5/A6
    const SchemaPart('pengajuan (B1)', PengajuanSchema.statements, since: 3),
  ],
);
```

Lalu tambahkan DAO ke registry AppDatabase dan tes buka-ulang/upgrade.

## Validasi

Lihat PROGRES 23 Desember 2026: analyze bersih, 93 tes lulus, APK debug berhasil
dari clone path ASCII; review emulator Android (Pixel_9_Pro, Android 17) untuk splash,
login/akun nonaktif, sesi setelah restart, logout dan seed tidak berulang — screenshot di
[docs/bukti/r1](bukti/r1/). HP fisik belum diuji.

Jika build Windows gagal dengan `Unable to establish loopback connection`, set
`JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\jtmp` (folder pendek tanpa spasi).
Jika Gradle gagal menghapus folder `build/...assets`, hapus atribut `ReadOnly` folder
proyek (umum pada salinan dari OneDrive), lalu `flutter clean`.
