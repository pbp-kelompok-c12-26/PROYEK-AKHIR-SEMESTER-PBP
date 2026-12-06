import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../account/account_theme.dart';
import '../account/widgets/auth_widgets.dart';
import '../config.dart';
import 'login.dart';
import '../theme/pink_theme.dart';
import '../widgets/theme_toggle.dart';

/// Satu kabupaten/kota dari endpoint /lokasi/ (data API Wilayah Indonesia di backend).
class Location {
  const Location({required this.code, required this.label});

  final String code;
  final String label;

  factory Location.fromJson(Map<String, dynamic> json) =>
      Location(code: '${json['code']}', label: '${json['label']}');
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _password1Controller = TextEditingController();
  final _password2Controller = TextEditingController();

  List<Location> _locations = const [];
  String? _locationsError;
  bool _locationsLoading = true;
  Location? _domicile;

  /// Pesan error dari server per field (nama field = nama field Django).
  Map<String, String> _serverErrors = const {};
  bool _loading = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLocations());
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    _password1Controller.dispose();
    _password2Controller.dispose();
    super.dispose();
  }

  Future<void> _loadLocations() async {
    final request = context.read<CookieRequest>();
    setState(() {
      _locationsLoading = true;
      _locationsError = null;
    });
    try {
      final response = await request.get(apiUrl('/lokasi/'));
      final items = (response['locations'] as List<dynamic>? ?? const [])
          .map((item) => Location.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _locations = items;
        if (items.isEmpty) {
          _locationsError = 'Data lokasi sedang tidak bisa dimuat.';
        } else if (response['complete'] == false) {
          _locationsError = 'Sebagian provinsi gagal dimuat. Coba lagi nanti kalau kotamu belum ada.';
        }
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _locationsError = 'Data lokasi sedang tidak bisa dimuat.',
        );
      }
    } finally {
      if (mounted) setState(() => _locationsLoading = false);
    }
  }

  Future<void> _register(CookieRequest request) async {
    setState(() => _serverErrors = const {});
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final response = await request.postJson(
        apiUrl('/auth/register/'),
        jsonEncode({
          'username': _usernameController.text.trim(),
          'phone_number': _phoneController.text.trim(),
          'domicile_code': _domicile?.code ?? '',
          'password1': _password1Controller.text,
          'password2': _password2Controller.text,
        }),
      );
      if (!mounted) return;

      if (response['status'] == true) {
        // Kembali ke Login (dibuka dari Login maupun dari halaman Akun mode tamu).
        navigator.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
          (route) => false,
        );
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                response['message'] ?? 'Akun berhasil dibuat. Silakan masuk.',
              ),
            ),
          );
      } else {
        final errors = <String, String>{};
        final raw = response['errors'];
        if (raw is Map) {
          raw.forEach((field, messages) {
            if (messages is List && messages.isNotEmpty) {
              errors['$field'] = '${messages.first}';
            }
          });
        }
        setState(() => _serverErrors = errors);
        _formKey.currentState!.validate();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Pendaftaran gagal.'),
            ),
          );
      }
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Tidak bisa terhubung ke server. Periksa koneksi internetmu.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Validator lokal + pesan error dari server untuk field Django `field`.
  FormFieldValidator<String> _check(
    String field,
    String? Function(String value) local,
  ) {
    return (value) => local(value ?? '') ?? _serverErrors[field];
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();

    return Theme(
      data: accountTheme(context),
      child: Scaffold(
        backgroundColor: context.sw.page(AccColors.cream),
        appBar: AppBar(
          backgroundColor: context.sw.page(AccColors.cream),
          foregroundColor: AccColors.plum,
          elevation: 0,
          scrolledUnderElevation: 0,
          actions: const [ThemeToggle(), SizedBox(width: 12)],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _RegisterHero(),
                      const SizedBox(height: 32),
                      const Text(
                        'SwapDrobe',
                        style: TextStyle(fontSize: 26, color: AccColors.plum),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Mulai cerita baru.',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AccColors.plum,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Buat akun untuk mengelola lemarimu dan bertukar pakaian.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AccColors.gray500,
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (_serverErrors['__all__'] != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AccColors.errorBg,
                            border: Border.all(color: const Color(0xFFFECACA)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _serverErrors['__all__']!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AccColors.errorText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      AccField(
                        label: 'Username',
                        required: true,
                        child: TextFormField(
                          controller: _usernameController,
                          style: accFieldText,
                          decoration: accInputDecoration(
                            helper: 'Maksimal 150 karakter. Huruf, angka, dan @/./+/-/_ saja.',
                          ),
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _clearServerError('username'),
                          validator: _check(
                            'username',
                            (v) => v.trim().isEmpty
                                ? 'Username wajib diisi.'
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      AccField(
                        label: 'Nomor HP',
                        required: true,
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          style: accFieldText,
                          decoration: accInputDecoration(
                            hint: 'Contoh: 081234567890',
                          ),
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _clearServerError('phone_number'),
                          validator: _check(
                            'phone_number',
                            (v) => v.trim().isEmpty
                                ? 'Nomor HP wajib diisi.'
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      AccField(
                        label: 'Domisili',
                        required: true,
                        child: _buildDomicileField(),
                      ),
                      const SizedBox(height: 20),
                      AccField(
                        label: 'Password',
                        required: true,
                        child: TextFormField(
                          controller: _password1Controller,
                          obscureText: _obscure,
                          style: accFieldText,
                          decoration: accInputDecoration(
                            helper:
                                'Minimal 8 karakter, tidak boleh hanya angka.',
                            suffix: IconButton(
                              tooltip: _obscure
                                  ? 'Tampilkan password'
                                  : 'Sembunyikan password',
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
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _clearServerError('password1'),
                          validator: _check(
                            'password1',
                            (v) => v.isEmpty ? 'Password wajib diisi.' : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      AccField(
                        label: 'Konfirmasi password',
                        required: true,
                        child: TextFormField(
                          controller: _password2Controller,
                          obscureText: _obscure,
                          style: accFieldText,
                          decoration: accInputDecoration(
                            helper: 'Masukkan password yang sama.',
                          ),
                          onChanged: (_) => _clearServerError('password2'),
                          validator: _check('password2', (v) {
                            if (v.isEmpty) {
                              return 'Konfirmasi password wajib diisi.';
                            }
                            if (v != _password1Controller.text) {
                              return 'Password tidak sama.';
                            }
                            return null;
                          }),
                        ),
                      ),
                      const SizedBox(height: 28),
                      AccAuthActions(
                        submitLabel: 'Buat Akun',
                        loading: _loading,
                        onSubmit: () => _register(request),
                        onGuest: () => continueAsGuest(context),
                      ),
                      const SizedBox(height: 28),
                      AccSwitchLink(
                        question: 'Sudah punya akun?',
                        linkText: 'Masuk',
                        onTap: _loading ? null : () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 16),
                      const AccPrivacyNote(),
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

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
    }
  }

  Widget _buildDomicileField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Autocomplete<Location>(
          displayStringForOption: (location) => location.label,
          optionsBuilder: (value) {
            final query = value.text.trim().toLowerCase();
            if (query.isEmpty) return const Iterable<Location>.empty();
            return _locations
                .where(
                  (location) => location.label.toLowerCase().contains(query),
                )
                .take(20);
          },
          onSelected: (location) {
            setState(() => _domicile = location);
            _clearServerError('domicile_code');
          },
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              enabled: !_locationsLoading,
              style: accFieldText,
              decoration: accInputDecoration(
                hint: 'Ketik kota/kabupaten, mis. Depok',
                helper: _locationsLoading
                    ? 'Memuat daftar kota...'
                    : 'Ketik lalu pilih dari daftar rekomendasi.',
                suffix: _locationsLoading
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
              onChanged: (text) {
                // Mengetik ulang membatalkan pilihan: harus memilih dari daftar lagi.
                if (_domicile != null && text != _domicile!.label) {
                  setState(() => _domicile = null);
                }
              },
              validator: (_) {
                if (_domicile == null) {
                  return 'Pilih domisili dari daftar rekomendasi.';
                }
                return _serverErrors['domicile_code'];
              },
            );
          },
        ),
        if (_locationsError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _locationsError!,
                    style: const TextStyle(
                      color: AccColors.berry,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _locationsLoading ? null : _loadLocations,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Panel gradasi + tagline (.acc-register-hero), versi ringkas untuk layar HP.
class _RegisterHero extends StatelessWidget {
  const _RegisterHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AccGradients.registerHero,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 10),
            blurRadius: 15,
            spreadRadius: -3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Swap what you have.\nRefresh your wardrobe.',
            style: TextStyle(
              color: AccColors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF7DD3FC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.sync_rounded, color: AccColors.plum, size: 26),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Satu pakaian.\nBanyak kemungkinan.',
                    style: TextStyle(
                      color: AccColors.plum,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Atur lemari, rencanakan outfit, dan temukan teman untuk bertukar '
            'pakaian. Semua dalam satu tempat.',
            style: TextStyle(
              color: AccColors.white.withValues(alpha: 0.95),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
