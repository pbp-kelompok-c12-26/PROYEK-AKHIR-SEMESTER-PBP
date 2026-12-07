import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../account/account_routes.dart';
import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/models/choices.dart';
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
import '../../widgets/location_input.dart';
import '../explore_repository.dart';
import '../widgets/auth_required_dialog.dart';
import '../widgets/catalog_card.dart';
import '../widgets/catalog_pagination.dart';
import '../widgets/hero_carousel.dart';
import '../../theme/pink_theme.dart';

/// Halaman Jelajahi (templates/home/index.html).
class ExplorePage extends StatefulWidget {
  const ExplorePage({this.repository, this.listings, super.key});

  final ExploreRepository? repository;
  final ItemsForSwapRepository? listings;

  @override
  State<ExplorePage> createState() => ExplorePageState();
}

class ExplorePageState extends State<ExplorePage> {
  late final CookieRequest _request = context.read<CookieRequest>();
  late final ExploreRepository _repo =
      widget.repository ?? ExploreRepository(WardrobeApi(_request));
  late final ItemsForSwapRepository _listings =
      widget.listings ?? ItemsForSwapRepository(WardrobeApi(_request));

  final _scroll = ScrollController();
  final _catalogKey = GlobalKey();
  final _search = TextEditingController();
  final _shoeMin = TextEditingController();
  final _shoeMax = TextEditingController();

  CatalogFilters _filters = const CatalogFilters();

  /// Nilai select filter sebelum "Terapkan filter" ditekan.
  late CatalogFilters _draft = _filters;
  bool _filterOpen = false;
  int _locationResetKey = 0;

  CatalogPage? _page;
  bool _loading = true;
  String? _error;

  List<WilayahLocation> _locations = const [];
  bool _loadingLocations = false;
  String? _locationsError;

