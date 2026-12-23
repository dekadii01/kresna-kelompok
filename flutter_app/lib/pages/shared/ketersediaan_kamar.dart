import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../database/availability.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

/// Penjelasan ketersediaan satu kamar menurut jadwal (R5).
///
/// Dipasang R3 pada detail/daftar kamar pemilik dan dapat dipakai A4.
/// Data dari `Availability.holds`; widget hanya menampilkan, tidak
/// menghitung status sendiri.
class KetersediaanKamar extends StatelessWidget {
  const KetersediaanKamar({super.key, required this.holds});
  final List<RoomHold> holds;

  @override
  Widget build(BuildContext context) {
    final lines = describeHolds(holds);
    return Semantics(
      container: true,
      label: 'Ketersediaan kamar',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Ketersediaan', style: T.label())),
                StatusBadge(
                  label: roomStatusLabel(holds),
                  strong: holds.isEmpty,
                  icon: holds.isEmpty ? 'check' : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(line, style: T.body()),
              ),
          ],
        ),
      ),
    );
  }
}

/// Label status konsisten dengan `Kamar.statusLabel`.
String roomStatusLabel(List<RoomHold> holds) {
  if (holds.any((h) => h.isResident)) return 'Terisi';
  if (holds.isNotEmpty) return 'Direservasi';
  return 'Kosong';
}

/// Kalimat penjelasan berbahasa Indonesia; tanggal selesai eksklusif
/// ditampilkan sebagai tanggal check-out.
List<String> describeHolds(List<RoomHold> holds) {
  if (holds.isEmpty) {
    return const [
      'Kosong dan belum ada reservasi. Dapat diajukan untuk periode mana pun.',
    ];
  }
  return [
    for (final h in holds)
      if (h.isResident)
        h.openEnded
            ? 'Ditempati ${h.nama} sejak ${Fmt.date(h.mulai)}'
                  '${h.akhirKontrak == null ? '' : ', kontrak sampai ${Fmt.date(h.akhirKontrak)}'}. '
                  'Belum ada rencana keluar disetujui, jadi belum dapat dipesan '
                  'untuk periode berikutnya.'
            : 'Ditempati ${h.nama} sampai rencana keluar ${Fmt.date(h.selesai)}. '
                  'Dapat dipesan mulai tanggal itu; check-in tetap menunggu '
                  'check-out aktual.'
      else
        'Direservasi ${h.nama}: ${Fmt.date(h.mulai)} s.d. check-out '
            '${h.selesai == null ? '-' : Fmt.date(h.selesai)}.',
  ];
}
