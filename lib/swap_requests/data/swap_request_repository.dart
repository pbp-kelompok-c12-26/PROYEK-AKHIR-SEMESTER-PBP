import '../../digital_wardrobe/data/wardrobe_api.dart';
import '../models/swap_request.dart';

/// Akses endpoint DRF Swap Request (swap_requests/api_urls.py).
///
/// Memakai [WardrobeApi] supaya sesi login, token CSRF, dan penanganan error
/// sama dengan modul lain (pbp_django_auth hanya mendukung GET/POST tanpa CSRF).
class SwapRequestRepository {
  SwapRequestRepository(this.api);

  final WardrobeApi api;

  static const base = '/api/swap-requests/';

  /// Semua request yang terlihat oleh pengguna (masuk & keluar).
  Future<List<SwapRequest>> fetchAll() async {
    final data = await api.get(base);
    final rows = data is Map ? data['results'] : data;
    if (rows is! List) {
      throw const FormatException('Format data Swap Request tidak valid.');
    }
    return rows
        .whereType<Map>()
        .map((row) => SwapRequest.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  /// Detail request; server sekaligus menandai notifikasinya sudah dilihat.
  Future<SwapRequest> fetchDetail(int id) async =>
      _parse(await api.get('$base$id/'));

  /// Semua request untuk satu pakaian milikku (halaman "Orang-orang yang tertarik").
  Future<ItemRequestsData> fetchItemRequests(
    int itemId, {
    String? cycle,
  }) async {
    final query = cycle == null
        ? ''
        : '?cycle=${Uri.encodeQueryComponent(cycle)}';
    final data = await api.get('${base}item/$itemId/$query');
    if (data is! Map) {
      throw const FormatException('Format data request pakaian tidak valid.');
    }
    return ItemRequestsData.fromJson(Map<String, dynamic>.from(data));
  }

  /// Data form ajukan swap (pakaian yang diminta).
  Future<SwapFormContext> fetchCreateContext(int requestedItemId) =>
      _formContext('item=$requestedItemId');

  /// Data form edit swap.
  Future<SwapFormContext> fetchEditContext(int swapId) =>
      _formContext('swap=$swapId');

  Future<SwapFormContext> _formContext(String query) async {
    final data = await api.get('${base}form-context/?$query');
    if (data is! Map) {
      throw const FormatException('Format data form swap tidak valid.');
    }
    return SwapFormContext.fromJson(Map<String, dynamic>.from(data));
  }

  Future<SwapRequest> create({
    required int requestedItemId,
    required int offeredItemId,
    required String message,
  }) async => _parse(
    await api.sendJson('POST', base, {
      'requested_item_id': requestedItemId,
      'offered_item_id': offeredItemId,
      'message': message,
    }),
  );

  Future<SwapRequest> update(
    int id, {
    required int offeredItemId,
    required String message,
  }) async => _parse(
    await api.sendJson('PATCH', '$base$id/', {
      'offered_item_id': offeredItemId,
      'message': message,
    }),
  );

  /// Pemilik pakaian menyetujui (`accept`) atau menolak (`reject`).
  Future<SwapRequest> respond(int id, String action) async => _parse(
    await api.sendJson('POST', '$base$id/respond/', {'action': action}),
  );

  /// Konfirmasi penyelesaian: `done` (Selesai swap) atau `cancel` (Batalkan swap).
  Future<SwapRequest> confirm(int id, String choice) async => _parse(
    await api.sendJson('POST', '$base$id/confirm/', {'choice': choice}),
  );

  Future<void> delete(int id) => api.delete('$base$id/');

  /// Hapus banyak request; mengembalikan jumlah yang diproses server.
  Future<int> bulkDelete(List<int> ids) async {
    final data = await api.sendJson('POST', '${base}bulk-delete/', {
      'swap_ids': ids,
    });
    return data is Map ? (data['processed'] as num?)?.toInt() ?? 0 : 0;
  }

  static SwapRequest _parse(dynamic data) {
    if (data is! Map) {
      throw const FormatException('Format data Swap Request tidak valid.');
    }
    return SwapRequest.fromJson(Map<String, dynamic>.from(data));
  }
}
