import 'package:flutter/material.dart';

import '../wardrobe_theme.dart';
import 'holo.dart';
import '../../theme/pink_theme.dart';

/// Toast cyan di bawah layar (.wd-toast), dipakai untuk semua pesan sukses/gagal.
/// Pesan sama persis dengan pesan Django/JS di website. Tampil 4 detik.
void showWardrobeToast(BuildContext context, String message) {
  showWardrobeToastOn(ScaffoldMessenger.maybeOf(context), message);
}

/// Sama dengan [showWardrobeToast], untuk dipakai setelah `await` (halaman bisa
/// sudah ditutup, jadi messenger diambil sebelum menunggu).
void showWardrobeToastOn(ScaffoldMessengerState? messenger, String message) {
  if (message.isEmpty || messenger == null || !messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        backgroundColor: WdColors.toast,
        elevation: 8,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          message,
          style: WdText.body.copyWith(
            color: WdColors.navy,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
}

/// Badge status pakaian (.sw-status-badge), mis. "Sudah dihapus dari lemari".
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: WdGradients.badge,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: WdText.tiny.copyWith(
          color: WdColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Pill status merah di detail pakaian (.wd-status-pill).
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: WdColors.berry,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: WdText.small.copyWith(
          color: WdColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Link "‹ Kembali ke lemari" (.wd-back).
class BackLink extends StatelessWidget {
  const BackLink({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Navigator.of(context).maybePop(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: WdColors.slate,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: WdText.body.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak info "Lemari digital ≠ items untuk swap" (.wd-info).
class InfoBanner extends StatelessWidget {
  const InfoBanner({required this.title, required this.text, super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        // Tema pink: kotak info polos #FCE9ED (theme-pink.css).
        gradient: context.sw.isPink ? null : WdGradients.info,
        color: context.sw.isPink ? PinkColors.info : null,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.infoBorder(WdColors.lilac)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: WdColors.plum,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: WdText.body.copyWith(
                    color: WdColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(text, style: WdText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ikon gantungan baju + panah tukar dari website (SVG di wd-empty__icon).
class HangerSwapIcon extends StatelessWidget {
  const HangerSwapIcon({
    this.size = 40,
    this.color = WdColors.white,
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _HangerPainter(color));
  }
}

class _HangerPainter extends CustomPainter {
  _HangerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64; // viewBox 0 0 64 64
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3.5 * s;
    // Kait: M32 29 V25 C32 22 37 21 37 17 C37 14 35 12 32 12 C29 12 27 14 27 16
    final hook = Path()
      ..moveTo(32 * s, 29 * s)
      ..lineTo(32 * s, 25 * s)
      ..cubicTo(32 * s, 22 * s, 37 * s, 21 * s, 37 * s, 17 * s)
      ..cubicTo(37 * s, 14 * s, 35 * s, 12 * s, 32 * s, 12 * s)
      ..cubicTo(29 * s, 12 * s, 27 * s, 14 * s, 27 * s, 16 * s);
    canvas.drawPath(hook, paint);
    // Badan: M6 50 L32 29 L58 50 Q60 52 57 52 H7 Q4 52 6 50 Z
    final body = Path()
      ..moveTo(6 * s, 50 * s)
      ..lineTo(32 * s, 29 * s)
      ..lineTo(58 * s, 50 * s)
      ..quadraticBezierTo(60 * s, 52 * s, 57 * s, 52 * s)
      ..lineTo(7 * s, 52 * s)
      ..quadraticBezierTo(4 * s, 52 * s, 6 * s, 50 * s)
      ..close();
    canvas.drawPath(body, paint);
    // Panah tukar: M24 43 H40 M27 39 L22 43 L27 47 M37 39 L42 43 L37 47
    paint.strokeWidth = 3 * s;
    final arrows = Path()
      ..moveTo(24 * s, 43 * s)
      ..lineTo(40 * s, 43 * s)
      ..moveTo(27 * s, 39 * s)
      ..lineTo(22 * s, 43 * s)
      ..lineTo(27 * s, 47 * s)
      ..moveTo(37 * s, 39 * s)
      ..lineTo(42 * s, 43 * s)
      ..lineTo(37 * s, 47 * s);
    canvas.drawPath(arrows, paint);
  }

  @override
  bool shouldRepaint(_HangerPainter oldDelegate) => oldDelegate.color != color;
}

/// Kotak kosong (.wd-empty): ikon gradasi, judul, teks, dan satu tombol aksi.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.text,
    this.action,
    super.key,
  });

  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              gradient: WdGradients.emptyIcon,
              borderRadius: BorderRadius.circular(24),
              boxShadow: WdShadows.large,
            ),
            child: const Center(child: HangerSwapIcon(size: 44)),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: WdText.title.copyWith(fontSize: 20, height: 28 / 20),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Text(text, textAlign: TextAlign.center, style: WdText.body),
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// Panel putih di dalam form (.wd-panel).
class WdPanel extends StatelessWidget {
  const WdPanel({
    required this.children,
    this.title,
    this.titleRequired = false,
    this.trailing,
    super.key,
  });

  final String? title;

  /// Tampilkan tanda * merah setelah judul (.wd-required).
  final bool titleRequired;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: title),
                          if (titleRequired)
                            const TextSpan(
                              text: ' *',
                              style: TextStyle(color: WdColors.berry),
                            ),
                        ],
                      ),
                      style: WdText.body.copyWith(
                        fontSize: 16,
                        height: 24 / 16,
                        fontWeight: FontWeight.w700,
                        color: WdColors.navy,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// Pesan kecil saat data yang tampil berasal dari cache (offline), atau
/// (dengan [message] & [icon] lain) saat sebagian data belum termuat.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    required this.onRetry,
    this.loading = false,
    this.message = offlineMessage,
    this.icon = Icons.cloud_off_rounded,
    super.key,
  });

  static const offlineMessage =
      'Kamu sedang offline. Menampilkan isi lemari yang terakhir tersimpan.';

  /// Endpoint modul lain (Swap Request, Items for Swap, Kalender) gagal dimuat.
  static const partialMessage =
      'Sebagian status pakaian (swap request, item swap, jadwal) belum '
      'termuat. Tanda kunci dan label bisa belum lengkap.';

  final VoidCallback onRetry;
  final bool loading;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3DEC8)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF9A5A24)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: WdText.small.copyWith(color: WdColors.navy),
            ),
          ),
          TextButton(
            onPressed: loading ? null : onRetry,
            child: Text(
              loading ? 'Memuat...' : 'Coba lagi',
              style: WdText.small.copyWith(
                fontWeight: FontWeight.w600,
                color: WdColors.berry,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gagal memuat & belum ada data sama sekali.
class LoadErrorState extends StatelessWidget {
  const LoadErrorState({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Lemari belum bisa dimuat',
      text: message,
      action: HoloButton(
        label: 'Coba lagi',
        icon: Icons.refresh_rounded,
        onPressed: onRetry,
      ),
    );
  }
}
