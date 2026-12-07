import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../screens/login.dart';
import '../../theme/pink_theme.dart';

/// Modal "Login atau Daftar Akun" (base.html #auth-required-modal) untuk aksi
/// yang butuh akun saat pengguna menjelajah sebagai tamu.
Future<void> showAuthRequiredDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: WdColors.navyAlpha(0.4),
    builder: (dialogContext) => Dialog(
      backgroundColor: context.sw.surface(WdColors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Login atau Daftar Akun',
              textAlign: TextAlign.center,
              style: WdText.title.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Container(height: 1, color: WdColors.navyAlpha(0.1)),
            const SizedBox(height: 12),
            const Text(
              'Kamu perlu memiliki akun untuk melanjutkan aksi ini.',
              textAlign: TextAlign.center,
              style: WdText.body,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: WdColors.navy,
                      minimumSize: const Size(0, 44),
                      shape: const StadiumBorder(),
                      side: BorderSide(color: WdColors.navyAlpha(0.2)),
                    ),
                    child: const Text('Lanjutkan tanpa akun'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialogContext)
                        .pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => const LoginPage(),
                          ),
                          (route) => false,
                        ),
                    style: FilledButton.styleFrom(
                      backgroundColor: WdColors.btnNavy,
                      minimumSize: const Size(0, 44),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Log In'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
