import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../wardrobe_theme.dart';

/// Lapisan cahaya latar hologram (partials/holo_bg.html):
/// .sw-holo-glow--top, .sw-holo-glow--bottom, dan .sw-holo-sheen.
/// Taruh sebagai anak pertama Stack yang di-clip.
class HoloBackground extends StatelessWidget {
  const HoloBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            left: -64,
            top: -96,
            child: _Glow(
              size: 288,
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -112,
            child: _Glow(
              size: 320,
              color: WdColors.holoBlue.withValues(alpha: 0.5),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // filter: blur(64px)
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Tombol navy dengan efek hologram (.wd-btn--holo.sw-btn-holo).
/// Di website kilau biru muncul saat hover; di HP kilau muncul saat ditekan.
class HoloButton extends StatefulWidget {
  const HoloButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.round = false,
    this.loading = false,
    this.locked = false,
    this.expand = false,
    this.height = 40,
    this.trailingIcon,
    this.fontWeight,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Ikon di kanan label, mis. panah "Buka lemariku →" (.home-slide__btn).
  final IconData? trailingIcon;

  /// Ketebalan label kalau berbeda dari .wd-btn (600), mis. .home-slide__btn (700).
  final FontWeight? fontWeight;

  /// .wd-btn--round (sudut penuh), mis. "Kelola Items for Swap".
  final bool round;
  final bool loading;

  /// .wd-btn.is-locked: abu-abu, tidak bisa ditekan (pakaian terkunci swap request).
  final bool locked;
  final bool expand;
  final double height;

  @override
  State<HoloButton> createState() => _HoloButtonState();
}

class _HoloButtonState extends State<HoloButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  static const _holoColors = [
    WdColors.btnNavy,
    WdColors.btnNavy,
    Color(0xFF2B3A92),
    Color(0xFF4A66CC),
    Color(0xFF8FA9F2),
    Color(0xFF5C7BDA),
    Color(0xFF2B3A92),
  ];
  static const _holoStops = [0.0, 0.40, 0.54, 0.66, 0.76, 0.86, 1.0];

  bool get _enabled =>
      widget.onPressed != null && !widget.loading && !widget.locked;

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  void _press(bool down) {
    if (!_enabled) return;
    if (down) {
      _shine.forward();
    } else {
      _shine.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.round ? 999 : 8);
    final foreground = widget.locked ? WdColors.slate : WdColors.white;
    final labelStyle = WdText.button.copyWith(
      color: foreground,
      fontWeight: widget.fontWeight,
    );
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        else if (widget.icon != null)
          Icon(widget.icon, size: 16, color: foreground),
        if (widget.loading || widget.icon != null) const SizedBox(width: 8),
        // Flexible hanya kalau lebarnya terbatas (expand); di Row biasa lebarnya bebas.
        if (widget.expand)
          Flexible(
            child: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
          )
        else
          Text(widget.label, style: labelStyle),
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(widget.trailingIcon, size: 16, color: foreground),
        ],
      ],
    );

    final button = Semantics(
      button: true,
      enabled: _enabled,
      child: GestureDetector(
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: _enabled ? widget.onPressed : null,
        child: AnimatedBuilder(
          animation: _shine,
          builder: (context, child) {
            final t = Curves.easeOut.transform(_shine.value);
            // background-size 250%: posisi 0% = navy polos, 100% = kilau biru.
            final start = -1 - 3 * t;
            // Kilau putih bergerak dari kanan (130%) ke kiri (-30%).
            final sheen = 1.6 - 3.2 * t;
            return Opacity(
              opacity: widget.onPressed == null && !widget.locked ? 0.6 : 1,
              child: Container(
                height: widget.height,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: widget.locked ? WdColors.cream : null,
                  gradient: widget.locked
                      ? null
                      : LinearGradient(
                          begin: Alignment(start, -0.2),
                          end: Alignment(start + 5, 0.2),
                          colors: _holoColors,
                          stops: _holoStops,
                        ),
                ),
                foregroundDecoration: widget.locked
                    ? null
                    : BoxDecoration(
                        borderRadius: radius,
                        gradient: LinearGradient(
                          begin: Alignment(sheen - 1.2, -0.3),
                          end: Alignment(sheen + 1.2, 0.3),
                          colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: 0.4 * t),
                            Colors.white.withValues(alpha: 0),
                          ],
                          stops: const [0.42, 0.5, 0.58],
                        ),
                      ),
                child: child,
              ),
            );
          },
          child: Center(widthFactor: 1, child: content),
        ),
      ),
    );
    if (widget.expand) return button;
    // Di layar sangat sempit tombol mengecil, tidak terpotong/overflow.
    return FittedBox(fit: BoxFit.scaleDown, child: button);
  }
}

/// Tombol kecil di kartu: "Edit" (garis tepi) dan "Hapus" (berry) — .wd-card-btn.
class CardPillButton extends StatelessWidget {
  const CardPillButton.edit({required this.onPressed, super.key})
    : danger = false,
      label = 'Edit';

  const CardPillButton.delete({required this.onPressed, super.key})
    : danger = true,
      label = 'Hapus';

  final bool danger;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final Color background;
    final Color foreground;
    final Border? border;
    if (danger) {
      background = enabled ? WdColors.berry : WdColors.cream;
      foreground = enabled ? WdColors.white : WdColors.slate;
      border = null;
    } else {
      background = Colors.transparent;
      foreground = enabled ? WdColors.navy : WdColors.slate;
      border = Border.all(color: WdColors.navyAlpha(enabled ? 0.25 : 0.1));
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: background,
            border: border,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!danger) ...[
                Icon(Icons.edit_outlined, size: 14, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol persegi biasa: berry (.wd-btn--danger) atau garis tepi (.wd-btn--outline).
class WdButton extends StatelessWidget {
  const WdButton.danger({
    required this.label,
    required this.onPressed,
    this.icon,
    this.locked = false,
    this.wide = false,
    super.key,
  }) : outline = false;

  const WdButton.outline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.wide = false,
    super.key,
  }) : outline = true,
       locked = false;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outline;
  final bool locked;

  /// .wd-btn--wide: lebar minimal.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !locked;
    final Color background = outline
        ? Colors.transparent
        : (locked ? WdColors.cream : WdColors.berry);
    final Color foreground = outline
        ? WdColors.navy
        : (locked ? WdColors.slate : WdColors.white);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
            border: outline ? Border.all(color: WdColors.navyAlpha(0.2)) : null,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: wide ? 56 : 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: foreground),
                  const SizedBox(width: 8),
                ],
                Text(label, style: WdText.button.copyWith(color: foreground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
