import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'account/widgets/login_required_view.dart';
import 'digital_wardrobe/data/wardrobe_api.dart';
import 'items_for_swap/items_for_swap_routes.dart';
import 'screens/account_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/items_for_swap_screen.dart';
import 'screens/login.dart';
import 'screens/outfit_calendar_screen.dart';
import 'screens/swap_requests_screen.dart';
import 'screens/wardrobe_screen.dart';
import 'services/auth_state.dart';
import 'swap_requests/state/swap_unread_counter.dart';
import 'swap_requests/swap_request_routes.dart';
import 'theme/pink_theme.dart';
import 'widgets/app_nav.dart';
import 'widgets/site_header.dart';
import 'widgets/site_nav_bar.dart';
import 'widgets/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tema pilihan terakhir (standar / pink), seperti localStorage di website.
  await ThemeController.instance.load();
  runApp(const SwapDrobeApp());
}

/// Latar halaman tema standar (--sw-cream di website).
const _pageColor = Color(0xFFF7F5F0);

class SwapDrobeApp extends StatelessWidget {
  const SwapDrobeApp({super.key, this.themeController});

  /// Untuk test; aplikasi memakai [ThemeController.instance].
  final ThemeController? themeController;

  static ThemeData buildTheme({required bool pink}) {
    const plum = Color(0xFF8C3F5B);
    const page = _pageColor;
    final palette = pink ? SwPalette.pink : SwPalette.light;
    return ThemeData(
      useMaterial3: true,
      // Font Poppins seperti website SwapDrobe (didaftarkan di pubspec.yaml).
      fontFamily: 'Poppins',
      colorScheme: ColorScheme.fromSeed(seedColor: plum),
      scaffoldBackgroundColor: palette.page(page),
      appBarTheme: AppBarTheme(
        backgroundColor: pink ? PinkColors.header : Colors.white,
        foregroundColor: const Color(0xFF34252B),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        // .sw-header di tema pink: garis bawah tipis berwarna berry.
        shape: pink
            ? const Border(bottom: BorderSide(color: Color(0x29AF3F5F)))
            : null,
      ),
      // Isi input (.wd-input, .acc-* input, .sr-input...). Tema pink: #FFF0F2.
      inputDecorationTheme: InputDecorationTheme(
        fillColor: palette.input(Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: pink ? PinkColors.surface : null,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: pink ? PinkColors.surface : null,
      ),
      popupMenuTheme: PopupMenuThemeData(color: pink ? PinkColors.menu : null),
      // Tema pink: tiap halaman dilatari gradasi .sw-page (theme-pink.css).
      pageTransitionsTheme: SwPageTransitionsBuilder.theme(),
      extensions: [palette],
    );
  }

  @override
  Widget build(BuildContext context) {
    // State login (token) dan klien API dipakai bersama seluruh aplikasi
    // (pola MultiProvider Tutorial 10).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
        Provider(create: (context) => WardrobeApi(context.read<AuthState>())),
      ],
      child: ValueListenableBuilder<bool>(
        valueListenable: themeController ?? ThemeController.instance,
        builder: (context, pink, _) => MaterialApp(
          title: 'SwapDrobe',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(pink: pink),
          // Pergantian tema dianimasikan seperti transisi 180 ms di website.
          themeAnimationDuration: const Duration(milliseconds: 180),
          home: const AuthGate(),
        ),
      ),
    );
  }
}

/// Halaman awal: splash beranimasi, lalu AppShell kalau token login tersimpan,
/// selain itu halaman Login.
///
/// Token dimuat bersamaan dengan animasi splash. Halaman berikutnya dibuka
/// setelah keduanya selesai (kalau token belum termuat, splash tetap tampil).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _restored = false;
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthState>().init().whenComplete(() {
      if (mounted) setState(() => _restored = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget page;
    if (!_restored || !_splashDone) {
      page = Scaffold(
        key: const ValueKey('splash'),
        backgroundColor: context.sw.page(_pageColor),
        body: SwapDrobeSplash(
          onFinished: () => setState(() => _splashDone = true),
        ),
      );
    } else if (context.read<AuthState>().isLoggedIn) {
      page = const AppShell();
    } else {
      page = const LoginPage();
    }
    // Pindah dari splash ke halaman berikutnya dengan fade halus.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: page,
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _screens = <Widget>[
    ExploreScreen(),
    WardrobeScreen(),
    OutfitCalendarScreen(),
    ItemsForSwapScreen(),
    SwapRequestsScreen(),
  ];

  static const _guestLockedLabels = [
    'Lemari Saya',
    'Kalender Outfit',
    'Item Swap Saya',
    'Permintaan Swap',
  ];

  @override
  void initState() {
    super.initState();
    // Tombol "Jelajahi pakaian" di modul Swap Request membuka tab Jelajahi.
    SwapRequestNav.openExplore = () => setState(() => _selectedIndex = 0);
    // Tombol "Kelola Items for Swap" di Lemari membuka tab Item Swap.
    ItemsForSwapNav.openTab = () => setState(() => _selectedIndex = 3);
    AppNav.selectTab = (index) => setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    SwapRequestNav.openExplore = null;
    ItemsForSwapNav.openTab = null;
    AppNav.selectTab = null;
    super.dispose();
  }

  Future<void> _openAccount() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const AccountScreen()),
    );
    // Tombol "Atur pakaian swap kamu" di Profil membuka tab Item Swap.
    if (result == openItemsForSwapResult && mounted) {
      setState(() => _selectedIndex = 3);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Transparan di tema pink supaya gradasi halaman terlihat.
      backgroundColor: context.sw.page(_pageColor),
      // Header website (.sw-header): logo, Disukai, tema pink, menu akun.
      appBar: SiteHeader(onOpenProfile: _openAccount),
      body: IndexedStack(
        index: _selectedIndex,
        // Tamu ("Lanjutkan Tanpa Akun") hanya bisa membuka Jelajahi; modul lain
        // butuh login, sama seperti website yang mengarahkan ke halaman Login.
        children: context.read<AuthState>().isLoggedIn
            ? _screens
            : [
                _screens.first,
                for (final label in _guestLockedLabels)
                  LoginRequiredView(feature: label),
              ],
      ),
      // Navigasi modul seperti .sw-nav di website (label, ikon, warna sama).
      bottomNavigationBar: SiteNavBar(
        selectedIndex: _selectedIndex,
        onSelected: (index) {
          setState(() => _selectedIndex = index);
          // Tab Permintaan Swap dibuka: muat ulang daftar & badge notifikasi.
          if (index == 4) SwapRequestNav.requestReload();
        },
        // Badge merah di menu "Permintaan Swap".
        badgeIndex: 4,
        badgeCount: SwapUnreadCounter.instance,
      ),
    );
  }
}
