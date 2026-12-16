# Target Flutter Koswata — Bootstrap Kelompok

Folder ini adalah implementasi **baru** milik kelompok. Saat setup hanya tersedia layar bootstrap dan satu smoke test; fitur bisnis belum dikerjakan.

- Aturan: [AGENTS.md](../AGENTS.md).
- Pembagian: [PEMBAGIAN_TUGAS_KELOMPOK.md](../PEMBAGIAN_TUGAS_KELOMPOK.md).
- Status: [docs/PROGRES.md](../docs/PROGRES.md).
- Kontrak: [docs/KONTRAK_MODUL.md](../docs/KONTRAK_MODUL.md).
- UI/fitur/source lengkap acuan: [referensi/koswata/flutter_app](../referensi/koswata/flutter_app/).

Gunakan Flutter **3.47.2 stable / Dart 3.13.2**. Package Dart `temu_kos` tetap agar pola import referensi dapat dipakai. Nama aplikasi tetap Koswata. Target kelompok memakai Android application ID/namespace **`com.kresna.koswata`** agar dapat dipasang berdampingan dengan aplikasi referensi `com.temukos.temu_kos`, tanpa mencampur database instalasi lama.

```text
flutter pub get
flutter analyze
flutter test
flutter run
```

Dependensi, lockfile, dan foto bersama sudah disediakan sebagai fondasi. Database, sesi, komponen tema final, halaman dan aturan bisnis diimplementasikan oleh pemilik paketnya. Akun demo referensi baru dapat digunakan setelah seed/auth selesai; jangan mengklaim tersedia pada bootstrap ini.

## A2 — Fondasi bersama tersedia

Pada branch `codex/saya/a2-fondasi-ui`, tema DM Sans lokal/monokrom, komponen UI,
AppState/AppScope dan DataLoader sudah terpasang pada bootstrap. Baca
[handoff A2](../docs/HANDOFF_A2.md) untuk signature, contoh integrasi, kontrak
SessionGateway A1 dan batas dependensi. Login/database bisnis tetap menunggu
paket terkait. A2 belum otomatis masuk main; lihat PROGRES untuk validasi/review.
