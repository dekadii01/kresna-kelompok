# Handoff R7 — Waktu, validator dan exception bersama

23 Desember 2026. Anggota Rezya (GitHub `Zyaasat`). Branch `codex/rezya/r7-validasi-waktu`
dari main `a2701e1`. Reviewer: Saya.

## Isi

- `lib/utils/clock.dart` — `Clock` WITA dan `WitaCalendar`.
- `lib/utils/validators.dart` — `Ref` (nilai tetap) dan `V` (validator).
- `lib/database/app_exception.dart` — exception domain dan penerjemah constraint SQLite.
- `lib/main.dart` — satu perubahan: `main()` memasang `SearchServices(calendar: WitaCalendar())`.
  Repository pencarian tetap kosong sampai R2/R5, jadi Beranda/Cari masih error/retry.

## Sumber adaptasi

`referensi/koswata/flutter_app/lib/utils/clock.dart`, `utils/validators.dart`,
`database/app_exception.dart`. Tidak ada import runtime dari referensi. Perbedaan disengaja:

- `Clock` menambah `isDate/isMonth/parseMonth/monthOf/daysBetween/useSystemTime`;
  operasi dengan tanggal tidak valid melempar `ArgumentError` (bukan null-check crash).
- `V.name/email/password` mendelegasikan `AuthRules` A1 (pesan identik dengan referensi).
- Ditambah `V.date`, `V.startDate` (≤ 90 hari), `V.months` (1–12), `V.rupiahOrZero`
  (deposit), `V.optionalText`, `V.utility`; `Ref.utilityModes/accountStatuses/minMonths/maxMonths`.
- Ditambah `NotFound`, penanganan NOT NULL, dan `errorMessage(Object)` untuk UI.

## Integrasi berikutnya

- B1 (`KalenderSewa`): setelah PR B1 masuk main, ubah `WitaCalendar implements
  SearchCalendar, KalenderSewa` atau jadikan `SearchCalendar` alias (A3), tanpa adapter kedua.
- R1 memakai `Clock.today` untuk `UserDao(today:)` dan seed; `friendlyDbError` untuk DAO.
- Utilitas `listrik/air` memakai nilai `Ref.utilityModes`; class `Utilitas` B1 tetap milik Bima.

## Validasi

Lihat PROGRES 23 Desember 2026: analyze bersih, 75 tes lulus. Jalankan:

```text
cd flutter_app
flutter analyze --no-pub --fatal-infos
flutter test --no-pub test/shared
```

Jika path clone berisi karakter non-ASCII dan analyzer crash, jalankan dari drive `subst`.

## Revisi review (23 Desember 2026, Saya)

`V.phone` mewajibkan awalan 08 atau 62 (sebelumnya `8123456789` diterima, padahal tautan
WhatsApp A4 menolaknya). Berlaku untuk nomor WhatsApp kos dan nomor HP penghuni.
