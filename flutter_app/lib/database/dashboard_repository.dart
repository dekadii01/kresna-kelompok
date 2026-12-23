import '../models/dashboard_pemilik.dart';

/// Kontrak data dashboard pemilik (B8). Implementasi membaca jumlah kos,
/// kamar, penghuni aktif dan kamar direservasi dari query R2/R3/R4/R5, lalu
/// menyusun angka keuangan dengan `DashboardPemilik.hitung` dari data B1–B7
/// milik pemilik yang sama. Hanya untuk role pemilik.
abstract interface class DashboardRepository {
  Future<DashboardPemilik> dashboard(int actorId);
}
