import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../digital_wardrobe/data/wardrobe_repository.dart';
import '../digital_wardrobe/screens/wardrobe_home_screen.dart';
import '../digital_wardrobe/state/wardrobe_provider.dart';
import '../digital_wardrobe/wardrobe_theme.dart';
import '../items_for_swap/items_for_swap_routes.dart';
import 'login.dart';

/// Tab "Lemari" di AppShell: modul Digital Wardrobe.
///
/// Membuat [WardrobeProvider] sekali (state tetap ada saat pindah tab karena
/// AppShell memakai IndexedStack) dan memakai [CookieRequest] yang sama dengan
/// login, sehingga semua request membawa sesi Django user yang sedang masuk.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  late final CookieRequest _request = context.read<CookieRequest>();
  late final WardrobeProvider _provider = WardrobeProvider(
    repository: WardrobeRepository(WardrobeApi(_request)),
    // Cache lemari dikaitkan dengan sesi login supaya tidak tertukar antarakun.
    ownerKey: () => _request.cookies['sessionid']?.value ?? '',
  )..onSessionExpired = _onSessionExpired;

  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load();
    });
    // Pakaian pindah ke / kembali dari Items for Swap: muat ulang lemari.
    ItemsForSwapNav.changed.addListener(_onSwapChanged);
  }

  void _onSwapChanged() {
    if (mounted) _provider.refresh();
  }

  @override
  void dispose() {
    ItemsForSwapNav.changed.removeListener(_onSwapChanged);
    _provider.dispose();
    super.dispose();
  }

  /// Sesi Django habis: bersihkan sesi di perangkat lalu kembali ke Login
  /// (langkah yang sama dengan tombol Keluar di halaman Akun).
  Future<void> _onSessionExpired() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    final navigator = Navigator.of(context);
    _request.loggedIn = false;
    _request.jsonData = {};
    _request.cookies = {};
    _request.headers.remove('cookie');
    await _request.persist('{}');
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WardrobeProvider>.value(
      value: _provider,
      child: const WardrobeTheme(child: WardrobeHomeScreen()),
    );
  }
}
