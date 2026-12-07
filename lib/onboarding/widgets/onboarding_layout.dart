import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../onboarding_style.dart';
import '../../theme/pink_theme.dart';

/// Ikon garis dari template website (stroke="currentColor").
class OnbIcon extends StatelessWidget {
  const OnbIcon(
    this.paths, {
    this.size = 16,
    this.color,
    this.stroke = 2.4,
    super.key,
  });

  /// Isi elemen `svg` (path/circle) dengan viewBox 0 0 24 24.
  final String paths;
  final double size;
  final Color? color;
  final double stroke;

  static const arrowRight = '<path d="M5 12h14M13 6l6 6-6 6"/>';
  static const arrowLeft = '<path d="M19 12H5M11 6l-6 6 6 6"/>';
  static const check = '<path d="m5 12 5 5L20 7"/>';
  static const camera =
      '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>';

  @override
  Widget build(BuildContext context) {
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#000" stroke-width="$stroke" stroke-linecap="round" '
        'stroke-linejoin="round">$paths</svg>';
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(
        color ?? IconTheme.of(context).color ?? WdColors.navy,
        BlendMode.srcIn,
      ),
    );
  }
}

/// Lingkaran cahaya buram (filter: blur(64px)).
class OnbGlow extends StatelessWidget {
  const OnbGlow({
    required this.size,
    required this.color,
    this.blur = 64,
    super.key,
  });

