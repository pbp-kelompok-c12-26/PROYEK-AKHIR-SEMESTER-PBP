import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../../widgets/location_input.dart';
import '../models/item_for_swap.dart';

/// Pesan location_autocomplete.js saat data wilayah gagal dimuat.
const locationsErrorMessage =
    'Daftar kota/kabupaten dari API Wilayah Indonesia sedang tidak bisa '
    'dimuat, jadi lokasi belum bisa dipilih. Coba lagi beberapa saat lagi.';

/// Akses REST Items for Swap (items_for_swap/api_urls.py) + tombol suka
/// (home/api_views.py LikeToggleAPIView).
class ItemsForSwapRepository {
  ItemsForSwapRepository(this.api);

  final WardrobeApi api;

  static const String base = '/api/items-for-swap/';

  Future<List<ItemForSwap>> fetchMyListings() async {
    return _list(await api.get('${base}mine/'), ItemForSwap.fromJson);
  }

  Future<List<SwapCandidate>> fetchCandidates() async {
    return _list(await api.get('${base}candidates/'), SwapCandidate.fromJson);
  }

  Future<ItemForSwapDetail> fetchDetail(int listingId) async {
    final data = await api.get('$base$listingId/');
    if (data is! Map) {
      throw const FormatException('Format data item swap tidak valid.');
    }
    return ItemForSwapDetail.fromJson(Map<String, dynamic>.from(data));
  }

  /// `POST /api/items-for-swap/` (ItemForSwap.list_item).
  Future<ItemForSwap> createListing({
    required int clothingItemId,
    required String meetingCityCode,
    required String meetingPlace,
    required String reason,
  }) async {
    final data = await api.sendJson('POST', base, {
      'clothing_item_id': clothingItemId,
      'meeting_city_code': meetingCityCode,
      'meeting_place': meetingPlace,
      'reason': reason,
    });
    return ItemForSwap.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// `PATCH /api/items-for-swap/<id>/` (ItemForSwapEditForm).
  Future<ItemForSwap> updateListing({
    required int listingId,
    required String? meetingCityCode,
    required String meetingPlace,
    required String reason,
  }) async {
    final data = await api.sendJson('PATCH', '$base$listingId/', {
      if (meetingCityCode != null && meetingCityCode.isNotEmpty)
        'meeting_city_code': meetingCityCode,
      'meeting_place': meetingPlace,
      'reason': reason,
    });
    return ItemForSwap.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// `DELETE /api/items-for-swap/<id>/` = "Kembalikan ke lemari".
  Future<void> returnListing(int listingId) async {
    await api.delete('$base$listingId/');
  }

  /// `POST /api/home/items-for-swap/<id>/like/` -> (liked, like_count).
  ///
  /// [like] adalah status yang diinginkan (bukan toggle), jadi klik ganda atau
  /// tampilan yang belum diperbarui (mis. sudah disukai dari website) tidak
  /// membalik status like.
  Future<({bool liked, int likeCount})> setLike(
    int listingId, {
    required bool like,
  }) async {
    final data = await api.sendJson(
      'POST',
      '/api/home/items-for-swap/$listingId/like/',
      {'liked': like},
    );
    final map = data is Map ? data : const {};
    return (
      liked: map['liked'] == true,
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Daftar kab/kota untuk autocomplete lokasi (home/wilayah.py).
  Future<List<WilayahLocation>> fetchLocations() async {
    final data = await api.get('/lokasi/');
    final raw = data is Map ? data['locations'] : null;
    if (data is! Map || data['error'] == true || raw is! List || raw.isEmpty) {
      throw const FormatException(locationsErrorMessage);
    }
    return [
      for (final item in raw)
        if (item is Map)
          WilayahLocation.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  static List<T> _list<T>(
    dynamic data,
    T Function(Map<String, dynamic>) parse,
  ) {
    final raw = data is Map ? (data['results'] ?? data['data']) : data;
    if (raw is! List) {
      throw const FormatException('Format data Items for Swap tidak valid.');
    }
    return [
      for (final item in raw)
        if (item is Map) parse(Map<String, dynamic>.from(item)),
    ];
  }
}
