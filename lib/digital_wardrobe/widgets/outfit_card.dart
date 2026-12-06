import 'package:flutter/material.dart';

import '../logic/wardrobe_logic.dart';
import '../models/clothing_item.dart';
import '../wardrobe_theme.dart';
import 'common.dart';
import 'holo.dart';
import 'wardrobe_image.dart';
import '../../theme/pink_theme.dart';

/// Kolase foto outfit (.wd-collage): susunan mengikuti jumlah pakaian 1–5.
class OutfitCollage extends StatelessWidget {
  const OutfitCollage({required this.items, required this.statuses, super.key});

  final List<OutfitItem> items;
  final List<String> statuses;

  @override
  Widget build(BuildContext context) {
    final tiles = items.take(5).toList();
    if (tiles.isEmpty) {
      return ColoredBox(
        color: context.sw.info(WdColors.cream),
        child: Center(child: Text('Belum ada pakaian', style: WdText.small)),
      );
    }
    final layout = collageLayout(tiles.length);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 4.0; // gap: 0.25rem
        final cellW = (constraints.maxWidth - gap * 5) / 6;
        final cellH = (constraints.maxHeight - gap) / 2;
        return Stack(
          children: [
            for (var i = 0; i < tiles.length; i++)
              Positioned(
                left: layout[i].column * (cellW + gap),
                top: layout[i].row * (cellH + gap),
                width:
                    layout[i].columnSpan * cellW +
                    (layout[i].columnSpan - 1) * gap,
                height:
                    layout[i].rowSpan * cellH + (layout[i].rowSpan - 1) * gap,
                child: _CollageTile(
                  item: tiles[i],
                  status: i < statuses.length ? statuses[i] : '',
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CollageTile extends StatelessWidget {
  const _CollageTile({required this.item, required this.status});

  final OutfitItem item;
  final String status;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: WdColors.blush,
      child: Stack(
        fit: StackFit.expand,
        children: [
          WardrobeImage(
            url: item.imageUrl,
            semanticLabel: item.name,
            opacity: status.isEmpty ? 1 : 0.6,
          ),
          if (status.isNotEmpty)
            Positioned(left: 6, right: 6, bottom: 6, child: _LeftBadge(status)),
        ],
      ),
    );
  }
}

class _LeftBadge extends StatelessWidget {
  const _LeftBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(alignment: Alignment.bottomLeft, child: StatusBadge(label));
  }
}

/// Kartu outfit di tab Koleksi Outfit (partials/outfit_card.html).
class OutfitCard extends StatelessWidget {
  const OutfitCard({
    required this.outfit,
    required this.summary,
    required this.removing,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Outfit outfit;
  final OutfitSummary summary;
  final bool removing;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static String heroTag(int id) => 'wd-outfit-collage-$id';

  @override
  Widget build(BuildContext context) {
    final itemTotal = outfit.items.length > 5
        ? 5
        : outfit.items.length; // maks. 5 di kolase
    return AnimatedOpacity(
      opacity: removing ? 0.35 : 1,
      duration: const Duration(milliseconds: 150),
      child: IgnorePointer(
        ignoring: removing,
        child: Container(
          decoration: BoxDecoration(
            color: context.sw.surface(WdColors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.sw.border(WdColors.navyAlpha(0.05)),
            ),
            boxShadow: WdShadows.card,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Hero(
                          tag: heroTag(outfit.id),
                          child: Material(
                            color: context.sw.photo(WdColors.cream),
                            child: OutfitCollage(
                              items: outfit.items,
                              statuses: summary.statuses,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            outfit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: WdText.body.copyWith(
                              color: WdColors.navy,
                              fontWeight: FontWeight.w700,
                              height: 1.375,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            outfitMeta(itemTotal, summary),
                            style: WdText.small,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        CardPillButton.edit(onPressed: onEdit),
                        CardPillButton.delete(onPressed: onDelete),
                      ],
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
