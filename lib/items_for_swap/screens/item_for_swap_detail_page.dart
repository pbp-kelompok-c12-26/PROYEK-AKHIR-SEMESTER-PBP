import 'package:flutter/material.dart';

import '../../account/account_routes.dart';
import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/common.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../outfit_calendar/session.dart';
import '../../swap_requests/swap_request_routes.dart';
import '../../widgets/like_button.dart';
import '../items_for_swap_routes.dart';
import '../models/item_for_swap.dart';
import '../repositories/items_for_swap_repository.dart';
import '../widgets/ifs_parts.dart';
import '../widgets/swap_dialogs.dart';
import '../../theme/pink_theme.dart';
import '../../widgets/not_found_view.dart';

/// Detail item swap (templates/items_for_swap/detail.html).
class ItemForSwapDetailPage extends StatefulWidget {
  const ItemForSwapDetailPage({
    required this.listingId,
    this.repository,
    super.key,
  });

  final int listingId;
  final ItemsForSwapRepository? repository;

  @override
  State<ItemForSwapDetailPage> createState() => _ItemForSwapDetailPageState();
}

class _ItemForSwapDetailPageState extends State<ItemForSwapDetailPage> {
  late final ItemsForSwapRepository _repository =
      widget.repository ?? itemsForSwapRepositoryOf(context);

  ItemForSwapDetail? _detail;
  String? _error;

  /// Server menjawab 404: item swap sudah dihapus / tidak ada.
  bool _notFound = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final detail = await _repository.fetchDetail(widget.listingId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _error = null;
        _notFound = false;
      });
    } on SessionExpiredException {
      if (mounted) await goToLoginAfterSessionExpired(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _notFound = isNotFoundError(error);
      });
    } on NetworkException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Item swap tidak ditemukan.');
    }
  }

  Future<void> _toggleLike(ItemForSwap listing) async {
    try {
      final result = await _repository.setLike(
        listing.id,
        like: !listing.isLiked,
      );
      if (!mounted || _detail == null) return;
      final detail = _detail!;
      ItemForSwap update(ItemForSwap l) => l.id == listing.id
          ? l.copyWith(isLiked: result.liked, likeCount: result.likeCount)
          : l;
      setState(() {
        _detail = ItemForSwapDetail(
          listing: update(detail.listing),
          isOwner: detail.isOwner,
          canRequest: detail.canRequest,
          existingRequestId: detail.existingRequestId,
          others: detail.others.map(update).toList(),
        );
      });
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    }
  }

  Future<void> _edit(ItemForSwap listing) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = await openListingForm(context, listing: listing);
    if (message == null) return;
    showWardrobeToastOn(messenger, message);
    await _load();
  }

  Future<void> _return(ItemForSwap listing) async {
    final ok = await confirmReturnToWardrobe(
      context,
      name: listing.clothingItem.name,
      fromDetail: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await _repository.returnListing(listing.id);
      ItemsForSwapNav.notifyChanged();
      navigator.pop();
      showWardrobeToastOn(
        messenger,
        '"${listing.clothingItem.name}" dikembalikan ke lemari.',
      );
    } catch (error) {
      if (mounted) await handleSwapError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestSwap(ItemForSwap listing) async {
    await openSwapRequestForm(
      context,
      requestedItemId: listing.clothingItem.id,
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      backgroundColor: context.sw.page(WdColors.cream),
      body: SafeArea(
        child: detail == null
            ? (_error == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const _Back(),
                        const SizedBox(height: 24),
                        if (_notFound)
                          const NotFoundView()
                        else
                          EmptyState(
                            title: 'Item swap belum bisa dimuat',
                            text: _error!,
                            action: HoloButton(
                              label: 'Coba lagi',
                              icon: Icons.refresh_rounded,
                              onPressed: _load,
                            ),
                          ),
                      ],
                    ))
            : RefreshIndicator(
                color: WdColors.berry,
                onRefresh: _load,
                child: _body(detail),
              ),
      ),
    );
  }

  Widget _body(ItemForSwapDetail detail) {
    final listing = detail.listing;
    final width = MediaQuery.sizeOf(context).width;
    final lg = width >= WdBreakpoints.lg;
    final photo = _PhotoCard(listing: listing, isOwner: detail.isOwner);
    final info = _InfoColumn(
      detail: detail,
      busy: _busy,
      onLike: () => _toggleLike(listing),
      onEdit: () => _edit(listing),
      onReturn: () => _return(listing),
      onRequest: () => _requestSwap(listing),
      onOpenRequest: (id) => openSwapRequestDetail(context, id),
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1152),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Back(),
                const SizedBox(height: 28),
                if (lg)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: photo),
                      const SizedBox(width: 24),
                      Expanded(flex: 10, child: info),
                    ],
                  )
                else ...[
                  photo,
                  const SizedBox(height: 24),
                  info,
                ],
                if (detail.others.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _Others(
                    isOwner: detail.isOwner,
                    ownerName: listing.ownerName,
                    others: detail.others,
                    onLike: _toggleLike,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// .ifs-back "← Kembali"
class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => Navigator.of(context).maybePop(),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Text(
            '← Kembali',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w600,
              color: WdColors.plum,
            ),
          ),
        ),
      ),
    );
  }
}

