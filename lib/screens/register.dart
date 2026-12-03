import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import 'login.dart';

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
        navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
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

  InputDecoration _decoration(
    String label,
    IconData icon, {
    String? helper,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 3,
      errorMaxLines: 4,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Buat akun SwapDrobe',
                      subtitle: 'Kelola lemarimu dan mulai tukar pakaian.',
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _usernameController,
                      decoration: _decoration('Username', Icons.person_outline),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _clearServerError('username'),
                      validator: _check(
                        'username',
                        (v) =>
                            v.trim().isEmpty ? 'Username wajib diisi.' : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _decoration(
                        'Nomor HP',
                        Icons.phone_outlined,
                        helper: 'Contoh: 081234567890',
                      ),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _clearServerError('phone_number'),
                      validator: _check(
                        'phone_number',
                        (v) =>
                            v.trim().isEmpty ? 'Nomor HP wajib diisi.' : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildDomicileField(),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password1Controller,
                      obscureText: _obscure,
                      decoration: _decoration(
                        'Password',
                        Icons.lock_outline,
                        helper: 'Minimal 8 karakter, tidak boleh hanya angka.',
                        suffix: IconButton(
                          tooltip: _obscure
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _clearServerError('password1'),
                      validator: _check(
                        'password1',
                        (v) => v.isEmpty ? 'Password wajib diisi.' : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password2Controller,
                      obscureText: _obscure,
                      decoration: _decoration(
                        'Konfirmasi password',
                        Icons.lock_outline,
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
                    if (_serverErrors['__all__'] != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _serverErrors['__all__']!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _loading ? null : () => _register(request),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Daftar'),
                    ),
                  ],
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
              decoration: _decoration(
                'Domisili (kab/kota)',
                Icons.location_on_outlined,
                helper: _locationsLoading
                    ? 'Memuat daftar kota...'
                    : 'Ketik lalu pilih dari daftar, mis. "Depok".',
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
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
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
