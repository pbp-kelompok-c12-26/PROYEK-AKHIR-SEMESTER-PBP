import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../screens/login.dart';
import '../../theme/pink_theme.dart';

/// Modal "Login atau Daftar Akun" (base.html #auth-required-modal) untuk aksi
/// yang butuh akun saat pengguna menjelajah sebagai tamu.
///
/// Ukuran dan warna mengikuti .sw-auth-dialog di static/css/layout.css:
/// tombol bertumpuk di HP, berdampingan (1.2fr : 1fr) mulai 640px.
Future<void> showAuthRequiredDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    // .sw-auth-dialog::backdrop: hitam 75%.
    barrierColor: Colors.black.withValues(alpha: 0.75),
    builder: (dialogContext) {
      final sm = MediaQuery.sizeOf(dialogContext).width >= WdBreakpoints.sm;

      final guest = _AuthDialogButton(
        label: 'Lanjutkan tanpa akun',
        color: _guestPink,
        sm: sm,
        onPressed: () => Navigator.of(dialogContext).pop(),
      );
      final login = _AuthDialogButton(
        label: 'Log In',
        color: _loginGreen,
        sm: sm,
        onPressed: () => Navigator.of(dialogContext).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
          (route) => false,
        ),
      );

      return Dialog(
        backgroundColor: context.sw.surface(WdColors.white),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 544), // 34rem
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sm ? 28 : 20,
              vertical: sm ? 28 : 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Login atau Daftar Akun',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: sm ? 30 : 24,
                    height: sm ? 36 / 30 : 32 / 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: (sm ? 30 : 24) * -0.025,
                    color: WdColors.navy,
                  ),
                ),
                const SizedBox(height: 16),
                Container(height: 1, color: WdColors.navyAlpha(0.15)),
                const SizedBox(height: 16),
                Text(
                  'Kamu perlu memiliki akun untuk melanjutkan aksi ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: sm ? 16 : 14,
                    height: sm ? 24 / 16 : 20 / 14,
                    color: WdColors.slate,
                  ),
                ),
                const SizedBox(height: 20),
                if (sm)
                  Row(
                    children: [
                      Expanded(flex: 6, child: guest),
                      const SizedBox(width: 12),
                      Expanded(flex: 5, child: login),
                    ],
                  )
                else ...[
                  guest,
                  const SizedBox(height: 12),
                  login,
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// .sw-auth-dialog__btn--guest
const _guestPink = Color(0xFFD50959);

/// .sw-auth-dialog__btn--login
const _loginGreen = Color(0xFF0DA35A);

/// .sw-auth-dialog__btn: tinggi min. 3rem, sudut 1rem, teks putih tebal.
class _AuthDialogButton extends StatelessWidget {
  const _AuthDialogButton({
    required this.label,
    required this.color,
    required this.sm,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final bool sm;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: sm ? 16 : 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
