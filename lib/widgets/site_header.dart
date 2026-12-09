import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../account/models/user_profile.dart';
import '../account/screens/account_settings_screen.dart';
import '../explore/screens/liked_items_page.dart';
import '../explore/widgets/auth_required_dialog.dart';
import '../screens/account_screen.dart';
import '../screens/login.dart';
import '../theme/pink_theme.dart';
import 'app_nav.dart';
import 'theme_toggle.dart';
import '../services/auth_state.dart';
import '../digital_wardrobe/data/wardrobe_api.dart';

const _navy = Color(0xFF171F63); // --sw-navy
const _berry = Color(0xFFAF3F5F); // --sw-berry
const _plum = Color(0xFF6063B4); // --sw-plum
const _slate = Color(0xFF56546A); // --sw-slate
const _blush = Color(0xFFEDDFEE); // --sw-blush

/// .sw-avatar: gradasi berry → lilac → biru.
const _avatarGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_berry, Color(0xFFC9A6E8), Color(0xFF9FB4F0)],
);

/// Profil pengguna yang sedang login untuk menu akun di header
/// (nama, foto, jumlah items for swap). Dimuat ulang setelah profil diubah.
class CurrentUser {
  CurrentUser._();

  static final profile = ValueNotifier<UserProfile?>(null);

  static Future<void> refresh(WardrobeApi api) async {
    if (!api.auth.isLoggedIn) {
      profile.value = null;
      return;
    }
    try {
      final response = await api.get('/auth/profile/');
      if (response is Map<String, dynamic> && response['status'] == true) {
        profile.value = UserProfile.fromJson(response);
      }
    } catch (_) {
      // Menu akun tetap bisa dibuka dengan data terakhir.
    }
  }
}

/// Header website (.sw-header di templates/base.html): logo Swapdrobe,
/// "Swap your fits" (mulai 640px), tombol Disukai, toggle tema pink, dan menu
/// akun (garis tiga + avatar). Di halaman yang dibuka di atas halaman utama
/// ada tombol kembali di kiri logo.
class SiteHeader extends StatelessWidget implements PreferredSizeWidget {
  const SiteHeader({this.onOpenProfile, super.key});

