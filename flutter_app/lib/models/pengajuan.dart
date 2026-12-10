/// Model domain pengajuan sewa dan reservasi (paket B1).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/pengajuan.dart`
/// dengan snapshot biaya dipisahkan ke [SnapshotSewa] dan aturan transisi
/// status dijadikan fungsi murni agar dapat diuji tanpa database.
library;

/// Status pengajuan. Empat nilai pertama disimpan di kolom `status`;
/// [checkIn] dan [tidakDatang] diturunkan dari `penghuni_id` dan
/// `tidak_datang` sehingga tidak ada sumber status kedua.
class PengajuanStatus {
  PengajuanStatus._();

  static const menunggu = 'menunggu';
  static const diterima = 'diterima';
  static const ditolak = 'ditolak';
  static const dibatalkan = 'dibatalkan';
  static const checkIn = 'check_in';
  static const tidakDatang = 'tidak_datang';

  /// Nilai yang boleh tersimpan pada kolom `pengajuan.status`.
  static const stored = [menunggu, diterima, ditolak, dibatalkan];

  /// Semua status yang dapat tampil di UI.
  static const all = [
    menunggu,
    diterima,
    checkIn,
    ditolak,
    dibatalkan,
    tidakDatang,
  ];

  static String label(String status) => switch (status) {
    diterima => 'Reservasi dikonfirmasi',
    checkIn => 'Sudah check-in',
    tidakDatang => 'Tidak datang',
    ditolak => 'Ditolak',
    dibatalkan => 'Dibatalkan',
    _ => 'Menunggu',
  };

  /// Menurunkan status tampilan dari kolom tersimpan.
  static String derive({
    required String stored,
    int? penghuniId,
    bool tidakDatang = false,
  }) {
    if (tidakDatang) return PengajuanStatus.tidakDatang;
    if (stored == diterima && penghuniId != null) return checkIn;
    return stored;
  }

  /// Pengajuan terbuka: masih menunggu atau reservasi sebelum check-in.
  /// Satu akun hanya boleh memiliki satu pengajuan terbuka.
  static bool isOpen(String status) => status == menunggu || status == diterima;
}

/// Aturan listrik/air sesuai kontrak modul.
class Utilitas {
  Utilitas._();

  static const termasuk = 'termasuk';
  static const terpisah = 'terpisah';
  static const konfirmasi = 'konfirmasi';
  static const options = [termasuk, terpisah, konfirmasi];

  static String label(String value) => switch (value) {
    termasuk => 'Termasuk sewa',
    terpisah => 'Ditagih terpisah',
    _ => 'Konfirmasi ke pemilik',
  };
}

/// Harga dan biaya kamar yang dibekukan pada saat pengajuan dikirim.
///
/// Snapshot inilah yang disetujui, dipakai saat check-in (B2) dan tagihan
/// (B4); perubahan harga kamar sesudahnya tidak mengubah pengajuan.
class SnapshotSewa {
  const SnapshotSewa({
    required this.hargaBulanan,
    this.deposit = 0,
    this.listrik = Utilitas.konfirmasi,
    this.air = Utilitas.konfirmasi,
  });

  static const maxRupiah = 1000000000;

  final int hargaBulanan;
  final int deposit;
  final String listrik;
  final String air;

  /// Sewa dasar untuk seluruh durasi (tanpa utilitas variabel).
  int sewaDasar(int durasiBulan) => hargaBulanan * durasiBulan;

  /// Sewa dasar ditambah deposit sekali.
  int totalAwal(int durasiBulan) => sewaDasar(durasiBulan) + deposit;

  /// Pesan kesalahan bila nilai snapshot tidak valid, atau null.
  String? validate() {
    if (hargaBulanan < 1 || hargaBulanan > maxRupiah) {
      return 'Harga sewa kamar tidak valid.';
    }
    if (deposit < 0 || deposit > maxRupiah) return 'Deposit kamar tidak valid.';
    if (!Utilitas.options.contains(listrik) ||
        !Utilitas.options.contains(air)) {
      return 'Aturan listrik/air kamar tidak valid.';
    }
    return null;
  }

  factory SnapshotSewa.fromMap(Map<String, Object?> m) => SnapshotSewa(
    hargaBulanan: (m['harga_sewa'] as int?) ?? (m['harga'] as int?) ?? 0,
    deposit: (m['deposit'] as int?) ?? 0,
    listrik: (m['listrik'] as String?) ?? Utilitas.konfirmasi,
    air: (m['air'] as String?) ?? Utilitas.konfirmasi,
  );

  Map<String, Object?> toMap() => {
    'harga_sewa': hargaBulanan,
    'deposit': deposit,
    'listrik': listrik,
    'air': air,
  };

  @override
  bool operator ==(Object other) =>
      other is SnapshotSewa &&
      other.hargaBulanan == hargaBulanan &&
      other.deposit == deposit &&
      other.listrik == listrik &&
      other.air == air;

  @override
  int get hashCode => Object.hash(hargaBulanan, deposit, listrik, air);
}

/// Batas teks alasan yang sama dengan constraint tabel `pengajuan`.
class AlasanPengajuan {
  AlasanPengajuan._();

