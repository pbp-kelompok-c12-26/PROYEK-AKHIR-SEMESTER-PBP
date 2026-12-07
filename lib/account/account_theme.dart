import 'package:flutter/material.dart';

/// Palet & gaya modul Akun (Login, Register, Profil).
///
/// Nilai diambil dari CSS website SwapDrobe: static/css/base.css (--sw-*),
/// static/css/components.css (.sw-btn-holo) dan static/accounts/css/accounts.css (.acc-*).
class AccColors {
  AccColors._();

  static const navy = Color(0xFF171F63); // --sw-navy
  static const berry = Color(0xFFAF3F5F); // --sw-berry
  static const plum = Color(0xFF6063B4); // --sw-plum: judul & label form auth
  static const lilac = Color(0xFFE6C4F9); // --sw-lilac
  static const blush = Color(0xFFEDDFEE); // --sw-blush
  static const cream = Color(0xFFF7F5F0); // --sw-cream: latar halaman
  static const slate = Color(0xFF56546A); // --sw-slate
  static const white = Color(0xFFFFFFFF);
  static const holoLilac = Color(0xFFC9A6E8); // --sw-holo-lilac
  static const holoBlue = Color(0xFF9FB4F0); // --sw-holo-blue
  static const btnNavy = Color(0xFF26307F); // --sw-btn-navy

  static const gray500 = Color(0xFF6B7280); // .acc-login__lead
  static const gray600 = Color(0xFF4B5563); // .acc-auth__switch
  static const inputBorder = Color(0xFFE5E7EB); // input form auth
  static const inputFocus = Color(0xFF3462AE); // input:focus
  static const guestButton = Color(0xFFE5E7EB); // .acc-auth-btn--guest
  static const link = Color(0xFF0284C7); // .acc-auth__switch-link
  static const required = Color(0xFFDC2626); // tanda * & .errorlist
  static const errorBg = Color(0xFFFEF2F2); // .acc-register__alert
  static const errorText = Color(0xFFB91C1C);
  static const prefStyle = Color(0xFFE8E6F8); // .acc-pref--style
}

class AccGradients {
  AccGradients._();

  /// .acc-login-hero: lapisan pink di atas foto (90deg).
  static const loginHeroOverlay = LinearGradient(
    colors: [Color(0x73BE2253), Color(0x1AE13B69)],
  );

  /// .acc-register-hero: 145deg #E13B65 -> #F2CEE0 -> #3462AE.
  static const registerHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE13B65), Color(0xFFF2CEE0), Color(0xFF3462AE)],
  );

  /// .acc-hero (Profil Saya): berry -> #BE4E74 -> #C96490 -> #A978BE -> #8F86D6.
  static const profileHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0, .28, .55, .8, 1],
    colors: [
      AccColors.berry,
      Color(0xFFBE4E74),
      Color(0xFFC96490),
      Color(0xFFA978BE),
      Color(0xFF8F86D6),
    ],
  );

  /// .acc-avatar: berry -> holo lilac -> holo blue.
  static const avatar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AccColors.berry, AccColors.holoLilac, AccColors.holoBlue],
  );

  /// .sw-btn-holo saat diam: navy dengan kilau biru tipis.
  static const holoButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AccColors.btnNavy,
      AccColors.btnNavy,
      Color(0xFF2B3A92),
      Color(0xFF4A66CC),
    ],
    stops: [0, .55, .8, 1],
  );
}

/// Tema Poppins untuk halaman modul Akun; modul lain tidak ikut berubah.
ThemeData accountTheme(BuildContext context) {
  final base = Theme.of(context);
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: AccColors.plum,
      error: AccColors.berry,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'Poppins',
      bodyColor: AccColors.navy,
      displayColor: AccColors.navy,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AccColors.inputFocus,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AccColors.plum,
    ),
  );
}

/// Input form Login/Register: border abu, radius 12, fokus biru (accounts.css).
InputDecoration accInputDecoration({
  String? hint,
  String? helper,
  Widget? suffix,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
    helperText: helper,
    helperMaxLines: 3,
    helperStyle: const TextStyle(color: AccColors.gray500, fontSize: 12),
    errorMaxLines: 4,
    errorStyle: const TextStyle(color: AccColors.berry, fontSize: 12),
    filled: true,
    // Warna isi dari inputDecorationTheme (putih; tema pink: #FFF0F2).
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    suffixIcon: suffix,
    border: border(AccColors.inputBorder),
    enabledBorder: border(AccColors.inputBorder),
    disabledBorder: border(AccColors.inputBorder),
    focusedBorder: border(AccColors.inputFocus, 1.5),
    errorBorder: border(AccColors.berry),
    focusedErrorBorder: border(AccColors.berry, 1.5),
  );
}

const accFieldText = TextStyle(
  fontSize: 14,
  color: Color(0xFF1E1E1E),
  fontFamily: 'Poppins',
);
