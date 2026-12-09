import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';

/// Halaman pembuka beranimasi saat aplikasi dibuka (sekitar 2 detik).
///
/// Urutan animasi:
/// 1. Dua busur warna holo berputar mengelilingi pusat (circular fashion:
///    pakaian berpindah tangan), lalu berputar ke dalam dan menyatu.
/// 2. Kotak hologram logo terbentuk sambil berputar pelan ke posisi tegak.
/// 3. Gantungan baju di dalam logo tergambar garis demi garis, disusul kilau
///    cahaya yang menyapu kotak.
/// 4. Nama "SwapDrobe" muncul dengan wipe halus; logo naik sedikit supaya
///    komposisinya tetap di tengah.
///
/// Logo digambar ulang dari bentuk swapdrobe_logo.svg (warna & garis sama)
/// supaya tiap bagiannya bisa dianimasikan. Setelah selesai, [onFinished]
/// dipanggil dan AuthGate membuka halaman berikutnya.
class SwapDrobeSplash extends StatefulWidget {
  const SwapDrobeSplash({required this.onFinished, super.key});

  final VoidCallback onFinished;

  /// Durasi animasi; ditambah fade 300 ms ke halaman berikutnya = sekitar 2 detik.
  static const duration = Duration(milliseconds: 1700);

  @override
  State<SwapDrobeSplash> createState() => _SwapDrobeSplashState();
}

