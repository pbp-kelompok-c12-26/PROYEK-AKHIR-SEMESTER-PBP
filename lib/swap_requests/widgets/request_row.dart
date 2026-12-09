import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../logic/swap_request_logic.dart';
import '../models/swap_request.dart';
import 'swap_parts.dart';

/// Kerangka satu baris (.sr-row): kotak bergaris tepi, badge notifikasi di
/// pojok kanan atas, dan latar ungu muda saat dipilih (.sr-row.is-selected).
class _RowShell extends StatelessWidget {
  const _RowShell({
    required this.child,
    required this.unread,
    this.selected = false,
    this.onTap,
  });

  final Widget child;
  final int unread;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: EdgeInsets.fromLTRB(12, unread > 0 ? 32 : 12, 12, 12),
              decoration: BoxDecoration(
                color: selected ? SrColors.selectedRow : WdColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? WdColors.plum.withValues(alpha: 0.42)
                      : SrColors.border,
                ),
              ),
              child: child,
            ),
          ),
        ),
        if (unread > 0)
          Positioned(top: 8, right: 8, child: NotificationCount(unread)),
      ],
    );
  }
}

/// Kotak centang pilih banyak (accent-color berry).
class SrCheckbox extends StatelessWidget {
  const SrCheckbox({
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.semanticLabel,
    super.key,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Checkbox(
        value: value,
        tristate: tristate,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        activeColor: WdColors.berry,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        side: BorderSide(
          color: onChanged == null
              ? WdColors.navyAlpha(0.2)
              : WdColors.navyAlpha(0.45),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}

/// Satu request dengan pasangan pakaian (partials/request_row.html).
///
/// Dipakai di tab "Request kamu" dan halaman request per pakaian.
class SwapRequestRow extends StatelessWidget {
  const SwapRequestRow({
    required this.swap,
    required this.person,
    required this.giveItem,
    required this.getItem,
    required this.heading,
    required this.toLabel,
    required this.onDetail,
    this.selectionMode = false,
    this.selected = false,
    this.onSelected,
    super.key,
  });

  final SwapRequest swap;

  /// Pihak lain yang tampil di avatar & meta.
  final SwapParty person;
  final SwapItem? giveItem;
  final SwapItem? getItem;
  final String heading;

  /// "kepada" (request kamu) atau "dari" (request masuk).
  final String toLabel;
  final VoidCallback onDetail;
  final bool selectionMode;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  bool get _locked => swap.status == SwapStatus.awaiting;

  @override
  Widget build(BuildContext context) {
    final meta = WdText.tiny;
    final main = Row(
      children: [
        if (selectionMode) ...[
          Tooltip(
            message: _locked
                ? 'Awaiting exchange tidak dapat dihapus'
                : 'Pilih request ${swap.code}',
            child: SrCheckbox(
              value: selected,
              semanticLabel: 'Pilih request ${swap.code}',
              onChanged: _locked ? null : (v) => onSelected?.call(v ?? false),
            ),
          ),
          const SizedBox(width: 8),
        ],
        SwapAvatar(party: person),
        const SizedBox(width: 8),
        SwapThumb(item: giveItem),
        const SizedBox(width: 8),
        const SvgStrokeIcon(SvgStrokeIcon.swapArrows),
        const SizedBox(width: 8),
        SwapThumb(item: getItem),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                heading,
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: WdColors.navy,
                ),
              ),
              Text(
                swap.offeredItemName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WdText.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: WdColors.navy,
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${swap.code} · $toLabel '),
                    TextSpan(
                      text: '@${person.username}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: WdColors.plum,
                      ),
                    ),
                    TextSpan(text: ' · ${formatTanggal(swap.createdAt)}'),
                  ],
                ),
                style: meta,
              ),
            ],
          ),
        ),
      ],
    );

    return _RowShell(
      unread: swap.unreadCount,
      selected: selectionMode && selected,
      onTap: selectionMode && !_locked
          ? () => onSelected?.call(!selected)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          main,
          const SizedBox(height: 12),
          // Wrap: kalau badge panjang, tombol turun ke baris bawah
          // (tidak keluar dari kartu di layar HP yang sempit).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              SwapStatusBadge(status: swap.status),
              DetailButton(onTap: onDetail),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tombol "Detail" bergaris tepi (.sr-btn-detail) dengan ikon mata.
class DetailButton extends StatelessWidget {
  const DetailButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: WdColors.navyAlpha(0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 14,
                color: WdColors.navy,
              ),
              const SizedBox(width: 6),
              Text(
                'Detail',
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: WdColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu kelompok request masuk per pakaian (index_list.html, tab masuk).
class IncomingGroupRow extends StatelessWidget {
  const IncomingGroupRow({
    required this.group,
    required this.onSeeAll,
    this.selectionMode = false,
    this.selectedIds = const {},
    this.onToggle,
    super.key,
  });

  final IncomingGroup group;
  final VoidCallback? onSeeAll;
  final bool selectionMode;
  final Set<int> selectedIds;
  final void Function(int id, bool selected)? onToggle;

  @override
  Widget build(BuildContext context) {
    return _RowShell(
      unread: group.unreadCount,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwapThumb(item: group.item, size: ThumbSize.lg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WdText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: WdColors.navy,
                      ),
                    ),
                    Text(
                      '${group.total} request masuk',
                      style: WdText.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: WdColors.plum,
                      ),
                    ),
                    Text(
                      group.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WdText.tiny,
                    ),
                    if (selectionMode) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Request untuk pakaian ini',
                        style: WdText.small.copyWith(
                          fontWeight: FontWeight.w700,
                          color: WdColors.plum,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final swap in group.requests) ...[
                        _BulkOption(
                          swap: swap,
                          selected: selectedIds.contains(swap.id),
                          onChanged: (v) => onToggle?.call(swap.id, v),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Wrap: badge panjang (mis. "Dikembalikan ke lemari") membuat
          // tombol turun ke baris bawah, tidak keluar dari kartu.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              SwapStatusBadge(
                status: group.topStatus,
                label: group.topLabel,
                returned: group.returnedToWardrobe,
              ),
              if (onSeeAll != null)
                HoloButton(
                  label: 'Lihat semua request',
                  round: true,
                  height: 36,
                  onPressed: onSeeAll,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opsi pilih di dalam kelompok (.sr-bulk-option).
class _BulkOption extends StatelessWidget {
  const _BulkOption({
    required this.swap,
    required this.selected,
    required this.onChanged,
  });

  final SwapRequest swap;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final locked = swap.status == SwapStatus.awaiting;
    return Opacity(
      opacity: locked ? 0.65 : 1,
      child: Tooltip(
        message: locked
            ? 'Awaiting exchange tidak dapat dihapus'
            : 'Pilih ${swap.code}',
        child: InkWell(
          onTap: locked ? null : () => onChanged(!selected),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? SrColors.selectedOption : WdColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? WdColors.plum.withValues(alpha: 0.45)
                    : WdColors.navyAlpha(0.08),
              ),
            ),
            child: Row(
              children: [
                SrCheckbox(
                  value: selected,
                  semanticLabel:
                      'Pilih ${swap.code} dari @${swap.requester.username}',
                  onChanged: locked ? null : (v) => onChanged(v ?? false),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${swap.code} · @${swap.requester.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WdText.small.copyWith(
                          fontWeight: FontWeight.w700,
                          color: WdColors.navy,
                        ),
                      ),
                      Text(swap.statusLabel, style: WdText.small),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: SwapStatusBadge(status: swap.status, wrap: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
