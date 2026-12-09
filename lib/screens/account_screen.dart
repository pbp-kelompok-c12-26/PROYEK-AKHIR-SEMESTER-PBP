import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../account/account_repository.dart';
import '../account/account_routes.dart';
import '../account/account_theme.dart';
import '../account/screens/account_settings_screen.dart';
import '../account/models/user_profile.dart';
import '../account/widgets/auth_widgets.dart';
import '../digital_wardrobe/widgets/common.dart';
import '../digital_wardrobe/widgets/holo.dart';
import '../explore/widgets/catalog_card.dart';
import '../items_for_swap/items_for_swap_routes.dart';
import '../items_for_swap/models/item_for_swap.dart';
import 'login.dart';
import 'register.dart';
import '../theme/pink_theme.dart';
import '../widgets/site_footer.dart';
import '../widgets/site_header.dart';
import '../digital_wardrobe/data/wardrobe_api.dart';
import '../outfit_calendar/session.dart';
import '../services/auth_state.dart';

/// Hasil pop halaman Akun: buka tab Item Swap (tombol "Atur pakaian swap kamu").
const openItemsForSwapResult = 'open-items-for-swap';

/// Log Out (menu akun header & halaman Profil): cabut token di server, hapus
/// token tersimpan, lalu buka halaman Login.
Future<void> logoutAndGoToLogin(BuildContext context) async {
  final auth = context.read<AuthState>();
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  // Token tetap dihapus dari perangkat walaupun server tidak terjangkau.
  await auth.logout();
  CurrentUser.profile.value = null;
  const message = 'Logout berhasil.';

  navigator.pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    (route) => false,
  );
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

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
  List<ItemForSwap> _listings = const [];

  @override
  void initState() {
    super.initState();
    if (context.read<AuthState>().isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load() async {
    final api = context.read<WardrobeApi>();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await api.get('/auth/profile/');
      if (!mounted) return;
      if (response is Map<String, dynamic> && response['status'] == true) {
        setState(() => _profile = UserProfile.fromJson(response));
        CurrentUser.profile.value = _profile;
        _loadListings();
      } else {
        setState(
          () => _error =
              'Sesi kamu sudah berakhir. Silakan keluar lalu masuk lagi.',
        );
      }
    } on SessionExpiredException {
      // Token sudah tidak berlaku: kembali ke Login, sama seperti modul lain.
      if (mounted) await goToLoginAfterSessionExpired(context);
    } on NetworkException {
      if (mounted) {
        setState(
          () =>
              _error = 'Profil belum bisa dimuat. Periksa koneksi internetmu.',
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Kartu pakaian yang sedang ditawarkan (accounts/partials/listing_card.html).
  Future<void> _loadListings() async {
    try {
      final listings = await AccountRepository.of(context).fetchMyListings();
      if (mounted) setState(() => _listings = listings);
    } catch (_) {
      // Kartu listing bersifat tambahan; profil tetap tampil.
    }
  }

  Future<void> _openSettings() async {
    final message = await openAccountSettings(context);
    if (!mounted || message == null) return;
    showWardrobeToast(context, message);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.read<AuthState>().isLoggedIn;

    return Theme(
      data: accountTheme(context),
      child: Scaffold(
        backgroundColor: context.sw.page(AccColors.cream),
        // Header website yang sama dengan halaman utama.
        appBar: SiteHeader(onOpenProfile: _load),
        body: loggedIn ? _buildProfile() : const _GuestView(),
      ),
    );
  }

  Widget _buildProfile() {
    final profile = _profile;
    final wideScreen = MediaQuery.sizeOf(context).width >= 640;
    final children = <Widget>[
      ProfileHero(
        actions: [
          if (profile != null)
            AccHeroButton(
              label: 'Lihat Profil Publik',
              icon: Icons.visibility_outlined,
              ghost: true,
              onPressed: () => openPublicProfile(context, profile.username),
            ),
          AccHeroButton(
            label: 'Edit dan Atur Profil',
            icon: Icons.manage_accounts_outlined,
            onPressed: _openSettings,
          ),
        ],
        child: profile != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileIdentityCard(profile: profile),
                  SizedBox(height: wideScreen ? 20 : 12),
                  // .acc-stats: 3 kolom mulai 640px; di HP satu kartu ringkas.
                  ProfileStats(
                    children: [
                      ProfileStatCard(
                        label: 'Pakaian tersedia untuk swap',
                        value: profile.swapCount,
                      ),
                      ProfileStatCard(
                        label: 'Swap selesai',
                        value: profile.completedSwapCount,
                      ),
                      ProfileStatCard(
                        label: 'Like didapatkan',
                        value: profile.likesReceivedCount,
                      ),
                    ],
                  ),
                ],
              )
            : ProfileHeroStatus(
                loading: _loading,
                error: _error,
                onRetry: _load,
              ),
      ),
      if (profile != null) ...[
        const SizedBox(height: 24),
        // .acc-listings: kartu privasi jadi sel pertama grid, lalu kartu item.
        _ListingsGrid(
          children: [
            _PrivacyCard(wardrobeCount: profile.wardrobeCount),
            for (final listing in _listings)
              CatalogCard(
                listing: listing,
                isMine: true,
                useDisplayName: true,
                onLike: () {},
                onRequest: () {},
                onOwner: () {},
                onDetail: () => openListingDetail(context, listing.id),
              ),
          ],
        ),
      ],
    ];

    // .sw-main + .acc-page (max-width 72rem, antar bagian 1.5rem).
    final wide = MediaQuery.sizeOf(context).width >= 640;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.only(top: wide ? 40 : 32),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1152),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

/// Kontainer gradasi berry-ungu dengan judul "Profil Saya" (.acc-hero).
class ProfileHero extends StatelessWidget {
  const ProfileHero({
    required this.child,
    this.eyebrow = 'AKUN & KOLEKSI',
    this.title = 'Profil Saya',
    this.actions = const [],
    super.key,
  });

  final Widget child;
  final String eyebrow;
  final String title;

  /// Tombol di kanan judul (.acc-hero__btn / __btn-ghost).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sm = width >= 640;
    // padding .acc-hero: 2rem (>=1024px), 1.75rem (>=640px); di HP lebih
    // rapat (1rem) supaya kartu pink tidak terlalu besar.
    final padding = width >= 1024 ? 32.0 : (sm ? 28.0 : 16.0);
    final radius = BorderRadius.circular(sm ? 32 : 24);

    // .acc-hero__head: judul di kiri, tombol di kanan; turun ke bawah
    // kalau tidak muat (flex-wrap, jarak .75rem).
    final head = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: TextStyle(
                fontSize: sm ? 12 : 11,
                fontWeight: FontWeight.w600,
                letterSpacing: (sm ? 12 : 11) * 0.28,
                color: AccColors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: sm ? 30 : 22,
                fontWeight: FontWeight.w800,
                letterSpacing: (sm ? 30 : 22) * -0.025,
                color: AccColors.white,
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Wrap(spacing: 10, runSpacing: 10, children: actions),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        gradient: AccGradients.profileHero,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AccColors.navy.withValues(alpha: 0.45),
            offset: const Offset(0, 20),
            blurRadius: 48,
            spreadRadius: -20,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // Lapisan cahaya hologram (partials/holo_bg.html).
            const Positioned.fill(child: HoloBackground()),
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: double.infinity, child: head),
                  SizedBox(height: sm ? 20 : 14),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileHeroStatus extends StatelessWidget {
  const ProfileHeroStatus({
    required this.loading,
    required this.error,
    required this.onRetry,
    super.key,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.sw.surface(AccColors.white),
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
/// Susunan:
/// - < 640px: avatar kecil di samping teks (lebih ringkas, tidak perlu banyak
///   scroll), badge preferensi mengalir di bawahnya;
/// - >= 640px: avatar di samping teks;
/// - >= 1024px: badge preferensi pindah ke kanan kartu.
class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sm = width >= 640;
    final lg = width >= 1024;

    final avatar = AccAvatar(
      name: profile.name,
      imageUrl: profile.profilePicture,
      size: sm ? 112 : 72,
    );
    final text = _IdentityText(profile: profile, sm: sm);
    // Avatar di samping teks; di HP rata atas supaya bio panjang tetap rapi.
    final main = Row(
      crossAxisAlignment: sm
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        avatar,
        SizedBox(width: sm ? 24 : 14),
        Expanded(child: text),
      ],
    );
    final prefs = _PrefList(profile: profile, alignEnd: lg, compact: !sm);

    return Container(
      padding: EdgeInsets.all(sm ? 32 : 18),
      decoration: BoxDecoration(
        color: context.sw.surface(AccColors.white),
        borderRadius: BorderRadius.circular(24),
        boxShadow: _softShadow,
      ),
      // .acc-identity__row: kolom (jarak 1.5rem), baris mulai 1024px.
      child: lg
          ? Row(
              children: [
                Expanded(child: main),
                const SizedBox(width: 24),
                prefs,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                main,
                SizedBox(height: sm ? 24 : 16),
                prefs,
              ],
            ),
    );
  }
}

/// Bayangan tipis kartu putih (shadow-sm di website).
final _softShadow = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.05),
    offset: const Offset(0, 1),
    blurRadius: 2,
  ),
];

/// Nama, @username, domisili · tanggal bergabung, dan bio
/// (.acc-identity__text, jarak antarbaris .375rem).
class _IdentityText extends StatelessWidget {
  const _IdentityText({required this.profile, required this.sm});

  final UserProfile profile;
  final bool sm;

  @override
  Widget build(BuildContext context) {
    final muted = AccColors.slate.withValues(alpha: 0.7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          profile.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: sm ? 30 : 20,
            height: 1.25,
            fontWeight: FontWeight.w800,
            color: AccColors.navy,
          ),
        ),
        SizedBox(height: sm ? 6 : 2),
        Text(
          '@${profile.username}',
          style: TextStyle(
            fontSize: sm ? 14 : 12,
            fontWeight: FontWeight.w700,
            color: AccColors.berry,
          ),
        ),
        SizedBox(height: sm ? 8 : 6),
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
                // Flexible: domisili panjang turun ke baris baru, tidak meluber.
                Flexible(
                  child: Text(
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
                ),
              ],
            ),
            if (profile.joinedLabel != null) ...[
              // Di HP tanggal bergabung turun ke baris sendiri (tanpa titik)
              // supaya titik pemisah tidak menggantung di ujung baris.
              if (sm)
                const Text(
                  '·',
                  style: TextStyle(fontSize: 12, color: AccColors.slate),
                ),
              SizedBox(
                width: sm ? null : double.infinity,
                child: Text(
                  'Bergabung ${profile.joinedLabel}',
                  style: const TextStyle(fontSize: 12, color: AccColors.slate),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          profile.bio.isEmpty ? 'Belum ada biografi.' : profile.bio,
          style: profile.bio.isEmpty
              ? TextStyle(
                  fontSize: sm ? 14 : 12,
                  fontStyle: FontStyle.italic,
                  color: muted,
                )
              : TextStyle(
                  fontSize: sm ? 14 : 12,
                  height: 1.625,
                  color: AccColors.navy.withValues(alpha: 0.9),
                ),
        ),
      ],
    );
  }
}

