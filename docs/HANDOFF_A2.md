# Handoff A2 — Fondasi UI dan state bersama

14 Desember 2026. Anggota: Saya (`dekadii01`), branch `codex/saya/a2-fondasi-ui`.
Status: siap review Bima; belum digabung ke main.

## Hasil dan sumber adaptasi

Acuan `referensi/koswata/flutter_app/lib/app/theme.dart`, `models/user.dart`,
`widgets/common.dart`, `app_icon.dart`, `sheet.dart`, `form_fields.dart`,
`kos_image.dart`, serta pola `app_state.dart`/`data_loader.dart` diadaptasi per
paket A2. Snapshot tidak diubah dan tidak diimpor saat runtime.

- `AppColors`, `T`, `buildTheme()`, `gutter(context)=16`, `navGutter(context)=8`.
  DM Sans lokal berlisensi OFL; monokrom dan hierarki ukuran mengikuti referensi.
- `common.dart`: PillButton (loading menonaktifkan aksi), CircleIconButton,
  PageHeader, EmptyState, kartu ringkasan/statistik, badge, avatar, SearchField,
  ChoicePill, InfoRow dan komponen presentasi referensi lainnya.
- `form_fields.dart`: AppTextField/FieldLabel/fieldDecoration dan
  SelectField/SelectOption, validasi inline dan sheet pilihan.
  DateField menerima DateTime? value, DateTime firstDate/lastDate wajib,
  ValueChanged<DateTime> onChanged. Tanggal tampilan `dd MMM yyyy` Indonesia.
  Berbeda dari signature string referensi: konversi tanggal WITA dan batas
  bisnis dipasok caller dari R7; tidak ada default tanggal komputer.
- `sheet.dart`: showAppSheet<T>, showConfirmSheet (dismiss/Batal = false),
  SheetObjectCard, showToast melalui rootMessengerKey. Safe area, keyboard,
  scroll dan preferensi reduced motion ditangani bersama.
- `KosImage`/`KosPlaceholder`: aset/foto persisten dengan fallback referensi.
  Penyimpanan foto unggahan tetap pada paket fitur terkait, bukan A2.
- `Fmt.money/twoDigits/initials`: format presentasi; bukan validator domain R7.
- `AppUser`, Role dan Verification menyediakan tipe bersama mengikuti kolom
  referensi; auth/DAO/user management A1/A8 belum dikerjakan.

## Cara memakai state dan pemuatan data

Pasang AppScope di atas MaterialApp. `AppScope.of(context)` berlangganan;
`AppScope.read(context)` untuk callback tanpa langganan. Setelah transaksi
SQLite berhasil, panggil `bump()` agar DataLoader membaca ulang sumber yang sama.
`tab` adalah ValueNotifier<int>; goTab(0..4) disambungkan ke shell pada A7.

```dart
DataLoader<List<Pengajuan>>(
  deps: [actorId, filter],
  load: () => repository.mine(actorId),
  builder: (context, items) => /* daftar atau EmptyState milik fitur */,
)
```

Semua filter/periode/identitas yang memengaruhi query wajib masuk deps.
Callback load tidak boleh menjalankan mutasi atau dipanggil langsung di build.
DataLoader membuang tampilan lama ketika versi/deps berubah, menangkap error
sinkron/async, menyediakan retry dan mengabaikan respons generasi lama/dispose.
Jika error perlu pesan/aksi khusus, gunakan
`errorBuilder(context, Object error, VoidCallback retry)`; jangan menampilkan
raw SQL/error internal. Error akses/sesi dari R7 dipetakan di caller/adaptor A1.
A2 tidak menyalin DataException/SessionInvalid milik R7. Signature deniedBuilder
referensi belum dipakai: satu errorBuilder menerima semua tipe error.

## Handoff A1, R1/R7, A7 dan Bima

- A1 mengimplementasikan `SessionGateway.read/write/clear/findById` dari preferences
  untuk ID sesi dan user SQLite R1. Ini dependency injection, bukan database kedua.
  Pasang `AppState(sessions: gateway)` di root. Tanpa gateway, operasi sesi gagal
  dengan StateError; aplikasi A2 hanya bootstrap tanpa login palsu.
- `signIn(AppUser)` dipanggil A1 **setelah** password diverifikasi di DAO.
  Pembacaan ulang user menolak akun nonaktif; hal ini tidak menggantikan guard DAO.
  Pemilik pending/rejected tetap diterima sesuai status aktif referensi.
- restoreSession/refreshSession/signOut menjaga state/tab/versi/notice dan
  mengabaikan refresh lama. Write/clear diurutkan agar logout tidak disalip write.
  Caller harus await dan mencegah pengiriman ganda. Storage error diteruskan.
- R7 tetap memiliki Clock, validator dan exception; R1 tetap satu AppDatabase,
  schema/seed/requireActor. Tidak ada implementasi paket Rezya di A2.
- A7 memasang kelima tab sesuai role. Bootstrap A2 belum shell/halaman bisnis.
- Bima bisa menulis UI dengan komponen/kontrak A2. Integrasi DAO masih menunggu
  R1/R3/R4/R5/R7 sesuai paket; tidak perlu menunggu semua A3–A8 selesai.

## Review/integrasi

Bima mereview diff A2 terhadap main. Branch ini berangkat dari main tanpa mengambil
commit Bima. Main tidak di-merge otomatis. Setelah instruksi integrasi dan review,
gabung A2 dengan merge yang mempertahankan commit, lalu perbarui branch paket Bima.
Dokumen PROGRES pada branch Bima berisi status B1–B8 yang lebih baru: saat merge,
pertahankan baris/catatan Bima dan hanya tambahkan status A2 ini.

Validasi akhir dan keterbatasan dicatat di docs/PROGRES.md. Tidak ada perangkat
Android terhubung saat pemeriksaan; widget test bukan bukti layout sempurna di HP.
