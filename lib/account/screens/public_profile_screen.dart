import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../explore/widgets/auth_required_dialog.dart';
import '../../explore/widgets/catalog_card.dart';
import '../../explore/widgets/catalog_pagination.dart';
import '../../items_for_swap/items_for_swap_routes.dart';
import '../../items_for_swap/models/item_for_swap.dart';
import '../../outfit_calendar/session.dart';
import '../../screens/account_screen.dart';
import '../../swap_requests/swap_request_routes.dart';
import '../account_repository.dart';
import '../account_theme.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/site_footer.dart';
import '../../widgets/site_header.dart';
import '../../services/auth_state.dart';

/// Profil publik (templates/accounts/public_profile.html). Nomor HP tidak
/// pernah ditampilkan.
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({
    required this.username,
    this.repository,
    super.key,
  });

  final String username;
  final AccountRepository? repository;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late final AccountRepository _repo =
      widget.repository ?? AccountRepository.of(context);
  PublicProfile? _data;
  bool _loading = true;
  String? _error;

  bool get _guest => !context.read<AuthState>().isLoggedIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _repo.fetchPublicProfile(widget.username);
      if (mounted) setState(() => _data = data);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = error.status == 404
            ? 'Pengguna tidak ditemukan.'
            : error.message,
      );
    } catch (error) {
      if (mounted) setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _requireAccount() async {
    if (!_guest) return true;
    await showAuthRequiredDialog(context);
    return false;
  }

  Future<void> _toggleLike(ItemForSwap listing) async {
    if (!await _requireAccount() || !mounted) return;
    try {
      final result = await itemsForSwapRepositoryOf(context)
          .setLike(listing.id, like: !listing.isLiked);
      if (!mounted) return;
      final data = _data!;
      setState(() {
        _data = PublicProfile(
          profile: data.profile,
          isOwnProfile: data.isOwnProfile,
          listings: [
            for (final item in data.listings)
              item.id == listing.id
                  ? item.copyWith(
                      isLiked: result.liked,
                      likeCount: result.likeCount,
                    )
                  : item,
          ],
        );
      });
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final wide = MediaQuery.sizeOf(context).width >= 640;
    final stats = data == null
        ? const <ProfileStatCard>[]
        : [
            ProfileStatCard(
              label: 'Pakaian tersedia untuk swap',
              value: data.profile.swapCount,
            ),
            ProfileStatCard(
              label: 'Swap selesai',
              value: data.profile.completedSwapCount,
            ),
            ProfileStatCard(
              label: 'Like didapatkan',
              value: data.profile.likesReceivedCount,
            ),
          ];
    return Theme(
      data: accountTheme(context),
      child: Scaffold(
        backgroundColor: context.sw.page(AccColors.cream),
        appBar: const SiteHeader(),
        body: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
            children: [
              ProfileHero(
                eyebrow: 'PROFIL PUBLIK',
                title: 'Profil Pengguna',
                actions: [
                  if (data?.isOwnProfile ?? false)
                    AccHeroButton(
                      label: 'Ke Profil Saya',
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const AccountScreen(),
                        ),
                      ),
                    ),
                ],
                child: data == null
                    ? ProfileHeroStatus(
                        loading: _loading,
                        error: _error,
                        onRetry: _load,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileIdentityCard(profile: data.profile),
                          SizedBox(height: wide ? 20 : 12),
                          // Di HP: satu kartu ringkas tiga kolom.
                          if (!wide)
                            ProfileStats(children: stats)
                          else
                            for (var i = 0; i < stats.length; i++) ...[
                              if (i > 0) const SizedBox(height: 12),
                              stats[i],
                            ],
                        ],
                      ),
              ),
              if (data != null) ...[
                const SizedBox(height: 24),
                if (data.listings.isEmpty)
                  _NoListings(name: data.profile.name)
                else
                  CatalogGrid(
                    children: [
                      for (final listing in data.listings)
                        CatalogCard(
                          listing: listing,
                          isMine: data.isOwnProfile,
                          useDisplayName: true,
                          onLike: () => _toggleLike(listing),
                          onDetail: () async {
                            if (await _requireAccount() && context.mounted) {
                              await openListingDetail(context, listing.id);
                            }
                          },
                          onRequest: () async {
                            if (await _requireAccount() && context.mounted) {
                              await openSwapRequestForm(
                                context,
                                requestedItemId: listing.clothingItem.id,
                              );
                            }
                          },
                          onOwner: () {},
                        ),
                    ],
                  ),
              ],
              const SiteFooter(sidePadding: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoListings extends StatelessWidget {
  const _NoListings({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: context.sw.surface(AccColors.white),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AccColors.navy.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          const Text(
            'Belum ada pakaian yang sedang ditawarkan untuk swap.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AccColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$name belum memiliki pakaian yang sedang ditawarkan untuk swap saat ini.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AccColors.slate),
          ),
        ],
      ),
    );
  }
}
