class Barang {
  const Barang({
    required this.id,
    required this.penghuniId,
    required this.nama,
    required this.kategori,
    required this.jumlah,
    required this.kondisi,
    required this.tanggalBeli,
  });

  final int id;
  final int penghuniId;
  final String nama;

  /// Elektronik / Pakaian / Alat Makan / Lainnya
  final String kategori;
  final int jumlah;

  /// Baik / Rusak
  final String kondisi;
  final String tanggalBeli;

  factory Barang.fromMap(Map<String, Object?> m) => Barang(
    id: m['id'] as int,
    penghuniId: m['penghuni_id'] as int,
    nama: m['nama'] as String,
    kategori: m['kategori'] as String,
    jumlah: m['jumlah'] as int,
    kondisi: m['kondisi'] as String,
    tanggalBeli: m['tanggal_beli'] as String,
  );

  static String iconFor(String kategori) => switch (kategori) {
    'Elektronik' => 'laptop',
    'Pakaian' => 'shirt',
    'Alat Makan' => 'utensils',
    _ => 'box',
  };
}

/// Proyeksi baca A6 dari relasi penghuni/kamar/kos bersama, bukan tabel hunian baru.
class BarangResidence {
  const BarangResidence({
    required this.penghuniId,
    required this.kosNama,
    required this.kamarNomor,
  });
  final int penghuniId;
  final String kosNama, kamarNomor;
}

class BarangData {
  BarangData(this.tenancy, List<Barang> items)
    : items = List.unmodifiable(items);
  final BarangResidence? tenancy;
  final List<Barang> items;
}

class BarangOptions {
  static const categories = ['Elektronik', 'Pakaian', 'Alat Makan', 'Lainnya'];
  static const conditions = ['Baik', 'Rusak'];
}
