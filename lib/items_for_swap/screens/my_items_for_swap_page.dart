import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../outfit_calendar/session.dart';
import '../../widgets/holo_banner.dart';
import '../../widgets/like_button.dart';
import '../items_for_swap_routes.dart';
import '../models/item_for_swap.dart';
import '../repositories/items_for_swap_repository.dart';
import '../widgets/ifs_parts.dart';
import '../widgets/swap_dialogs.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/site_footer.dart';

/// Halaman "Item Swap Saya" (templates/items_for_swap/index.html, views.index):
/// tab aktif / selesai, cari nama pakaian, urutkan terbaru / terlama.
class MyItemsForSwapPage extends StatefulWidget {
  const MyItemsForSwapPage({required this.request, this.repository, super.key});

  final CookieRequest request;
  final ItemsForSwapRepository? repository;

  @override
  State<MyItemsForSwapPage> createState() => _MyItemsForSwapPageState();
}

class _MyItemsForSwapPageState extends State<MyItemsForSwapPage> {
  late final ItemsForSwapRepository _repository =
      widget.repository ?? ItemsForSwapRepository(WardrobeApi(widget.request));
  final _search = TextEditingController();

  List<ItemForSwap> _listings = const [];
  bool _loading = true;
  String? _error;

  /// 'active' atau 'done' (?tab=)
  String _tab = 'active';

  /// Kata kunci yang sudah dikirim (?q=); berubah saat Enter ditekan.
  String _query = '';

  /// 'newest' atau 'oldest' (?sort=)
  String _sort = 'newest';

  final Set<int> _busy = {};