/// Tiga badge preferensi (.acc-prefs, jarak .625rem).
class _PrefList extends StatelessWidget {
  const _PrefList({
    required this.profile,
    required this.alignEnd,
    this.compact = false,
  });

  final UserProfile profile;

  /// Rata kanan saat badge berada di sisi kanan kartu (>= 1024px).
  final bool alignEnd;

  /// Di HP: badge lebih kecil dan mengalir (badge pendek berbagi baris).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pills = _pills();
    if (compact) {
      return Wrap(spacing: 8, runSpacing: 8, children: pills);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < pills.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          pills[i],
        ],
      ],
    );
  }

  List<Widget> _pills() {
    return [
      _PrefPill(
        compact: compact,
        label: 'Ukuran pakaian favorit',
        labelColor: AccColors.berry,
        background: AccColors.blush,
        value: profile.clothingSizes.isEmpty
            ? 'Belum diisi'
            : profile.clothingSizes.join(', '),
      ),
      _PrefPill(
        compact: compact,
        label: 'Ukuran alas kaki favorit',
        labelColor: AccColors.navy,
        background: AccColors.lilac.withValues(alpha: 0.75),
        value: profile.shoeSizes.isEmpty
            ? 'Belum diisi'
            : profile.shoeSizes.map((size) => 'EU $size').join(', '),
      ),
      _PrefPill(
        compact: compact,
        label: 'Gaya',
        labelColor: AccColors.plum,
        background: AccColors.prefStyle,
        value: profile.styles.isEmpty
            ? 'Belum dipilih'
            : profile.styles.join(', '),
      ),
    ];
  }
}

