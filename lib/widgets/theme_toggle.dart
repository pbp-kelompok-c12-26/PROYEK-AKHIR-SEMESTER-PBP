import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/pink_theme.dart';

/// Tombol "Aktifkan tema pink" di header website (.sw-theme-toggle).
///
/// Pil 52x30 dengan lingkaran putih yang bergeser ke kanan saat tema pink
/// aktif. Ikonnya matahari (standar) atau bintang (pink), sama dengan SVG di
/// templates/base.html.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, this.controller});

  final ThemeController? controller;

  static const _sunSvg =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.8" '
      'stroke-linecap="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2m0 '
      '16v2M4.93 4.93l1.42 1.42m11.3 11.3 1.42 1.42M2 12h2m16 0h2M4.93 '
      '19.07l1.42-1.42m11.3-11.3 1.42-1.42"/></svg>';
  static const _starSvg =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.8" '
      'stroke-linecap="round" stroke-linejoin="round"><path d="M12 3.5 14.6 '
      '9l5.9.8-4.3 4.1 1 5.8-5.2-2.8-5.2 2.8 1-5.8-4.3-4.1 5.9-.8L12 3.5Z"/></svg>';

  @override
  Widget build(BuildContext context) {
    final theme = controller ?? ThemeController.instance;
    // Layar HP (lebar <= 400px): toggle sedikit lebih kecil supaya header lega.
    final small = MediaQuery.sizeOf(context).width <= 400;
    final width = small ? 48.0 : 52.0;
    final height = small ? 28.0 : 30.0;
    final thumb = small ? 22.0 : 24.0;
    final travel = small ? 20.0 : 22.0;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return ValueListenableBuilder<bool>(
      valueListenable: theme,
      builder: (context, pink, _) {
        final label = pink ? 'Matikan tema pink' : 'Aktifkan tema pink';
        return Semantics(
          toggled: pink,
          label: label,
          button: true,
          excludeSemantics: true,
          child: Tooltip(
            message: label,
            child: GestureDetector(
              key: const ValueKey('theme-toggle'),
              behavior: HitTestBehavior.opaque,
              onTap: theme.toggle,
              child: Padding(
                // Area sentuh minimal 48 px tanpa memperbesar tampilan.
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: AnimatedContainer(
                  duration: duration,
                  width: width,
                  height: height,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height),
                    border: Border.all(
                      color: pink
                          ? PinkColors.focusBorder
                          : const Color(0xFFDED9E6),
                    ),
                    // Kedua kondisi memakai gradasi supaya warnanya bisa
                    // dianimasikan mulus. Kalau satu warna polos dan satu
                    // gradasi, pil sempat transparan di tengah animasi.
                    gradient: LinearGradient(
                      colors: pink
                          ? const [PinkColors.berry, PinkColors.mist]
                          : const [Color(0xFFF0EDF5), Color(0xFFF0EDF5)],
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: duration,
                      width: thumb,
                      height: thumb,
                      transform: Matrix4.translationValues(
                        pink ? travel : 0,
                        0,
                        0,
                      ),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pink ? const Color(0xFFFFF9F7) : Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x2E171F63),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: SvgPicture.string(
                        pink ? _starSvg : _sunSvg,
                        width: 14,
                        height: 14,
                        colorFilter: ColorFilter.mode(
                          pink ? PinkColors.berry : const Color(0xFF171F63),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
