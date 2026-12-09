import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../items_for_swap/items_for_swap_routes.dart';
import '../../screens/items_for_swap_screen.dart';
import '../../widgets/app_nav.dart';
import '../logic/wardrobe_logic.dart';
import '../models/choices.dart';
import '../models/clothing_item.dart';
import '../state/wardrobe_provider.dart';
import '../wardrobe_routes.dart';
import '../wardrobe_theme.dart';
import '../widgets/action_runner.dart';
import '../widgets/common.dart';
import '../widgets/delete_dialog.dart';
import '../widgets/holo.dart';
import '../widgets/item_card.dart';
import '../widgets/outfit_card.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/site_footer.dart';

/// Halaman "Lemari Digital Saya" (templates/digital_wardrobe/index.html):
/// hero + statistik, info, tab Koleksi Pakaian / Koleksi Outfit.
class WardrobeHomeScreen extends StatefulWidget {
  const WardrobeHomeScreen({super.key});

  @override
  State<WardrobeHomeScreen> createState() => _WardrobeHomeScreenState();
}

class _WardrobeHomeScreenState extends State<WardrobeHomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Link "Buat outfit" dari Kalender Outfit (?tab=outfit&add_outfit=1).
    AppNav.addOutfitRequests.addListener(_onAddOutfitRequest);
    AppNav.outfitDetailRequests.addListener(_onOutfitDetailRequest);
  }

  void _onOutfitDetailRequest() {
    final id = AppNav.outfitDetailRequests.value;
    if (id == null || !mounted) return;
    context.read<WardrobeProvider>().setTab(1);
    WardrobeRoutes.openOutfitDetail(context, id);
  }

  void _onAddOutfitRequest() {
    if (!mounted) return;
    context.read<WardrobeProvider>().setTab(1);
    _addOutfit();
  }

  @override
  void dispose() {
    AppNav.addOutfitRequests.removeListener(_onAddOutfitRequest);
    AppNav.outfitDetailRequests.removeListener(_onOutfitDetailRequest);
    _searchController.dispose();
    super.dispose();
  }

  // ---------------- Aksi ----------------

  Future<void> _addItem() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openItemForm(context);
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  Future<void> _editItem(ClothingItem item) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openItemForm(context, item: item);
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  Future<void> _deleteItem(ClothingItem item) async {
    final provider = context.read<WardrobeProvider>();
    final ok = await confirmDeleteItem(
      context,
      name: item.name,
      outfitCount: outfitsUsingItem(item.id, provider.outfits).length,
    );
    if (!ok || !mounted) return;
    await runWardrobeAction(context, () => provider.deleteItem(item));
  }

  Future<void> _bulkDelete() async {
    final provider = context.read<WardrobeProvider>();
    final invalid = validateBulkSelection(provider.selected.length);
    if (invalid.isNotEmpty) {
      showWardrobeToast(context, invalid);
      return;
    }
    final ok = await confirmBulkDelete(
      context,
      count: provider.selected.length,
    );
    if (!ok || !mounted) return;
    await runWardrobeAction(context, provider.deleteSelected);
  }

  Future<void> _addOutfit() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openOutfitForm(context);
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  Future<void> _editOutfit(Outfit outfit) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await WardrobeRoutes.openOutfitForm(
      context,
      outfit: outfit,
    );
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  Future<void> _deleteOutfit(Outfit outfit) async {
    final provider = context.read<WardrobeProvider>();
    final schedule = provider.wardrobeContext.scheduleOf(outfit.id);
    final ok = await confirmDeleteOutfit(
      context,
      name: outfit.name,
      upcoming: schedule.upcoming,
      history: schedule.history,
    );
    if (!ok || !mounted) return;
    await runWardrobeAction(context, () => provider.deleteOutfit(outfit));
  }

  void _openItemsForSwap() {
    // Sama dengan link navbar "Item Swap Saya" di website: buka tab Item Swap.
    final openTab = ItemsForSwapNav.openTab;
    if (openTab != null) {
      openTab();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          backgroundColor: context.sw.page(WdColors.cream),
          body: const SafeArea(child: ItemsForSwapScreen()),
        ),
      ),
    );
  }

  void _clearFilters(WardrobeProvider provider) {
    _searchController.clear();
    provider.clearFilters();
  }

  // ---------------- Tampilan ----------------

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WardrobeProvider>();
    final onItemsTab = provider.tab == 0;

    return ColoredBox(
      color: context.sw.page(WdColors.cream),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final horizontal = width >= WdBreakpoints.sm ? 24.0 : 16.0;
          return Stack(
            children: [
              RefreshIndicator(
                color: WdColors.berry,
                onRefresh: provider.refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        24,
                        horizontal,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1216),
                            child: _buildPage(provider, width - horizontal * 2),
                          ),
                        ),
                      ),
                    ),
                    // Footer website; ruang ekstra di bawahnya untuk bar Mode Pilih.
                    SliverPadding(
                      padding: EdgeInsets.only(
                        bottom: provider.selectMode && onItemsTab ? 100 : 0,
                      ),
                      sliver: const SliverToBoxAdapter(child: SiteFooter()),
                    ),
                  ],
                ),
              ),
              if (onItemsTab)
                _BulkBar(
                  visible: provider.selectMode,
                  count: provider.selected.length,
                  allSelected: provider.allVisibleSelected,
                  onSelectAll: provider.toggleSelectAll,
                  onCancel: provider.toggleSelectMode,
                  onDelete: provider.selected.isEmpty ? null : _bulkDelete,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPage(WardrobeProvider provider, double contentWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (provider.isOffline) ...[
          OfflineBanner(
            onRetry: provider.refresh,
            loading: provider.isRefreshing,
          ),
          const SizedBox(height: 16),
        ] else if (provider.hasPartialData) ...[
          // fetchContext gagal sebagian: status kunci/label bisa kurang.
          OfflineBanner(
            onRetry: provider.refresh,
            loading: provider.isRefreshing,
            message: OfflineBanner.partialMessage,
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 16),
        ],
        _WardrobeHero(
          totalItems: provider.items.length,
          totalOutfits: provider.outfits.length,
          totalForSwap: provider.wardrobeContext.totalForSwap,
          width: contentWidth,
          onAddItem: _addItem,
          onAddOutfit: _addOutfit,
          onManageSwap: _openItemsForSwap,
        ),
        const SizedBox(height: 24),
        const InfoBanner(
          title: 'Lemari digital ≠ items untuk swap',
          text:
              'Wardrobe adalah area privat untuk kamu mengelola pakaianmu sendiri. '
              'Menambah pakaian pada wardrobe tidak otomatis menawarkannya untuk '
              'bertukar. Kamu bisa menambahkan items untuk swap dari pakaian pada '
              'wardrobemu di segmen lain.',
        ),
        const SizedBox(height: 24),
        _WardrobeTabs(tab: provider.tab, onChanged: provider.setTab),
        const SizedBox(height: 24),
        // Geser kiri/kanan untuk pindah tab.
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity < -350 && provider.tab == 0) provider.setTab(1);
            if (velocity > 350 && provider.tab == 1) provider.setTab(0);
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: provider.tab == 0
                ? KeyedSubtree(
                    key: const ValueKey('tab-pakaian'),
                    child: _buildItemsTab(provider, contentWidth),
                  )
                : KeyedSubtree(
                    key: const ValueKey('tab-outfit'),
                    child: _buildOutfitsTab(provider, contentWidth),
                  ),
          ),
        ),
      ],
    );
  }

  /// Loading / gagal saat belum ada data sama sekali.
  Widget? _loadState(WardrobeProvider provider) {
    if (provider.hasData) return null;
    if (provider.error != null) {
      return LoadErrorState(
        message: provider.error!,
        onRetry: provider.refresh,
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  // ---------------- Tab Koleksi Pakaian ----------------

  Widget _buildItemsTab(WardrobeProvider provider, double width) {
    final loadState = _loadState(provider);
    final filtered = provider.filteredItems;
    final visible = provider.visibleItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FilterBar(
          provider: provider,
          controller: _searchController,
          width: width,
          // Tombol "Pilih" hanya muncul kalau ada kartu yang bisa dipilih.
          showSelect: visible.isNotEmpty,
        ),
        const SizedBox(height: 24),
        if (loadState != null)
          loadState
        else if (visible.isEmpty)
          provider.filter.isFiltered
              ? EmptyState(
                  title: 'Tidak ada pakaian yang cocok',
                  text: 'Coba kata kunci atau filter lain.',
                  action: WdButton.outline(
                    label: 'Hapus filter',
                    onPressed: () => _clearFilters(provider),
                  ),
                )
              : EmptyState(
                  title: 'Lemarimu masih kosong',
                  text: 'Tambahkan pakaian pertamamu supaya gampang dipadu-padankan jadi outfit.',
                  action: HoloButton(
                    label: 'Tambah pakaian pertama',
                    icon: Icons.add_rounded,
                    onPressed: _addItem,
                  ),
                )
        else ...[
          _ResponsiveGrid(
            width: width,
            children: [
              for (final item in visible)
                ItemCard(
                  key: ValueKey('item-${item.id}'),
                  item: item,
                  locked: provider.isLocked(item.id),
                  selectMode: provider.selectMode,
                  selected: provider.selected.contains(item.id),
                  removing: provider.isRemoving('item-${item.id}'),
                  onOpen: () => WardrobeRoutes.openItemDetail(context, item.id),
                  onEdit: () => _editItem(item),
                  onDelete: () => _deleteItem(item),
                  onToggleSelect: () => provider.toggleSelected(item.id),
                  onLongPress: () {
                    if (!provider.selectMode) provider.toggleSelectMode();
                    if (!provider.selected.contains(item.id)) {
                      provider.toggleSelected(item.id);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          _ListFooter(
            shown: visible.length,
            total: filtered.length,
            hasMore: filtered.length > provider.filter.limit,
            onLoadMore: provider.loadMore,
          ),
        ],
      ],
    );
  }

  // ---------------- Tab Koleksi Outfit ----------------

  Widget _buildOutfitsTab(WardrobeProvider provider, double width) {
    final loadState = _loadState(provider);
    final wide = width >= WdBreakpoints.sm;
    const hint = Text(
      'Padukan sampai 5 pakaian dari lemarimu menjadi satu outfit.',
      style: WdText.body,
    );
    final createButton = HoloButton(
      label: 'Buat outfit',
      icon: Icons.add_rounded,
      onPressed: _addOutfit,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          Row(
            children: [
              const Expanded(child: hint),
              const SizedBox(width: 12),
              createButton,
            ],
          )
        else ...[
          hint,
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: createButton),
        ],
        const SizedBox(height: 24),
        if (loadState != null)
          loadState
        else if (provider.outfits.isEmpty)
          provider.items.isNotEmpty
              ? EmptyState(
                  title: 'Belum ada outfit',
                  text: 'Pilih beberapa pakaian dari lemarimu dan simpan sebagai outfit favorit.',
                  action: HoloButton(
                    label: 'Buat outfit pertama',
                    icon: Icons.add_rounded,
                    onPressed: _addOutfit,
                  ),
                )
              : EmptyState(
                  title: 'Belum ada outfit',
                  text: 'Tambahkan pakaian ke lemarimu dulu, baru padu-padankan jadi outfit.',
                  action: HoloButton(
                    label: 'Tambah pakaian',
                    icon: Icons.add_rounded,
                    onPressed: _addItem,
                  ),
                )
        else
          _ResponsiveGrid(
            width: width,
            children: [
              for (final outfit in provider.outfits)
                OutfitCard(
                  key: ValueKey('outfit-${outfit.id}'),
                  outfit: outfit,
                  summary: provider.summaryOf(outfit),
                  removing: provider.isRemoving('outfit-${outfit.id}'),
                  onOpen: () =>
                      WardrobeRoutes.openOutfitDetail(context, outfit.id),
                  onEdit: () => _editOutfit(outfit),
                  onDelete: () => _deleteOutfit(outfit),
                ),
            ],
          ),
      ],
    );
  }
}

// ======================================================================
// HERO + STATISTIK (.wd-hero)
// ======================================================================

class _WardrobeHero extends StatelessWidget {
  const _WardrobeHero({
    required this.totalItems,
    required this.totalOutfits,
    required this.totalForSwap,
    required this.width,
    required this.onAddItem,
    required this.onAddOutfit,
    required this.onManageSwap,
  });

  final int totalItems;
  final int totalOutfits;
  final int totalForSwap;
  final double width;
  final VoidCallback onAddItem;
  final VoidCallback onAddOutfit;
  final VoidCallback onManageSwap;

  @override
  Widget build(BuildContext context) {
    final sm = width >= WdBreakpoints.sm;
    final stats = [
      _StatCard(
        compact: !sm,
        label: 'Koleksi pakaian kamu',
        value: totalItems,
        action: HoloButton(
          label: 'Tambah pakaian',
          icon: Icons.add_rounded,
          onPressed: onAddItem,
        ),
      ),
      _StatCard(
        compact: !sm,
        label: 'Koleksi outfit kamu',
        value: totalOutfits,
        action: HoloButton(
          label: 'Tambah Outfit',
          icon: Icons.add_rounded,
          onPressed: onAddOutfit,
        ),
      ),
      _StatCard(
        compact: !sm,
        label: 'Tersedia untuk swap',
        value: totalForSwap,
        action: HoloButton(
          label: 'Kelola Items for Swap',
          icon: Icons.arrow_forward_rounded,
          round: true,
          onPressed: onManageSwap,
        ),
      ),
    ];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: WdGradients.hero,
        borderRadius: BorderRadius.circular(24),
        boxShadow: WdShadows.hero,
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: HoloBackground()),
          Padding(
            padding: EdgeInsets.all(sm ? 28 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'LEMARI PRIBADIMU',
                  style: WdText.eyebrow.copyWith(fontSize: sm ? 12 : 11),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lemari Digital Saya',
                  style: WdText.heroTitle.copyWith(
                    fontSize: sm ? 36 : 22,
                    height: sm ? 40 / 36 : 28 / 22,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Simpan, padu-padankan, dan pilih mana yang siap ditukar.',
                  style: sm
                      ? WdText.heroTagline
                      : WdText.heroTagline.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                        ),
                ),
                SizedBox(height: sm ? 20 : 14),
                if (width >= WdBreakpoints.md)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < stats.length; i++) ...[
                          if (i > 0) const SizedBox(width: 16),
                          Expanded(child: stats[i]),
                        ],
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0) SizedBox(height: sm ? 16 : 10),
                    stats[i],
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.action,
    this.compact = false,
  });

  final String label;
  final int value;
  final Widget action;

  /// HP: kartu lebih pendek, angka dan tombol sebaris (tombol tetap di kanan).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // Angka berganti dengan animasi hitung naik/turun.
    final number = TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => Text(
        '${animated.round()}',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: compact ? 28 : 36,
          height: compact ? 32 / 28 : 40 / 36,
          fontWeight: FontWeight.w800,
          color: WdColors.navy,
        ),
      ),
    );
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 0 : 144),
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.7),
            spreadRadius: 1,
          ),
          BoxShadow(
            color: WdColors.navyAlpha(0.35),
            offset: const Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: WdText.body),
          SizedBox(height: compact ? 6 : 12),
          if (compact)
            Row(
              children: [
                number,
                const SizedBox(width: 12),
                Expanded(
                  child: Align(alignment: Alignment.centerRight, child: action),
                ),
              ],
            )
          else ...[
            number,
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerRight, child: action),
          ],
        ],
      ),
    );
  }
}

