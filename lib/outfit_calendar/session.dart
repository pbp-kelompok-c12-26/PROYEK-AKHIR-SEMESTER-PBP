import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../screens/login.dart';

/// Dipanggil saat server bilang sesi login sudah habis (401/403):
/// hapus sesi yang tersimpan, lalu kembali ke halaman Login.
/// Caranya sama dengan modul Digital Wardrobe (`wardrobe_screen.dart`).
Future<void> goToLoginAfterSessionExpired(BuildContext context) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final request = context.read<CookieRequest>();

  request.loggedIn = false;
  request.jsonData = {};
  request.cookies = {};
  request.headers.remove('cookie');
  await request.persist('{}');

  messenger.showSnackBar(
    const SnackBar(content: Text('Sesi kamu sudah habis. Silakan masuk lagi.')),
  );
  navigator.pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    (route) => false,
  );
}

/// Pesan error yang ramah untuk ditampilkan ke user.
String friendlyError(Object? error) {
  if (error is ApiException) return error.message;
  if (error is NetworkException) return error.message;
  if (error is SessionExpiredException) return error.message;
  return 'Terjadi kesalahan. Coba lagi.';
}