  bool get _guest => !_request.loggedIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    ItemsForSwapNav.changed.addListener(_reloadSilently);
  }

  @override
  void dispose() {
    ItemsForSwapNav.changed.removeListener(_reloadSilently);
    _scroll.dispose();
    _search.dispose();
    _shoeMin.dispose();
    _shoeMax.dispose();
    super.dispose();
  }

  void _reloadSilently() => _load(page: _page?.page ?? 1);

  Future<void> _load({int page = 1, bool scrollToCatalog = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _repo.fetchCatalog(_filters, page: page);
      if (!mounted) return;
      setState(() => _page = result);
      if (scrollToCatalog) _scrollToCatalog();
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadLocations() async {
    if (_loadingLocations || _locations.isNotEmpty) return;
    setState(() {
      _loadingLocations = true;
      _locationsError = null;
    });
    try {
      final locations = await _listings.fetchLocations();
      if (mounted) setState(() => _locations = locations);
    } catch (_) {
      if (mounted) setState(() => _locationsError = locationsErrorMessage);
    } finally {
      if (mounted) setState(() => _loadingLocations = false);
    }
  }

  void _scrollToCatalog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _catalogKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitSearch() {
    _filters = _filters.copyWith(q: _search.text.trim());
    _load(scrollToCatalog: true);
  }

  void _applyFilters() {
    _filters = _draft.copyWith(
      q: _search.text.trim(),
      shoeMin: _shoeMin.text.trim(),
      shoeMax: _shoeMax.text.trim(),
      sort: _filters.sort,
    );
    _load(scrollToCatalog: true);
  }

  void _resetFilters() {
    _search.clear();
    _shoeMin.clear();
    _shoeMax.clear();
    setState(() {
      _filters = CatalogFilters(sort: _filters.sort);
      _draft = _filters;
      _locationResetKey++;
    });
    _load(scrollToCatalog: true);
  }

  void _changeSort(String sort) {
    _filters = _filters.copyWith(sort: sort);
    _draft = _draft.copyWith(sort: sort);
    _load(scrollToCatalog: true);
  }

  Future<bool> _requireAccount() async {
    if (!_guest) return true;
    await showAuthRequiredDialog(context);
    return false;
  }

  Future<void> _toggleLike(ItemForSwap listing) async {
    if (!await _requireAccount()) return;
    try {
      final result = await _listings.toggleLike(listing.id);
      if (!mounted) return;
      _replace(
        listing.copyWith(isLiked: result.liked, likeCount: result.likeCount),
      );
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    }
  }

  void _replace(ItemForSwap updated) {
    final page = _page;
    if (page == null) return;
    setState(() {
      _page = CatalogPage(
        count: page.count,
        page: page.page,
        numPages: page.numPages,
        hasNext: page.hasNext,
        userName: page.userName,
        shoeError: page.shoeError,
        results: [
          for (final item in page.results)
            item.id == updated.id ? updated : item,
        ],
      );
    });
  }

  Future<void> _openDetail(ItemForSwap listing) async {
    if (!await _requireAccount() || !mounted) return;
    await openListingDetail(context, listing.id);
    if (mounted) _reloadSilently();
  }

  Future<void> _requestSwap(ItemForSwap listing) async {
    if (!await _requireAccount() || !mounted) return;
    await openSwapRequestForm(
      context,
      requestedItemId: listing.clothingItem.id,
    );
    if (mounted) _reloadSilently();
  }

  Future<void> _offer() async {
    if (!await _requireAccount() || !mounted) return;
    final message = await openListingForm(context);
    if (message != null && mounted) showWardrobeToast(context, message);
  }

  void _openWardrobe() async {
    if (await _requireAccount()) AppNav.selectTab?.call(1);
  }

  void _createOutfit() async {
    if (await _requireAccount()) AppNav.openAddOutfit();
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return RefreshIndicator(
      onRefresh: () => _load(page: _page?.page ?? 1),
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Urutan seperti templates/home/index.html: sapaan, hero, pencarian.
          _greeting(page?.userName ?? ''),
          const SizedBox(height: 20),
          HeroCarousel(
            onExplore: _scrollToCatalog,
            onOffer: _offer,
            onWardrobe: _openWardrobe,
            onCreateOutfit: _createOutfit,
          ),
          const SizedBox(height: 24),
          _searchBar(),
          const SizedBox(height: 12),
          _filterPanel(page?.shoeError ?? ''),
          const SizedBox(height: 24),
          KeyedSubtree(key: _catalogKey, child: _results(page)),
        ],
      ),
    );
  }

  Widget _greeting(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Temukan pakaian barumu.', style: WdText.pageTitle),
        const SizedBox(height: 6),
        Text(
          _guest
              ? 'Jelajahi pakaian yang siap kamu ajak berpetualang lagi. '
                    'Masuk untuk mengajukan swap dan menyukai item.'
              : 'Hai, ${userName.isEmpty ? 'kamu' : userName}! Ada banyak '
                    'pakaian yang siap kamu ajak berpetualang lagi.',
          style: WdText.body,
        ),
      ],
    );
  }

  Widget _searchBar() {
    final field = TextField(
      controller: _search,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _submitSearch(),
      style: WdText.body.copyWith(color: WdColors.navy),
      decoration: wardrobeInputDecoration(
        hint: 'Cari pakaian, kategori, atau pemilik...',
      ).copyWith(prefixIcon: const Icon(Icons.search, color: WdColors.slate)),
    );
    // .home-search: kolom di bawah 640px (tombol selebar layar), baris di atasnya.
    if (MediaQuery.sizeOf(context).width < WdBreakpoints.sm) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: 12),
          HoloButton(
            label: 'Cari pakaian',
            icon: Icons.search,
            expand: true,
            height: 48,
            onPressed: _submitSearch,
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: 8),
        HoloButton(
          label: 'Cari pakaian',
          icon: Icons.search,
          height: 48,
          onPressed: _submitSearch,
        ),
      ],
    );
  }

  Widget _filterPanel(String shoeError) {
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    Widget select(
      String label,
      String placeholder,
      Map<String, String> options,
      String value,
      CatalogFilters Function(String) update,
    ) {
      return LabeledField(
        label: label,
        child: FormSelect(
          value: value,
          placeholder: placeholder,
          options: {'': placeholder, ...options},
          onChanged: (v) => setState(() => _draft = update(v)),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.08))),
        boxShadow: WdShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              setState(() => _filterOpen = !_filterOpen);
              if (_filterOpen) _loadLocations();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.tune, size: 18, color: WdColors.navy),
                  const SizedBox(width: 8),
                  Text(
                    'Filter',
                    style: WdText.body.copyWith(
                      color: WdColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_filters.active) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: WdGradients.badge,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'aktif',
                        style: WdText.tiny.copyWith(
                          color: WdColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    _filterOpen ? Icons.expand_less : Icons.expand_more,
                    color: WdColors.navy,
                  ),
                ],
              ),
            ),
          ),
          if (_filterOpen)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Filter',
                              style: WdText.title.copyWith(fontSize: 16),
                            ),
                            const Text(
                              'Pilih pakaian sesuai preferensimu.',
                              style: WdText.small,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _resetFilters,
                        child: Text(
                          'Reset',
                          style: WdText.small.copyWith(
                            color: WdColors.plum,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FormRow(
                    wide: wide,
                    children: [
                      select(
                        'Kategori',
                        'Semua kategori',
                        WardrobeChoices.categories,
                        _draft.category,
                        (v) => _draft.copyWith(category: v),
                      ),
                      select(
                        'Gender',
                        'Semua gender',
                        WardrobeChoices.genders,
                        _draft.gender,
                        (v) => _draft.copyWith(gender: v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FormRow(
                    wide: wide,
                    children: [
                      select(
                        'Ukuran pakaian',
                        'Semua ukuran',
                        WardrobeChoices.sizes,
                        _draft.size,
                        (v) => _draft.copyWith(size: v),
                      ),
                      select(
                        'Warna',
                        'Semua warna',
                        WardrobeChoices.colors,
                        _draft.color,
                        (v) => _draft.copyWith(color: v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  select(
                    'Kondisi',
                    'Semua kondisi',
                    WardrobeChoices.conditions,
                    _draft.condition,
                    (v) => _draft.copyWith(condition: v),
                  ),
                  const SizedBox(height: 12),
                  LabeledField(
                    label: 'Ukuran sepatu (EU)',
                    error: shoeError.isEmpty
                        ? null
                        : 'Input tidak valid. $shoeError',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Masukkan rentang ukuran, '
                          '${WardrobeChoices.shoeSizeMin}–${WardrobeChoices.shoeSizeMax}.',
                          style: WdText.small,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(child: _shoeField(_shoeMin, 'Min')),
                            const SizedBox(width: 8),
                            const Text('–', style: WdText.body),
                            const SizedBox(width: 8),
                            Expanded(child: _shoeField(_shoeMax, 'Max')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LabeledField(
                    label: 'Lokasi bertemu',
                    child: LocationInput(
                      key: ValueKey(_locationResetKey),
                      locations: _locations,
                      initialLabel: _draft.locationLabel,
                      loading: _loadingLocations,
                      loadError: _locationsError,
                      onRetry: () {
                        _locations = const [];
                        _loadLocations();
                      },
                      onChanged: (location) => setState(
                        () => _draft = _draft.copyWith(
                          location: location?.code ?? '',
                          locationLabel: location?.label ?? '',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  HoloButton(
                    label: 'Terapkan filter',
                    expand: true,
                    height: 44,
                    onPressed: _applyFilters,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _shoeField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: WdText.body.copyWith(color: WdColors.navy),
      decoration: wardrobeInputDecoration(hint: hint),
    );
  }

  Widget _results(CatalogPage? page) {
    final narrow = MediaQuery.sizeOf(context).width < WdBreakpoints.sm;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pilihan yang cocok buat kamu', style: WdText.title),
        const SizedBox(height: 4),
        Text(
          '${page?.count ?? 0} pakaian · Semua item di sini tersedia untuk ditukar.',
          style: WdText.small,
        ),
      ],
    );
    // .home-sort: label "Urutkan" di samping pilihan.
    final sort = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Urutkan', style: WdText.label.copyWith(fontSize: 12)),
        const SizedBox(width: 8),
        SizedBox(
          width: 170,
          child: Semantics(
            label: 'Urutkan',
            child: FormSelect(
              value: _filters.sort,
              placeholder: 'Rekomendasi',
              options: WardrobeChoices.catalogSorts,
              onChanged: _changeSort,
            ),
          ),
        ),
      ],
    );
    // .home-results__head: kolom di bawah 640px, baris di atasnya.
    final Widget header = narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 12), sort],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: title),
              const SizedBox(width: 12),
              sort,
            ],
          );

    Widget body;
    if (_loading && page == null) {
      body = const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_error != null && page == null) {
      body = EmptyState(
        title: 'Katalog belum bisa dimuat',
        text: _error!,
        action: HoloButton(label: 'Coba lagi', onPressed: _load),
      );
    } else if (page == null || page.results.isEmpty) {
      body = _filters.active
          ? EmptyState(
              title: 'Belum ada yang cocok dengan filtermu',
              text: 'Coba longgarkan filter atau cari dengan kata kunci lain.',
              action: HoloButton(
                label: 'Reset filter',
                onPressed: _resetFilters,
              ),
            )
          : EmptyState(
              title: 'Belum ada pakaian yang ditawarkan',
              text:
                  'Jadilah yang pertama! Tawarkan pakaian dari lemarimu supaya '
                  'bisa ditukar dengan pengguna lain.',
              action: HoloButton(label: 'Tawarkan pakaian', onPressed: _offer),
            );
    } else {
      body = Column(
        children: [
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          CatalogGrid(
            children: [
              for (final listing in page.results)
                CatalogCard(
                  listing: listing,
                  onLike: () => _toggleLike(listing),
                  onDetail: () => _openDetail(listing),
                  onRequest: () => _requestSwap(listing),
                  onOwner: () => openPublicProfile(context, listing.owner),
                ),
            ],
          ),
          const SizedBox(height: 20),
          CatalogPagination(
            page: page.page,
            numPages: page.numPages,
            hasNext: page.hasNext,
            onPage: (number) => _load(page: number, scrollToCatalog: true),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [header, const SizedBox(height: 16), body],
    );
  }
}