// ======================================================================
// TAB (.wd-tabs)
// ======================================================================

class _WardrobeTabs extends StatelessWidget {
  const _WardrobeTabs({required this.tab, required this.onChanged});

  final int tab;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: WdColors.navyAlpha(0.1))),
      ),
      // Bisa digeser ke samping kalau layar terlalu sempit untuk dua tab.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            _TabLabel(
              label: 'Koleksi Pakaian',
              active: tab == 0,
              onTap: () => onChanged(0),
            ),
            const SizedBox(width: 24),
            _TabLabel(
              label: 'Koleksi Outfit',
              active: tab == 1,
              onTap: () => onChanged(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  height: 28 / 18,
                  fontWeight: FontWeight.w700,
                  color: active ? WdColors.navy : WdColors.slate,
                ),
                child: Text(label),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: -1,
              child: AnimatedScale(
                scale: active ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: WdGradients.stripe,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================================
// FILTER (.wd-filter)
// ======================================================================

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.provider,
    required this.controller,
    required this.width,
    required this.showSelect,
  });

  final WardrobeProvider provider;
  final TextEditingController controller;
  final double width;
  final bool showSelect;

  @override
  Widget build(BuildContext context) {
    final filter = provider.filter;
    final search = _SearchField(controller: controller, provider: provider);
    final category = _SelectBox(
      label: 'Kategori',
      value: filter.category,
      options: {'': 'Semua kategori', ...WardrobeChoices.categories},
      onChanged: provider.setCategory,
    );
    final sort = _SelectBox(
      label: 'Urutkan',
      value: filter.sort,
      options: WardrobeChoices.sorts,
      onChanged: provider.setSort,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Chip(
              label: 'Semua pakaian',
              active: filter.show != 'idle',
              onTap: () => provider.setShow('all'),
            ),
            _Chip(
              label: 'Jarang dipakai',
              active: filter.show == 'idle',
              onTap: () => provider.setShow('idle'),
            ),
            if (showSelect || provider.selectMode)
              _Chip(
                label: provider.selectMode ? 'Selesai' : 'Pilih',
                icon: Icons.check_box_outlined,
                active: false,
                pressed: provider.selectMode,
                onTap: provider.toggleSelectMode,
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (width >= WdBreakpoints.sm)
          Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 12),
              SizedBox(width: 180, child: category),
              const SizedBox(width: 12),
              SizedBox(width: 140, child: sort),
            ],
          )
        else ...[
          search,
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: category),
              const SizedBox(width: 12),
              Expanded(child: sort),
            ],
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
    this.pressed = false,
  });

  final String label;
  final bool active;
  final bool pressed;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active || pressed,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: active ? WdGradients.chip : null,
            color: active ? null : (pressed ? WdColors.blush : WdColors.white),
            borderRadius: BorderRadius.circular(999),
            border: active ? null : Border.all(color: WdColors.navyAlpha(0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: WdColors.navy),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: active ? WdColors.white : WdColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.controller, required this.provider});

  final TextEditingController controller;
  final WardrobeProvider provider;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: WdColors.navyAlpha(0.1)),
    );
    return SizedBox(
      height: 44,
      child: TextField(
        controller: widget.controller,
        textInputAction: TextInputAction.search,
        style: WdText.body.copyWith(color: WdColors.navy),
        onChanged: (value) {
          setState(() {}); // tampilkan/sembunyikan tombol hapus teks
          widget.provider.setQueryDebounced(value);
        },
        onSubmitted: widget.provider.setQuery,
        decoration: InputDecoration(
          hintText: 'Cari di lemari saya...',
          hintStyle: WdText.body.copyWith(color: WdColors.placeholder),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 18,
            color: WdColors.navy,
          ),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: WdColors.slate,
                  ),
                  onPressed: () {
                    widget.controller.clear();
                    widget.provider.setQuery('');
                    setState(() {});
                  },
                ),
          filled: true,
          // Warna isi dari inputDecorationTheme (putih; tema pink: #FFF0F2).
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: WdColors.plum, width: 1.5),
          ),
        ),
      ),
    );
  }
}

