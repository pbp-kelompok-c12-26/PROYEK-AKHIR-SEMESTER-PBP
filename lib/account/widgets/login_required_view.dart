import 'package:flutter/material.dart';

import '../../screens/login.dart';
import '../../screens/register.dart';
import '../account_theme.dart';
import 'auth_widgets.dart';

/// Pengganti modul yang butuh login saat aplikasi dibuka sebagai tamu.
class LoginRequiredView extends StatelessWidget {
  const LoginRequiredView({required this.feature, super.key});

  final String feature;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: accountTheme(context),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AccColors.blush,
                    Color(0xFFF3E4F8),
                    Color(0xFFE6E4FA),
                  ],
                ),
                border: Border.all(
                  color: AccColors.plum.withValues(alpha: 0.15),
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AccColors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AccColors.berry,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Masuk untuk membuka $feature',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AccColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Fitur ini butuh akun supaya lemari, outfit, dan '
                    'pertukaranmu tersimpan dengan aman.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AccColors.slate),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginPage(),
                      ),
                      (route) => false,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AccColors.btnNavy,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Masuk'),
                  ),
                  const SizedBox(height: 14),
                  AccSwitchLink(
                    question: 'Belum punya akun?',
                    linkText: 'Daftar sekarang',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RegisterPage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
