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
import 'widgets/app_nav.dart';

void main() {
  runApp(const SwapDrobeApp());
}

class SwapDrobeApp extends StatelessWidget {
  const SwapDrobeApp({super.key});

  @override
  Widget build(BuildContext context) {
    const plum = Color(0xFF8C3F5B);

    // Satu CookieRequest untuk seluruh aplikasi (pola Tutorial 8):
    // menyimpan cookie sesi Django supaya semua modul memakai login yang sama.
    return Provider(
      create: (_) => CookieRequest(),
      child: MaterialApp(
        title: 'SwapDrobe',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          // Font Poppins seperti website SwapDrobe (didaftarkan di pubspec.yaml).
          fontFamily: 'Poppins',
          colorScheme: ColorScheme.fromSeed(seedColor: plum),
          scaffoldBackgroundColor: const Color(0xFFFFFAFC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFFFAFC),
            foregroundColor: Color(0xFF34252B),
            elevation: 0,
            surfaceTintColor: Colors.transparent,
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Color(0xFFFFFAFC),
            indicatorColor: Color(0xFFF2DCE5),
          ),
        ),
        home: const AuthGate(),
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
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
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
            const Text(
              'SwapDrobe',
              style: TextStyle(fontWeight: FontWeight.w700),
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
