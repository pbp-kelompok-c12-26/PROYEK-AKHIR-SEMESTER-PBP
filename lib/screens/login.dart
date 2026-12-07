import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../account/account_theme.dart';
import '../account/widgets/auth_widgets.dart';
import '../config.dart';
import '../main.dart';
import '../onboarding/onboarding_screen.dart';
import 'register.dart';
import '../theme/pink_theme.dart';
import '../widgets/theme_toggle.dart';

/// Masuk ke aplikasi tanpa akun (sama dengan tombol "Lanjutkan Tanpa Akun" di web).
void continueAsGuest(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const AppShell()),
    (route) => false,
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  /// Pesan gagal login, tampil di kotak "Belum bisa masuk" seperti di web.
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login(CookieRequest request) async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final response = await request.login(apiUrl('/auth/login/'), {
        'username': _usernameController.text.trim(),
        'password': _passwordController.text,
      });
      if (!mounted) return;

      if (request.loggedIn) {
        final name = response['display_name'] ?? response['username'];
        // Login pertama -> onboarding (sama dengan accounts.views.login_user di website).
        final firstLogin = response['onboarding_completed'] == false;
        // Hapus halaman Login/Register dari riwayat supaya tombol Back tidak kembali ke Login.
        navigator.pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) =>
                firstLogin ? const OnboardingScreen() : const AppShell(),
          ),
          (route) => false,
        );
        if (firstLogin) return;
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Selamat datang, $name!')));
      } else {
        setState(
          () => _error = 'Periksa kembali username dan kata sandi kamu.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Tidak bisa terhubung ke server. Periksa koneksi internetmu.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();

    return Theme(
      data: accountTheme(context),
      child: Scaffold(
        backgroundColor: context.sw.page(AccColors.cream),
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _LoginHero(),
                          const SizedBox(height: 36),
                          const Text(
                            'Selamat datang kembali!',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AccColors.plum,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Lemari dan inspirasi outfit kamu sudah menunggu.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AccColors.gray500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          AccField(
                            label: 'Username',
                            child: TextFormField(
                              controller: _usernameController,
                              style: accFieldText,
                              decoration: accInputDecoration(),
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.username],
                              validator: (value) =>
                                  (value == null || value.trim().isEmpty)
                                  ? 'Username wajib diisi.'
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 20),
                          AccField(
                            label: 'Kata sandi',
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: _obscure,
                              style: accFieldText,
                              decoration: accInputDecoration(
                                suffix: IconButton(
                                  tooltip: _obscure
                                      ? 'Tampilkan kata sandi'
                                      : 'Sembunyikan kata sandi',
                                  color: AccColors.slate,
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                ),
                              ),
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) =>
                                  _loading ? null : _login(request),
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                  ? 'Kata sandi wajib diisi.'
                                  : null,
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 20),
                            AccErrorBox(
                              title: 'Belum bisa masuk',
                              message: _error!,
                            ),
                          ],
                          const SizedBox(height: 24),
                          AccAuthActions(
                            submitLabel: 'Masuk',
                            loading: _loading,
                            onSubmit: () => _login(request),
                            onGuest: () => continueAsGuest(context),
                          ),
                          const SizedBox(height: 28),
                          AccSwitchLink(
                            question: 'Belum punya akun?',
                            linkText: 'Daftar sekarang',
                            onTap: _loading
                                ? null
                                : () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => const RegisterPage(),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 16),
                          const AccPrivacyNote(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Tombol tema pink, sama dengan header website di halaman login.
              const Positioned(top: 8, right: 16, child: ThemeToggle()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner foto + tagline (.acc-login-hero).
class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        constraints: const BoxConstraints(minHeight: 200),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/login-hero.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AccGradients.loginHeroOverlay,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 200),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 26, vertical: 26),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Swap what you have.\nRefresh your wardrobe.',
                    style: TextStyle(
                      color: AccColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Atur lemari, rencanakan outfit, dan tukar pakaian. '
                    'Semua dalam satu tempat.',
                    style: TextStyle(color: AccColors.white, fontSize: 13),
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
