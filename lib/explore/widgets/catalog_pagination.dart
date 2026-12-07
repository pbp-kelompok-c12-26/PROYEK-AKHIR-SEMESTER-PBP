import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';

/// .home-pagination: nomor halaman + "Berikutnya" (opsional).
class CatalogPagination extends StatelessWidget {
  const CatalogPagination({
    required this.page,
    required this.numPages,
    required this.onPage,
    this.hasNext = false,
    this.showNext = true,
    super.key,
  });

  final int page;
  final int numPages;
  final bool hasNext;
  final bool showNext;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    if (numPages <= 1) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var number = 1; number <= numPages; number++)
          _PageLink(
            label: '$number',
            active: number == page,
            onTap: number == page ? null : () => onPage(number),
          ),
        if (showNext && hasNext)
          _PageLink(
            label: 'Berikutnya',
            icon: Icons.arrow_forward,
            onTap: () => onPage(page + 1),
          ),
      ],
    );
  }
}

class _PageLink extends StatelessWidget {
  const _PageLink({
    required this.label,
    this.active = false,
    this.icon,
    this.onTap,
  });

  final String label;
  final bool active;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? WdColors.navy : WdColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: WdColors.navyAlpha(active ? 1 : 0.12)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: WdText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: active ? WdColors.white : WdColors.navy,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 6),
                Icon(icon, size: 16, color: WdColors.navy),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Grid kartu katalog: 1 kolom, 2 kolom ≥480px, 3 kolom ≥1280px
/// (.home-grid). Baris disusun manual karena tinggi kartu berbeda-beda.
class CatalogGrid extends StatelessWidget {
  const CatalogGrid({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1280 - 48
            ? 3
            : width >= WdBreakpoints.xs - 40
            ? 2
            : 1;
        const gap = 16.0;
        // Satu kolom: kartu langsung disusun. IntrinsicHeight hanya perlu untuk
        // menyamakan tinggi kartu sebaris, dan di sini justru menambah ruang
        // kosong di bawah tombol kartu.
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
          for (var i = 0; i < columns; i++) {
            if (i > 0) cells.add(const SizedBox(width: gap));
            final index = start + i;
            cells.add(
              Expanded(
                child: index < children.length
                    ? children[index]
                    : const SizedBox.shrink(),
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
        return Column(children: rows);
      },
    );
  }
}
