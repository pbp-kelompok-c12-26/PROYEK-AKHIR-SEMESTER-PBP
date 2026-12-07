import 'package:flutter/material.dart';

import '../theme/pink_theme.dart';

/// Palet & gaya modul Digital Wardrobe.
///
/// Semua nilai diambil dari CSS website SwapDrobe (tema "light"):
/// static/css/base.css (:root --sw-*), static/css/components.css (.sw-btn-holo,
/// .sw-status-badge) dan static/digital_wardrobe/css/wardrobe.css (.wd-*).
class WdColors {
  WdColors._();

  static const navy = Color(0xFF171F63); // --sw-navy: teks utama, judul
  static const berry = Color(0xFFAF3F5F); // --sw-berry: tombol hapus, hero
  static const plum = Color(0xFF6063B4); // --sw-plum: aksen biru-ungu
  static const pink = Color(0xFFD788B2); // --sw-pink
  static const lilac = Color(0xFFE6C4F9); // --sw-lilac
  static const blush = Color(0xFFEDDFEE); // --sw-blush
  static const cream = Color(0xFFF7F5F0); // --sw-cream: latar halaman
  static const slate = Color(0xFF56546A); // --sw-slate: teks pendukung
  static const white = Color(0xFFFFFFFF);
  static const holoLilac = Color(0xFFC9A6E8); // --sw-holo-lilac
  static const holoBlue = Color(0xFF9FB4F0); // --sw-holo-blue
  static const btnNavy = Color(0xFF26307F); // --sw-btn-navy
  static const toast = Color(0xFF83E7FF); // .wd-toast

  /// rgb(23 31 99 / a): garis tepi tipis berwarna navy.
  static Color navyAlpha(double alpha) => navy.withValues(alpha: alpha);

  /// rgb(86 84 106 / 0.7): warna placeholder input.
  static final placeholder = slate.withValues(alpha: 0.7);
}

class WdGradients {
  WdGradients._();

  /// .wd-hero & .wd-outfit-items: berry -> #C65A86 -> #8F86D6 (to bottom right).
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [WdColors.berry, Color(0xFFC65A86), Color(0xFF8F86D6)],
  );

  /// .wd-tab__underline & .wd-dialog__stripe: berry -> holo lilac -> holo blue.
  static const stripe = LinearGradient(
    colors: [WdColors.berry, WdColors.holoLilac, WdColors.holoBlue],
  );

  /// .wd-chip--radio aktif: berry -> #B66CB0 -> plum.
  static const chip = LinearGradient(
    colors: [WdColors.berry, Color(0xFFB66CB0), WdColors.plum],
  );

  /// .sw-status-badge & .wd-card__flag: berry -> #C46AA6 -> plum.
  static const badge = LinearGradient(
    colors: [WdColors.berry, Color(0xFFC46AA6), WdColors.plum],
  );

  /// .wd-info: #FBEFF5 -> putih -> #EEF1FB.
  static const info = LinearGradient(
    colors: [Color(0xFFFBEFF5), WdColors.white, Color(0xFFEEF1FB)],
  );

  /// .wd-worn: #FBE7F0 -> #EFE3FA -> #E3EAFB.
  static const worn = LinearGradient(
    colors: [Color(0xFFFBE7F0), Color(0xFFEFE3FA), Color(0xFFE3EAFB)],
  );

  /// .wd-modal__panel: #F2B8CF -> #E2CDF5 -> #C3D0F7 (to bottom right).
  static const modal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2B8CF), Color(0xFFE2CDF5), Color(0xFFC3D0F7)],
  );

  /// .wd-empty__icon: berry -> pink -> holo blue (to bottom right).
  static const emptyIcon = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [WdColors.berry, WdColors.pink, WdColors.holoBlue],
  );
}

class WdShadows {
  WdShadows._();

  /// .wd-hero: 0 10px 30px -12px rgba(23,31,99,0.35)
  static final hero = [
    BoxShadow(
      color: WdColors.navyAlpha(0.35),
      offset: const Offset(0, 10),
      blurRadius: 30,
      spreadRadius: -12,
    ),
  ];

  /// .wd-card: 0 1px 2px rgba(23,31,99,0.06)
  static final card = [
    BoxShadow(
      color: WdColors.navyAlpha(0.06),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  /// .wd-card.is-selected: ring berry 2px + 0 14px 30px -14px rgba(175,63,95,0.45)
  static final selected = [
    const BoxShadow(color: WdColors.berry, spreadRadius: 2),
    BoxShadow(
      color: WdColors.berry.withValues(alpha: 0.45),
      offset: const Offset(0, 14),
      blurRadius: 30,
      spreadRadius: -14,
    ),
  ];

  /// shadow-lg (toast, ikon kosong)
  static final large = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      offset: const Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      offset: const Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
  ];

  /// shadow-2xl (dialog & modal)
  static final dialog = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.25),
      offset: const Offset(0, 25),
      blurRadius: 50,
      spreadRadius: -12,
    ),
  ];
}

/// Ukuran layar (breakpoint) yang sama dengan Tailwind di website.
class WdBreakpoints {
  WdBreakpoints._();

  static const xs = 480.0; // .wd-grid jadi 2 kolom
  static const sm = 640.0;
  static const md = 768.0; // statistik hero jadi 3 kolom
  static const lg = 1024.0; // .wd-grid jadi 4 kolom

  /// Jumlah kolom grid kartu (.wd-grid): 1 / 2 (>=480) / 4 (>=1024).
  static int gridColumns(double width) {
    if (width >= lg) return 4;
    if (width >= xs) return 2;
    return 1;
  }
}

/// Tema Material untuk seluruh halaman modul Lemari (font Poppins seperti website).
ThemeData wardrobeTheme(ThemeData base) {
  final textTheme = base.textTheme.apply(
    fontFamily: 'Poppins',
    bodyColor: WdColors.navy,
    displayColor: WdColors.navy,
  );
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Poppins'),
    scaffoldBackgroundColor: (base.extension<SwPalette>() ?? SwPalette.light)
        .page(WdColors.cream),
    colorScheme: base.colorScheme.copyWith(
      primary: WdColors.navy,
      secondary: WdColors.plum,
      error: WdColors.berry,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: WdColors.navy,
      selectionHandleColor: WdColors.plum,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: WdColors.berry,
    ),
  );
}

/// Bungkus halaman modul supaya memakai [wardrobeTheme].
class WardrobeTheme extends StatelessWidget {
  const WardrobeTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(data: wardrobeTheme(Theme.of(context)), child: child);
  }
}

/// Gaya teks yang sering dipakai (ukuran & ketebalan dari CSS website).
class WdText {
  WdText._();

  static const _font = 'Poppins';

  static const eyebrow = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 3.1, // 0.28em
    color: Color(0xCCFFFFFF),
  );
  static const heroTitle = TextStyle(
    fontFamily: _font,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: WdColors.white,
  );
  static const heroTagline = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    height: 20 / 14,
    color: Color(0xD9FFFFFF),
  );
  static const body = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    height: 20 / 14,
    color: WdColors.slate,
  );
  static const small = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    height: 16 / 12,
    color: WdColors.slate,
  );
  static const tiny = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    color: WdColors.slate,
  );
  static const label = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    color: WdColors.navy,
  );
  static const button = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    fontFamily: _font,
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w700,
    color: WdColors.navy,
  );
  static const pageTitle = TextStyle(
    fontFamily: _font,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    color: WdColors.navy,
  );
}