/// .ifs-photo-card: foto 4:3 + baris pemilik dan status.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.listing, required this.isOwner});

  final ItemForSwap listing;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final item = listing.clothingItem;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.05))),
        boxShadow: WdShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: context.sw.photo(WdColors.cream),
                child: item.image.isEmpty
                    ? const SizedBox.expand()
                    : WardrobeImage(url: item.image, semanticLabel: item.name),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'Lihat profil @${listing.owner}',
                    button: true,
                    child: InkWell(
                      onTap: () => openPublicProfile(context, listing.owner),
                      child: Row(
                        children: [
                          OwnerAvatar(
                            username: listing.owner,
                            picture: listing.ownerPicture,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: isOwner
                                            ? 'Ditawarkan oleh · '
                                            : 'Pemilik pakaian · ',
                                      ),
                                      const TextSpan(
                                        text: 'Lihat profil →',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: WdColors.plum,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: WdText.small,
                                ),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: '${listing.ownerName} '),
                                      TextSpan(
                                        text: '@${listing.owner}',
                                        style: WdText.small.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w700,
                                    color: WdColors.navy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IfsStatus(
                  label: listing.statusLabel,
                  available: listing.isAvailable,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({
    required this.detail,
    required this.busy,
    required this.onLike,
    required this.onEdit,
    required this.onReturn,
    required this.onRequest,
    required this.onOpenRequest,
  });

  final ItemForSwapDetail detail;
  final bool busy;
  final VoidCallback onLike;
  final VoidCallback onEdit;
  final VoidCallback onReturn;
  final VoidCallback onRequest;
  final ValueChanged<int> onOpenRequest;

  @override
  Widget build(BuildContext context) {
    final listing = detail.listing;
    final item = listing.clothingItem;
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    final specs = <(String, String)>[
      ('Kategori', item.categoryLabel),
      ('Ukuran', item.sizeLabel),
      ('Kondisi', item.conditionLabel),
      ('Warna', item.colorLabel),
      ('Gender pakaian', item.genderLabel),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ITEM UNTUK SWAP',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.4,
                      color: WdColors.plum,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.name,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: sm ? 30 : 24,
                      height: sm ? 36 / 30 : 32 / 24,
                      fontWeight: FontWeight.w800,
                      color: WdColors.navy,
                    ),
                  ),
                  if (listing.postedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Ditawarkan ${formatLongDate(listing.postedAt!)}',
                      style: WdText.body,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            _LikeBox(
              listing: listing,
              interactive: canShowLike(
                available: listing.isAvailable,
                isMine: detail.isOwner,
                liked: listing.isLiked,
              ),
              onTap: onLike,
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: sm ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: sm ? 1.9 : 1.7,
          children: [
            for (final spec in specs) _Spec(label: spec.$1, value: spec.$2),
            if (listing.isAvailable)
              _Spec(
                label: 'Request berlangsung',
                value: '${listing.requestCount}',
                highlight: true,
              ),
          ],
        ),
        const SizedBox(height: 20),
        _About(listing: listing),
        const SizedBox(height: 20),
        Align(alignment: Alignment.centerRight, child: _actions()),
      ],
    );
  }

  Widget _actions() {
    final listing = detail.listing;
    if (detail.isOwner) {
      if (!listing.isAvailable) return const SizedBox.shrink();
      return Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          _ActionButton.outline(label: 'Edit listing', onTap: onEdit),
          if (listing.hasLockingRequest)
            const Tooltip(
              message: 'Pertukaran Awaiting harus diselesaikan atau dibatalkan bersama',
              child: _ActionButton.waiting(label: 'Menunggu pertukaran'),
            )
          else
            _ActionButton.returnToWardrobe(
              label: 'Kembalikan ke lemari',
              onTap: busy ? null : onReturn,
            ),
        ],
      );
    }
    if (detail.existingRequestId != null) {
      return Container(
        constraints: const BoxConstraints(maxWidth: 384),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: IfsColors.hasRequest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Kamu sudah punya request aktif untuk pakaian ini.',
              textAlign: TextAlign.right,
              style: WdText.small.copyWith(
                fontWeight: FontWeight.w600,
                color: WdColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => onOpenRequest(detail.existingRequestId!),
              child: Text(
                'Lihat detail request →',
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: WdColors.plum,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (detail.canRequest) {
      return HoloButton(
        label: 'Ajukan swap',
        round: true,
        height: 44,
        onPressed: onRequest,
      );
    }
    return const SizedBox.shrink();
  }
}

/// Kotak "{n} likes" (.ifs-like). Bisa ditekan hanya jika tombol like web tampil.
class _LikeBox extends StatelessWidget {
  const _LikeBox({
    required this.listing,
    required this.interactive,
    required this.onTap,
  });

  final ItemForSwap listing;
  final bool interactive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final liked = listing.isLiked && interactive;
    final orb = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: liked ? likedPink : Colors.transparent,
      ),
      alignment: Alignment.center,
      child: interactive
          ? LikeHeart(liked: liked, size: 24)
          : const Icon(
              Icons.favorite_border_rounded,
              size: 24,
              color: WdColors.navy,
            ),
    );
    final content = Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          orb,
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56),
            child: Text(
              '${listing.likeCount} likes',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w700,
                color: WdColors.navy,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: interactive,
      label: interactive
          ? '${listing.isLiked ? 'Hapus suka' : 'Sukai'} ${listing.clothingItem.name}; ${listing.likeCount} suka'
          : '${listing.likeCount} suka',
      child: Material(
        color: context.sw.surface(WdColors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: WdColors.navyAlpha(0.1)),
        ),
        child: interactive
            ? InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: content,
              )
            : content,
      ),
    );
  }
}

