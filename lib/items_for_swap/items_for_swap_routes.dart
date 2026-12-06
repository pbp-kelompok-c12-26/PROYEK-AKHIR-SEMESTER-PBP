import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../digital_wardrobe/wardrobe_theme.dart';
import 'models/item_for_swap.dart';
import 'repositories/items_for_swap_repository.dart';
import 'screens/item_for_swap_detail_page.dart';
import 'screens/item_for_swap_form_page.dart';

/// Navigasi modul Items for Swap untuk modul lain.
class ItemsForSwapNav {
  ItemsForSwapNav._();

  /// Bertambah setiap listing dibuat / dikembalikan ke lemari, supaya Lemari
  /// dan Item Swap Saya memuat ulang datanya.
  static final changed = ValueNotifier<int>(0);

  static void notifyChanged() => changed.value++;

  /// Pindah ke tab Item Swap di AppShell (diisi oleh main.dart).
  static VoidCallback? openTab;
}

ItemsForSwapRepository itemsForSwapRepositoryOf(BuildContext context) =>
    ItemsForSwapRepository(WardrobeApi(context.read<CookieRequest>()));

/// Halaman detail item swap (`/items-for-swap/<id>/`).
Future<void> openListingDetail(BuildContext context, int listingId) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          WardrobeTheme(child: ItemForSwapDetailPage(listingId: listingId)),
    ),
  );
}

/// Form tambah (listing = null) / edit item swap, tampil seperti pop-up
/// .sw-fmodal di website. Mengembalikan pesan sukses atau null.
Future<String?> openListingForm(BuildContext context, {ItemForSwap? listing}) {
  return Navigator.of(context).push<String>(
    PageRouteBuilder<String>(
      fullscreenDialog: true,
      opaque: false,
      barrierColor: WdColors.navyAlpha(0.4),
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, _, _) =>
          WardrobeTheme(child: ItemForSwapFormPage(listing: listing)),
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
