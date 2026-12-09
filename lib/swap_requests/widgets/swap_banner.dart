import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../logic/swap_request_logic.dart';
import 'swap_parts.dart';
import '../../theme/pink_theme.dart';

/// Banner hologram halaman Permintaan Swap
/// (digital_wardrobe/partials/holo_banner.html dengan summary_rows).
class SwapHoloBanner extends StatelessWidget {
  const SwapHoloBanner({
    required this.summary,
    required this.onExplore,
    super.key,
  });

  final List<SummaryRow> summary;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    return Container(
      width: double.infinity,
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
            // Lebih rapat di HP supaya banner tidak memanjang.
            padding: EdgeInsets.symmetric(
              horizontal: sm ? 24 : 20,
              vertical: sm ? 28 : 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PERMINTAAN SWAP', style: WdText.eyebrow),
                const SizedBox(height: 4),
                Text(
                  'Kelola Pertukaranmu',
                  style: sm
                      ? WdText.heroTitle
                      : WdText.heroTitle.copyWith(
                          fontSize: 22,
                          height: 28 / 22,
                        ),
                ),
                SizedBox(height: sm ? 8 : 6),
                Text(
                  'Pantau permintaan swap masuk dan pengajuanmu di satu tempat.',
                  style: WdText.heroTagline.copyWith(
                    fontSize: sm ? null : 13,
                    height: sm ? null : 18 / 13,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                SizedBox(height: sm ? 16 : 12),
                Wrap(
                  spacing: sm ? 12 : 8,
                  runSpacing: sm ? 12 : 8,
                  children: [for (final row in summary) _SummaryChip(row)],
                ),
                SizedBox(height: sm ? 20 : 14),
                _WhiteButton(label: '→ Jelajahi pakaian', onTap: onExplore),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// .sw-holo-summary: "2 Masuk aktif : [1 Pending] [1 Awaiting exchange]"
class _SummaryChip extends StatelessWidget {
  const _SummaryChip(this.row);

  final SummaryRow row;

  @override
  Widget build(BuildContext context) {
    final base = WdText.small.copyWith(color: WdColors.navy);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(SrColors.border)),
        boxShadow: [
          BoxShadow(
            color: WdColors.navyAlpha(0.5),
            offset: const Offset(0, 8),
            blurRadius: 18,
            spreadRadius: -14,
          ),
        ],
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${row.total}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const TextSpan(text: ' '),
                TextSpan(
                  text: row.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: base,
          ),
          _SummaryPill(
            count: row.pending,
            text: 'Pending',
            background: SrColors.pendingBg,
            foreground: SrColors.pendingFg,
          ),
          _SummaryPill(
            count: row.awaiting,
            text: 'Awaiting exchange',
            background: SrColors.awaitingBg,
            foreground: SrColors.awaitingFg,
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.count,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final int count;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final style = WdText.small.copyWith(color: foreground);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: style.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(text, style: style.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// .sw-holo-banner__button: tombol putih bulat.
class _WhiteButton extends StatelessWidget {
  const _WhiteButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: context.sw.surface(WdColors.white),
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: WdColors.navyAlpha(0.45),
                offset: const Offset(0, 6),
                blurRadius: 16,
                spreadRadius: -6,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: WdText.button.copyWith(
                  color: WdColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
