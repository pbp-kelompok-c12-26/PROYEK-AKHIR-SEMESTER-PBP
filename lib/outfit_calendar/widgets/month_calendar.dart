import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../models/outfit_schedule.dart';
import '../../theme/pink_theme.dart';

/// Kotak kalender bulanan, meniru `.cal-month` di `outfit_calendar/index.html`.
///
/// - Tanggal yang punya jadwal: kotak gradasi (atau kolase foto pakaian)
///   dengan nama outfit di bawah.
/// - Tanggal kosong: kotak bergaris; diketuk untuk membuat jadwal.
/// - Tanggal di luar bulan ini ikut tampil dengan warna pudar.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.schedulesByDate,
    required this.thumbsFor,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onTapSchedule,
    required this.onTapEmpty,
  });

  /// Bulan yang ditampilkan (tanggal 1).
  final DateTime month;

  /// Kunci: "YYYY-MM-DD" (lihat [toApiDate]).
  final Map<String, OutfitSchedule> schedulesByDate;

  /// URL foto pakaian (maks. 4) untuk kolase di kotak tanggal.
  final List<String> Function(OutfitSchedule schedule) thumbsFor;

  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<OutfitSchedule> onTapSchedule;
  final ValueChanged<DateTime> onTapEmpty;

  /// Semua tanggal yang tampil: dari Senin sebelum tanggal 1 sampai Minggu
  /// sesudah tanggal terakhir (sama dengan `monthdatescalendar` di views.py).
  List<DateTime> _visibleDates() {
    final leading = DateTime(month.year, month.month, 1).weekday - 1;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final total = ((leading + daysInMonth + 6) ~/ 7) * 7;
    return [
      for (var i = 0; i < total; i++)
        DateTime(month.year, month.month, 1 - leading + i),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    final gap = sm ? 8.0 : 4.0;
    final today = DateUtils.dateOnly(DateTime.now());
    final dates = _visibleDates();

    return Container(
      padding: EdgeInsets.all(sm ? 20 : 16),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // .cal-month__head
          Row(
            children: [
              _NavButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Bulan sebelumnya',
                onTap: onPrev,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${monthNames[month.month - 1]} ${month.year}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 28 / 18,
                        fontWeight: FontWeight.w800,
                        color: WdColors.navy,
                      ),
                    ),
                    InkWell(
                      onTap: onToday,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          'Hari ini',
                          style: TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: WdColors.plum,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _NavButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Bulan berikutnya',
                onTap: onNext,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // .cal-weekdays
          Row(
            children: [
              for (final name in weekdayShortNames)
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: sm ? 12 : 11,
                      fontWeight: FontWeight.w700,
                      color: WdColors.slate,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),

          // .cal-grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dates.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: gap,
              crossAxisSpacing: gap,
              mainAxisExtent: sm ? 92 : 64,
            ),
            itemBuilder: (context, index) {
              final date = dates[index];
              final schedule = schedulesByDate[toApiDate(date)];
              return _DayCell(
                date: date,
                inMonth: date.month == month.month,
                isToday: DateUtils.isSameDay(date, today),
                schedule: schedule,
                thumbs: schedule == null ? const [] : thumbsFor(schedule),
                sm: sm,
                onTap: () => schedule == null
                    ? onTapEmpty(date)
                    : onTapSchedule(schedule),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Tombol bulat ‹ › (.cal-month__nav).
class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: WdColors.navyAlpha(0.15))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, color: WdColors.navy, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Satu kotak tanggal (.cal-day).
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.schedule,
    required this.thumbs,
    required this.sm,
    required this.onTap,
  });

  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final OutfitSchedule? schedule;
  final List<String> thumbs;
  final bool sm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheduled = schedule != null;
    final radius = BorderRadius.circular(12);

    final label = Padding(
      padding: EdgeInsets.all(sm ? 8 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w700,
              color: scheduled
                  ? WdColors.white
                  : (isToday ? WdColors.berry : WdColors.navy),
            ),
          ),
          const Spacer(),
          if (scheduled)
            Text(
              schedule!.displayName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: sm ? 12 : 10,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: WdColors.white,
              ),
            ),
        ],
      ),
    );

    final BoxDecoration decoration;
    if (scheduled) {
      // .cal-day--scheduled (+ .is-today: cincin putih lalu navy)
      decoration = BoxDecoration(
        gradient: WdGradients.hero,
        borderRadius: radius,
        boxShadow: isToday
            ? const [
                BoxShadow(color: WdColors.navy, spreadRadius: 3),
                BoxShadow(color: WdColors.white, spreadRadius: 1),
              ]
            : null,
      );
    } else {
      // .cal-day--empty (+ .is-today: cincin berry)
      decoration = BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: radius,
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.1))),
        boxShadow: isToday
            ? const [BoxShadow(color: WdColors.berry, spreadRadius: 2)]
            : null,
      );
    }

    Widget cell = DecoratedBox(
      decoration: decoration,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (scheduled && thumbs.isNotEmpty) ...[
              _Thumbs(thumbs),
              // .cal-day__shade: gelap di bawah supaya nama outfit terbaca
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      WdColors.navyAlpha(0.85),
                      WdColors.navyAlpha(0.1),
                      WdColors.navyAlpha(0.3),
                    ],
                  ),
                ),
              ),
            ],
            label,
          ],
        ),
      ),
    );

    if (!inMonth) cell = Opacity(opacity: 0.4, child: cell);

    return Semantics(
      button: true,
      label: scheduled
          ? '${formatLongDate(date)}, ${schedule!.displayName}'
          : '${formatLongDate(date)}, belum ada jadwal',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: cell,
        ),
      ),
    );
  }
}

/// Kolase 1-4 foto pakaian (.cal-day__thumbs--N).
class _Thumbs extends StatelessWidget {
  const _Thumbs(this.urls);

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    Widget img(int i) => Expanded(child: WardrobeImage(url: urls[i]));
    const gapH = SizedBox(width: 1);
    const gapV = SizedBox(height: 1);

    final Widget child;
    switch (urls.length) {
      case 1:
        child = WardrobeImage(url: urls[0]);
      case 2:
        child = Row(children: [img(0), gapH, img(1)]);
      case 3:
        // Foto pertama memanjang 2 baris di kiri.
        child = Row(
          children: [
            img(0),
            gapH,
            Expanded(child: Column(children: [img(1), gapV, img(2)])),
          ],
        );
      default:
        child = Column(
          children: [
            Expanded(child: Row(children: [img(0), gapH, img(1)])),
            gapV,
            Expanded(child: Row(children: [img(2), gapH, img(3)])),
          ],
        );
    }
    return ColoredBox(color: WdColors.white, child: child);
  }
}
