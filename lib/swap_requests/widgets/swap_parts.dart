import 'package:flutter/material.dart';

import '../../account/account_routes.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../models/swap_request.dart';
import '../../theme/pink_theme.dart';

/// Warna khusus Swap Request dari static/swap_requests/css/swap_requests.css.
class SrColors {
  SrColors._();

  // .sr-status--...
  static const pendingBg = Color(0xFFDCEBFF);
  static const pendingFg = Color(0xFF2B4C9B);
  static const rejectedBg = Color(0xFFFBE1EA);
  static const awaitingBg = Color(0xFFE4F3D5);
  static const awaitingFg = Color(0xFF3C6E2A);
  static const completedBg = Color(0xFF3E8E4E);
  static const returnedBg = Color(0xFFFFF0B8);
  static const returnedFg = Color(0xFF725400);

  static const notification = Color(0xFFDC2626); // .sw-nav__badge
  static const accept = Color(0xFF0DA35A); // .sr-respond__accept
  static const note = Color(0xFFEEF4FF); // .sr-note & .sr-callout--contact
  static const calloutInfo = Color(0xFFE8F8FC); // .sr-callout--info
  static const confirmBox = Color(0xFFF3F8EC); // .sr-confirm__box
  static const disabled = Color(0xFFECEAF1); // .sr-action--disabled
  static const filterBorder = Color(0xFFE3E3EF); // .sr-filter
  static const selectedSoft = Color(0xFFF3EEF9); // .sr-bulk-toolbar__count
  static const selectedRow = Color(0xFFFCFAFF); // .sr-row.is-selected
  static const selectedOption = Color(
    0xFFF8F4FB,
  ); // .sr-bulk-option.is-selected

  /// .sr-filter.is-active: #C13D70 -> #6B63BC
  static const filterActive = LinearGradient(
    colors: [Color(0xFFC13D70), Color(0xFF6B63BC)],
  );

  /// .sr-avatar: berry -> pink -> plum (to bottom right)
  static const avatar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [WdColors.berry, WdColors.pink, WdColors.plum],
  );

  /// .sw-fmodal__panel / .sr-sent: gradasi pink -> lilac -> biru.
  static const sent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF4C6D6), Color(0xFFE6CFF3), WdColors.holoBlue],
  );

  /// .sr-row:hover / panel: garis tepi rgb(23 31 99 / 0.1)
  static final border = WdColors.navyAlpha(0.1);
}

/// Warna badge per status (SwapRequest.STATUS_STYLES).
(Color, Color) statusColors(String status, {bool returned = false}) {
  if (returned) return (SrColors.returnedBg, SrColors.returnedFg);
  return switch (status) {
    SwapStatus.pending => (SrColors.pendingBg, SrColors.pendingFg),
    SwapStatus.awaiting => (SrColors.awaitingBg, SrColors.awaitingFg),
    SwapStatus.completed => (SrColors.completedBg, WdColors.white),
    _ => (SrColors.rejectedBg, WdColors.berry),
  };
}

/// Badge status (.sr-status), partials/status_badge.html.
class SwapStatusBadge extends StatelessWidget {
  const SwapStatusBadge({
    required this.status,
    this.label,
    this.returned = false,
    this.wrap = false,
    super.key,
  });

  final String status;
  final String? label;
  final bool returned;

  /// Teks boleh turun baris (di opsi pilih banyak pada layar sempit).
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = statusColors(status, returned: returned);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label ?? SwapStatus.label(status),
        softWrap: wrap,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// Ukuran foto pakaian (.sr-thumb--md/lg/xl/hero).
enum ThumbSize {
  md(48),
  lg(56),
  xl(80),
  hero(80);

  const ThumbSize(this.side);
  final double side;
}

/// Foto pakaian kecil (partials/thumb.html). Tanpa foto: ikon gantungan.
class SwapThumb extends StatelessWidget {
  const SwapThumb({
    required this.item,
    this.size = ThumbSize.md,
    this.side,
    super.key,
  });

  final SwapItem? item;
  final ThumbSize size;

  /// Ukuran khusus (mis. hero 112px di layar lebar).
  final double? side;

  @override
  Widget build(BuildContext context) {
    final dimension = side ?? size.side;
    final image = item?.image ?? '';
    return Container(
      width: dimension,
      height: dimension,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: WdColors.blush,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SrColors.border),
      ),
      child: image.isNotEmpty
          ? WardrobeImage(url: image, semanticLabel: item?.name)
          : Center(
              child: CustomPaint(
                size: Size.square(dimension / 2),
                painter: const _HangerOutlinePainter(),
              ),
            ),
    );
  }
}

/// SVG gantungan di thumb.html: M12 4a2 2 0 1 0-2 2m2-2v2.5L3 15h18l-9-8.5
class _HangerOutlinePainter extends CustomPainter {
  const _HangerOutlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = WdColors.slate.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(12 * s, 4 * s)
      ..arcToPoint(
        Offset(10 * s, 6 * s),
        radius: Radius.circular(2 * s),
        largeArc: true,
        clockwise: false,
      )
      ..moveTo(12 * s, 4 * s)
      ..lineTo(12 * s, 6.5 * s)
      ..lineTo(3 * s, 15 * s)
      ..lineTo(21 * s, 15 * s)
      ..lineTo(12 * s, 6.5 * s);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ukuran avatar (.sr-avatar--sm/md/lg/xl).
enum AvatarSize {
  sm(36, 12),
  md(36, 14),
  lg(44, 14),
  xl(48, 18);

