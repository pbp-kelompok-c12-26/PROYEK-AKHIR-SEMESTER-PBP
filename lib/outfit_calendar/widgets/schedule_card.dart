import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../models/outfit_schedule.dart';
import '../../theme/pink_theme.dart';

/// Kotak "Jadwal Mendatang" (.cal-upcoming di website).
class UpcomingSchedulesCard extends StatelessWidget {
  const UpcomingSchedulesCard({
    super.key,
    required this.schedules,
    required this.onTap,
  });

  final List<OutfitSchedule> schedules;
  final ValueChanged<OutfitSchedule> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Jadwal Mendatang',
            style: TextStyle(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w800,
              color: WdColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          if (schedules.isEmpty)
            const Text(
              'Belum ada jadwal. Klik tanggal di kalender untuk menjadwalkan '
              'outfit.',
              style: WdText.body,
            )
          else
            for (var i = 0; i < schedules.length; i++) ...[
              if (i > 0) Divider(height: 1, color: WdColors.navyAlpha(0.1)),
              _UpcomingItem(
                schedule: schedules[i],
                onTap: () => onTap(schedules[i]),
              ),
            ],
        ],
      ),
    );
  }
}

/// Satu baris jadwal (.cal-upcoming__item).
class _UpcomingItem extends StatelessWidget {
  const _UpcomingItem({required this.schedule, required this.onTap});

  final OutfitSchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      hoverColor: WdColors.cream,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formatLongDate(schedule.date),
              style: const TextStyle(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w600,
                color: WdColors.plum,
              ),
            ),
            Text(
              schedule.displayName,
              style: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w700,
                color: WdColors.navy,
              ),
            ),
            if (schedule.note.isNotEmpty)
              Text(schedule.note, style: WdText.small),
          ],
        ),
      ),
    );
  }
}
