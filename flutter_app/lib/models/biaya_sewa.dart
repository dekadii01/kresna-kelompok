import '../utils/formatters.dart';

/// Biaya dasar bulanan, deposit sekali, dan aturan utilitas kamar
/// (kolom `deposit`, `listrik`, `air`); tanpa transfer/refund otomatis.
///
/// Model dasar R1 untuk dibaca R3 (kamar) dan disalin B1 sebagai snapshot.
/// Diadaptasi dari `referensi/koswata/flutter_app/lib/models/biaya_sewa.dart`.
class BiayaSewa {
  const BiayaSewa({
    this.deposit = 0,
    this.listrik = 'konfirmasi',
    this.air = 'konfirmasi',
  });
  final int deposit;
  final String listrik, air;

  static String label(String value) => switch (value) {
    'termasuk' => 'Termasuk sewa',
    'terpisah' => 'Ditagih terpisah',
    _ => 'Konfirmasi ke pemilik',
  };

  /// Ringkasan biaya untuk [months] bulan; utilitas terpisah tidak dijumlah.
  String summary(int monthly, int months) =>
      'Sewa $months bulan: ${Fmt.rupiah(monthly * months)}\n'
      'Deposit sekali: ${Fmt.rupiah(deposit)}\n'
      'Total dasar + deposit: ${Fmt.rupiah(monthly * months + deposit)}\n'
      'Listrik: ${label(listrik)}\nAir: ${label(air)}\n'
      'Utilitas terpisah mengikuti pemakaian/kesepakatan dan belum masuk total. '
      'Deposit dicatat dan dikembalikan manual oleh pemilik.';

  Map<String, Object?> toMap() => {
    'deposit': deposit,
    'listrik': listrik,
    'air': air,
  };

  factory BiayaSewa.fromMap(Map<String, Object?> m) => BiayaSewa(
    deposit: (m['deposit'] as int?) ?? 0,
    listrik: (m['listrik'] as String?) ?? 'konfirmasi',
    air: (m['air'] as String?) ?? 'konfirmasi',
  );
}