  const AvatarSize(this.side, this.fontSize);
  final double side;
  final double fontSize;
}

/// Avatar foto profil, fallback huruf pertama username (partials/avatar.html).
/// Diketuk: membuka profil publik orang tersebut.
class SwapAvatar extends StatelessWidget {
  const SwapAvatar({required this.party, this.size = AvatarSize.md, super.key});

  final SwapParty party;
  final AvatarSize size;

  @override
  Widget build(BuildContext context) {
    final picture = party.profilePicture;
    return Tooltip(
      message: 'Profil @${party.username}',
      child: Semantics(
        button: true,
        label: 'Buka profil ${party.displayName}',
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => openPublicProfile(context, party.username),
            child: _circle(picture),
          ),
        ),
      ),
    );
  }

  Widget _circle(String picture) {
    return Container(
      width: size.side,
      height: size.side,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SrColors.avatar,
        border: Border.all(color: WdColors.white, width: 2),
      ),
      child: picture.isNotEmpty
          ? WardrobeImage(
              url: picture,
              semanticLabel: 'Foto profil ${party.displayName}',
            )
          : Center(
              child: Text(
                party.initial,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: size.fontSize,
                  fontWeight: FontWeight.w700,
                  color: WdColors.white,
                ),
              ),
            ),
    );
  }
}

/// Garis-garis SVG sederhana (viewBox 24×24) yang digambar dengan stroke.
class SvgStrokeIcon extends StatelessWidget {
  const SvgStrokeIcon(
    this.paths, {
    this.size = 16,
    this.color = WdColors.navy,
    this.strokeWidth = 2,
    this.rotate = 0,
    super.key,
  });

  /// Daftar polyline: setiap polyline adalah daftar titik (x, y).
  final List<List<Offset>> paths;
  final double size;
  final Color color;
  final double strokeWidth;

  /// Rotasi dalam kuarter putaran (1 = 90°).
  final int rotate;

  /// ⇄ "M7 7h13l-3-3M17 17H4l3 3" (panah tukar di baris & overview).
  static const swapArrows = [
    [Offset(7, 7), Offset(20, 7), Offset(17, 4)],
    [Offset(17, 17), Offset(4, 17), Offset(7, 20)],
  ];

  /// ⇅ "M8 4v16l-3-3M16 20V4l3 3" (ikon di form ajukan swap).
  static const swapVertical = [
    [Offset(8, 4), Offset(8, 20), Offset(5, 17)],
    [Offset(16, 20), Offset(16, 4), Offset(19, 7)],
  ];

  /// Ikon daftar centang (toolbar "Kelola request").
  static const checklist = [
    [Offset(9, 6), Offset(20, 6)],
    [Offset(9, 12), Offset(20, 12)],
    [Offset(9, 18), Offset(20, 18)],
    [Offset(3, 6), Offset(4, 7), Offset(6, 5)],
    [Offset(3, 12), Offset(4, 13), Offset(6, 11)],
    [Offset(3, 18), Offset(4, 19), Offset(6, 17)],
  ];

  /// Silang (tutup / batal memilih).
  static const close = [
    [Offset(6, 6), Offset(18, 18)],
    [Offset(18, 6), Offset(6, 18)],
  ];

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: rotate,
      child: CustomPaint(
        size: Size.square(size),
        painter: _StrokePainter(paths, color, strokeWidth),
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.paths, this.color, this.strokeWidth);

  final List<List<Offset>> paths;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final points in paths) {
      final path = Path()..moveTo(points.first.dx * s, points.first.dy * s);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx * s, point.dy * s);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokePainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.paths != paths;
}

/// Badge angka merah (.sw-nav__badge.sr-row__notification).
class NotificationCount extends StatelessWidget {
  const NotificationCount(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count perubahan belum dilihat',
      child: Container(
        height: 19,
        constraints: const BoxConstraints(minWidth: 19),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SrColors.notification,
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
          '$count',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            height: 1,
            fontWeight: FontWeight.w800,
            color: WdColors.white,
          ),
        ),
      ),
    );
  }
}

/// Link "← Kembali ke Permintaan Swap" (.sr-back).
class SwapBackLink extends StatelessWidget {
  const SwapBackLink({this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            '← Kembali ke Permintaan Swap',
            style: WdText.body.copyWith(
              color: WdColors.plum,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Panel putih bersudut besar (.sr-panel).
class SwapPanel extends StatelessWidget {
  const SwapPanel({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.sw.border(SrColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Kotak daftar (.sr-list): latar putih, garis tepi tipis, jarak antar-baris 12px.
class SwapListBox extends StatelessWidget {
  const SwapListBox({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(SrColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Kotak kosong di dalam daftar (.sr-empty).
class SwapEmpty extends StatelessWidget {
  const SwapEmpty({required this.title, required this.text, super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 8),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: WdText.body.copyWith(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: WdColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center, style: WdText.body),
        ],
      ),
    );
  }
}

/// Ikon info lingkaran (SVG "circle + i") di catatan & callout.
class InfoCircleIcon extends StatelessWidget {
  const InfoCircleIcon({this.size = 20, this.color = WdColors.plum, super.key});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.info_outline_rounded, size: size, color: color);
}
