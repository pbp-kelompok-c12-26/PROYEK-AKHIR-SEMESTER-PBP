import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../logic/swap_request_logic.dart';
import '../models/swap_request.dart';
import '../swap_request_routes.dart';
import '../widgets/swap_parts.dart';
import 'swap_request_detail_screen.dart';
import '../../theme/pink_theme.dart';

/// "Request kamu sudah terkirim!" (templates/swap_requests/sent.html),
/// lengkap dengan confetti sekali tampil seperti di website.
class SwapRequestSentScreen extends StatefulWidget {
  const SwapRequestSentScreen({required this.swap, super.key});

  final SwapRequest swap;

  @override
  State<SwapRequestSentScreen> createState() => _SwapRequestSentScreenState();
}

class _SwapRequestSentScreenState extends State<SwapRequestSentScreen>
    with SingleTickerProviderStateMixin {
  // Confetti 1,45 detik (elapsed < 1450 di sent.html).
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  );
  final _pieces = List.generate(64, (_) => _Piece.random());

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Confetti hanya sekali, dan tidak tampil kalau animasi dimatikan
    // (prefers-reduced-motion di website).
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _confetti.forward();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _openDetail() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WardrobeTheme(
          child: SwapRequestDetailScreen(swapId: widget.swap.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final swap = widget.swap;
    final owner = swap.owner;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 40, 16, 40),
                  decoration: BoxDecoration(
                    gradient: SrColors.sent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Request kamu sudah terkirim!',
                        textAlign: TextAlign.center,
                        style: WdText.pageTitle.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Sekarang giliran '),
                            TextSpan(
                              text: '@${owner.username}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: WdColors.plum,
                              ),
                            ),
                            const TextSpan(
                              text: ' melihat penawaran pakaian yang kamu ajukan.',
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: WdText.body.copyWith(
                          color: WdColors.navyAlpha(0.7),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _card(swap),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confetti,
                builder: (context, _) => _confetti.isAnimating
                    ? CustomPaint(
                        painter: _ConfettiPainter(_pieces, _confetti.value),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(SwapRequest swap) {
    final owner = swap.owner;
    return Container(
      constraints: const BoxConstraints(maxWidth: 576),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: WdColors.navyAlpha(0.45),
            offset: const Offset(0, 20),
            blurRadius: 50,
            spreadRadius: -20,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: WdColors.lilac,
                  shape: BoxShape.circle,
                  border: Border.all(color: WdColors.white, width: 2),
                ),
                child: const Icon(
                  Icons.send_outlined,
                  size: 22,
                  color: WdColors.plum,
                ),
              ),
              Transform.translate(
                offset: const Offset(-8, 0),
                child: SwapAvatar(party: owner, size: AvatarSize.xl),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwapStatusBadge(status: swap.status),
          const SizedBox(height: 12),
          Text(
            'Satu langkah menuju cerita baru',
            textAlign: TextAlign.center,
            style: WdText.title.copyWith(fontWeight: FontWeight.w800),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Permintaan ${swap.code} dikirim ke '),
                TextSpan(
                  text: '@${owner.username}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: WdColors.plum,
                  ),
                ),
                TextSpan(text: ' pada ${formatTanggal(swap.createdAt)}'),
              ],
            ),
            textAlign: TextAlign.center,
            style: WdText.small,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WdColors.berry.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TradeSide(
                    item: swap.offeredItem,
                    label: 'Kamu memberikan',
                    name: swap.offeredItemName,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SvgStrokeIcon(SvgStrokeIcon.swapArrows),
                ),
                Expanded(
                  child: _TradeSide(
                    item: swap.requestedItem,
                    label: 'Kamu dapatkan',
                    name: swap.requestedItemName,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              HoloButton(
                label: 'Lihat permintaan',
                round: true,
                onPressed: _openDetail,
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => SwapRequestNav.goToExplore(context),
                  borderRadius: BorderRadius.circular(999),
                  child: Ink(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: WdColors.navyAlpha(0.25)),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        'Kembali jelajahi',
                        style: WdText.button.copyWith(color: WdColors.navy),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Satu sisi pertukaran (.sr-trade__side).
class _TradeSide extends StatelessWidget {
  const _TradeSide({
    required this.item,
    required this.label,
    required this.name,
  });

  final SwapItem? item;
  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SwapThumb(item: item),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: WdText.tiny.copyWith(fontSize: 10)),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: WdColors.navy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Satu kertas confetti (parameter acak sama dengan sent.html).
class _Piece {
  _Piece({
    required this.vx,
    required this.vy,
    required this.gravity,
    required this.width,
    required this.height,
    required this.rotation,
    required this.spin,
    required this.color,
  });

  factory _Piece.random() {
    final random = math.Random();
    final angle = random.nextDouble() * math.pi * 2;
    final speed = 2.5 + random.nextDouble() * 6;
    return _Piece(
      vx: math.cos(angle) * speed,
      vy: math.sin(angle) * speed - 2,
      gravity: 0.14 + random.nextDouble() * 0.12,
      width: 5 + random.nextDouble() * 6,
      height: 7 + random.nextDouble() * 8,
      rotation: random.nextDouble() * math.pi,
      spin: (random.nextDouble() - 0.5) * 0.22,
      color: _palette[random.nextInt(_palette.length)],
    );
  }

  static const _palette = [
    Color(0xFFD5306D),
    Color(0xFFFF90B7),
    Color(0xFFC9A6E8),
    Color(0xFF9FB4F0),
    Color(0xFFFFD166),
    Color(0xFFAF3F5F),
  ];

  final double vx;
  final double vy;
  final double gravity;
  final double width;
  final double height;
  final double rotation;
  final double spin;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress);

  final List<_Piece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // ±60 fps: posisi = hasil simulasi per-frame di website.
    final frames = progress * 1450 / 16.67;
    final origin = Offset(size.width / 2, math.max(100, size.height * 0.38));
    final paint = Paint();
    for (final p in pieces) {
      // vx dikali 0.992 setiap frame -> deret geometri.
      final damping = math.pow(0.992, frames).toDouble();
      final x = origin.dx + p.vx * (1 - damping) / (1 - 0.992);
      final y =
          origin.dy + p.vy * frames + p.gravity * frames * (frames + 1) / 2;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + p.spin * frames);
      paint.color = p.color;
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.width, height: p.height),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