  @override
  void initState() {
    super.initState();
    ItemsForSwapNav.changed.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    ItemsForSwapNav.changed.removeListener(_load);
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final listings = await _repository.fetchMyListings();
      if (!mounted) return;
      setState(() {
        _listings = listings;
        _error = null;
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _messageOf(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Sama dengan queryset views.index.
  List<ItemForSwap> get _visible {
    final keyword = _query.toLowerCase();
    final rows = _listings
        .where((l) => _tab == 'done' ? !l.isAvailable : l.isAvailable)
        .where(
          (l) =>
              keyword.isEmpty ||
              l.clothingItem.name.toLowerCase().contains(keyword),
        )
        .toList();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    rows.sort((a, b) {
      final order = (a.postedAt ?? epoch).compareTo(b.postedAt ?? epoch);
      return _sort == 'oldest' ? order : -order;
    });
    return rows;
  }

  Future<void> _add() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await openListingForm(context);
    if (message != null) showWardrobeToastOn(messenger, message);
  }

  Future<void> _edit(ItemForSwap listing) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await openListingForm(context, listing: listing);
    if (message == null) return;
    showWardrobeToastOn(messenger, message);
    await _load();
  }

  Future<void> _openDetail(ItemForSwap listing) async {
    await openListingDetail(context, listing.id);
    if (mounted) await _load();
  }

  Future<void> _return(ItemForSwap listing) async {
    final name = listing.clothingItem.name;
    final ok = await confirmReturnToWardrobe(context, name: name);
    if (!ok || !mounted) return;
    setState(() => _busy.add(listing.id));
    try {
      await _repository.returnListing(listing.id);
      if (!mounted) return;
      showWardrobeToast(context, '"$name" dikembalikan ke lemari.');
      ItemsForSwapNav.notifyChanged();
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) showWardrobeToast(context, _messageOf(error));
      await _load();
    } finally {
      if (mounted) setState(() => _busy.remove(listing.id));
    }
  }

  Future<void> _toggleLike(ItemForSwap listing) async {
    try {
      final result = await _repository.toggleLike(listing.id);
      if (!mounted) return;
      setState(() {
        _listings = [
          for (final l in _listings)
            l.id == listing.id
                ? l.copyWith(isLiked: result.liked, likeCount: result.likeCount)
                : l,
        ];
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } catch (error) {
      if (mounted) showWardrobeToast(context, _messageOf(error));
    }
  }

  static String _messageOf(Object error) {
    if (error is ApiException) return error.message;
    if (error is NetworkException) return error.message;
    if (error is FormatException) return error.message;
    return 'Terjadi kesalahan. Coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    return WardrobeTheme(
      child: ColoredBox(
        color: context.sw.page(WdColors.cream),
        child: RefreshIndicator(
          color: WdColors.berry,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HoloBanner(
                        eyebrow: 'ITEM SWAP SAYA',
                        title: 'Item untuk Swap',
                        subtitle: 'Kelola pakaian kamu untuk ditukar dengan orang lain.',
                        buttonLabel:
                            '+ Tambahkan pakaian dari lemari untuk ditukar',
                        onButton: _add,
                      ),
                      const SizedBox(height: 16),
                      const _InfoBox(),
                      const SizedBox(height: 8),
                      _Tabs(
                        tab: _tab,
                        onChanged: (tab) => setState(() => _tab = tab),
                      ),
                      const SizedBox(height: 16),
                      _searchRow(),
                      const SizedBox(height: 16),
                      _table(),
                    ],
                  ),
                ),
              ),
              const SiteFooter(sidePadding: false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchRow() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
    );
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) => setState(() => _query = value.trim()),
            style: WdText.body.copyWith(color: WdColors.navy),
            decoration: InputDecoration(
              hintText: 'Cari item untuk swap...',
              hintStyle: WdText.body.copyWith(color: WdColors.placeholder),
              filled: true,
              // Warna isi dari inputDecorationTheme (putih; tema pink: #FFF0F2).
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: context.sw.surface(WdColors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.sw.border(Color(0xFFE5E5E5))),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _sort,
              borderRadius: BorderRadius.circular(12),
              style: WdText.body.copyWith(color: WdColors.navy),
              items: const [
                DropdownMenuItem(value: 'newest', child: Text('Terbaru ↓')),
                DropdownMenuItem(value: 'oldest', child: Text('Terlama ↑')),
              ],
              onChanged: (value) {
                if (value == null) return;
                // Seperti onchange="this.form.submit()": kata kunci ikut dikirim.
                setState(() {
                  _sort = value;
                  _query = _search.text.trim();
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _table() {
    Widget shell(List<Widget> children) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    if (_loading) {
      return shell(const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ]);
    }
    if (_error != null && _listings.isEmpty) {
      return EmptyState(
        title: 'Item swap belum bisa dimuat',
        text: _error!,
        action: HoloButton(
          label: 'Coba lagi',
          icon: Icons.refresh_rounded,
          onPressed: () {
            setState(() => _loading = true);
            _load();
          },
        ),
      );
    }

    final rows = _visible;
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.md;
    final active = _tab == 'active';
    return shell([
      if (wide) _HeaderRow(active: active),
      if (rows.isEmpty)
        Container(
          decoration: wide
              ? const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
                )
              : null,
          padding: const EdgeInsets.all(32),
          child: Text(
            _query.isNotEmpty
                ? 'Tidak ada item yang cocok dengan "$_query".'
                : _tab == 'done'
                ? 'Belum ada swap yang selesai.'
                : 'Belum ada item yang ditawarkan.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: IfsColors.empty,
            ),
          ),
        ),
      for (var i = 0; i < rows.length; i++)
        _ListingRow(
          listing: rows[i],
          wide: wide,
          showActivity: active,
          first: i == 0 && !wide,
          busy: _busy.contains(rows[i].id),
          onOpen: () => _openDetail(rows[i]),
          onEdit: () => _edit(rows[i]),
          onReturn: () => _return(rows[i]),
          onLike: () => _toggleLike(rows[i]),
        ),
    ]);
  }
}

/// .ifs-info
class _InfoBox extends StatelessWidget {
  const _InfoBox();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: 'Poppins',
      fontSize: 14.4,
      height: 1.5,
      color: WdColors.navy,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: context.sw.info(IfsColors.info),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Item yang sudah masuk daftar swap tidak dapat dikelola di lemari pribadi lagi\n',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: 'Kamu masih bisa mengembalikannya ke lemari pribadimu, tapi itemnya akan dihapus dari daftar swap kamu.',
            ),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// .ifs-tabs: "Item swap aktif" / "Swap selesai" dengan garis gradasi.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.tab, required this.onChanged});

  final String tab;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget item(String value, String label) {
      final on = tab == value;
      return InkWell(
        onTap: () => onChanged(value),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20.8,
                    fontWeight: FontWeight.w600,
                    color: on ? WdColors.navy : WdColors.slate,
                  ),
                ),
              ),
              Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: on ? WdGradients.stripe : null,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        spacing: 32,
        runSpacing: 8,
        children: [
          item('active', 'Item swap aktif'),
          item('done', 'Swap selesai'),
        ],
      ),
    );
  }
}

