import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../account/account_theme.dart';
import '../account/models/user_profile.dart';
import '../account/widgets/auth_widgets.dart';
import '../config.dart';
import 'login.dart';
import 'register.dart';

/// Hasil pop halaman Akun: buka tab Item Swap (tombol "Atur pakaian swap kamu").
const openItemsForSwapResult = 'open-items-for-swap';

/// Halaman "Profil Saya" (sama dengan templates/accounts/profile.html di web).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  UserProfile? _profile;
  String? _error;
  bool _loading = false;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    if (context.read<CookieRequest>().loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load() async {
    final request = context.read<CookieRequest>();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await request.get(apiUrl('/auth/profile/'));
      if (!mounted) return;
      if (response is Map<String, dynamic> && response['status'] == true) {
        setState(() => _profile = UserProfile.fromJson(response));
      } else {
        setState(
          () => _error =
              'Sesi kamu sudah berakhir. Silakan keluar lalu masuk lagi.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = 'Profil belum bisa dimuat. Periksa koneksi internetmu.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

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
    final loggedIn = context.read<CookieRequest>().loggedIn;

    return Theme(
      data: accountTheme(context),
      child: Scaffold(
        backgroundColor: AccColors.cream,
        appBar: AppBar(
          title: const Text(
            'Akun & Profil',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: AccColors.cream,
          foregroundColor: AccColors.navy,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: loggedIn ? _buildProfile() : const _GuestView(),
      ),
    );
  }

  Widget _buildProfile() {
    final profile = _profile;
    final children = <Widget>[
      _ProfileHero(
        child: profile != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _IdentityCard(profile: profile),
                  const SizedBox(height: 20),
                  _StatCard(
                    label: 'Pakaian tersedia untuk swap',
                    value: profile.swapCount,
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'Swap selesai',
                    value: profile.completedSwapCount,
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'Like didapatkan',
                    value: profile.likesReceivedCount,
                  ),
                ],
              )
            : _HeroStatus(loading: _loading, error: _error, onRetry: _load),
      ),
      if (profile != null) ...[
        const SizedBox(height: 24),
        _PrivacyCard(wardrobeCount: profile.wardrobeCount),
      ],
      const SizedBox(height: 24),
      OutlinedButton.icon(
        onPressed: _loggingOut ? null : _logout,
        icon: const Icon(Icons.logout),
        label: Text(_loggingOut ? 'Keluar...' : 'Keluar'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AccColors.berry,
          side: BorderSide(color: AccColors.berry.withValues(alpha: 0.4)),
          backgroundColor: AccColors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kontainer gradasi berry-ungu dengan judul "Profil Saya" (.acc-hero).
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AccGradients.profileHero,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AccColors.navy.withValues(alpha: 0.45),
            offset: const Offset(0, 20),
            blurRadius: 48,
            spreadRadius: -20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'AKUN & KOLEKSI',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
              color: AccColors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: AccColors.white,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _HeroStatus extends StatelessWidget {
  const _HeroStatus({
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AccColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: error == null || loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AccColors.slate),
                ),
                const SizedBox(height: 12),
                TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
              ],
            ),
    );
  }
}

/// Kartu putih identitas + preferensi (.acc-identity), tanpa nomor HP.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final muted = AccColors.slate.withValues(alpha: 0.7);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AccColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccAvatar(name: profile.name, imageUrl: profile.profilePicture),
          const SizedBox(height: 18),
          Text(
            profile.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AccColors.navy,
            ),
          ),
          Text(
            '@${profile.username}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AccColors.berry,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AccColors.plum,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    profile.domicile.isEmpty
                        ? 'Domisili belum diisi'
                        : profile.domicile,
                    style: TextStyle(
                      fontSize: 12,
                      color: profile.domicile.isEmpty ? muted : AccColors.slate,
                      fontStyle: profile.domicile.isEmpty
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ],
              ),
              if (profile.joinedLabel != null) ...[
                const Text(
                  '·',
                  style: TextStyle(fontSize: 12, color: AccColors.slate),
                ),
                Text(
                  'Bergabung ${profile.joinedLabel}',
                  style: const TextStyle(fontSize: 12, color: AccColors.slate),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            profile.bio.isEmpty ? 'Belum ada biografi.' : profile.bio,
            style: profile.bio.isEmpty
                ? TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: muted,
                  )
                : TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: AccColors.navy.withValues(alpha: 0.9),
                  ),
          ),
          const SizedBox(height: 18),
          _PrefPill(
            label: 'Ukuran pakaian favorit',
            labelColor: AccColors.berry,
            background: AccColors.blush,
            value: profile.clothingSizes.isEmpty
                ? 'Belum diisi'
                : profile.clothingSizes.join(', '),
          ),
          const SizedBox(height: 10),
          _PrefPill(
            label: 'Ukuran alas kaki favorit',
            labelColor: AccColors.navy,
            background: AccColors.lilac.withValues(alpha: 0.75),
            value: profile.shoeSizes.isEmpty
                ? 'Belum diisi'
                : profile.shoeSizes.map((size) => 'EU $size').join(', '),
          ),
          const SizedBox(height: 10),
          _PrefPill(
            label: 'Gaya',
            labelColor: AccColors.plum,
            background: AccColors.prefStyle,
            value: profile.styles.isEmpty
                ? 'Belum dipilih'
                : profile.styles.join(', '),
          ),
        ],
      ),
    );
  }
}

