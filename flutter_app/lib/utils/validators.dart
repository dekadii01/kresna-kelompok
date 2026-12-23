import '../models/auth.dart';
import 'clock.dart';

/// Daftar nilai tetap yang dipakai form dan lapisan data (R7).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/utils/validators.dart`.
/// Nilai yang sama dipakai CHECK constraint SQLite pada schema R1.
class Ref {
  Ref._();

  static const baliRegions = [
    'Denpasar',
    'Badung',
    'Gianyar',
    'Tabanan',
    'Buleleng',
    'Jembrana',
    'Klungkung',
    'Bangli',
    'Karangasem',
  ];
  static const kosTypes = ['Putra', 'Putri', 'Campur'];

  /// Fasilitas filter pencarian (sesuai HTML).
  static const searchFacilities = ['AC', 'Wi-Fi', 'KM dalam', 'Parkir motor'];

  /// Fasilitas form kamar (sesuai HTML pemilik).
  static const roomFacilities = [
    'AC',
    'Wi-Fi',
    'KM dalam',
    'Parkir motor',
    'Kasur',
    'Lemari',
    'Meja belajar',
  ];
  static const itemCategories = [
    'Elektronik',
    'Pakaian',
    'Alat Makan',
    'Lainnya',
  ];
  static const itemConditions = ['Baik', 'Rusak'];

  /// Aturan listrik/air pada kamar dan snapshot sewa.
  static const utilityModes = ['termasuk', 'terpisah', 'konfirmasi'];

  /// Status aktif akun, terpisah dari verifikasi pemilik.
  static const accountStatuses = ['aktif', 'nonaktif'];

  static const maxRupiah = 1000000000;

  /// Durasi sewa/perpanjangan per pengajuan.
  static const minMonths = 1;
  static const maxMonths = 12;

  /// Tanggal mulai sewa paling lambat N hari dari hari ini (WITA).
  static const maxStartAheadDays = 90;

  // Batas wilayah Bali untuk titik lokasi.
  static const latMin = -9.0;
  static const latMax = -8.0;
  static const lngMin = 114.4;
  static const lngMax = 115.8;
}

/// Validator bersama. Mengembalikan pesan error berbahasa Indonesia atau
/// null bila valid. Fungsi yang sama dipanggil ulang di DAO sebagai pengaman
/// kedua (form bukan satu-satunya guard).
///
/// Nama/email/password mendelegasikan ke [AuthRules] milik A1 agar form dan
/// DAO tidak memakai dua aturan berbeda.
class V {
  V._();

  static String normalizeEmail(String value) => AuthRules.normalizeEmail(value);

  /// Menghapus spasi, tanda hubung, titik, kurung, dan `+` dari nomor telepon.
  static String normalizePhone(String value) =>
      value.replaceAll(RegExp(r'[\s().+-]'), '');

  /// Kunci keunikan nomor kamar per kos (trim + tanpa beda kapital).
  static String normalizeRoomNumber(String value) => value.trim().toLowerCase();

