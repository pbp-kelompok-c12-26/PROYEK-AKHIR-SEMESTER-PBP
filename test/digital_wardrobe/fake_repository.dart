import 'dart:async';

import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_repository.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/clothing_item.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/wardrobe_context.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

/// Repository palsu: data di memori, request hapus bisa ditahan dengan Completer.
class FakeRepository extends WardrobeRepository {
  FakeRepository({
    required this.itemsData,
    this.outfitsData = const [],
    this.contextData = const WardrobeContext(),
  }) : super(WardrobeApi(AuthState()));

  List<ClothingItem> itemsData;
  List<Outfit> outfitsData;
  WardrobeContext contextData;
  Completer<void>? deleteGate;
  Object? deleteError;
  int fetchCount = 0;

  @override
  Future<List<ClothingItem>> fetchItems() async {
    fetchCount++;
    return itemsData;
  }

  @override
  Future<List<Outfit>> fetchOutfits() async => outfitsData;

  @override
  Future<WardrobeContext> fetchContext({DateTime? now}) async => contextData;

  @override
  Future<void> deleteItem(int id) async {
    await deleteGate?.future;
    if (deleteError != null) throw deleteError!;
    itemsData = itemsData.where((item) => item.id != id).toList();
  }

  @override
  Future<void> deleteOutfit(int id) async {
    await deleteGate?.future;
    if (deleteError != null) throw deleteError!;
    outfitsData = outfitsData.where((outfit) => outfit.id != id).toList();
  }

  @override
  Future<BulkDeleteResult> bulkDelete(Iterable<int> ids) async {
    final removed = ids
        .where((id) => !contextData.lockedItemIds.contains(id))
        .toList();
    itemsData = itemsData.where((item) => !removed.contains(item.id)).toList();
    return BulkDeleteResult(
      removed: removed,
      skipped: const [],
      message: '${removed.length} pakaian dihapus dari lemarimu.',
    );
  }
}
