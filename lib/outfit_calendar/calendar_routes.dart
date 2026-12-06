import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import 'data/calendar_repository.dart';
import 'models/outfit_schedule.dart';
import 'screens/schedule_detail_screen.dart';
import 'screens/schedule_form_screen.dart';

/// Form jadwal sebagai pop-up (data-form-modal di website).
/// Mengembalikan jadwal yang tersimpan, atau null kalau dibatalkan.
Future<OutfitSchedule?> openScheduleForm(
  BuildContext context, {
  OutfitSchedule? existing,
  DateTime? date,
  CalendarRepository? repository,
}) {
  return Navigator.of(context).push<OutfitSchedule>(
    PageRouteBuilder<OutfitSchedule>(
      fullscreenDialog: true,
      opaque: false,
      barrierColor: WdColors.navyAlpha(0.4),
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, _, _) => WardrobeTheme(
        child: ScheduleFormScreen(
          existing: existing,
          initialDate: date,
          repository: repository,
        ),
      ),
      transitionsBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    ),
  );
}

/// Halaman detail jadwal. Mengembalikan tanggal jadwal kalau jadwalnya
/// dihapus (kalender lalu membuka bulan tanggal itu, seperti redirect web).
Future<DateTime?> openScheduleDetail(
  BuildContext context,
  int scheduleId, {
  CalendarRepository? repository,
}) {
  return Navigator.of(context).push<DateTime>(
    MaterialPageRoute<DateTime>(
      builder: (_) => WardrobeTheme(
        child: ScheduleDetailScreen(
          scheduleId: scheduleId,
          repository: repository,
        ),
      ),
    ),
  );
}