/// Dropdown filter (.wd-select).
class _SelectBox extends StatelessWidget {
  const _SelectBox({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        height: 44,
        padding: const EdgeInsets.only(left: 12, right: 8),
        decoration: BoxDecoration(
          color: context.sw.surface(WdColors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.1))),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: options.containsKey(value) ? value : options.keys.first,
            isExpanded: true,
            borderRadius: BorderRadius.circular(12),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: WdColors.navy,
            ),
            style: WdText.body.copyWith(
              color: WdColors.navy,
              fontWeight: FontWeight.w600,
            ),
            dropdownColor: context.sw.menu(WdColors.white),
            items: [
              for (final entry in options.entries)
                DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (selected) {
              if (selected != null) onChanged(selected);
            },
          ),
        ),
      ),
    );
  }
}

// ======================================================================
// GRID, FOOTER, BAR HAPUS BANYAK
// ======================================================================

/// Grid kartu (.wd-grid): 1 kolom, 2 kolom (>=480), 4 kolom (>=1024); gap 16.
/// Kartu dalam satu baris sama tinggi seperti CSS grid.
class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({required this.width, required this.children});

  final double width;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final columns = WdBreakpoints.gridColumns(width);
    const gap = 16.0;
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: gap),
            children[i],
          ],
        ],
      );
    }
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      final cells = <Widget>[];
      for (var c = 0; c < columns; c++) {
        if (c > 0) cells.add(const SizedBox(width: gap));
        final index = start + c;
        cells.add(
          Expanded(
            child: index < children.length ? children[index] : const SizedBox(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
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

class _ListFooter extends StatelessWidget {
  const _ListFooter({
    required this.shown,
    required this.total,
    required this.hasMore,
    required this.onLoadMore,
  });

  final int shown;
  final int total;
  final bool hasMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Menampilkan $shown dari $total pakaian',
          style: WdText.body,
          textAlign: TextAlign.center,
        ),
        if (hasMore) ...[
          const SizedBox(height: 12),
          Material(
            color: context.sw.surface(WdColors.white),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: WdColors.navyAlpha(0.1)),
            ),
            child: InkWell(
              onTap: onLoadMore,
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 40,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      'Muat lebih banyak',
                      style: WdText.button.copyWith(color: WdColors.navy),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Bar bawah mode Pilih (.wd-bulkbar): jumlah dipilih + aksi.
class _BulkBar extends StatelessWidget {
  const _BulkBar({
    required this.visible,
    required this.count,
    required this.allSelected,
    required this.onSelectAll,
    required this.onCancel,
    required this.onDelete,
  });

  final bool visible;
  final int count;
  final bool allSelected;
  final VoidCallback onSelectAll;
  final VoidCallback onCancel;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final countText = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$count',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const TextSpan(text: ' dipilih'),
        ],
      ),
      style: WdText.body.copyWith(color: WdColors.white),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _BarLink(
          label: allSelected ? 'Batalkan pilihan' : 'Pilih semua',
          onTap: onSelectAll,
        ),
        _BarLink(label: 'Batal', onTap: onCancel),
        const SizedBox(width: 4),
        Opacity(
          opacity: onDelete == null ? 0.5 : 1,
          child: Material(
            color: WdColors.berry,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Hapus terpilih',
                      style: WdText.small.copyWith(
                        color: WdColors.white,
                        fontWeight: FontWeight.w700,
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

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      left: 16,
      right: 16,
      bottom: visible ? 20 : -160,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 460;
                return Container(
                  padding: narrow
                      ? const EdgeInsets.fromLTRB(20, 12, 8, 8)
                      : const EdgeInsets.fromLTRB(20, 8, 8, 8),
                  decoration: BoxDecoration(
                    color: WdColors.navy,
                    borderRadius: BorderRadius.circular(narrow ? 24 : 999),
                    boxShadow: [
                      BoxShadow(
                        color: WdColors.navyAlpha(0.6),
                        offset: const Offset(0, 18),
                        blurRadius: 40,
                        spreadRadius: -16,
                      ),
                    ],
                  ),
                  child: narrow
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            countText,
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(child: actions),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: countText),
                            actions,
                          ],
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BarLink extends StatelessWidget {
  const _BarLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          label,
          style: WdText.small.copyWith(
            color: WdColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