/// Badge preferensi berbentuk pil (.acc-pref).
class _PrefPill extends StatelessWidget {
  const _PrefPill({
    required this.label,
    required this.labelColor,
    required this.background,
    required this.value,
  });

  final String label;
  final Color labelColor;
  final Color background;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: label,
              style: TextStyle(fontWeight: FontWeight.w700, color: labelColor),
            ),
            TextSpan(
              text: '  ·  ',
              style: TextStyle(color: labelColor.withValues(alpha: 0.6)),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 12, color: AccColors.navy),
      ),
    );
  }
}

/// Kartu statistik putih (.acc-stat).
class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AccColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AccColors.slate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AccColors.navy,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu "Yang pribadi, tetap di lemarimu." (.acc-privacy).
class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({required this.wardrobeCount});

  final int wardrobeCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AccColors.blush, Color(0xFFF3E4F8), Color(0xFFE6E4FA)],
        ),
        border: Border.all(color: AccColors.plum.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AccColors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: AccColors.berry,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Yang pribadi, tetap di lemarimu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AccColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              'Hanya pakaian yang kamu tawarkan untuk swap yang muncul di '
              'profil publik. Pakaian di lemari ($wardrobeCount item), outfit, '
              'dan kalender outfit-mu tersimpan selalu pribadi.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.6,
                color: AccColors.slate,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _PillButton(
            label: 'Atur pakaian swap kamu',
            onPressed: () => Navigator.of(context).pop(openItemsForSwapResult),
          ),
        ],
      ),
    );
  }
}

/// Tombol pil navy holo (.sw-btn-holo berbentuk pil).
class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AccGradients.holoButton,
        borderRadius: radius,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              label,
              style: const TextStyle(
                color: AccColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tampilan Akun untuk tamu ("Lanjutkan Tanpa Akun").
class _GuestView extends StatelessWidget {
  const _GuestView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _ProfileHero(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AccColors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AccAvatar(name: '?', size: 80)),
                    const SizedBox(height: 16),
                    const Text(
                      'Kamu belum masuk',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AccColors.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masuk atau buat akun untuk mengelola lemari, '
                      'menyimpan outfit, dan bertukar pakaian.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AccColors.slate),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: _PillButton(
                        label: 'Masuk',
                        onPressed: () => Navigator.of(context)
                            .pushAndRemoveUntil(
                              MaterialPageRoute<void>(
                                builder: (_) => const LoginPage(),
                              ),
                              (route) => false,
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AccSwitchLink(
                      question: 'Belum punya akun?',
                      linkText: 'Daftar sekarang',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RegisterPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
