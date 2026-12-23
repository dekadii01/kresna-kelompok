import '../models/dashboard_pemilik.dart';
import '../models/user.dart';
import '../utils/clock.dart';
import 'app_database.dart';
import 'availability.dart';
import 'dashboard_repository.dart';

/// Ringkasan Dashboard pemilik (B8) dari DAO yang sama dengan halaman
/// daftarnya, sehingga angka tidak punya query kedua yang bisa berbeda.
class DashboardDao implements DashboardRepository {
  DashboardDao(this.app);
  final AppDatabase app;

  @override
  Future<DashboardPemilik> dashboard(int actorId) async {
    final actor = await requireActor(app.db, actorId, roles: {Role.pemilik});
    final bulan = Clock.currentMonth();
    final rooms = await Availability.countRooms(app.db, ownerId: actor.id);
    return DashboardPemilik.hitung(
      bulan: bulan,
      kosCount: (await app.kos.listOwned(actor.id)).length,
      totalRooms: rooms.total,
      activeResidents: rooms.occupied,
      reservedRooms: rooms.reserved,
      pembayaran: await app.pembayaran.listForOwner(actor.id, bulan: bulan),
      tagihan: await app.tagihan.list(actor.id, owner: true, bulan: bulan),
      pengajuan: await app.pengajuan.listForOwner(actor.id),
      kelanjutan: await app.sewaLanjutan.list(actor.id, owner: true),
      deposit: await app.deposit.list(actor.id, owner: true),
    );
  }
}
