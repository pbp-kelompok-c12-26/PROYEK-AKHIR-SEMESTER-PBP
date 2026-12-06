import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../account_theme.dart';

/// Label di atas field (.acc-login__label / .acc-register__label).
class AccFieldLabel extends StatelessWidget {
  const AccFieldLabel(this.text, {this.required = false, super.key});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AccColors.required),
              ),
          ],
        ),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AccColors.plum,
        ),
      ),
    );
  }
}

/// Field berlabel: label + input.
class AccField extends StatelessWidget {
  const AccField({
    required this.label,
    required this.child,
    this.required = false,
    super.key,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccFieldLabel(label, required: required),
        child,
      ],
    );
  }
}

/// Tombol "Lanjutkan Tanpa Akun" + tombol kirim holo (.acc-auth-actions).
class AccAuthActions extends StatelessWidget {
  const AccAuthActions({
    required this.submitLabel,
    required this.onSubmit,
    required this.onGuest,
    this.loading = false,
    super.key,
  });

  final String submitLabel;
  final VoidCallback? onSubmit;
  final VoidCallback? onGuest;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AccButton(
            key: const ValueKey('acc-guest'),
            label: 'Lanjutkan Tanpa Akun',
            onPressed: loading ? null : onGuest,
            color: AccColors.guestButton,
            foreground: AccColors.plum,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AccButton(
            key: const ValueKey('acc-submit'),
            label: submitLabel,
            onPressed: loading ? null : onSubmit,
            gradient: AccGradients.holoButton,
            foreground: AccColors.white,
            loading: loading,
          ),
        ),
      ],
    );
  }
}

class _AccButton extends StatelessWidget {
  const _AccButton({
    required this.label,
    required this.onPressed,
    required this.foreground,
    this.color,
    this.gradient,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color foreground;
  final Color? color;
  final Gradient? gradient;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Opacity(
      opacity: onPressed == null && !loading ? 0.6 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Center(
                  child: loading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: foreground,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '→',
                              style: TextStyle(color: foreground, fontSize: 14),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Belum punya akun? Daftar sekarang" (.acc-auth__switch).
class AccSwitchLink extends StatelessWidget {
  const AccSwitchLink({
    required this.question,
    required this.linkText,
    required this.onTap,
    super.key,
  });

  final String question;
  final String linkText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$question ',
        children: [
          TextSpan(
            text: linkText,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AccColors.link,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTap,
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 14, color: AccColors.gray600),
    );
  }
}

/// Catatan privasi di bawah form (.acc-auth__privacy).
class AccPrivacyNote extends StatelessWidget {
  const AccPrivacyNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Privasi kamu penting. Data akun hanya digunakan untuk mengelola '
      'lemari dan pertukaran.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, color: AccColors.gray500, height: 1.5),
    );
  }
}

/// Kotak error di dalam form (.acc-login-error / .acc-register__alert).
class AccErrorBox extends StatelessWidget {
  const AccErrorBox({required this.title, required this.message, super.key});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AccColors.blush,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ⓘ',
            style: TextStyle(fontSize: 18, color: AccColors.berry, height: 1.4),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AccColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AccColors.gray500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar bulat: foto profil, atau inisial di atas gradasi (.acc-avatar).
class AccAvatar extends StatelessWidget {
  const AccAvatar({
    required this.name,
    this.imageUrl,
    this.size = 96,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final fallback = Center(
      child: Text(
        initial,
        style: TextStyle(
          color: AccColors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.32,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AccGradients.avatar,
        border: Border.all(color: AccColors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 4),
            blurRadius: 6,
          ),
        ],
      ),
      child: ClipOval(
        child: imageUrl == null
            ? fallback
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
