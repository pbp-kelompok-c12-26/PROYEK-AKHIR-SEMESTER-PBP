import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../onboarding_style.dart';

/// Panel hologram di langkah Welcome (.home-holo-panel.home-welcome__art):
/// gradien yang bergeser pelan, kilau putih, Burhan si burung hantu, dan ikon melayang.
///
/// Semua animasi CSS memakai satu jam (detik berjalan):
/// - home-holo-shift 9s alternate, home-holo-sweep 6s
/// - home-float 6s / 7s (-2s) / 8s (-4s)
/// Kalau HP diatur "kurangi animasi", semuanya diam (prefers-reduced-motion).
class WelcomeArt extends StatefulWidget {
  const WelcomeArt({super.key});

  @override
  State<WelcomeArt> createState() => _WelcomeArtState();
}

class _WelcomeArtState extends State<WelcomeArt>
    with SingleTickerProviderStateMixin {
  // 504 detik = kelipatan semua durasi (6, 7, 8, 18), jadi animasi tetap mulus saat berulang.
  static const _cycleSeconds = 504;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _cycleSeconds),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock
        ..stop()
        ..value = 0;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Nilai 0 -> 1 -> 0 dengan ease-in-out, untuk keyframe "0%, 100% {a} 50% {b}".
  static double _pingPong(double seconds, double period, {double delay = 0}) {
    final phase = ((seconds + delay) % period) / period;
    final half = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return Curves.easeInOut.transform(half);
  }

  /// home-float: naik 10px lalu turun lagi.
  static Offset _float(double seconds, double period, {double delay = 0}) =>
      Offset(0, -10 * _pingPong(seconds, period, delay: delay));

  @override
  Widget build(BuildContext context) {
    final sm = Onb.isSm(context);
    final lg = Onb.isLg(context);
    // aspect-ratio: 5/4 (HP), 4/3 (sm), 5/4 (lg)
    final aspect = sm && !lg ? 4 / 3 : 5 / 4;

    return AspectRatio(
      aspectRatio: aspect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Onb.navy(0.55),
              offset: const Offset(0, 30),
              blurRadius: 60,
              spreadRadius: -30,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: LayoutBuilder(
            builder: (context, box) => AnimatedBuilder(
              animation: _clock,
              builder: (context, _) =>
                  _buildPanel(box.biggest, _clock.value * _cycleSeconds),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(Size size, double seconds) {
    // home-holo-shift: background-position 0% 30% -> 100% 70% (bolak-balik 9 detik)
    final shift = _pingPong(seconds, 18);
    final shiftX = -1 - 2.4 * shift;
    final shiftY = -1 - 2.4 * (0.3 + 0.4 * shift);
    // home-holo-sweep: kilau 120% -> -20% -> 120% (6 detik)
    final sweep = 1.2 - 1.4 * _pingPong(seconds, 6);
    final sweepX = -1 - 3 * sweep;

    return Stack(
      children: [
        // .home-holo-panel: linear-gradient(135deg, ...) dengan background-size 220%
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(shiftX, shiftY),
                end: Alignment(shiftX + 4.4, shiftY + 4.4),
                colors: const [
                  Color(0xFFAF3F5F),
                  Color(0xFFC65A86),
                  Color(0xFFC9A6E8),
                  Color(0xFF9FB4F0),
                  Color(0xFFD788B2),
                ],
                stops: const [0, 0.30, 0.58, 0.80, 1],
              ),
            ),
          ),
        ),
        // digital_wardrobe/partials/holo_bg.html
        const Positioned.fill(child: HoloBackground()),
        // .home-holo-shine: kilau putih miring yang menyapu panel
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(sweepX, -1.45),
                  end: Alignment(sweepX + 5, 1.45),
                  colors: [
                    Colors.white.withValues(alpha: 0),
                    Colors.white.withValues(alpha: 0.35),
                    Colors.white.withValues(alpha: 0),
                  ],
                  stops: const [0.30, 0.45, 0.60],
                ),
              ),
            ),
          ),
        ),
        // .home-welcome__step
        Positioned(
          left: 24,
          top: 20,
          child: Text(
            '01 / 03',
            style: Onb.text(
              11,
              weight: FontWeight.w600,
              color: Onb.white(0.85),
              letterSpacing: 11 * 0.28,
            ),
          ),
        ),
        // .home-welcome__spark-1 (home-float-b) & spark-2 (home-float-c)
        Positioned(
          right: size.width * 0.10,
          top: size.height * 0.14,
          child: Transform.translate(
            offset: _float(seconds, 7, delay: 2),
            child: Text(
              '✦',
              style: Onb.text(24, color: Onb.white(0.9), height: 32 / 24),
            ),
          ),
        ),
        Positioned(
          left: size.width * 0.08,
          bottom: size.height * 0.12,
          child: Transform.translate(
            offset: _float(seconds, 8, delay: 4),
            child: Text(
              '✦',
              style: Onb.text(20, color: Onb.white(0.8), height: 28 / 20),
            ),
          ),
        ),
        // .home-welcome__stage: halo + Burhan (home-float-a)
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, stage) {
                final width = stage.maxWidth;
                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    _Halo(size: width * 0.62),
                    Transform.translate(
                      offset: _float(seconds, 6),
                      child: OverflowBox(
                        maxWidth: width * 1.18,
                        maxHeight: double.infinity,
                        child: _BurhanImage(width: width * 1.18),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        // .home-welcome__tag (home-float-b)
        Positioned(
          right: 24,
          bottom: 24,
          child: Transform.translate(
            offset: _float(seconds, 7, delay: 2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Onb.white(0.9),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    offset: const Offset(0, 1),
                    blurRadius: 3,
                  ),
                ],
              ),
              child: Text(
                '♥ Pre-loved, still lovely',
                style: Onb.text(
                  11,
                  weight: FontWeight.w700,
                  color: WdColors.berry,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// .home-welcome__halo: lingkaran putih buram di belakang Burhan.
class _Halo extends StatelessWidget {
  const _Halo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Onb.white(0.45),
        ),
      ),
    );
  }
}

/// .home-welcome__img dengan filter: drop-shadow(0 18px 24px navy/.25).
class _BurhanImage extends StatelessWidget {
  const _BurhanImage({required this.width});

  final double width;

  static const _asset = 'assets/images/burhan_onboarding.png';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      _asset,
      width: width,
      fit: BoxFit.contain,
      semanticLabel: 'Burhan si burung hantu merapikan lemari pakaian',
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Bayangan: salinan gambar berwarna navy yang digeser & dibuat buram.
        Transform.translate(
          offset: const Offset(0, 18),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(Onb.navy(0.25), BlendMode.srcIn),
              child: ExcludeSemantics(
                child: Image.asset(_asset, width: width, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        image,
      ],
    );
  }
}
