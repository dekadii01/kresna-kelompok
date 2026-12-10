/// Pengajuan kelanjutan sewa: perpanjangan (B6) dan keluar (B7).
///
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/sewa_lanjutan.dart`.
/// Satu tabel `sewa_lanjutan` dipakai kedua jenis; aturan perpanjangan ada
/// di `perpanjangan.dart`, aturan keluar menyusul di B7.
class SewaLanjutan {
  const SewaLanjutan({
    required this.id,
    required this.penghuniId,
    required this.jenis,
    required this.status,
    required this.mulai,
    required this.dibuatPada,
    this.nama = '',
    this.kosNama = '',
    this.kamarNomor = '',
    this.selesai,
    this.durasi = 0,
    this.harga = 0,
    this.catatan,
    this.alasan,
    this.diputuskanPada,
    this.keluarAktual,
    this.tanggalMasuk,
  });

  static const perpanjangan = 'perpanjangan';
  static const keluar = 'keluar';

  static const menunggu = 'menunggu';
  static const disetujui = 'disetujui';
  static const ditolak = 'ditolak';
  static const dibatalkan = 'dibatalkan';

  /// Pengajuan keluar yang sudah check-out aktual.
  static const tuntas = 'selesai';

  static const maxTeks = 300;

  final int id;
  final int penghuniId;
  final String jenis;
  final String status;

  /// Perpanjangan: awal periode tambahan. Keluar: rencana tanggal keluar.
  final String mulai;

  /// Akhir periode tambahan (eksklusif); null untuk pengajuan keluar.
  final String? selesai;
  final int durasi;

  /// Harga bulanan yang dikunci saat pengajuan perpanjangan.
  final int harga;
  final String dibuatPada;
  final String? catatan;

  /// Alasan keputusan pemilik.
  final String? alasan;
  final String? diputuskanPada;
  final String? keluarAktual;

  // Snapshot/gabungan untuk tampilan.
  final String nama;
  final String kosNama;
  final String kamarNomor;
  final String? tanggalMasuk;

  bool get isRenewal => jenis == perpanjangan;
  bool get isPending => status == menunggu;

  /// Terbuka: menunggu keputusan, atau rencana keluar disetujui yang belum
  /// check-out. Perpanjangan yang disetujui sudah menjadi bagian kontrak.
  bool get isOpen => isPending || (!isRenewal && status == disetujui);

  /// Total sewa periode tambahan.
  int get total => harga * durasi;

  String get title => isRenewal ? 'Perpanjangan sewa' : 'Pengajuan keluar';

  String get statusLabel => switch (status) {
    disetujui => isRenewal ? 'Disetujui' : 'Menunggu check-out',
    ditolak => 'Ditolak',
    dibatalkan => 'Dibatalkan',
    tuntas => 'Sudah check-out',
    _ => 'Menunggu keputusan',
  };

  /// Satu pengajuan kelanjutan terbuka per hunian.
  static String? cekPengajuanTerbuka(Iterable<SewaLanjutan> milikHunian) =>
      milikHunian.any((s) => s.isOpen)
      ? 'Masih ada pengajuan aktif. Batalkan atau tunggu keputusan sebelum '
            'mengajukan lagi.'
      : null;

  /// Pencari hanya dapat membatalkan pengajuan yang masih terbuka. Guard
  /// tambahan untuk rencana keluar yang sudah disetujui ada di B7.
  String? cekBolehDibatalkan() => isOpen
      ? null
      : 'Pengajuan ini tidak dapat dibatalkan. Perpanjangan yang sudah '
            'disetujui menjadi bagian kontrak.';

  static String? validateCatatan(String? value) =>
      (value ?? '').trim().length > maxTeks
      ? 'Catatan maksimal $maxTeks karakter.'
      : null;

  /// Alasan keputusan pemilik: wajib saat menolak, maksimal 300 karakter.
  static String? validateAlasan(String? value, {required bool approve}) {
    final text = (value ?? '').trim();
    if (text.length > maxTeks) return 'Alasan maksimal $maxTeks karakter.';
    if (!approve && text.isEmpty) return 'Isi alasan penolakan.';
    return null;
  }

  factory SewaLanjutan.fromMap(Map<String, Object?> m) => SewaLanjutan(
    id: m['id'] as int,
    penghuniId: m['penghuni_id'] as int,
    jenis: m['jenis'] as String,
    status: m['status'] as String,
    mulai: m['mulai'] as String,
    selesai: m['selesai'] as String?,
    durasi: (m['durasi'] as int?) ?? 0,
    harga: (m['harga'] as int?) ?? 0,
    catatan: m['catatan'] as String?,
    alasan: m['alasan'] as String?,
    dibuatPada: m['dibuat_pada'] as String,
    diputuskanPada: m['diputuskan_pada'] as String?,
    keluarAktual: m['keluar_aktual'] as String?,
    tanggalMasuk: m['check_in'] as String?,
    nama: (m['pemohon_nama'] as String?) ?? '',
    kosNama:
        (m['kos_nama'] as String?) ?? (m['kos_nama_snapshot'] as String?) ?? '',
    kamarNomor:
        (m['kamar_nomor'] as String?) ??
        (m['kamar_nomor_snapshot'] as String?) ??
        '',
  );
}