  final double size;
  final Color color;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// body.home-onb: latar cream dengan tiga cahaya yang diam di tempat (.home-onb__glows).
class OnbBackground extends StatelessWidget {
  const OnbBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ColoredBox(
      color: context.sw.page(WdColors.cream),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    const Positioned(
                      left: -128,
                      top: -160,
                      child: OnbGlow(size: 480, color: Color(0x80E6C4F9)),
                    ),
                    const Positioned(
                      right: -96,
                      bottom: -192,
                      child: OnbGlow(size: 520, color: Color(0x599FB4F0)),
                    ),
                    Positioned(
                      right: size.width * 0.25,
                      top: size.height / 3,
                      child: const OnbGlow(size: 288, color: Color(0x40D788B2)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Logo Swapdrobe (home/partials/brand_logo.html dengan size='sm').
class OnbLogo extends StatelessWidget {
  const OnbLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Swapdrobe',
      child: SvgPicture.asset(
        'assets/images/swapdrobe_logo.svg',
        height: Onb.isSm(context) ? 36 : 28,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Batang progres langkah (.home-progress--current / --done / --next).
class OnbProgress extends StatelessWidget {
  const OnbProgress({required this.step, this.total = 3, super.key});

  /// Langkah yang sedang aktif, mulai dari 1.
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Langkah $step dari $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var s = 1; s <= total; s++) ...[
            if (s > 1) const SizedBox(width: 8),
            Container(
              width: s == step ? 40 : 20,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: s == step ? Onb.progressGradient : null,
                color: s == step ? null : Onb.navy(s < step ? 0.4 : 0.15),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// .home-onb__header: logo, progres (langkah 2 & 3, mulai layar sm), tombol Lewati.
class OnbHeader extends StatelessWidget {
  const OnbHeader({required this.onSkip, this.step, super.key});

  final VoidCallback? onSkip;

  /// Langkah untuk progres di tengah header; null di langkah Welcome.
  final int? step;

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(sm ? 32 : 20, 24, sm ? 32 : 20, 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const OnbLogo(),
              _SkipButton(onPressed: onSkip),
            ],
          ),
          // .home-onb-progress: display none di HP, flex mulai sm
          if (step != null && sm) OnbProgress(step: step!),
        ],
      ),
    );
  }
}

/// .home-onb__skip: "Lewati ›"
class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OnbFrostedPill(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      background: Onb.white(0.7),
      border: Onb.navy(0.1),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Lewati', style: Onb.text(14, weight: FontWeight.w600)),
          const SizedBox(width: 4),
          Text('›', style: Onb.text(14, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Pil putih transparan dengan backdrop-filter: blur(8px)
/// (tombol Lewati, Kembali, dan poin Welcome).
class OnbFrostedPill extends StatelessWidget {
  const OnbFrostedPill({
    required this.child,
    required this.height,
    required this.padding,
    required this.background,
    required this.border,
    this.onPressed,
    super.key,
  });

  final Widget child;
  final double height;
  final EdgeInsets padding;
  final Color background;
  final Color border;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
      side: BorderSide(color: border),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Material(
          color: background,
          shape: shape,
          child: InkWell(
            onTap: onPressed,
            customBorder: shape,
            // :hover -> background putih penuh
            highlightColor: Colors.white,
            splashFactory: NoSplash.splashFactory,
            child: Container(
              height: height,
              padding: padding,
              // widthFactor: 1 -> lebar pil mengikuti isinya (inline-flex)
              child: Align(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// .home-holo-text: teks bergradien Holo Berry.
class HoloText extends StatelessWidget {
  const HoloText(this.text, {required this.style, this.textAlign, super.key});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: Onb.holoTextGradient.createShader,
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}

/// Judul dengan sebagian kata bergradien, mis. "Set Up [Profil Kamu]".
class OnbTitle extends StatelessWidget {
  const OnbTitle({
    required this.title,
    required this.highlight,
    required this.style,
    this.textAlign = TextAlign.center,
    super.key,
  });

  final String title;
  final String highlight;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$title '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: HoloText(highlight, style: style, textAlign: textAlign),
          ),
        ],
      ),
      style: style,
      textAlign: textAlign,
    );
  }
}

/// home/partials/onboarding_heading.html
class OnbHeading extends StatelessWidget {
  const OnbHeading({
    required this.eyebrow,
    required this.title,
    required this.highlight,
    required this.subtitle,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String highlight;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    return Column(
      children: [
        Text(eyebrow, style: Onb.eyebrow(context), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        OnbTitle(
          title: title,
          highlight: highlight,
          style: Onb.text(
            sm ? 36 : 30,
            weight: FontWeight.w800,
            height: sm ? 40 / 36 : 36 / 30,
            letterSpacing: (sm ? 36 : 30) * -0.025,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Onb.text(
            sm ? 16 : 14,
            color: WdColors.slate,
            height: sm ? 24 / 16 : 20 / 14,
          ),
        ),
      ],
    );
  }
}

/// .home-onb-card: kartu putih tempat form.
class OnbCard extends StatelessWidget {
  const OnbCard({required this.children, required this.spacing, super.key});

  final List<Widget> children;

  /// Jarak antar bagian (.home-onb-card--profile 1.75rem, --sizes 2rem).
  final double spacing;

  @override
  Widget build(BuildContext context) {
    // box-shadow: 0 20px 50px -30px navy/.45 (+ garis tipis navy/.05)
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Onb.navy(0.45),
            offset: const Offset(0, 20),
            blurRadius: 50,
            spreadRadius: -30,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(Onb.isSm(context) ? 32 : 20),
            decoration: BoxDecoration(
              color: Onb.white(0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Onb.navy(0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) SizedBox(height: spacing),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// .home-onb-label / .home-onb-legend + .home-onb-hint
class OnbFieldHeader extends StatelessWidget {
  const OnbFieldHeader({
    required this.label,
    this.note,
    this.hint,
    this.chips = false,
    super.key,
  });

  final String label;

  /// .home-onb-legend__note, mis. "(standar EU)".
  final String? note;
  final String? hint;

  /// .home-onb-hint--chips: jarak bawah lebih besar sebelum chip.
  final bool chips;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (note != null)
                TextSpan(
                  text: ' $note',
                  style: Onb.text(
                    14,
                    weight: FontWeight.w500,
                    color: WdColors.slate,
                  ),
                ),
            ],
          ),
          style: Onb.text(14, weight: FontWeight.w700, height: 20 / 14),
        ),
        if (hint != null)
          Padding(
            padding: EdgeInsets.only(bottom: chips ? 12 : 8),
            child: Text(
              hint!,
              style: Onb.text(12, color: WdColors.slate, height: 16 / 12),
            ),
          ),
      ],
    );
  }
}

/// .home-onb-error: pesan error dari server di bawah field.
class OnbError extends StatelessWidget {
  const OnbError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message!,
        style: Onb.text(
          12,
          weight: FontWeight.w600,
          color: WdColors.berry,
          height: 16 / 12,
        ),
      ),
    );
  }
}
