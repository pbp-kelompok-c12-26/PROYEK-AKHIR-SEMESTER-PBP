import '../logic/wardrobe_logic.dart';
import '../models/clothing_item.dart';
import '../models/wardrobe_context.dart';
import 'wardrobe_api.dart';

/// Semua endpoint yang dipakai modul Digital Wardrobe (lihat docs/drf-api.md di
/// proyek Django). Hanya lapisan ini yang tahu URL dan bentuk JSON.
class WardrobeRepository {
  WardrobeRepository(this.api);

  final WardrobeApi api;

  static const _items = '/api/digital-wardrobe/items/';
  static const _outfits = '/api/digital-wardrobe/outfits/';
  static const _bulkDelete = '/api/digital-wardrobe/items/bulk-delete/';
  static const _swapRequests = '/api/swap-requests/';
  static const _myListings = '/api/items-for-swap/mine/';
  static const _schedules = '/api/outfit-calendar/schedules/';

  // ---------- Pakaian ----------

  /// Isi lemari (in_wardrobe): server juga memperbarui tanda "jarang dipakai".
  Future<List<ClothingItem>> fetchItems() async {
    final data = await api.get(_items);
    return _list(data).map(ClothingItem.fromJson).toList();
  }

  Future<ClothingItem> fetchItem(int id) async {
    final data = await api.get('$_items$id/');
    return ClothingItem.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Tambah (POST) atau edit (PATCH, seperti modal website) pakaian.
  Future<ClothingItem> saveItem({
    int? id,
    required Map<String, String> fields,
    UploadFile? image,
  }) async {
    final data = await api.sendMultipart(
      id == null ? 'POST' : 'PATCH',
      id == null ? _items : '$_items$id/',
      fields: fields,
      file: image,
    );
    return ClothingItem.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> deleteItem(int id) => api.delete('$_items$id/');

  /// Hapus banyak sekaligus. Balasan: {ok, removed, skipped, total_items, message}.
  Future<BulkDeleteResult> bulkDelete(Iterable<int> ids) async {
    final data = await api.sendJson('POST', _bulkDelete, {
      'items': ids.toList(),
    });
    final map = data is Map ? data : const {};
    List<int> idList(String key) => (map[key] as List<dynamic>? ?? const [])
        .map((value) => int.tryParse('$value') ?? 0)
        .toList();
    return BulkDeleteResult(
      removed: idList('removed'),
      skipped: idList('skipped'),
      message: '${map['message'] ?? ''}',
    );
  }

  // ---------- Outfit ----------

  Future<List<Outfit>> fetchOutfits() async {
    final data = await api.get(_outfits);
    return _list(data).map(Outfit.fromJson).toList();
  }

  Future<Outfit> saveOutfit({
    int? id,
    required String name,
    required String description,
    required List<int> itemIds,
  }) async {
    final data = await api.sendJson(
      id == null ? 'POST' : 'PATCH',
      id == null ? _outfits : '$_outfits$id/',
      {'name': name, 'description': description, 'item_ids': itemIds},
    );
    return Outfit.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> deleteOutfit(int id) => api.delete('$_outfits$id/');

  // ---------- Data pendukung dari modul lain ----------

  /// Susun [WardrobeContext] dari endpoint baca Swap Request, Items for Swap,
  /// dan Kalender Outfit. Kalau salah satu gagal, bagian itu dikosongkan dan
  /// `complete` = false (lemari tetap bisa dipakai).
  Future<WardrobeContext> fetchContext({DateTime? now}) async {
    final results = await Future.wait([
      _tryGet(_swapRequests),
      _tryGet(_myListings),
      _tryGet(_schedules),
    ]);
    final swaps = results[0];
    final listings = results[1];
    final schedules = results[2];

    final locked = <int>{};
    final swappedAway = <int>{};
    for (final swap in _list(swaps)) {
      final requested = _itemId(swap['requested_item']);
      final offered = _itemId(swap['offered_item']);
      final status = '${swap['status']}';
      if (status == 'pending' || status == 'awaiting_exchange') {
        // SwapRequest.objects.has_active_request(item)
        if (requested != null) locked.add(requested);
        if (offered != null) locked.add(offered);
      } else if (status == 'completed') {
        // Pakaian yang kita serahkan saat swap selesai sudah milik orang lain.
        final role = '${swap['role']}';
        final given = role == 'owner'
            ? requested
            : (role == 'requester' ? offered : null);
        if (given != null) swappedAway.add(given);
      }
    }

    final listed = <int>{};
    for (final listing in _list(listings)) {
      if ('${listing['status']}' != 'available') continue;
      final id = _itemId(listing['clothing_item']);
      if (id != null) listed.add(id);
    }

    final today = serverToday(now);
    final counts = <int, List<int>>{};
    final scheduledItems = <int>{};
    for (final schedule in _list(schedules)) {
      final outfitId = int.tryParse('${schedule['outfit_id']}');
      final date = DateTime.tryParse('${schedule['date']}T00:00:00Z');
      if (outfitId != null && date != null) {
        final count = counts.putIfAbsent(outfitId, () => [0, 0]);
        // views.schedule_counts: mendatang = date > hari ini, riwayat = date <= hari ini
        if (date.isAfter(today)) {
          count[0]++;
        } else {
          count[1]++;
        }
      }
      for (final worn
          in (schedule['worn_items'] as List<dynamic>? ?? const [])) {
        if (worn is Map) {
          final id = int.tryParse('${worn['clothing_item_id']}');
          if (id != null) scheduledItems.add(id);
        }
      }
    }

    return WardrobeContext(
      lockedItemIds: locked,
      listedItemIds: listed,
      swappedAwayIds: swappedAway,
      schedules: counts.map(
        (key, value) => MapEntry(key, ScheduleCount(value[0], value[1])),
      ),
      scheduledItemIds: scheduledItems,
      complete: swaps != null && listings != null && schedules != null,
    );
  }

  Future<dynamic> _tryGet(String path) async {
    try {
      return await api.get(path);
    } on SessionExpiredException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  static List<Map<String, dynamic>> _list(dynamic data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static int? _itemId(dynamic summary) =>
      summary is Map ? int.tryParse('${summary['id']}') : null;
}

class BulkDeleteResult {
  const BulkDeleteResult({
    required this.removed,
    required this.skipped,
    required this.message,
  });

  final List<int> removed;
  final List<int> skipped;
  final String message;
}
