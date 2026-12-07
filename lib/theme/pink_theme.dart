import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tema Pink, sama dengan website (static/css/theme-pink.css).
///
/// Seperti di website, tema ini hanya mengganti warna latar: halaman, kartu,
/// panel, dialog, input, kotak info, dan tempat foto. Warna teks, tombol,
/// dan gradasi hero tetap memakai tema standar.
class PinkColors {
  PinkColors._();

  static const berry = Color(0xFFD5306D); // --sw-theme-pink-berry
  static const mist = Color(0xFFFF90B7); // --sw-theme-pink-mist
  static const page = Color(0xFFF6D8E1); // --sw-theme-pink-page
  static const surface = Color(0xFFFFF7F6); // --sw-theme-pink-surface
  static const raised = Color(0xFFFFF0F2); // --sw-theme-pink-raised (input)
  static const soft = Color(0xFFF5CBD8); // --sw-theme-pink-soft
  static const border = Color(0xFFE4B3C3); // --sw-theme-pink-border
  static const info = Color(0xFFFCE9ED); // .wd-info, .sr-note, dst.
  static const infoBorder = Color(0xFFE9BDC9);
  static const photo = Color(0xFFF4DCDD); // latar foto (.wd-card__photo, dst.)
  static const menu = Color(0xFFFFF5F5); // [role="listbox"], autocomplete
  static const focusFill = Color(0xFFFFFDFC); // input:focus
  static const focusBorder = Color(0xFFD788A7);
  static const header = Color(0xFFFFF7F6); // .sw-header
  static const navIndicator = Color(0xFFF1CBD7); // --sw-theme-pink-hover

  /// html[data-theme="pink"] .sw-page:
  /// linear-gradient(125deg, #F2CBD8 0%, #F8DCE2 38%, #FFE4D2 72%, #F2C9DC 100%).
  static const pageGradient = LinearGradient(
    // 125deg (searah jarum jam dari atas) = ke kanan-bawah.
    begin: Alignment(-0.819, -0.574),
    end: Alignment(0.819, 0.574),
    stops: [0, 0.38, 0.72, 1],
    colors: [
      Color(0xFFF2CBD8),
      Color(0xFFF8DCE2),
      Color(0xFFFFE4D2),
      Color(0xFFF2C9DC),
    ],
  );
}

/// Palet aktif, dipasang sebagai [ThemeExtension] di [MaterialApp].
///
/// Setiap warna menerima warna tema standar (`base`), jadi tampilan tema
/// standar tidak berubah sama sekali. [amount] 0 = standar, 1 = pink; nilai di
/// antaranya dipakai saat animasi pergantian tema (website: transisi 180 ms).
@immutable
class SwPalette extends ThemeExtension<SwPalette> {
  const SwPalette({required this.amount, this.onPageGradient = false});

  static const light = SwPalette(amount: 0);
  static const pink = SwPalette(amount: 1);

  final double amount;

  /// `true` kalau widget berada di halaman yang sudah dilatari [PinkColors.pageGradient]
  /// (lihat [SwPageTransitionsBuilder]); latar halaman lalu dibuat transparan.
  final bool onPageGradient;

  bool get isPink => amount >= 0.5;

  Color _mix(Color base, Color pinkColor) =>
      amount == 0 ? base : Color.lerp(base, pinkColor, amount)!;

  /// Latar halaman (--sw-cream).
  Color page(Color base) => onPageGradient && isPink
      ? Colors.transparent
      : _mix(base, PinkColors.page);

  /// Kartu, panel, dialog, header (.wd-card, .wd-panel, .wd-dialog__panel...).
  Color surface(Color base) => _mix(base, PinkColors.surface);

  /// Garis tepi kartu dan input.
  Color border(Color base) => _mix(base, PinkColors.border);

  /// Isi input, select, textarea.
  Color input(Color base) => _mix(base, PinkColors.raised);

  /// Kotak info, catatan, dan peringatan (.wd-info, .sr-note, .acc-privacy...).
  Color info(Color base) => _mix(base, PinkColors.info);
  Color infoBorder(Color base) => _mix(base, PinkColors.infoBorder);

  /// Latar tempat foto saat foto belum tampil.
  Color photo(Color base) => _mix(base, PinkColors.photo);

  /// Daftar pilihan (dropdown, autocomplete lokasi).
  Color menu(Color base) => _mix(base, PinkColors.menu);

  @override
  SwPalette copyWith({double? amount, bool? onPageGradient}) => SwPalette(
    amount: amount ?? this.amount,
    onPageGradient: onPageGradient ?? this.onPageGradient,
  );

  @override
  SwPalette lerp(covariant SwPalette? other, double t) {
    if (other == null) return this;
    return SwPalette(
      amount: lerpDouble(amount, other.amount, t)!,
      onPageGradient: t < 0.5 ? onPageGradient : other.onPageGradient,
    );
  }
}

extension SwPaletteContext on BuildContext {
  /// Palet tema aktif. Memakai `Theme.of`, jadi widget ikut dibangun ulang
  /// saat tema diganti.
  SwPalette get sw {
    final palette = Theme.of(this).extension<SwPalette>() ?? SwPalette.light;
    return _SwPageGradientScope.isActive(this)
        ? palette.copyWith(onPageGradient: true)
        : palette;
  }
}

/// Penanda bahwa halaman ini sudah dilatari gradasi pink.
class _SwPageGradientScope extends InheritedWidget {
  const _SwPageGradientScope({required super.child});

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SwPageGradientScope>() !=
      null;

  @override
  bool updateShouldNotify(_SwPageGradientScope oldWidget) => false;
}

/// Membungkus transisi halaman bawaan Flutter. Saat tema pink aktif, setiap halaman
/// diberi latar [PinkColors.pageGradient] di dalam transisinya, sehingga gradasi
/// ikut bergerak bersama halaman dan halaman di bawahnya tidak terlihat.
class SwPageTransitionsBuilder extends PageTransitionsBuilder {
  const SwPageTransitionsBuilder(this.inner);

  final PageTransitionsBuilder inner;

  /// Semua builder bawaan Flutter, masing-masing dibungkus.
  static PageTransitionsTheme theme() => PageTransitionsTheme(
    builders: {
      for (final entry in const PageTransitionsTheme().builders.entries)
        entry.key: SwPageTransitionsBuilder(entry.value),
    },
  );

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      inner.delegatedTransition;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final pink = Theme.of(context).extension<SwPalette>()?.isPink ?? false;
    final page = pink && route.opaque
        ? DecoratedBox(
            decoration: const BoxDecoration(gradient: PinkColors.pageGradient),
            child: _SwPageGradientScope(child: child),
          )
        : child;
    return inner.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      page,
    );
  }
}

/// Pilihan tema yang disimpan di perangkat. Kuncinya sama dengan
/// `localStorage['swapdrobe-theme']` di website: 'pink' atau 'light'.
class ThemeController extends ValueNotifier<bool> {
  ThemeController._() : super(false);

  static final instance = ThemeController._();
  static const storageKey = 'swapdrobe-theme';

  bool get isPink => value;

  /// Membaca pilihan tersimpan. Kalau gagal, tetap memakai tema standar.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = prefs.getString(storageKey) == 'pink';
    } catch (_) {
      value = false;
    }
  }

  Future<void> setPink(bool pink) async {
    value = pink;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, pink ? 'pink' : 'light');
    } catch (_) {
      // Pilihan tetap berlaku selama aplikasi terbuka.
    }
  }

  Future<void> toggle() => setPink(!value);
}