  static String? requiredText(
    String? value,
    String label, {
    int max = 80,
    int min = 1,
  }) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return '$label wajib diisi.';
    if (text.length < min) return '$label minimal $min karakter.';
    if (text.length > max) return '$label maksimal $max karakter.';
    return null;
  }

  /// Teks opsional: kosong diperbolehkan, tetapi dibatasi panjangnya.
  static String? optionalText(String? value, String label, {int max = 300}) {
    final text = (value ?? '').trim();
    return text.length > max ? '$label maksimal $max karakter.' : null;
  }

  static String? name(String? value) => AuthRules.name(value);
  static String? email(String? value) => AuthRules.email(value);
  static String? password(String? value) => AuthRules.password(value);

  /// Nomor HP/WhatsApp Indonesia: angka dan pemisah umum, 10–14 digit,
  /// diawali 08 atau 62 agar tautan `wa.me` selalu menuju nomor yang benar.
  static String? phone(String? value, {String label = 'Nomor HP'}) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return '$label wajib diisi.';
    final message = 'Isi $label yang valid, 10–14 digit.';
    if (!RegExp(r'^\+?[\d\s().-]+$').hasMatch(raw)) return message;
    final digits = normalizePhone(raw);
    if (!RegExp(r'^\d{10,14}$').hasMatch(digits)) return message;
    if (!RegExp(r'^(0|62)8').hasMatch(digits)) {
      return 'Awali $label dengan 08 atau 62.';
    }
    return null;
  }

  /// Rupiah bulat > 0 dan ≤ Rp 1.000.000.000 (harga, pembayaran).
  static String? rupiah(String? value, {String label = 'nominal'}) {
    final parsed = _wholeNumber(value);
    if (parsed == null || !validRupiah(parsed)) {
      return 'Isi $label bulat lebih dari Rp 0, maksimal Rp 1.000.000.000.';
    }
    return null;
  }

  /// Rupiah bulat 0 s.d. Rp 1.000.000.000 (deposit boleh 0).
  static String? rupiahOrZero(String? value, {String label = 'nominal'}) {
    final parsed = _wholeNumber(value);
    if (parsed == null || !validRupiahOrZero(parsed)) {
      return 'Isi $label bulat Rp 0 sampai Rp 1.000.000.000.';
    }
    return null;
  }

  static bool validRupiah(int value) => value > 0 && value <= Ref.maxRupiah;
  static bool validRupiahOrZero(int value) =>
      value >= 0 && value <= Ref.maxRupiah;

  /// Jumlah barang: bilangan bulat 1–100.000.
  static String? quantity(String? value) {
    final parsed = _wholeNumber(value);
    if (parsed == null || parsed < 1 || parsed > 100000) {
      return 'Jumlah harus berupa angka bulat minimal 1.';
    }
    return null;
  }

  /// Tanggal `YYYY-MM-DD` yang benar-benar ada.
  static String? date(String? value, {String label = 'Tanggal'}) {
    if (value == null || value.isEmpty) return '$label wajib diisi.';
    if (!Clock.isDate(value)) return 'Masukkan $label yang valid.';
    return null;
  }

  /// Tanggal valid dan tidak di masa depan (WITA).
  static String? pastOrToday(String? value, {String label = 'Tanggal'}) {
    final error = date(value, label: label);
    if (error != null) return error;
    if (value!.compareTo(Clock.today()) > 0) {
      return '$label tidak boleh di masa depan.';
    }
    return null;
  }

  static bool validPastDate(String? value) => pastOrToday(value) == null;

  /// Tanggal mulai sewa: hari ini (WITA) hingga [Ref.maxStartAheadDays] hari
  /// ke depan. Pesan sama dengan filter pencarian A3.
  static String? startDate(String? value) {
    if (value == null || !Clock.isDate(value)) {
      return 'Pilih tanggal masuk yang valid.';
    }
    final today = Clock.today();
    if (value.compareTo(today) < 0 ||
        value.compareTo(Clock.dayOffset(today, Ref.maxStartAheadDays)) > 0) {
      return 'Tanggal masuk harus hari ini hingga '
          '${Ref.maxStartAheadDays} hari ke depan.';
    }
    return null;
  }

  /// Durasi sewa/perpanjangan 1–12 bulan.
  static String? months(int? value) =>
      value == null || value < Ref.minMonths || value > Ref.maxMonths
      ? 'Durasi sewa harus ${Ref.minMonths}–${Ref.maxMonths} bulan.'
      : null;

  /// Periode sewa `YYYY-MM` antara 2000-01 dan 2100-12.
  static String? month(String? value) {
    if (!Clock.isMonth(value)) return 'Pilih bulan sewa yang valid.';
    if (value!.compareTo('2000-01') < 0 || value.compareTo('2100-12') > 0) {
      return 'Pilih bulan yang valid antara tahun 2000 dan 2100.';
    }
    return null;
  }

  static bool validPoint(double? lat, double? lng) =>
      lat != null &&
      lng != null &&
      lat.isFinite &&
      lng.isFinite &&
      lat >= Ref.latMin &&
      lat <= Ref.latMax &&
      lng >= Ref.lngMin &&
      lng <= Ref.lngMax;

  static String? point(double? lat, double? lng) => validPoint(lat, lng)
      ? null
      : 'Pilih titik dalam wilayah Bali (latitude −9 s.d. −8, '
            'longitude 114.4 s.d. 115.8).';

  static String? region(String? value) => Ref.baliRegions.contains(value)
      ? null
      : 'Pilih kabupaten atau kota di Bali.';

  static String? kosType(String? value) =>
      Ref.kosTypes.contains(value) ? null : 'Pilih tipe kos.';

  static String? utility(String? value, {String label = 'aturan utilitas'}) =>
      Ref.utilityModes.contains(value) ? null : 'Pilih $label yang valid.';

  static String? reviewComment(String? value) {
    final text = (value ?? '').trim();
    if (text.length < 5) return 'Tulis komentar minimal 5 karakter.';
    if (text.length > 600) return 'Komentar maksimal 600 karakter.';
    return null;
  }

  static String? rating(int? value) =>
      value == null || value < 1 || value > 5 ? 'Pilih 1–5 bintang.' : null;

  /// Bilangan bulat tanpa tanda/pemisah; null bila bukan angka bulat.
  static int? _wholeNumber(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty || !RegExp(r'^\d{1,12}$').hasMatch(raw)) return null;
    return int.tryParse(raw);
  }
}
