import 'package:flutter/material.dart';

import '../outfit_calendar/screens/calendar_screen.dart';

/// Tab "Kalender" di AppShell. Isi modulnya ada di `lib/outfit_calendar/`.
class OutfitCalendarScreen extends StatelessWidget {
  const OutfitCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => const CalendarScreen();
}
