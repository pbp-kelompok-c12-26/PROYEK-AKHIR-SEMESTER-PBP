import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../account/account_routes.dart';
import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/form_parts.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../items_for_swap/items_for_swap_routes.dart';
import '../../items_for_swap/models/item_for_swap.dart';
import '../../items_for_swap/repositories/items_for_swap_repository.dart';
import '../../outfit_calendar/session.dart';
import '../../swap_requests/swap_request_routes.dart';
import '../../widgets/app_nav.dart';
import '../../widgets/like_button.dart';
import '../explore_repository.dart';
import '../widgets/catalog_card.dart';
import '../widgets/catalog_pagination.dart';
import '../../theme/pink_theme.dart';

/// Buka halaman "Pakaian yang kamu sukai" (/liked/).
Future<void> openLikedItems(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const WardrobeTheme(child: LikedItemsPage()),
    ),
  );
}

/// templates/home/liked_items.html
class LikedItemsPage extends StatefulWidget {
  const LikedItemsPage({this.repository, this.listings, super.key});

  final ExploreRepository? repository;
  final ItemsForSwapRepository? listings;

  @override
  State<LikedItemsPage> createState() => _LikedItemsPageState();
}

class _LikedItemsPageState extends State<LikedItemsPage> {
  late final ExploreRepository _repo =
      widget.repository ??
      ExploreRepository(WardrobeApi(context.read<CookieRequest>()));
  late final ItemsForSwapRepository _listings =
      widget.listings ?? itemsForSwapRepositoryOf(context);

  final _search = TextEditingController();
  String _query = '';
  CatalogPage? _page;
  bool _loading = true;
  String? _error;
  bool _emptiedByUnlike = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({int page = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _repo.fetchLiked(q: _query, page: page);
      if (mounted) {
        setState(() {
          _page = result;
          _emptiedByUnlike = false;
        });
      }
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submitSearch() {
    _query = _search.text.trim();
    _load();
  }

  /// Batal suka: kartu hilang dari koleksi (liked_items.js).
  Future<void> _unlike(ItemForSwap listing) async {
    try {
      final result = await _listings.toggleLike(listing.id);
      if (!mounted || result.liked) return;
      final page = _page!;
      final remaining = [
        for (final item in page.results)
          if (item.id != listing.id) item,
      ];
      setState(() {
        _page = CatalogPage(
          count: page.count - 1,
          page: page.page,
          numPages: page.numPages,
          hasNext: page.hasNext,
          results: remaining,
        );
        _emptiedByUnlike = remaining.isEmpty;
      });
      if (remaining.isEmpty && page.count - 1 > 0) {
        _load(page: page.page > 1 ? page.page - 1 : 1);
      }
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    }
  }

  void _explore() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppNav.selectTab?.call(0);
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      appBar: AppBar(
        backgroundColor: context.sw.page(WdColors.cream),
        foregroundColor: WdColors.navy,
        title: const Text('Disukai'),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(page: _page?.page ?? 1),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _hero(page?.count ?? 0),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _submitSearch(),
                    style: WdText.body.copyWith(color: WdColors.navy),
                    decoration:
                        wardrobeInputDecoration(
                          hint: 'Cari pakaian yang kamu sukai...',
                        ).copyWith(
                          prefixIcon: const Icon(
                            Icons.search,
                            color: WdColors.slate,
                          ),
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                HoloButton(label: 'Cari', onPressed: _submitSearch),
              ],
            ),
            const SizedBox(height: 20),
            _body(page),
          ],
        ),
      ),
    );
  }

  Widget _hero(int total) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [WdColors.berry, Color(0xFFC65A86), WdColors.pink],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Koleksi pribadimu',
            style: WdText.eyebrow.copyWith(
              color: WdColors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pakaian yang kamu sukai',
            style: WdText.heroTitle.copyWith(
              color: WdColors.white,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$total pakaian yang menarik perhatianmu, dalam satu tempat.',
            style: WdText.body.copyWith(
              color: WdColors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _explore,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sukai lebih banyak pakaian',
                  style: WdText.body.copyWith(
                    color: WdColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: WdColors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(CatalogPage? page) {
    if (_loading && page == null) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null && page == null) {
      return EmptyState(
        title: 'Pakaian disukai belum bisa dimuat',
        text: _error!,
        action: HoloButton(label: 'Coba lagi', onPressed: _load),
      );
    }
    if (page == null || page.results.isEmpty) {
      return _LikedEmpty(
        title: _query.isNotEmpty && !_emptiedByUnlike
            ? 'Tidak ada pakaian yang cocok'
            : 'Belum ada pakaian yang disukai',
        // Halaman jadi kosong setelah batal suka -> teks .home-liked-empty JS.
        text: _emptiedByUnlike
            ? 'Sukai pakaian dari Jelajahi untuk menyimpannya di sini.'
            : 'Tekan ikon love pada pakaian di Jelajahi untuk menyimpannya di sini.',
        onExplore: _explore,
      );
    }
    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(minHeight: 2),
        CatalogGrid(
          children: [
            for (final listing in page.results)
              CatalogCard(
                listing: listing,
                onLike: () => _unlike(listing),
                onDetail: () => openListingDetail(context, listing.id),
                onRequest: () => openSwapRequestForm(
                  context,
                  requestedItemId: listing.clothingItem.id,
                ),
                onOwner: () => openPublicProfile(context, listing.owner),
              ),
          ],
        ),
        const SizedBox(height: 20),
        CatalogPagination(
          page: page.page,
          numPages: page.numPages,
          showNext: false,
          onPage: (number) => _load(page: number),
        ),
      ],
    );
  }
}

class _LikedEmpty extends StatelessWidget {
  const _LikedEmpty({
    required this.title,
    required this.text,
    required this.onExplore,
  });

  final String title;
  final String text;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: WdColors.blush,
              shape: BoxShape.circle,
            ),
            child: const LikeHeart(liked: false, size: 32),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: WdText.title),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: WdText.body),
          const SizedBox(height: 20),
          HoloButton(label: 'Jelajahi pakaian', onPressed: onExplore),
        ],
      ),
    );
  }
}
