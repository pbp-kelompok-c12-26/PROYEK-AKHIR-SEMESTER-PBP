import 'package:flutter/foundation.dart';

/// Navigasi antartab AppShell untuk link lintas modul di website.
class AppNav {
  AppNav._();

  /// Pindah tab AppShell (diisi oleh main.dart). 0 = Jelajahi, 1 = Lemari,
  /// 2 = Kalender, 3 = Item Swap, 4 = Request.
  static void Function(int index)? selectTab;

  /// Bertambah setiap ada permintaan membuka form tambah outfit di Lemari.
  static final addOutfitRequests = ValueNotifier<int>(0);

  /// Permintaan membuka detail outfit di Lemari (id outfit).
  static final outfitDetailRequests = ValueNotifier<int?>(null);

  /// Link "Lihat outfit →" (digital_wardrobe:outfit_detail).
  static void openOutfitDetail(int outfitId) {
    selectTab?.call(1);
    outfitDetailRequests.value = null;
    outfitDetailRequests.value = outfitId;
  }

  /// Link "Buat outfit" (digital_wardrobe:index?tab=outfit&add_outfit=1).
  static void openAddOutfit() {
    selectTab?.call(1);
    addOutfitRequests.value++;
  }
}
