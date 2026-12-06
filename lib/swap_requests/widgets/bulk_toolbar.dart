import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import 'request_row.dart';
import 'swap_parts.dart';
import '../../theme/pink_theme.dart';

/// Toolbar "Kelola request" untuk hapus banyak (partials/bulk_toolbar.html +
/// static/swap_requests/js/bulk_delete.js).
class BulkToolbar extends StatelessWidget {
  const BulkToolbar({
    required this.selectionMode,
    required this.selectedCount,
    required this.selectableCount,
    required this.onToggleMode,
    required this.onSelectAll,
    required this.onSubmit,
    this.busy = false,
    super.key,
  });

  final bool selectionMode;
  final int selectedCount;
  final int selectableCount;
  final VoidCallback onToggleMode;
  final ValueChanged<bool> onSelectAll;
  final VoidCallback onSubmit;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final allSelected = selectableCount > 0 && selectedCount == selectableCount;
    final partly = selectedCount > 0 && selectedCount < selectableCount;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.sw.surface(WdColors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.sw.border(WdColors.navyAlpha(0.09))),
        boxShadow: [
          BoxShadow(
            color: WdColors.navyAlpha(0.35),
            offset: const Offset(0, 5),
            blurRadius: 18,
            spreadRadius: -15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF8EAF1), Color(0xFFEEEAFB)],
                  ),
                ),
                child: const Center(
                  child: SvgStrokeIcon(
                    SvgStrokeIcon.checklist,
                    size: 19,
                    color: WdColors.plum,
                    strokeWidth: 1.8,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola request',
                      style: WdText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: WdColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Pilih beberapa request untuk menghapusnya sekaligus.',
                      style: WdText.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (selectionMode && selectableCount > 0)
                _OutlinePill(
                  onTap: () => onSelectAll(!allSelected),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SrCheckbox(
                        value: partly ? null : allSelected,
                        tristate: true,
                        onChanged: (_) => onSelectAll(!allSelected),
                      ),
                      const SizedBox(width: 8),
                      const Text('Pilih semua'),
                    ],
                  ),
                ),
              if (selectionMode && selectedCount > 0)
                Container(
                  constraints: const BoxConstraints(minHeight: 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: SrColors.selectedSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$selectedCount dipilih',
                    style: WdText.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: WdColors.plum,
                    ),
                  ),
                ),
              if (selectionMode && selectedCount > 0)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: busy ? null : onSubmit,
                    borderRadius: BorderRadius.circular(999),
                    child: Ink(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: busy ? const Color(0xFFC7C6D2) : WdColors.berry,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          busy ? 'Menghapus…' : 'Hapus pilihan',
                          style: WdText.small.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: WdColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              _OutlinePill(
                active: selectionMode,
                onTap: onToggleMode,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgStrokeIcon(
                      selectionMode
                          ? SvgStrokeIcon.close
                          : SvgStrokeIcon.checklist,
                      color: selectionMode ? WdColors.plum : WdColors.navy,
                      strokeWidth: 1.8,
                    ),
                    const SizedBox(width: 8),
                    Text(selectionMode ? 'Batal memilih' : 'Pilih request'),
                  ],
                ),
              ),
            ],
          ),
          if (selectionMode) ...[
            const SizedBox(height: 8),
            const Text(
              'Awaiting exchange tidak bisa dipilih.',
              style: WdText.small,
            ),
          ],
        ],
      ),
    );
  }
}

/// Tombol pill bergaris tepi (.sr-bulk-toolbar__toggle / __select-all).
class _OutlinePill extends StatelessWidget {
  const _OutlinePill({
    required this.child,
    required this.onTap,
    this.active = false,
  });

  final Widget child;
  final VoidCallback onTap;

  /// aria-pressed="true": latar ungu muda, teks plum.
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? SrColors.selectedSoft : WdColors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? WdColors.plum.withValues(alpha: 0.38)
                  : WdColors.navyAlpha(0.16),
            ),
          ),
          child: DefaultTextStyle(
            style: WdText.small.copyWith(
              fontWeight: FontWeight.w700,
              color: active ? WdColors.plum : WdColors.navy,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 24),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