/// Badge preferensi berbentuk pil (.acc-pref).
class _PrefPill extends StatelessWidget {
  const _PrefPill({
    required this.label,
    required this.labelColor,
    required this.background,
    required this.value,
    this.compact = false,
  });

  final String label;
  final Color labelColor;
  final Color background;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 5 : 6,
      ),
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
        style: TextStyle(fontSize: compact ? 11 : 12, color: AccColors.navy),
      ),
    );
  }
}

/// Kartu statistik putih (.acc-stat).
class ProfileStatCard extends StatelessWidget {
  const ProfileStatCard({required this.label, required this.value, super.key});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: context.sw.surface(AccColors.white),
        borderRadius: BorderRadius.circular(16),
        boxShadow: _softShadow,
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
            style: TextStyle(
              fontSize: sm ? 30 : 24,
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
    final sm = MediaQuery.sizeOf(context).width >= 640;
    return Container(
      constraints: const BoxConstraints(minHeight: 320),
      alignment: Alignment.center,
      padding: EdgeInsets.all(sm ? 32 : 24),
      decoration: BoxDecoration(
        boxShadow: _softShadow,
        // .acc-privacy; tema pink: kotak info polos #FCE9ED.
        gradient: context.sw.isPink
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AccColors.blush, Color(0xFFF3E4F8), Color(0xFFE6E4FA)],
              ),
        color: context.sw.isPink ? PinkColors.info : null,
        border: Border.all(
          color: context.sw.infoBorder(AccColors.plum.withValues(alpha: 0.15)),
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          Text(
            'Yang pribadi, tetap di lemarimu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: sm ? 20 : 18,
              fontWeight: FontWeight.w800,
              color: AccColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              'Hanya pakaian yang kamu tawarkan untuk swap yang muncul di '
              'sini. Pakaian di lemari ($wardrobeCount item), outfit, '
              'dan kalender outfit-mu tersimpan selalu pribadi.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.625,
                color: AccColors.slate,
              ),
            ),
          ),
          const SizedBox(height: 24),
          AccPillButton(
            label: 'Atur pakaian swap kamu',
            onPressed: () => Navigator.of(context).pop(openItemsForSwapResult),
          ),
        ],
      ),
    );
  }
}

