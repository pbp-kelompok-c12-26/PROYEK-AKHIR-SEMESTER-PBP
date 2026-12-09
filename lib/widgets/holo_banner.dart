import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import '../digital_wardrobe/widgets/holo.dart';
import '../theme/pink_theme.dart';

/// Banner hologram judul halaman (digital_wardrobe/partials/holo_banner.html,
/// .sw-holo-banner): eyebrow, judul, subjudul, dan tombol putih berbentuk pil.
class HoloBanner extends StatelessWidget {
  const HoloBanner({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onButton,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: WdText.eyebrow.copyWith(fontSize: sm ? 12 : 11)),
        const SizedBox(height: 4),
        Text(
          title,
          style: WdText.heroTitle.copyWith(
            fontSize: sm ? 36 : 22,
            height: sm ? 40 / 36 : 28 / 22,
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          SizedBox(height: sm ? 8 : 6),
          Text(
            subtitle,
            style: WdText.heroTagline.copyWith(
              fontSize: sm ? 16 : 13,
              height: sm ? 24 / 16 : 18 / 13,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ],
    );

    final Widget? button = buttonLabel == null
        ? null
        : FilledButton(
            onPressed: onButton,
            style: FilledButton.styleFrom(
              backgroundColor: context.sw.surface(WdColors.white),
              foregroundColor: WdColors.navy,
              minimumSize: Size(0, sm ? 44 : 40),
              padding: EdgeInsets.symmetric(horizontal: sm ? 20 : 18),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(buttonLabel!, textAlign: TextAlign.center),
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
              horizontal: sm ? 32 : 20,
              vertical: sm ? 32 : 20,
            ),
            child: sm && button != null
                ? Row(
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: 20),
                      button,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      text,
                      if (button != null) ...[
                        const SizedBox(height: 14),
                        button,
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
