# Handoff R6 — Admin: dashboard, verifikasi, kelola kos

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r6-admin`
berantai **R4 ← R3 ← R2 ← R5 ← R1 ← R7**. Reviewer: Saya (A5/A8 terkait).

## Hasil

| Bagian | File |
| --- | --- |
| Data | `lib/database/admin_dao.dart`, `lib/models/admin.dart`, registry `AppDatabase.admin` |
| UI | `lib/pages/admin/admin_dashboard_page.dart`, `verifikasi_page.dart`, `kelola_kos_page.dart` |
| Integrasi | `lib/main.dart` tab Dashboard/Verifikasi/Kos admin |

## Sumber adaptasi

`referensi/.../pages/admin/admin_dashboard_page.dart`, `verifikasi_page.dart`,
`kelola_kos_page.dart`; `user_dao.dart` (`adminStats`, `decideOwner`); `kos_dao.dart`
(`listForAdmin`, `adminDelete`); `models/kos.dart` (`AdminKos`). Perbedaan:

- Operasi admin berada di `AdminDao` (bukan `UserDao`) agar tidak bentrok dengan A1/A8.
- `decideOwner` memeriksa status pending juga di klausa `UPDATE` (tidak ada keputusan ganda).
- Statistik kartu Kelola Kos ketiga = "Tampil publik" (rating/ulasan menunggu A5).
- Moderasi ulasan dipasang lewat `moderateReviews`; tanpa A5 tombolnya tidak tampil.
- `runAction` belum ada → `errorMessage` + toast.

## Untuk A5 (Saya)

```dart
AppPage.kos: (_) => KelolaKosPage(
  moderateReviews: (context, kos) => showReviewModeration(context, kos.kos.id),
),
```

Hapus ulasan harus memperbarui rating (`listKos` membaca AVG/COUNT dari `ulasan`).

## Validasi

Analyze bersih; 153 tes lulus (7 R6 di `test/admin/`). APK debug + review emulator
(screenshot `docs/bukti/r6/`). HP fisik belum diuji.