/// .ifs-spec / .ifs-spec--requests
class _Spec extends StatelessWidget {
  const _Spec({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? IfsColors.availableBg : WdColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight
              ? IfsColors.forest.withValues(alpha: 0.1)
              : WdColors.navyAlpha(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: highlight ? IfsColors.forest : WdColors.slate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: highlight ? 18 : 14,
              height: highlight ? 28 / 18 : 20 / 14,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w700,
              color: highlight ? IfsColors.forest : WdColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

/// .ifs-about: lokasi bertemu, deskripsi, catatan.
class _About extends StatelessWidget {
  const _About({required this.listing});

  final ItemForSwap listing;

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w700,
      color: WdColors.navy,
    );
    final divider = Container(height: 1, color: WdColors.navyAlpha(0.05));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.05))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Lokasi bertemu', style: label),
          const SizedBox(height: 4),
          Text(listing.meetingLocation, style: WdText.body),
          if (listing.reason.isNotEmpty) ...[
            const SizedBox(height: 12),
            divider,
            const SizedBox(height: 12),
            const Text('Tentang pakaian ini', style: label),
            const SizedBox(height: 4),
            Text(listing.reason, style: WdText.body),
          ],
          const SizedBox(height: 12),
          divider,
          const SizedBox(height: 12),
          const Text(
            'Atur detail pertukaran dengan pengguna lain setelah request disetujui.',
            style: WdText.small,
          ),
        ],
      ),
    );
  }
}

/// .ifs-action--outline / --waiting / --return
class _ActionButton extends StatelessWidget {
  const _ActionButton.outline({required this.label, required this.onTap})
    : background = Colors.transparent,
      foreground = WdColors.navy,
      bordered = true;
  const _ActionButton.waiting({required this.label})
    : onTap = null,
      background = WdColors.cream,
      foreground = WdColors.slate,
      bordered = false;
  const _ActionButton.returnToWardrobe({required this.label, this.onTap})
    : background = WdColors.blush,
      foreground = WdColors.berry,
      bordered = false;

  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: StadiumBorder(
        side: bordered
            ? BorderSide(color: WdColors.navyAlpha(0.2))
            : BorderSide.none,
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: WdText.button.copyWith(
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Pakaian lain dari {nama}" (.ifs-others), maksimal 3 kartu.
class _Others extends StatelessWidget {
  const _Others({
    required this.isOwner,
    required this.ownerName,
    required this.others,
    required this.onLike,
  });

  final bool isOwner;
  final String ownerName;
  final List<ItemForSwap> others;
  final ValueChanged<ItemForSwap> onLike;

  @override
  Widget build(BuildContext context) {
    final sm = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Pakaian lain dari $ownerName',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 20,
            height: 28 / 20,
            fontWeight: FontWeight.w800,
            color: WdColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Lihat penawaran lain dari pengguna ini.',
          style: WdText.body,
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: sm ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.82,
          children: [
            for (final other in others)
              _OtherCard(
                listing: other,
                showLike: canShowLike(
                  available: other.isAvailable,
                  isMine: isOwner,
                  liked: other.isLiked,
                ),
                onLike: () => onLike(other),
              ),
          ],
        ),
      ],
    );
  }
}

class _OtherCard extends StatelessWidget {
  const _OtherCard({
    required this.listing,
    required this.showLike,
    required this.onLike,
  });

  final ItemForSwap listing;
  final bool showLike;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final item = listing.clothingItem;
    void open() => openListingDetail(context, listing.id);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.05))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: open,
                    child: ColoredBox(
                      color: context.sw.photo(WdColors.cream),
                      child: item.image.isEmpty
                          ? const SizedBox.expand()
                          : WardrobeImage(
                              url: item.image,
                              semanticLabel: item.name,
                            ),
                    ),
                  ),
                  if (showLike)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: LikeButton(
                        liked: listing.isLiked,
                        itemName: item.name,
                        onPressed: onLike,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: open,
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w700,
                color: WdColors.navy,
              ),
            ),
          ),
          Text(
            '${item.categoryLabel} · ${item.sizeLabel}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: WdText.small,
          ),
        ],
      ),
    );
  }
}