  static const maxLength = 240;

  /// Alasan pembatalan wajib diisi, 1–240 karakter.
  static String? validateBatal(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty || text.length > maxLength) {
      return 'Isi alasan pembatalan, maksimal $maxLength karakter.';
    }
    return null;
  }

  /// Alasan penolakan opsional, maksimal 240 karakter.
  static String? validateTolak(String? value) {
    if ((value ?? '').trim().length > maxLength) {
      return 'Alasan penolakan maksimal $maxLength karakter.';
    }
    return null;
  }
}

/// Pengajuan sewa dan reservasi sebelum check-in. Persetujuan hanya
/// menahan periode; penghuni dan tagihan baru dibuat saat check-in (B2).
class Pengajuan {
  const Pengajuan({
    required this.id,
    required this.userId,
    required this.kamarId,
    required this.nama,
    required this.noHp,
    required this.asal,
    required this.rencanaMasuk,
    required this.durasiBulan,
    required this.akhirSewa,
    required this.snapshot,
    required this.status,
    required this.dibuatPada,
    this.catatan,
    this.alasanTolak,
    this.alasanBatal,
    this.penghuniId,
    this.diputuskanPada,
    this.kosId = 0,
    this.kosNama = '',
    this.kamarNomor = '',
    this.userEmail = '',
    this.kamarTerisi = false,
  });

  final int id;
  final int userId;
  final int kamarId;
  final String nama;
  final String noHp;
  final String asal;
  final String rencanaMasuk;
  final int durasiBulan;

  /// Batas check-out eksklusif.
  final String akhirSewa;
  final SnapshotSewa snapshot;

  /// Status tampilan (lihat [PengajuanStatus.derive]).
  final String status;
  final String dibuatPada;
  final String? catatan;
  final String? alasanTolak;
  final String? alasanBatal;
  final int? penghuniId;
  final String? diputuskanPada;

  // Kolom gabungan untuk tampilan.
  final int kosId;
  final String kosNama;
  final String kamarNomor;
  final String userEmail;

  /// Kamar masih ditempati penghuni aktif.
  final bool kamarTerisi;

  int get harga => snapshot.hargaBulanan;
  bool get isPending => status == PengajuanStatus.menunggu;
  bool get isReserved => status == PengajuanStatus.diterima;
  bool get isOpen => PengajuanStatus.isOpen(status);

  /// Pemilik hanya dapat mengonfirmasi pengajuan menunggu, pada periode
  /// yang sama dengan pengajuan, dan sebelum tanggal mulainya lewat.
  /// Ketersediaan periode tetap diperiksa DAO melalui R5.
  String? cekBolehDiterima({
    required String tanggalMasuk,
    required String today,
  }) {
    if (!isPending) return 'Pengajuan ini sudah diputuskan.';
    if (tanggalMasuk != rencanaMasuk) {
      return 'Periode harus sesuai pengajuan pencari.';
    }
    if (rencanaMasuk.compareTo(today) < 0) {
      return 'Tanggal mulai sudah lewat. Minta pencari membuat pengajuan baru.';
    }
    return null;
  }

  /// Penolakan hanya untuk pengajuan yang masih menunggu.
  String? cekBolehDitolak({String? alasan}) {
    if (!isPending) return 'Pengajuan ini sudah diputuskan.';
    return AlasanPengajuan.validateTolak(alasan);
  }

  /// Pencari dapat membatalkan pengajuan atau reservasi sebelum check-in.
  String? cekBolehDibatalkanPencari({required String alasan}) {
    if (!isOpen) return 'Pengajuan ini sudah tidak dapat dibatalkan.';
    return AlasanPengajuan.validateBatal(alasan);
  }

  factory Pengajuan.fromMap(Map<String, Object?> m) {
    final penghuniId = m['penghuni_id'] as int?;
    return Pengajuan(
      id: m['id'] as int,
      userId: m['user_id'] as int,
      kamarId: m['kamar_id'] as int,
      nama: m['nama'] as String,
      noHp: m['no_hp'] as String,
      asal: m['asal'] as String,
      rencanaMasuk: m['rencana_masuk'] as String,
      durasiBulan: (m['durasi_bulan'] as int?) ?? 1,
      akhirSewa: m['akhir_sewa'] as String,
      snapshot: SnapshotSewa.fromMap(m),
      status: PengajuanStatus.derive(
        stored: m['status'] as String,
        penghuniId: penghuniId,
        tidakDatang: m['tidak_datang'] == 1,
      ),
      dibuatPada: m['dibuat_pada'] as String,
      catatan: m['catatan'] as String?,
      alasanTolak: m['alasan_tolak'] as String?,
      alasanBatal: m['alasan_batal'] as String?,
      penghuniId: penghuniId,
      diputuskanPada: m['diputuskan_pada'] as String?,
      kosId: (m['kos_id'] as int?) ?? 0,
      kosNama: (m['kos_nama'] as String?) ?? '',
      kamarNomor: (m['kamar_nomor'] as String?) ?? '',
      userEmail: (m['user_email'] as String?) ?? '',
      kamarTerisi: m['kamar_terisi'] == 1,
    );
  }
}