  /// Membuka Profil Saya. Kosong = buka halaman Profil di atas halaman ini.
  final VoidCallback? onOpenProfile;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  static Future<void> openProfile(BuildContext context) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const AccountScreen()),
    );
    // "Atur pakaian swap kamu" di Profil membuka tab Item Swap.
    if (result == openItemsForSwapResult && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      AppNav.selectTab?.call(3);
    }
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppNav.selectTab?.call(0);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();
    final sm = MediaQuery.sizeOf(context).width >= 640;
    final pink = context.sw.isPink;
    final canPop = Navigator.of(context).canPop();

    return Material(
      color: pink ? PinkColors.header : Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: pink
                    ? const Color(0x29AF3F5F)
                    : _navy.withValues(alpha: 0.08),
              ),
            ),
          ),
          padding: EdgeInsets.only(left: canPop ? 4 : (sm ? 24 : 16)),
          child: Row(
            children: [
              if (canPop)
                IconButton(
                  tooltip: 'Kembali',
                  color: _navy,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              // Logo: ikon holo + tulisan "swapdrobe" (SVG yang sama dengan web).
              Flexible(
                child: Semantics(
                  button: true,
                  label: 'Swapdrobe, ke beranda',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => _goHome(context),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SvgPicture.asset(
                          'assets/images/swapdrobe_logo.svg',
                          height: sm ? 36 : 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: sm ? 16 : 8),
              if (sm) ...[
                InkWell(
                  onTap: () => _goHome(context),
                  child: const Text(
                    'Swap your fits',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w500,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
              SizedBox(
                width: sm ? 40 : 36,
                height: sm ? 40 : 36,
                child: IconButton(
                  tooltip: 'Pakaian yang kamu sukai',
                  padding: EdgeInsets.zero,
                  color: _navy,
                  hoverColor: _blush,
                  onPressed: () => auth.isLoggedIn
                      ? openLikedItems(context)
                      : showAuthRequiredDialog(context),
                  icon: Icon(Icons.favorite_border_rounded, size: sm ? 22 : 20),
                ),
              ),
              SizedBox(width: sm ? 16 : 10),
              const ThemeToggle(),
              SizedBox(width: sm ? 16 : 10),
              if (auth.isLoggedIn)
                _AccountButton(
                  onOpenProfile: onOpenProfile ?? () => openProfile(context),
                )
              else
                _SignInButton(),
              SizedBox(width: sm ? 24 : 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// .sw-signin: tombol "Sign In" berry untuk pengunjung.
class _SignInButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (route) => false,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: _berry,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: const Text('Sign In'),
    );
  }
}

/// Avatar bulat: foto profil atau huruf awal username (.sw-avatar).
class SiteAvatar extends StatelessWidget {
  const SiteAvatar({required this.profile, required this.size, super.key});

  final UserProfile? profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final picture = profile?.profilePicture;
    final username = profile?.username ?? '';
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: _avatarGradient,
      ),
      child: picture != null
          ? Image.network(
              picture,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            )
          : Text(
              username.isEmpty ? '' : username[0].toUpperCase(),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: size >= 48 ? 18 : 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
    );
  }
}

/// .sw-account__toggle: pil bergaris berisi ikon garis tiga + avatar.
class _AccountButton extends StatefulWidget {
  const _AccountButton({required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  State<_AccountButton> createState() => _AccountButtonState();
}

class _AccountButtonState extends State<_AccountButton> {
  @override
  void initState() {
    super.initState();
    if (CurrentUser.profile.value == null) {
      CurrentUser.refresh(context.read<WardrobeApi>());
    }
  }

  Future<void> _openMenu() async {
    // Jumlah items for swap bisa berubah dari tab lain; muat ulang di latar.
    CurrentUser.refresh(context.read<WardrobeApi>());
    final box = context.findRenderObject() as RenderBox?;
    final bottomRight = box == null
        ? Offset.zero
        : box.localToGlobal(box.size.bottomRight(Offset.zero));
    final screen = MediaQuery.sizeOf(context);
    final choice = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup menu akun',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (dialogContext, _, _) => Stack(
        children: [
          Positioned(
            top: bottomRight.dy + 8,
            right: (screen.width - bottomRight.dx).clamp(16, screen.width),
            child: ValueListenableBuilder<UserProfile?>(
              valueListenable: CurrentUser.profile,
              builder: (_, profile, _) => _AccountMenu(
                profile: profile,
                width: (screen.width - 32).clamp(0, 320),
              ),
            ),
          ),
        ],
      ),
      transitionBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'profile':
        widget.onOpenProfile();
      case 'settings':
        final message = await openAccountSettings(context);
        if (!mounted) return;
        CurrentUser.refresh(context.read<WardrobeApi>());
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      case 'logout':
        await logoutAndGoToLogin(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sedikit lebih kecil di HP supaya header tidak berdempetan.
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return ValueListenableBuilder<UserProfile?>(
      valueListenable: CurrentUser.profile,
      builder: (context, profile, _) => Tooltip(
        message: 'Menu akun',
        child: Material(
          color: Colors.transparent,
          shape: StadiumBorder(
            side: BorderSide(color: _navy.withValues(alpha: 0.2)),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: _openMenu,
            child: SizedBox(
              height: sm ? 44 : 40,
              child: Padding(
                padding: EdgeInsets.only(left: sm ? 12 : 10, right: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.menu_rounded, size: sm ? 20 : 18, color: _navy),
                    SizedBox(width: sm ? 8 : 6),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.white, spreadRadius: 2),
                        ],
                      ),
                      child: SiteAvatar(profile: profile, size: sm ? 36 : 32),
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
}

/// .sw-account__menu: kartu profil singkat + Pengaturan + Log Out.
class _AccountMenu extends StatelessWidget {
  const _AccountMenu({required this.profile, required this.width});

  final UserProfile? profile;
  final double width;

  @override
  Widget build(BuildContext context) {
    final pink = context.sw.isPink;
    final username = profile?.username ?? '';
    final name = profile?.name ?? '';
    final hasDisplayName = name.isNotEmpty && name != username;

    Widget link({
      required IconData icon,
      required String label,
      required String value,
      Color color = _navy,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: _blush,
        onTap: () => Navigator.of(context).pop(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Material(
      color: pink ? PinkColors.menu : Colors.white,
      elevation: 12,
      shadowColor: _navy.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              hoverColor: _blush,
              onTap: () => Navigator.of(context).pop('profile'),
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: _navy.withValues(alpha: 0.1)),
                      ),
                    ),
                    child: Row(
                      children: [
                        SiteAvatar(profile: profile, size: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    if (hasDisplayName) ...[
                                      TextSpan(text: '$name '),
                                      TextSpan(
                                        text: '@$username',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: _slate,
                                        ),
                                      ),
                                    ] else
                                      TextSpan(text: '@$username'),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  height: 24 / 16,
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${profile?.swapCount ?? 0}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const TextSpan(text: ' items for swap'),
                                  ],
                                ),
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  height: 16 / 12,
                                  color: _plum,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // .sw-account__stripe
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Container(
                      height: 4,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _berry,
                            Color(0xFFC9A6E8),
                            Color(0xFF9FB4F0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  link(
                    icon: Icons.manage_accounts_outlined,
                    label: 'Pengaturan Profil/Akun',
                    value: 'settings',
                  ),
                  link(
                    icon: Icons.logout_rounded,
                    label: 'Log Out',
                    value: 'logout',
                    color: _berry,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
