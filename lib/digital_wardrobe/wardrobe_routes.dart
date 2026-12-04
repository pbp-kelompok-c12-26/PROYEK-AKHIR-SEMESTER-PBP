import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/clothing_item.dart';
import 'screens/item_detail_screen.dart';
import 'screens/item_form_screen.dart';
import 'screens/outfit_detail_screen.dart';
import 'screens/outfit_form_screen.dart';
import 'state/wardrobe_provider.dart';
import 'wardrobe_theme.dart';

/// Navigasi antarhalaman modul Lemari.
///
/// Halaman baru menerima [WardrobeProvider] yang SAMA (ChangeNotifierProvider.value),
/// jadi perubahan di detail/form langsung terlihat di grid Lemari tanpa memuat ulang.
class WardrobeRoutes {
  WardrobeRoutes._();

  static Future<void> openItemDetail(BuildContext context, int itemId) {
    return _push(context, (_) => ItemDetailScreen(itemId: itemId));
  }

  static Future<void> openOutfitDetail(BuildContext context, int outfitId) {
    return _push(context, (_) => OutfitDetailScreen(outfitId: outfitId));
  }

  /// Form tambah (item = null) / edit pakaian. Mengembalikan pesan sukses atau null.
  static Future<String?> openItemForm(
    BuildContext context, {
    ClothingItem? item,
  }) {
    return _pushForm(context, (_) => ItemFormScreen(item: item));
  }

  /// Form tambah / edit outfit. [initialItemId] dari tombol "Pakai untuk Outfit".
  static Future<String?> openOutfitForm(
    BuildContext context, {
    Outfit? outfit,
    int? initialItemId,
  }) {
    return _pushForm(
      context,
      (_) => OutfitFormScreen(outfit: outfit, initialItemId: initialItemId),
    );
  }

  static Widget _wrap(WardrobeProvider provider, Widget child) {
    return ChangeNotifierProvider<WardrobeProvider>.value(
      value: provider,
      child: WardrobeTheme(child: child),
    );
  }

  /// Halaman detail: fade + geser sedikit dari kanan.
  static Future<T?> _push<T>(BuildContext context, WidgetBuilder builder) {
    final provider = context.read<WardrobeProvider>();
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, _, _) => _wrap(provider, builder(context)),
        transitionsBuilder: (context, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  /// Form (di website berupa modal): naik dari bawah seperti bottom sheet penuh.
  static Future<T?> _pushForm<T>(BuildContext context, WidgetBuilder builder) {
    final provider = context.read<WardrobeProvider>();
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        fullscreenDialog: true,
        opaque: false,
        barrierColor: WdColors.navyAlpha(0.4),
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, _, _) => _wrap(provider, builder(context)),
        transitionsBuilder: (context, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
  }
}
