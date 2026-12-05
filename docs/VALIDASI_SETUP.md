# Validasi Setup — 5 Desember 2026

Dokumen ini hanya untuk target bootstrap kelompok dan kelengkapan setup. Hasil 50 tes pada README referensi berasal dari proyek acuan sebelumnya, bukan implementasi baru.

| Pemeriksaan | Status |
| --- | --- |
| Flutter 3.47.2 stable / Dart 3.13.2 | Versi diverifikasi pada komputer setup |
| Snapshot source/aset | 106 file referensi dengan hash SHA-256 pada SNAPSHOT.json |
| Dependency target | `flutter pub get --offline` berhasil memakai lockfile referensi |
| Format/analyze target | Dua file Dart target diformat; `flutter analyze --fatal-infos`: No issues found |
| Smoke test target | `flutter test --reporter expanded`: 1 test passed |
| Build Android target | `flutter build apk --debug --no-pub` berhasil dengan application ID `com.kresna.koswata` |
| GitHub Actions cloud | Belum diverifikasi; workflow disediakan |
| Review langsung di HP/emulator | Belum dilakukan |

Source referensi tidak diubah dan tidak dipakai langsung sebagai source target. Tidak ada APK, database pengguna, SDK/cache, konfigurasi local.properties, token, atau signing key yang perlu masuk commit.
