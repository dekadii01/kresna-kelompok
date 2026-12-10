import 'deposit.dart';
import 'jadwal_tagihan.dart';
import 'kalender_sewa.dart';
import 'pengajuan.dart';

/// Check-in reservasi (paket B2).
///
/// Persetujuan (B1) hanya menahan periode. Check-in eksplisit oleh pemilik
/// membuat hunian tertaut, tagihan kontrak dan kewajiban deposit dalam satu
/// transaksi. Diadaptasi dari `PengajuanDao.checkIn` pada
/// `referensi/koswata/flutter_app/lib/database/pengajuan_dao.dart`.
class CheckIn {
  CheckIn._();

  /// Check-in hanya pada atau sesudah tanggal mulai dan sebelum akhir sewa,
  /// untuk reservasi yang belum check-in, ketika kamar benar-benar kosong dan
  /// akun pencari belum terhubung ke hunian aktif. Ketersediaan periode tetap
  /// diperiksa ulang lewat R5 di DAO.
  static String? cek(
    Pengajuan item, {
    required String today,
    required bool akunPunyaHunianAktif,
  }) {
    if (!item.isReserved) return 'Reservasi tidak tersedia untuk check-in.';
    if (today.compareTo(item.rencanaMasuk) < 0) {
      return 'Check-in baru tersedia pada tanggal mulai sewa.';
    }
    if (today.compareTo(item.akhirSewa) >= 0) {
      return 'Periode sewa sudah berakhir. Batalkan reservasi dan ajukan '
          'periode baru.';
    }
    if (item.kamarTerisi) return 'Kamar sudah ditempati.';
    if (akunPunyaHunianAktif) return 'Akun sudah terhubung ke hunian aktif.';
    return null;
  }

  /// Baris `penghuni` baru (tabel R4). Tanggal masuk = hari check-in aktual;
  /// kontrak, harga dan deposit memakai snapshot pengajuan.
  static Map<String, Object?> barisPenghuni(
    Pengajuan item, {
    required String today,
  }) => {
    'kamar_id': item.kamarId,
    'user_id': item.userId,
    'nama': item.nama,
    'no_hp': item.noHp,
    'asal': item.asal,
    'tanggal_masuk': today,
    'akhir_sewa': item.akhirSewa,
    'harga_sewa': item.harga,
    'kontrak_mulai': item.rencanaMasuk,
    ...DepositRecord.kolomCheckIn(item.snapshot),
  };

  /// Tagihan awal mengikuti periode kontrak, termasuk bila check-in
  /// terlambat dari tanggal mulai.
  static List<PeriodeTagihan> tagihanAwal(
    Pengajuan item,
    KalenderSewa kalender,
  ) => JadwalTagihan.kontrak(
    kalender,
    mulai: item.rencanaMasuk,
    durasi: item.durasiBulan,
    harga: item.harga,
    kamarNomor: item.kamarNomor,
  );
}

/// Pembatalan reservasi oleh pemilik dan pencatatan tidak datang (B2).
///
/// Pembatalan/no-show hanya sebelum check-in, menyimpan alasan dan melepas
/// periode (R5 hanya menghitung reservasi `diterima` tanpa penghuni). Tidak
/// ada denda, transfer atau refund otomatis.
class Pembatalan {
  Pembatalan._();

  /// Pemilik membatalkan reservasi atau mencatat tidak datang. Tidak datang
  /// baru dapat dicatat mulai tanggal masuk yang disepakati.
  static String? cekOlehPemilik(
    Pengajuan item, {
    required String alasan,
    required bool tidakDatang,
    required String today,
  }) {
    final alasanError = AlasanPengajuan.validateBatal(alasan);
    if (alasanError != null) return alasanError;
    if (!item.isReserved) {
      return 'Hanya reservasi sebelum check-in yang dapat dibatalkan.';
    }
    if (tidakDatang && today.compareTo(item.rencanaMasuk) < 0) {
      return 'Tidak datang baru bisa dicatat mulai tanggal masuk yang '
          'disepakati.';
    }
    return null;
  }

  /// Nilai kolom `pengajuan` untuk pembatalan oleh pencari maupun pemilik.
  static Map<String, Object?> baris({
    required String alasan,
    required String today,
    bool tidakDatang = false,
  }) => {
    'status': PengajuanStatus.dibatalkan,
    'diputuskan_pada': today,
    'alasan_batal': alasan.trim(),
    'tidak_datang': tidakDatang ? 1 : 0,
  };
}
