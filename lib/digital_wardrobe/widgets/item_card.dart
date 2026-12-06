import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../wardrobe_theme.dart';
import 'holo.dart';
import 'wardrobe_image.dart';
import '../../theme/pink_theme.dart';

/// Kartu pakaian di grid Lemari (partials/item_card.html).
///
/// Gesture: ketuk = buka detail (atau pilih saat mode Pilih), tekan lama =
/// masuk mode Pilih dan langsung memilih kartu ini.
class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.item,
    required this.locked,
    required this.selectMode,
    required this.selected,
    required this.removing,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleSelect,
    required this.onLongPress,
    super.key,
  });

  final ClothingItem item;

  /// Dipakai swap request aktif: Edit/Hapus/pilih dikunci.
  final bool locked;
  final bool selectMode;
  final bool selected;

  /// Sedang dihapus (optimistic UI): kartu memudar.
  final bool removing;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleSelect;
  final VoidCallback onLongPress;

  static String heroTag(int id) => 'wd-item-photo-$id';

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: removing ? 0.35 : 1,
      duration: const Duration(milliseconds: 150),
      child: IgnorePointer(
        ignoring: removing,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: context.sw.surface(WdColors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.sw.border(WdColors.navyAlpha(0.05)),
            ),
            boxShadow: selected ? WdShadows.selected : WdShadows.card,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: selectMode ? (locked ? null : onToggleSelect) : onOpen,
              onLongPress: locked ? null : onLongPress,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 4 / 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Hero(
                              tag: heroTag(item.id),
                              child: WardrobeImage(
                                url: item.imageUrl,
                                semanticLabel: item.name,
                              ),
                            ),
                          ),
                        ),
                        if (item.isListedForSwap || locked)
                          Positioned(
                            left: 8,
                            top: 8,
                            child: _Flag(
                              locked
                                  ? 'Pakaian sedang ditawarkan'
                                  : 'Listed for Swap',
                            ),
                          ),
                        if (selectMode)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: _SelectBox(
                              selected: selected,
                              disabled: locked,
                              label: item.name,
                              onTap: onToggleSelect,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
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
                            '${item.categoryLabel} · ${item.sizeLabel} · ${item.conditionLabel}',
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
                        Tooltip(
                          message: locked
                              ? 'Batalkan swap request aktif terlebih dahulu'
                              : 'Edit ${item.name}',
                          child: CardPillButton.edit(
                            onPressed: locked ? null : onEdit,
                          ),
                        ),
                        Tooltip(
                          message: locked
                              ? 'Batalkan swap request aktif terlebih dahulu'
                              : 'Hapus ${item.name}',
                          child: CardPillButton.delete(
                            onPressed: locked ? null : onDelete,
                          ),
                        ),
                      ],
                    ),
                    if (locked)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                        child: Text(
                          'Batalkan request aktif sebelum mengedit, menghapus, '
                          'atau menawarkan pakaian ini.',
                          style: WdText.tiny,
                        ),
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

class _Flag extends StatelessWidget {
  const _Flag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: WdGradients.badge,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: WdText.tiny.copyWith(
          color: WdColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Kotak centang mode Pilih (.wd-card__check).
class _SelectBox extends StatelessWidget {
  const _SelectBox({
    required this.selected,
    required this.disabled,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final bool disabled;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      enabled: !disabled,
      label: 'Pilih $label',
      child: GestureDetector(
        onTap: disabled ? null : onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: WdColors.navyAlpha(0.18),
                offset: const Offset(0, 2),
                blurRadius: 6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: selected ? WdColors.berry : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: disabled
                    ? WdColors.navyAlpha(0.15)
                    : (selected ? WdColors.berry : WdColors.navyAlpha(0.4)),
                width: 1.5,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}
