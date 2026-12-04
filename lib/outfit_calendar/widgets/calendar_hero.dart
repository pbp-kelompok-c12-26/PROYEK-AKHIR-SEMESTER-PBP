import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';

/// Banner judul hologram "PLANNER · Kalender Outfit", meniru
/// `digital_wardrobe/partials/holo_banner.html` (.sw-holo-banner).
class CalendarHero extends StatelessWidget {
  const CalendarHero({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PLANNER', style: WdText.eyebrow.copyWith(fontSize: sm ? 12 : 11)),
        const SizedBox(height: 4),
        Text(
          'Kalender Outfit',
          style: WdText.heroTitle.copyWith(
            fontSize: sm ? 36 : 24,
            height: sm ? 40 / 36 : 32 / 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Rencanakan outfit harianmu dari koleksi Digital Wardrobe.',
          style: WdText.heroTagline.copyWith(
            fontSize: sm ? 16 : 14,
            height: sm ? 24 / 16 : 20 / 14,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );

    // .sw-holo-banner__button: tombol putih berbentuk pil
    final button = FilledButton(
      onPressed: onAdd,
      style: FilledButton.styleFrom(
        backgroundColor: WdColors.white,
        foregroundColor: WdColors.navy,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: const Text('+ Jadwalkan Outfit'),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: WdGradients.hero,
        borderRadius: BorderRadius.circular(24),
        boxShadow: WdShadows.hero,
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: HoloBackground()),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sm ? 32 : 24,
              vertical: sm ? 32 : 28,
            ),
            child: sm
                ? Row(
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: 20),
                      button,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [text, const SizedBox(height: 20), button],
                  ),
          ),
        ],
      ),
    );
  }
}