/// Tombol pil navy holo (.sw-btn-holo berbentuk pil).
class AccPillButton extends StatelessWidget {
  const AccPillButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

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
            child: ProfileHero(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: context.sw.surface(AccColors.white),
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
                      child: AccPillButton(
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

/// Tombol di hero profil: putih (.acc-hero__btn) atau transparan
/// bergaris (.acc-hero__btn-ghost).
class AccHeroButton extends StatelessWidget {
  const AccHeroButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.ghost = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool ghost;

  /// Ikon di depan label, seperti tombol di website (mata / atur profil).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= 640;
    // .acc-hero__btn-ghost: putih 20% + garis putih 35%, padding 1rem.
    // .acc-hero__btn: putih + bayangan navy, padding 1.25rem, ikon berry.
    return Container(
      height: sm ? 40 : 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: ghost
            ? null
            : [
                BoxShadow(
                  color: AccColors.navy.withValues(alpha: 0.45),
                  offset: const Offset(0, 6),
                  blurRadius: 16,
                  spreadRadius: -6,
                ),
              ],
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(0, sm ? 40 : 36),
          backgroundColor: ghost
              ? AccColors.white.withValues(alpha: 0.2)
              : AccColors.white,
          foregroundColor: ghost ? AccColors.white : AccColors.navy,
          padding: EdgeInsets.symmetric(
            horizontal: ghost ? (sm ? 16 : 14) : (sm ? 20 : 16),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: ghost
                ? BorderSide(color: AccColors.white.withValues(alpha: 0.35))
                : BorderSide.none,
          ),
          textStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: sm ? 14 : 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: ghost ? AccColors.white : AccColors.berry,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label)),
          ],
        ),
      ),
    );
  }
}

/// Kartu statistik: bertumpuk di layar sempit, 3 kolom mulai 640px.
/// Tiga statistik profil.
/// - >= 640px: tiga kartu berdampingan (.acc-stats, jarak 1rem);
/// - < 640px: satu kartu putih dengan tiga kolom (angka di atas, label di
///   bawah) supaya tidak memakan tinggi layar.
class ProfileStats extends StatelessWidget {
  const ProfileStats({required this.children, super.key});

  final List<ProfileStatCard> children;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 640) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: context.sw.surface(AccColors.white),
          borderRadius: BorderRadius.circular(16),
          boxShadow: _softShadow,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AccColors.navy.withValues(alpha: 0.08),
                  ),
                Expanded(child: _CompactStat(stat: children[i])),
              ],
            ],
          ),
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

/// Satu kolom statistik di kartu ringkas HP.
class _CompactStat extends StatelessWidget {
  const _CompactStat({required this.stat});

  final ProfileStatCard stat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Text(
            '${stat.value}',
            style: const TextStyle(
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: AccColors.navy,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stat.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              height: 1.3,
              fontWeight: FontWeight.w500,
              color: AccColors.slate,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid .acc-listings: 1 kolom, 2 kolom mulai 768px, 3 kolom mulai 1024px
/// (jarak 1.25rem). Kartu dalam satu baris dibuat sama tinggi.
class _ListingsGrid extends StatelessWidget {
  const _ListingsGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 20.0;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1024 ? 3 : (width >= 768 ? 2 : 1);

    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
      if (columns == 1) {
        rows.add(children[start]);
        continue;
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                Expanded(
                  child: start + i < children.length
                      ? children[start + i]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
