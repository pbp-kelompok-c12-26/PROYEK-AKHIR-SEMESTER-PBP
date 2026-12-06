import 'package:flutter/material.dart';

import '../../widgets/holo_banner.dart';

/// Banner judul hologram "PLANNER · Kalender Outfit" (holo_banner.html).
class CalendarHero extends StatelessWidget {
  const CalendarHero({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return HoloBanner(
      eyebrow: 'PLANNER',
      title: 'Kalender Outfit',
      subtitle: 'Rencanakan outfit harianmu dari koleksi Digital Wardrobe.',
      buttonLabel: '+ Jadwalkan Outfit',
      onButton: onAdd,
    );
  }
}
