import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../onboarding_style.dart';
import 'onboarding_layout.dart';
import '../../theme/pink_theme.dart';

/// Tombol pil navy dengan efek hologram (.sw-btn-holo) untuk "Mulai", "Lanjut", "Selesai".
/// Di website kilau biru muncul saat hover; di HP muncul saat ditekan,
/// sama seperti HoloButton di modul Digital Wardrobe.
class OnbHoloButton extends StatefulWidget {
  const OnbHoloButton({
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.height = 48,
    this.fontSize = 14,
    this.gap = 8,
    this.horizontalPadding = 28,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final double height;
  final double fontSize;
  final double gap;
  final double horizontalPadding;
  final bool loading;

  @override
  State<OnbHoloButton> createState() => _OnbHoloButtonState();
}

class _OnbHoloButtonState extends State<OnbHoloButton>
    with SingleTickerProviderStateMixin {
  // transition: background-position .7s ease
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  bool _pressed = false;

  static const _colors = [
    WdColors.btnNavy,
    WdColors.btnNavy,
    Color(0xFF2B3A92),
    Color(0xFF4A66CC),
    Color(0xFF8FA9F2),
    Color(0xFF5C7BDA),
    Color(0xFF2B3A92),
  ];
  static const _stops = [0.0, 0.40, 0.54, 0.66, 0.76, 0.86, 1.0];

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  void _press(bool down) {
    if (!_enabled) return;
    setState(() => _pressed = down);
    if (down) {
      _shine.forward();
    } else {
      _shine.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leading = widget.loading
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : widget.leading;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading, SizedBox(width: widget.gap)],
        Text(
          widget.label,
          style: Onb.text(
            widget.fontSize,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        if (widget.trailing != null) ...[
          SizedBox(width: widget.gap),
          widget.trailing!,
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: GestureDetector(
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: _enabled ? widget.onPressed : null,
        // :active { transform: scale(.98) }
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 100),
          child: AnimatedBuilder(
            animation: _shine,
            builder: (context, child) {
              final t = Curves.ease.transform(_shine.value);
              final start = -1 - 3 * t; // background-position 0% -> 100%
              final sheen = 1.6 - 3.2 * t; // kilau putih 130% -> -30%
              return Container(
                height: widget.height,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.horizontalPadding,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    begin: Alignment(start, -0.2),
                    end: Alignment(start + 5, 0.2),
                    colors: _colors,
                    stops: _stops,
                  ),
                  boxShadow: t == 0
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFF2B3A92)
                                .withValues(alpha: 0.55 * t),
                            offset: const Offset(0, 8),
                            blurRadius: 22,
                            spreadRadius: -8,
                          ),
                          BoxShadow(
                            color: WdColors.holoBlue.withValues(
                              alpha: 0.45 * t,
                            ),
                            spreadRadius: 3,
                          ),
                        ],
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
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
              );
            },
            child: Center(widthFactor: 1, child: content),
          ),
        ),
      ),
    );
  }
}

/// .home-onb-back: "← Kembali"
class OnbBackButton extends StatelessWidget {
  const OnbBackButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OnbFrostedPill(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      background: Onb.white(0.8),
      border: Onb.navy(0.15),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OnbIcon(OnbIcon.arrowLeft, color: WdColors.navy),
          const SizedBox(width: 8),
          Text('Kembali', style: Onb.text(14, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Grid chip pilihan (home/partials/onboarding_chip.html + .home-onb-chips).
/// Bisa memilih lebih dari satu, seperti checkbox di website.
class OnbChipGrid<T> extends StatelessWidget {
  const OnbChipGrid({
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.columns,
    this.tall = false,
    super.key,
  });

  /// (nilai, label)
  final List<(T, String)> options;
  final Set<T> selected;
  final ValueChanged<T> onToggle;
  final int columns;

  /// .sw-chip--tall (tinggi 2.75rem); selain itu .sw-chip--wrap (min 40px, teks boleh 2 baris).
  final bool tall;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (value, label) in options)
              SizedBox(
                width: width,
                child: _Chip(
                  label: label,
                  selected: selected.contains(value),
                  tall: tall,
                  onTap: () => onToggle(value),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.tall,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool tall;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Semantics(
      checked: selected,
      button: true,
      child: Material(
        // .sw-chip / .sw-chip-input:checked + .sw-chip
        color: selected ? WdColors.lilac : const Color(0xFFECEAF1),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? const BorderSide(color: Color(0xFFB98DE0), width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          // :hover -> #E2DEEA
          highlightColor: selected
              ? Colors.transparent
              : const Color(0xFFE2DEEA),
          splashFactory: NoSplash.splashFactory,
          child: Container(
            height: tall ? 44 : null,
            constraints: tall ? null : const BoxConstraints(minHeight: 40),
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: tall ? 0 : 6,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Onb.text(
                14,
                weight: FontWeight.w600,
                color: selected ? WdColors.navy : Onb.navy(0.8),
                height: tall ? 20 / 14 : 1.25,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Input teks .sw-input (.sw-input--line untuk satu baris, .sw-input--area untuk biografi).
class OnbTextField extends StatefulWidget {
  const OnbTextField({
    required this.controller,
    required this.placeholder,
    this.multiline = false,
    this.maxLength,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String placeholder;
  final bool multiline;

  /// maxlength dari model Django (display_name: 15).
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  State<OnbTextField> createState() => _OnbTextFieldState();
}

class _OnbTextFieldState extends State<OnbTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: focused ? WdColors.berry : WdColors.pink.withValues(alpha: 0.3),
      ),
    );
    final field = TextField(
      controller: widget.controller,
      focusNode: _focus,
      onChanged: widget.onChanged,
      maxLines: widget.multiline ? null : 1,
      expands: widget.multiline,
      textAlignVertical: TextAlignVertical.top,
      keyboardType: widget.multiline
          ? TextInputType.multiline
          : TextInputType.text,
      inputFormatters: [
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      cursorColor: WdColors.navy,
      style: Onb.text(14, height: 20 / 14),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        // :focus -> background putih (tema pink: #FFFDFC; tidak fokus #FFF0F2)
        fillColor: focused
            ? (context.sw.isPink ? PinkColors.focusFill : Colors.white)
            : context.sw.input(const Color(0xFFF8F3FA)),
        hintText: widget.placeholder,
        hintStyle: Onb.text(
          14,
          color: WdColors.slate.withValues(alpha: 0.6),
          height: 20 / 14,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      height: widget.multiline ? 96 : 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // :focus -> box-shadow: 0 0 0 2px pink/.35
        boxShadow: focused
            ? [
                BoxShadow(
                  color: WdColors.pink.withValues(alpha: 0.35),
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: field,
    );
  }
}
