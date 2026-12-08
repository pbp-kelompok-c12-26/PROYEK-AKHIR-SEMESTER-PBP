import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/pink_theme.dart';

/// Satu menu navigasi modul: label dan ikon SVG yang sama dengan website.
class SiteNavItem {
  const SiteNavItem({required this.label, required this.svgPaths});

  final String label;

  /// Isi `<svg viewBox="0 0 24 24">` dari templates/base.html.
  final String svgPaths;
}

/// Menu navigasi modul, urutan dan ikonnya sama dengan `<nav class="sw-nav">`
/// di templates/base.html.
const siteNavItems = <SiteNavItem>[
  SiteNavItem(
    label: 'Jelajahi',
    svgPaths:
        '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/>',
  ),
  SiteNavItem(
    label: 'Lemari Saya',
    svgPaths: '<path d="M8 4 4 6.5 5.5 10 7 9.3V20h10V9.3l1.5.7L20 6.5 16 4c-.6 1.4-2.2 2.4-4 2.4S8.6 5.4 8 4z"/>',
  ),
  SiteNavItem(
    label: 'Kalender Outfit',
    svgPaths: '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M8 3v4M16 3v4M4 10h16M9 14h.01M12 14h.01M15 14h.01M9 17h.01M12 17h.01"/>',
  ),
  SiteNavItem(
    label: 'Item Swap Saya',
    svgPaths: '<path d="M7 7h12M15 3l4 4-4 4M17 17H5M9 13l-4 4 4 4"/>',
  ),
  SiteNavItem(
    label: 'Permintaan Swap',
    svgPaths: '<path d="m12 3 9 5-9 5-9-5z"/><path d="m3 13 9 5 9-5"/>',
  ),
];

/// Navigasi modul versi mobile, meniru .sw-nav di static/css/layout.css:
/// - latar putih (tema pink: #FFF7F6) dengan garis atas navy 10%;
/// - tiap menu: ikon 16px di atas label 12px, radius 12;
/// - menu aktif: latar lilac (#E6C4F9), teks navy tebal;
/// - menu lain: teks navy 80%, latar blush saat ditekan/hover.
///
/// Di layar sempit semua menu dibagi rata (label panjang boleh dua baris),
/// mulai 768px menu berada di tengah seperti di website.
class SiteNavBar extends StatelessWidget {
  const SiteNavBar({
    required this.selectedIndex,
    required this.onSelected,
    this.badgeIndex,
    this.badgeCount,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Menu yang diberi badge merah (Permintaan Swap) beserta angkanya.
  final int? badgeIndex;
  final ValueListenable<int>? badgeCount;

  static const _navy = Color(0xFF171F63); // --sw-navy

  @override
  Widget build(BuildContext context) {
    final pink = context.sw.isPink;
    final width = MediaQuery.sizeOf(context).width;
    final sm = width >= 640;
    final md = width >= 768;

    Widget item(int index) => _NavLink(
      key: ValueKey('site-nav-$index'),
      item: siteNavItems[index],
      active: index == selectedIndex,
      compact: !md,
      onTap: () => onSelected(index),
      badgeCount: index == badgeIndex ? badgeCount : null,
    );

    return Material(
      color: pink ? PinkColors.header : Colors.white,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: pink ? PinkColors.border : _navy.withValues(alpha: 0.1),
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            // .sw-nav__inner: padding 1rem x .5rem (1.5rem mulai 640px).
            padding: EdgeInsets.symmetric(
              horizontal: md ? 24 : (sm ? 16 : 8),
              vertical: 8,
            ),
            child: md
                // Mulai 768px: menu di tengah; kalau tidak muat bisa digeser
                // ke samping (overflow-x: auto di .sw-nav__inner).
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < siteNavItems.length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              item(i),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < siteNavItems.length; i++) ...[
                        if (i > 0) SizedBox(width: sm ? 12 : 4),
                        Expanded(child: item(i)),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Satu menu (.sw-nav__link).
class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.item,
    required this.active,
    required this.compact,
    required this.onTap,
    this.badgeCount,
    super.key,
  });

  final SiteNavItem item;
  final bool active;

  /// Layar sempit: padding samping lebih kecil dan label boleh dua baris.
  final bool compact;
  final VoidCallback onTap;
  final ValueListenable<int>? badgeCount;

  static const _lilac = Color(0xFFE6C4F9); // --sw-lilac
  static const _blush = Color(0xFFEDDFEE); // --sw-blush

  @override
  Widget build(BuildContext context) {
    final pink = context.sw.isPink;
    final color = active
        ? SiteNavBar._navy
        : SiteNavBar._navy.withValues(alpha: 0.8);
    final radius = BorderRadius.circular(12);

    final label = Text(
      item.label,
      textAlign: TextAlign.center,
      maxLines: compact ? 2 : 1,
      softWrap: compact,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        height: 16 / 12,
        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        color: color,
      ),
    );

    return Semantics(
      selected: active,
      button: true,
      child: Material(
        color: active ? _lilac : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          // :hover -> blush (tema pink: --sw-theme-pink-hover).
          hoverColor: pink ? PinkColors.navIndicator : _blush,
          highlightColor: pink ? PinkColors.navIndicator : _blush,
          splashFactory: NoSplash.splashFactory,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 4 : 16,
              vertical: 8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.string(
                  '<svg viewBox="0 0 24 24" fill="none" stroke="#000" '
                  'stroke-width="1.8" stroke-linecap="round" '
                  'stroke-linejoin="round">${item.svgPaths}</svg>',
                  width: 16,
                  height: 16,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
                const SizedBox(height: 4),
                if (badgeCount == null)
                  label
                else
                  // .sw-nav__label: badge merah di samping label.
                  ValueListenableBuilder<int>(
                    valueListenable: badgeCount!,
                    builder: (context, count, _) => count <= 0
                        ? label
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(child: label),
                              const SizedBox(width: 6),
                              _Badge(count: count),
                            ],
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge jumlah perubahan status yang belum dilihat (.sw-nav__badge).
class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 19,
      constraints: const BoxConstraints(minWidth: 19),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Text(
        '$count',
        semanticsLabel: '$count perubahan status belum dilihat',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1,
          color: Colors.white,
        ),
      ),
    );
  }
}
