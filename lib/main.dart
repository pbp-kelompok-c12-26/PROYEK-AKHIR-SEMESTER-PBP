import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'account/widgets/login_required_view.dart';
import 'explore/screens/liked_items_page.dart';
import 'explore/widgets/auth_required_dialog.dart';
import 'items_for_swap/items_for_swap_routes.dart';
import 'screens/account_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/items_for_swap_screen.dart';
import 'screens/login.dart';
import 'screens/outfit_calendar_screen.dart';
import 'screens/swap_requests_screen.dart';
import 'screens/wardrobe_screen.dart';
import 'swap_requests/state/swap_unread_counter.dart';
import 'swap_requests/swap_request_routes.dart';
import 'theme/pink_theme.dart';
import 'widgets/app_nav.dart';
import 'widgets/theme_toggle.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tema pilihan terakhir (standar / pink), seperti localStorage di website.
  await ThemeController.instance.load();
  runApp(const SwapDrobeApp());
}

/// Latar halaman tema standar.
const _pageColor = Color(0xFFFFFAFC);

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
        backgroundColor: pink ? PinkColors.header : page,
        foregroundColor: const Color(0xFF34252B),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        // .sw-header di tema pink: garis bawah tipis berwarna berry.
        shape: pink
            ? const Border(bottom: BorderSide(color: Color(0x29AF3F5F)))
            : null,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pink ? PinkColors.header : page,
        indicatorColor: pink
            ? PinkColors.navIndicator
            : const Color(0xFFF2DCE5),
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
    // Satu CookieRequest untuk seluruh aplikasi (pola Tutorial 8):
    // menyimpan cookie sesi Django supaya semua modul memakai login yang sama.
    return Provider(
      create: (_) => CookieRequest(),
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

/// Halaman awal: AppShell kalau sesi login tersimpan, selain itu halaman Login.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final request = context.read<CookieRequest>();
    return FutureBuilder<void>(
      future: request.init(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: context.sw.page(_pageColor),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return request.loggedIn ? const AppShell() : const LoginPage();
      },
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
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.checkroom_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            // Wordmark website: "swapdrobe" huruf kecil. Flexible + scaleDown
            // supaya tidak terpotong di layar sempit (ada 3 tombol di kanan).
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'swapdrobe',
                  semanticsLabel: 'SwapDrobe',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Ikon hati di navbar website -> halaman "Pakaian yang kamu sukai".
          IconButton(
            tooltip: 'Disukai',
            onPressed: () => context.read<CookieRequest>().loggedIn
                ? openLikedItems(context)
                : showAuthRequiredDialog(context),
            icon: const Icon(Icons.favorite_border_rounded),
          ),
          // Tombol tema pink di antara Disukai dan Akun, seperti navbar website.
          const ThemeToggle(),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Akun dan profil',
            onPressed: _openAccount,
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        // Tamu ("Lanjutkan Tanpa Akun") hanya bisa membuka Jelajahi; modul lain
        // butuh login, sama seperti website yang mengarahkan ke halaman Login.
        children: context.read<CookieRequest>().loggedIn
            ? _screens
            : [
                _screens.first,
                for (final label in _guestLockedLabels)
                  LoginRequiredView(feature: label),
              ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          // Tab Request dibuka: muat ulang daftar & badge notifikasi.
          if (index == 4) SwapRequestNav.requestReload();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Jelajahi',
          ),
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom_rounded),
            label: 'Lemari',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Kalender',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz_rounded),
            label: 'Item Swap',
          ),
          NavigationDestination(
            icon: _SwapBadge(child: Icon(Icons.markunread_mailbox_outlined)),
            selectedIcon: _SwapBadge(
              child: Icon(Icons.markunread_mailbox_rounded),
            ),
            label: 'Request',
          ),
        ],
      ),
    );
  }
}

/// Badge merah jumlah perubahan status Swap Request yang belum dilihat
/// (sama dengan badge di menu "Permintaan Swap" pada navbar website).
class _SwapBadge extends StatelessWidget {
  const _SwapBadge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: SwapUnreadCounter.instance,
      builder: (context, count, child) => Badge(
        isLabelVisible: count > 0,
        backgroundColor: const Color(0xFFDC2626),
        label: Text('$count'),
        child: child,
      ),
      child: child,
    );
  }
}