class _SwapDrobeSplashState extends State<SwapDrobeSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SwapDrobeSplash.duration,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenCompleteOrCancel(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pengaturan "kurangi animasi" di HP: langsung tampil tanpa animasi.
    if (MediaQuery.of(context).disableAnimations && !_controller.isCompleted) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'SwapDrobe',
      excludeSemantics: true,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final name = _SplashTimeline.name(t);
            return Transform.translate(
              // Logo mulai tepat di tengah layar, lalu naik saat nama muncul.
              offset: Offset(0, 30 * (1 - name)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: const Size.square(_SplashLogoPainter.canvas),
                    painter: _SplashLogoPainter(t),
                  ),
                  _SplashName(progress: name),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Jadwal tiap bagian animasi (0..1 dari durasi splash).
abstract final class _SplashTimeline {
  static double _segment(double t, double begin, double end, Curve curve) =>
      curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

  /// Putaran dua busur circular fashion.
  static double orbit(double t) => _segment(t, 0, 0.5, Curves.easeInOutCubic);

  /// Busur berputar ke dalam dan menyatu ke kotak logo.
  static double merge(double t) => _segment(t, 0.28, 0.5, Curves.easeInCubic);

  /// Kotak hologram terbentuk (scale + rotasi + fade).
  static double tile(double t) => _segment(t, 0.34, 0.62, Curves.easeOutBack);
  static double tileFade(double t) => _segment(t, 0.34, 0.46, Curves.easeOut);

  /// Riak lingkaran tipis saat busur menyatu ke logo.
  static double ripple(double t) => _segment(t, 0.46, 0.8, Curves.easeOutCubic);

  /// Garis gantungan baju: kait & badan bersamaan, lalu panah tukar.
  static double hook(double t) =>
      _segment(t, 0.46, 0.64, Curves.easeInOutCubic);
  static double body(double t) => _segment(t, 0.47, 0.7, Curves.easeInOutCubic);
  static double arrows(double t) => _segment(t, 0.64, 0.78, Curves.easeOut);

  /// Kilau cahaya menyapu kotak, berhenti di posisi kilau logo asli.
  static double shine(double t) => _segment(t, 0.62, 0.86, Curves.easeOutCubic);

  /// Nama aplikasi (dan logo naik ke posisi akhir).
  static double name(double t) => _segment(t, 0.62, 0.92, Curves.easeOutCubic);
}

/// Logo hologram + busur circular fashion, digambar sesuai waktu [t].
class _SplashLogoPainter extends CustomPainter {
  _SplashLogoPainter(this.t);

  final double t;

  /// Ukuran area gambar (busur mengorbit di luar kotak logo).
  static const canvas = 200.0;

  /// Sisi kotak logo.
  static const tileSize = 92.0;

  // Warna gradasi holo di swapdrobe_logo.svg (#hnbase).
  static const _holo = [
    Color(0xFFAF3F5F),
    Color(0xFFD788B2),
    Color(0xFFC9A6E8),
    Color(0xFF9FB4F0),
    Color(0xFFD788B2),
    Color(0xFFCA6D88),
  ];
  static const _holoStops = [0.0, 0.26, 0.44, 0.58, 0.76, 1.0];

  // Gantungan baju dalam koordinat SVG 64x64 (sudah termasuk translate 11.52
  // dan scale 0.64 dari logo asli).
  static final Path _hook = _hanger(
    (p) => p
      ..moveTo(27, 15)
      ..cubicTo(27, 8, 36, 6, 38, 12)
      ..cubicTo(40, 18, 32, 20, 32, 26)
      ..lineTo(32, 29),
  );
  static final Path _body = _hanger(
    (p) => p
      ..moveTo(32, 29)
      ..lineTo(58, 50)
      ..quadraticBezierTo(60, 52, 57, 52)
      ..lineTo(7, 52)
      ..quadraticBezierTo(4, 52, 6, 50)
      ..close(),
  );
  static final Path _bar = _hanger(
    (p) => p
      ..moveTo(24, 43)
      ..lineTo(40, 43),
  );
  static final Path _arrows = _hanger(
    (p) => p
      ..moveTo(27, 39)
      ..lineTo(22, 43)
      ..lineTo(27, 47)
      ..moveTo(37, 39)
      ..lineTo(42, 43)
      ..lineTo(37, 47),
  );

  static Path _hanger(void Function(Path) draw) {
    final path = Path();
    draw(path);
    return path.transform(
      (Matrix4.identity()
            ..translateByDouble(11.52, 11.52, 0, 1)
            ..scaleByDouble(0.64, 0.64, 1, 1))
          .storage,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    _paintOrbit(canvas, center);
    _paintRipple(canvas, center);
    _paintTile(canvas, center);
  }

  /// Dua busur holo yang mengorbit lalu menyatu ke kotak logo.
  void _paintOrbit(Canvas canvas, Offset center) {
    final merge = _SplashTimeline.merge(t);
    if (merge >= 1) return;
    final appear = _SplashTimeline._segment(t, 0, 0.14, Curves.easeOut);
    final opacity = appear * (1 - merge);
    if (opacity <= 0) return;

    final turn = _SplashTimeline.orbit(t);
    // Jari-jari menyusut dari orbit luar ke tepi kotak saat menyatu.
    final radius = lerpDouble(76, tileSize * 0.42, merge);
    final start = -math.pi / 2 + turn * math.pi * 2.25;
    // Busur memanjang saat mulai berputar, lalu memendek saat menyatu.
    final sweep = math.pi * 0.62 * (0.35 + 0.65 * appear) * (1 - merge);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final width = 3.2 * (1 - merge * 0.5);

    for (var i = 0; i < 2; i++) {
      final from = start + i * math.pi;
      final colors = i == 0
          ? const [Color(0x00AF3F5F), Color(0xFFAF3F5F)]
          : const [Color(0x009FB4F0), Color(0xFF8F86D6)];
      // Ujung butt: ekor transparan tidak meninggalkan titik; kepala busur
      // sudah ditutup "kancing" bulat.
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt
        ..strokeWidth = width
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.max(sweep, 0.001),
          colors: colors,
          transform: GradientRotation(from),
        ).createShader(rect);
      canvas.saveLayer(
        rect.inflate(8),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
      canvas.drawArc(rect, from, sweep, false, arc);
      // "Kancing" kecil di ujung busur, seperti benang yang menarik pakaian.
      final head = center + Offset.fromDirection(from + sweep, radius);
      canvas.drawCircle(
        head,
        width * 1.15 * (1 - merge),
        Paint()..color = colors.last,
      );
      canvas.restore();
    }
  }

  /// Satu riak lingkaran yang menyebar pelan dari logo lalu memudar.
  void _paintRipple(Canvas canvas, Offset center) {
    final ripple = _SplashTimeline.ripple(t);
    if (ripple <= 0 || ripple >= 1) return;
    canvas.drawCircle(
      center,
      lerpDouble(tileSize * 0.58, 90, ripple),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFFC9A6E8)
            .withValues(alpha: 0.55 * (1 - ripple)),
    );
  }

  /// Kotak hologram, gantungan baju, dan kilau cahaya.
  void _paintTile(Canvas canvas, Offset center) {
    final grow = _SplashTimeline.tile(t);
    final fade = _SplashTimeline.tileFade(t);
    if (fade <= 0) return;

    final k = tileSize / 64; // satuan SVG -> piksel
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: tileSize,
      height: tileSize,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(16.64 * k));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35 * (1 - grow)); // berputar pelan ke posisi tegak
    final scale = lerpDouble(0.45, 1, grow);
    canvas.scale(scale);
    canvas.saveLayer(
      rect.inflate(40),
      Paint()..color = Color.fromRGBO(0, 0, 0, fade),
    );

    // Bayangan berry lembut di bawah kotak.
    canvas.drawRRect(
      rrect.shift(Offset(0, tileSize * 0.12)).deflate(tileSize * 0.1),
      Paint()
        ..color = const Color(0x55AF3F5F)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // #hnbase: gradasi holo diagonal.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _holo,
          stops: _holoStops,
        ).createShader(rect),
    );

    // #hnshine: pita kilau; menyapu dari kiri atas lalu berhenti di posisi asli.
    final shift = (1 - _SplashTimeline.shine(t)) * -0.75;
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, -0.64),
          end: const Alignment(1, 0.64),
          colors: const [
            Color(0x00FFFFFF),
            Color(0x80FFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: [0.34 + shift, 0.47 + shift, 0.60 + shift],
        ).createShader(rect),
    );

    // #hnglow: cahaya putih di kiri atas.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.52, -0.64),
          radius: 0.42,
          colors: [Color(0xBFFFFFFF), Color(0x00FFFFFF)],
        ).createShader(rect),
    );

    // Garis tepi putih tipis.
    canvas.drawRRect(
      rrect.deflate(0.75 * k),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * k
        ..color = const Color(0xA6FFFFFF),
    );

    // Gantungan baju tergambar bertahap.
    canvas.translate(-tileSize / 2, -tileSize / 2);
    canvas.scale(k);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    _drawPartial(
      canvas,
      _hook,
      _SplashTimeline.hook(t),
      stroke..strokeWidth = 2.56,
    );
    _drawPartial(
      canvas,
      _body,
      _SplashTimeline.body(t),
      stroke..strokeWidth = 2.56,
    );
    final arrows = _SplashTimeline.arrows(t);
    _drawPartial(canvas, _bar, arrows, stroke..strokeWidth = 2.24);
    _drawPartial(canvas, _arrows, arrows, stroke..strokeWidth = 2.24);

    canvas.restore(); // saveLayer
    canvas.restore();
  }

  /// Gambar sebagian [path] (0..1 dari panjangnya), seperti garis yang ditarik.
  static void _drawPartial(
    Canvas canvas,
    Path path,
    double progress,
    Paint paint,
  ) {
    if (progress <= 0) return;
    if (progress >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(_SplashLogoPainter oldDelegate) => oldDelegate.t != t;
}

/// Nama "SwapDrobe": muncul dengan wipe kiri ke kanan, naik sedikit, dan
/// jarak hurufnya merapat ke ukuran akhir.
class _SplashName extends StatelessWidget {
  const _SplashName({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    // Wipe: tepi lembut bergerak dari kiri (-0,25) ke kanan (1).
    final edge = -0.25 + progress * 1.25;
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - progress)),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: const [Colors.white, Colors.transparent],
            stops: [edge.clamp(0.0, 1.0), (edge + 0.25).clamp(0.0, 1.0)],
          ).createShader(bounds),
          child: Text(
            'SwapDrobe',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 30,
              height: 36 / 30,
              fontWeight: FontWeight.w800,
              // Huruf merapat dari renggang ke tracking judul (-0.025em).
              letterSpacing: 30 * (0.12 - 0.145 * progress),
              color: WdColors.navy,
            ),
          ),
        ),
      ),
    );
  }
}
