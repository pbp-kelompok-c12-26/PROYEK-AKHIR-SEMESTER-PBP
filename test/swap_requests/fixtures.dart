import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/swap_requests/data/swap_request_repository.dart';
import 'package:swapdrobe_mobile/swap_requests/models/swap_request.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

/// JSON satu swap request seperti yang dikirim SwapRequestSerializer.
Map<String, dynamic> swapJson({
  required int id,
  String role = 'owner',
  String status = 'pending',
  int requestedId = 10,
  String requestedName = 'Kemeja Linen',
  String cycle = '5:2026-12-01T10:00:00+00:00',
  bool returned = false,
  int unread = 0,
  String created = '2026-12-01T03:30:00Z',
  String requester = 'budi',
  String owner = 'zahran',
}) => {
  'id': id,
  'code': 'SR-${id.toString().padLeft(4, '0')}',
  'requester': requester,
  'owner': owner,
  'requested_item': {
    'id': requestedId,
    'name': requestedName,
    'category': 'top',
    'size_label': 'M',
    'image': '',
    'condition': 'good',
    'color': 'neutral',
    'gender': 'unisex',
  },
  'offered_item': {
    'id': 100 + id,
    'name': 'Tawaran $id',
    'category': 'bottom',
    'size_label': 'L',
    'image': '',
    'condition': 'like_new',
    'color': 'earth',
  },
  'requested_item_name': requestedName,
  'offered_item_name': 'Tawaran $id',
  'message': '',
  'status': status,
  'status_note': SwapStatus.note(status),
  'requester_confirmation': '',
  'owner_confirmation': '',
  'role': role,
  'created_at': created,
  'unread_count': unread,
  'requester_profile': {
    'username': requester,
    'name': 'Budi',
    'profile_picture': null,
  },
  'owner_profile': {
    'username': owner,
    'name': 'Zahran',
    'profile_picture': null,
  },
  'requested_listing_cycle_key': cycle,
  'requested_listing_returned_to_wardrobe': returned,
};

SwapRequest swap({
  required int id,
  String role = 'owner',
  String status = 'pending',
  int requestedId = 10,
  String requestedName = 'Kemeja Linen',
  String cycle = '5:2026-12-01T10:00:00+00:00',
  bool returned = false,
  int unread = 0,
  String created = '2026-12-01T03:30:00Z',
}) => SwapRequest.fromJson(
  swapJson(
    id: id,
    role: role,
    status: status,
    requestedId: requestedId,
    requestedName: requestedName,
    cycle: cycle,
    returned: returned,
    unread: unread,
    created: created,
  ),
);

/// Repository palsu: data di memori, tanpa server.
class FakeSwapRepository extends SwapRequestRepository {
  FakeSwapRepository(this.data) : super(WardrobeApi(AuthState()));

  List<SwapRequest> data;
  List<int>? deletedIds;

  @override
  Future<List<SwapRequest>> fetchAll() async => data;

  @override
  Future<int> bulkDelete(List<int> ids) async {
    deletedIds = ids;
    data = data.where((s) => !ids.contains(s.id)).toList();
    return ids.length;
  }
}