const _headStyle = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: IfsColors.tableHead,
);

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          const Expanded(flex: 5, child: Text('PAKAIAN', style: _headStyle)),
          const Expanded(flex: 2, child: Text('STATUS', style: _headStyle)),
          if (active)
            const Expanded(
              flex: 2,
              child: Text('AKTIVITAS', style: _headStyle),
            ),
          const Expanded(flex: 4, child: Text('TINDAKAN', style: _headStyle)),
        ],
      ),
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({
    required this.listing,
    required this.wide,
    required this.showActivity,
    required this.first,
    required this.busy,
    required this.onOpen,
    required this.onEdit,
    required this.onReturn,
    required this.onLike,
  });

  final ItemForSwap listing;
  final bool wide;
  final bool showActivity;
  final bool first;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onReturn;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final item = listing.clothingItem;
    final status = listing.isAvailable
        ? IfsButton.blue(label: listing.statusLabel)
        : IfsButton.red(label: listing.statusLabel);
    final activity = Text(
      listing.requestCount > 0
          ? '${listing.requestCount} permintaan aktif'
          : 'Belum ada permintaan',
      style: ifsSub,
    );
    final actions = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        IfsButton.blue(label: 'Lihat detail', onTap: onOpen),
        if (listing.isAvailable) ...[
          IfsButton.grey(label: 'Edit', onTap: onEdit),
          if (listing.hasLockingRequest)
            const Tooltip(
              message: 'Pertukaran Awaiting harus diselesaikan atau dibatalkan bersama',
              child: IfsButton.grey(label: 'Menunggu pertukaran'),
            )
          else
            IfsButton.red(label: 'Kembalikan', onTap: busy ? null : onReturn),
        ],
      ],
    );
    final itemCell = Row(
      children: [
        SizedBox(
          width: 88,
          height: 88,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ColoredBox(
                    color: const Color(0xFFEEEEEE),
                    child: listing.photoUrl.isEmpty
                        ? const SizedBox.expand()
                        : WardrobeImage(
                            url: listing.photoUrl,
                            semanticLabel: item.name,
                          ),
                  ),
                ),
              ),
              // Listing milik sendiri: tombol like hanya tampil jika sudah disukai.
              if (canShowLike(
                available: listing.isAvailable,
                isMine: true,
                liked: listing.isLiked,
              ))
                Positioned(
                  top: 4,
                  right: 4,
                  child: LikeButton(
                    liked: listing.isLiked,
                    itemName: item.name,
                    compact: true,
                    onPressed: onLike,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onOpen,
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: IfsColors.tableHead,
                  ),
                ),
              ),
              Text('${item.sizeLabel} · ${item.conditionLabel}', style: ifsSub),
              Text(listing.ownerFullName, style: ifsSub),
            ],
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: first
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
            ),
      child: wide
          ? Row(
              children: [
                Expanded(flex: 5, child: itemCell),
                Expanded(
                  flex: 2,
                  child: Align(alignment: Alignment.centerLeft, child: status),
                ),
                if (showActivity) Expanded(flex: 2, child: activity),
                Expanded(flex: 4, child: actions),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                itemCell,
                const SizedBox(height: 10),
                Row(
                  children: [
                    status,
                    if (showActivity) ...[
                      const SizedBox(width: 10),
                      Expanded(child: activity),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                actions,
              ],
            ),
    );
  }
}
