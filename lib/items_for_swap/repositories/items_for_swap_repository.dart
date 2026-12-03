import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../models/item_for_swap.dart';

class ItemsForSwapRepository {
  ItemsForSwapRepository(this.api);

  final WardrobeApi api;

  static const String myListingsEndpoint =
      '/api/items-for-swap/mine/';

  static const String createListingEndpoint =
      '/api/items-for-swap/create/';

  static const String updateListingEndpoint =
      '/api/items-for-swap/';

  Future<List<ItemForSwap>> fetchMyListings() async {
    final response = await api.get(myListingsEndpoint);

    if (response is List) {
      return response
          .map(
            (item) => ItemForSwap.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    if (response is Map && response['results'] is List) {
      return (response['results'] as List)
          .map(
            (item) => ItemForSwap.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw const FormatException(
      'Format data Items for Swap dari server tidak valid.',
    );
  }

  Future<ItemForSwap> createListing({
    required int clothingItemId,
    required String meetingCityCode,
    required String meetingPlace,
    required String reason,
  }) async {
    final response = await api.sendJson(
      'POST',
      createListingEndpoint,
      {
        'clothing_item': clothingItemId,
        'meeting_city_code': meetingCityCode,
        'meeting_place': meetingPlace,
        'reason': reason,
      },
    );

    return _parseListingResponse(
      response,
      'Respons pembuatan item swap tidak valid.',
    );
  }

  Future<ItemForSwap> updateListing({
    required int listingId,
    required String meetingCityCode,
    required String meetingPlace,
    required String reason,
  }) async {
    final response = await api.sendJson(
      'POST',
      '$updateListingEndpoint$listingId/update/',
      {
        'meeting_city_code': meetingCityCode,
        'meeting_place': meetingPlace,
        'reason': reason,
      },
    );

    return _parseListingResponse(
      response,
      'Respons pembaruan item swap tidak valid.',
    );
  }

  Future<void> returnListing(int listingId) async {
    final response = await api.sendJson(
      'POST',
      '$updateListingEndpoint$listingId/return/',
      {},
    );

    if (response is! Map ||
        response['success'] != true) {
      final message = response is Map
          ? response['message']?.toString()
          : null;

      throw Exception(
        message ?? 'Gagal mengembalikan item ke wardrobe.',
      );
    }
  }

  ItemForSwap _parseListingResponse(
    dynamic response,
    String errorMessage,
  ) {
    if (response is Map) {
      final responseMap =
          Map<String, dynamic>.from(response);

      final data = responseMap['data'];

      if (data is Map) {
        return ItemForSwap.fromJson(
          Map<String, dynamic>.from(data),
        );
      }

      if (responseMap.containsKey('clothing_item')) {
        return ItemForSwap.fromJson(responseMap);
      }

      final message = responseMap['message']?.toString();

      if (message != null) {
        throw Exception(message);
      }
    }

    throw FormatException(errorMessage);
  }
}