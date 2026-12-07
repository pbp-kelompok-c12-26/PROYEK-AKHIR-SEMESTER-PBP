import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';
import '../../items_for_swap/models/item_for_swap.dart';
import '../../items_for_swap/widgets/ifs_parts.dart';
import '../../widgets/like_button.dart';
import '../../theme/pink_theme.dart';

/// Kartu katalog (templates/home/partials/catalog_card.html).
class CatalogCard extends StatelessWidget {
  const CatalogCard({
    required this.listing,
    required this.onLike,
    required this.onDetail,
    required this.onRequest,
    required this.onOwner,
    this.isMine = false,
    this.useDisplayName = false,
    super.key,
  });

  /// Kartu di Profil (accounts/partials/listing_card.html) menampilkan nama
  /// tampilan pemilik; katalog Jelajahi menampilkan username.
  final bool useDisplayName;

  final ItemForSwap listing;
  final bool isMine;
  final VoidCallback onLike;
  final VoidCallback onDetail;
  final VoidCallback onRequest;
  final VoidCallback onOwner;

  @override
  Widget build(BuildContext context) {
    final item = listing.clothingItem;
    final showLike = canShowLike(
      available: listing.isAvailable,
      isMine: isMine,
      liked: listing.isLiked,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.05))),
        boxShadow: WdShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: context.sw.photo(WdColors.cream),
                    child: item.image.isEmpty
                        ? const SizedBox.expand()
                        : WardrobeImage(
                            url: item.image,
                            semanticLabel: item.name,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          height: 1.375,
                          fontWeight: FontWeight.w700,
                          color: WdColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      alignment: WrapAlignment.end,
                      children: [
                        _Tag(
                          listing.statusLabel,
                          background: listing.isAvailable
                              ? IfsColors.forest
                              : WdColors.blush,
                          color: listing.isAvailable
                              ? WdColors.white
                              : WdColors.berry,
                        ),
                        if (listing.isAvailable)
                          _Tag(
                            '${listing.requestCount} request',
                            background: IfsColors.availableBg,
                            color: IfsColors.forest,
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.categoryLabel} · ${item.sizeLabel} · ${item.conditionLabel}',
                  style: WdText.small,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onOwner,
                    child: Row(
                      children: [
                        OwnerAvatar(
                          username: listing.owner,
                          picture: listing.ownerPicture,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            useDisplayName ? listing.ownerName : listing.owner,
                            overflow: TextOverflow.ellipsis,
                            style: WdText.small.copyWith(
                              fontWeight: FontWeight.w600,
                              color: WdColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (listing.meetingLocation.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  // Seperti website: lokasi rata kanan.
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: WdColors.slate,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              listing.meetingArea,
                              overflow: TextOverflow.ellipsis,
                              style: WdText.small,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (listing.isAvailable && isMine)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _OutlineButton('Lihat detail', onDetail),
            )
          else if (listing.isAvailable)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(child: _OutlineButton('Lihat detail', onDetail)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HoloButton(
                      label: 'Ajukan swap',
                      height: 40,
                      expand: true,
                      onPressed: onRequest,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Pakaian ini sudah ditukar',
                textAlign: TextAlign.center,
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: WdColors.berry,
                ),
              ),
            ),
            if (listing.isLiked)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _OutlineButton('Lihat detail', onDetail),
              ),
          ],
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.background, required this.color});

  final String label;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.sw.surface(WdColors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: WdColors.navyAlpha(0.15)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: WdColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
