import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../widgets/module_screen.dart';
import 'login.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    final request = context.read<CookieRequest>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loggingOut = true);

    String message = 'Kamu sudah keluar.';
    try {
      final response = await request.logout(apiUrl('/auth/logout/'));
      if (response['status'] == true) message = response['message'] ?? message;
    } catch (_) {
      // Server tidak terjangkau: tetap keluar di perangkat ini.
    }

    // pbp_django_auth belum menghapus cookie yang tersimpan saat logout;
    // bersihkan supaya aplikasi tidak menganggap masih login saat dibuka lagi.
    request.loggedIn = false;
    request.jsonData = {};
    request.cookies = {};
    request.headers.remove('cookie');
    await request.persist('{}');

    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<CookieRequest>().getJsonData();
    final name = user['display_name'] ?? user['username'];

    return Scaffold(
      appBar: AppBar(title: const Text('Akun & Profil')),
      body: ListView(
        children: [
          if (name != null)
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(
                '$name',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('@${user['username']}'),
            ),
          const ModuleScreen(
            title: 'Akun & Profil',
            description:
                'Kelola informasi profil, preferensi gaya, dan keamanan akun.',
            icon: Icons.account_circle_outlined,
            emptyTitle: 'Profil akan tampil di sini',
            emptyDescription:
                'Informasi profil akan dimuat dari backend PWS setelah endpoint '
                'profil tersambung.',
            features: [
              'Registrasi, login, dan logout.',
              'Lihat dan ubah profil serta preferensi ukuran.',
              'Kelola keamanan dan pengaturan akun.',
            ],
            shrinkWrap: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loggingOut ? null : _logout,
                    icon: const Icon(Icons.logout),
                    label: Text(_loggingOut ? 'Keluar...' : 'Keluar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
