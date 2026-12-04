import '../../digital_wardrobe/models/choices.dart';

/// Status & teks Swap Request, disalin dari swap_requests/models.py (SwapRequest).
class SwapStatus {
  SwapStatus._();

  static const pending = 'pending';
  static const rejected = 'rejected';
  static const awaiting = 'awaiting_exchange';
  static const completed = 'completed';

  /// STATUS_CHOICES
  static const labels = <String, String>{
    pending: 'Pending',
    rejected: 'Rejected',
    awaiting: 'Awaiting exchange',
    completed: 'Completed',
  };

  /// STATUS_NOTES
  static const notes = <String, String>{
    pending: 'Menunggu pemilik pakaian menyetujui atau menolak request ini.',
    rejected:
        'Request ditolak, salah satu pihak membatalkan pertukaran, atau item '
        'telah dibatalkan untuk ditawarkan.',
    awaiting:
        'Request disetujui. Hubungi satu sama lain untuk mengatur pertukaran, '
        'lalu konfirmasi penyelesaian di bawah.',
    completed:
        'Pertukaran selesai. Pakaian sudah pindah ke lemari pemilik barunya.',
  };

  static String label(String status) => labels[status] ?? status;
  static String note(String status) => notes[status] ?? '';
}

/// Pilihan konfirmasi penyelesaian (SwapRequest.CONFIRM_CHOICES).
class SwapConfirm {
  SwapConfirm._();

  static const done = 'done';
  static const cancel = 'cancel';

  static const choices = <String, String>{
    done: 'Selesai swap',
    cancel: 'Batalkan swap',
  };
}

/// Pakaian di dalam swap request (SwapItemSerializer di Django).
class SwapItem {
  const SwapItem({
    required this.id,
    required this.name,
    this.category = '',
    this.sizeLabel = '',
    this.image = '',
    this.condition = '',
    this.color = '',
    this.gender = '',
    this.categoryLabel = '',
    this.conditionLabel = '',
    this.colorLabel = '',
    this.genderLabel = '',
    this.owner = '',
  });

  final int id;
  final String name;
  final String category;
  final String sizeLabel;
  final String image;
  final String condition;
  final String color;
  final String gender;
  final String categoryLabel;
  final String conditionLabel;
  final String colorLabel;
  final String genderLabel;

  /// Username pemilik pakaian (dipakai di form: "milik @username").
  final String owner;

  factory SwapItem.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString() ?? '';
    final category = text('category');
    final condition = text('condition');
    final color = text('color');
    final gender = text('gender');
    // Label dikirim server; kalau server lama belum mengirim, pakai choices lokal.
    String labelOr(String key, Map<String, String> choices, String value) {
      final label = text(key);
      return label.isNotEmpty ? label : (choices[value] ?? value);
    }

    return SwapItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: text('name'),
      category: category,
      sizeLabel: text('size_label'),
      image: text('image'),
      condition: condition,
      color: color,
      gender: gender,
      categoryLabel: labelOr(
        'category_label',
        WardrobeChoices.categories,
        category,
      ),
      conditionLabel: labelOr(
        'condition_label',
        WardrobeChoices.conditions,
        condition,
      ),
      colorLabel: labelOr('color_label', WardrobeChoices.colors, color),
      genderLabel: labelOr('gender_label', WardrobeChoices.genders, gender),
      owner: text('owner'),
    );
  }

  /// Baris meta di kartu overview (partials/overview_item.html):
  /// "Atasan · M · Good · Netral · Unisex".
  String get overviewMeta => [
    categoryLabel,
    if (sizeLabel.isNotEmpty) sizeLabel,
    conditionLabel,
    colorLabel,
    if (genderLabel.isNotEmpty) genderLabel,
  ].where((part) => part.isNotEmpty).join(' · ');

  /// Baris meta di form (form.html .sr-get__meta): "Atasan · M · Good".
  String get formMeta => [
    categoryLabel,
    if (sizeLabel.isNotEmpty) sizeLabel,
    conditionLabel,
  ].where((part) => part.isNotEmpty).join(' · ');
}

/// Salah satu pihak swap (pengirim / pemilik pakaian).
class SwapParty {
  const SwapParty({
    required this.username,
    this.name = '',
    this.profilePicture = '',
    this.domicile = '',
    this.wardrobeCount = 0,
    this.likesCount = 0,
    this.completedSwapCount = 0,
    this.phoneNumber = '',
    this.email = '',
  });

  final String username;

  /// UserProfile.name: display name, atau username kalau kosong.
  final String name;
  final String profilePicture;
  final String domicile;
  final int wardrobeCount;
  final int likesCount;
  final int completedSwapCount;
  final String phoneNumber;
  final String email;

  String get displayName => name.isNotEmpty ? name : username;

  /// Huruf pertama username (fallback avatar: {{ person.username|first|upper }}).
  String get initial =>
      username.isEmpty ? '?' : username.substring(0, 1).toUpperCase();

  factory SwapParty.fromJson(String username, Object? json) {
    if (json is! Map) return SwapParty(username: username);
    String text(String key) => json[key]?.toString() ?? '';
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    final name = text('username');
    return SwapParty(
      username: name.isNotEmpty ? name : username,
      name: text('name'),
      profilePicture: text('profile_picture'),
      domicile: text('domicile'),
      wardrobeCount: number('wardrobe_count'),
      likesCount: number('likes_count'),
      completedSwapCount: number('completed_swap_count'),
      phoneNumber: text('phone_number'),
      email: text('email'),
    );
  }
}

/// Satu swap request (SwapRequestSerializer).
class SwapRequest {
  const SwapRequest({
    required this.id,
    required this.code,
    required this.requester,
    required this.owner,
    required this.requestedItemName,
    required this.offeredItemName,
    required this.status,
    this.requestedItem,
    this.offeredItem,
    this.message = '',
    this.statusNote = '',
    this.requesterConfirmation = '',
    this.ownerConfirmation = '',
    this.role,
    this.createdAt,
    this.unreadCount = 0,
    this.canEdit = false,
    this.canRespond = false,
    this.canDelete = true,
    this.listingCycleKey = '',
    this.returnedToWardrobe = false,
    this.requestedListingId,
  });

  final int id;
  final String code;
  final SwapParty requester;
  final SwapParty owner;
  final SwapItem? requestedItem;
  final SwapItem? offeredItem;
  final String requestedItemName;
  final String offeredItemName;
  final String message;
  final String status;
  final String statusNote;
  final String requesterConfirmation;
  final String ownerConfirmation;

  /// 'requester' atau 'owner' (SwapRequest.role_of).
  final String? role;
  final DateTime? createdAt;
  final int unreadCount;
  final bool canEdit;
  final bool canRespond;
  final bool canDelete;
  final String listingCycleKey;
  final bool returnedToWardrobe;
  final int? requestedListingId;

  bool get isRequester => role == 'requester';
  bool get isOwner => role == 'owner';
  String get statusLabel => SwapStatus.label(status);

  /// Lawan bicara pengguna (SwapRequest.other_party).
  SwapParty get other => isRequester ? owner : requester;

  /// Profil pengguna sendiri.
  SwapParty get me => isRequester ? requester : owner;

  String get myConfirmation =>
      isRequester ? requesterConfirmation : ownerConfirmation;
  String get otherConfirmation =>
      isRequester ? ownerConfirmation : requesterConfirmation;

  factory SwapRequest.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString() ?? '';
    SwapItem? item(String key) {
      final value = json[key];
      return value is Map
          ? SwapItem.fromJson(Map<String, dynamic>.from(value))
          : null;
    }

    final id = (json['id'] as num?)?.toInt() ?? 0;
    final status = text('status');
    final role = json['role']?.toString();
    final code = text('code');
    return SwapRequest(
      id: id,
      code: code.isNotEmpty ? code : 'SR-${id.toString().padLeft(4, '0')}',
      requester: SwapParty.fromJson(
        text('requester'),
        json['requester_profile'],
      ),
      owner: SwapParty.fromJson(text('owner'), json['owner_profile']),
      requestedItem: item('requested_item'),
      offeredItem: item('offered_item'),
      requestedItemName: text('requested_item_name'),
      offeredItemName: text('offered_item_name'),
      message: text('message'),
      status: status,
      statusNote: json['status_note']?.toString() ?? SwapStatus.note(status),
      requesterConfirmation: text('requester_confirmation'),
      ownerConfirmation: text('owner_confirmation'),
      role: role,
      createdAt: DateTime.tryParse(text('created_at')),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      // Fallback aturan model kalau server lama belum mengirim field ini.
      canEdit: json['can_edit'] is bool
          ? json['can_edit'] as bool
          : role == 'requester' && status == SwapStatus.pending,
      canRespond: json['can_respond'] is bool
          ? json['can_respond'] as bool
          : role == 'owner' && status == SwapStatus.pending,
      canDelete: json['can_delete'] is bool
          ? json['can_delete'] as bool
          : status != SwapStatus.awaiting,
      listingCycleKey: text('requested_listing_cycle_key'),
      returnedToWardrobe:
          json['requested_listing_returned_to_wardrobe'] == true,
      requestedListingId: (json['requested_listing_id'] as num?)?.toInt(),
    );
  }
}

/// Data form Ajukan / Edit swap (GET /api/swap-requests/form-context/).
class SwapFormContext {
  const SwapFormContext({
    this.existingRequestId,
    this.existingMessage = '',
    this.swapId,
    this.offeredItemId,
    this.message = '',
    this.requestedItem,
    this.offerableItems = const [],
    this.hasOfferable = false,
  });

  /// Sudah ada request aktif untuk pakaian ini: buka detailnya.
  final int? existingRequestId;
  final String existingMessage;
  final int? swapId;
  final int? offeredItemId;
  final String message;
  final SwapItem? requestedItem;
  final List<SwapItem> offerableItems;
  final bool hasOfferable;

  factory SwapFormContext.fromJson(Map<String, dynamic> json) {
    final requested = json['requested_item'];
    final items = json['offerable_items'];
    return SwapFormContext(
      existingRequestId: (json['existing_request_id'] as num?)?.toInt(),
      existingMessage: json['detail']?.toString() ?? '',
      swapId: (json['swap_id'] as num?)?.toInt(),
      offeredItemId: (json['offered_item_id'] as num?)?.toInt(),
      message: json['message']?.toString() ?? '',
      requestedItem: requested is Map
          ? SwapItem.fromJson(Map<String, dynamic>.from(requested))
          : null,
      offerableItems: items is List
          ? items
                .whereType<Map>()
                .map((e) => SwapItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      hasOfferable: json['has_offerable'] == true,
    );
  }
}

/// Semua request untuk satu pakaian milikku (`GET /api/swap-requests/item/<id>/`).
class ItemRequestsData {
  const ItemRequestsData({
    required this.itemName,
    required this.cycle,
    required this.requests,
    this.item,
  });

  final SwapItem? item;
  final String itemName;
  final String cycle;
  final List<SwapRequest> requests;

  static bool _isAccepted(SwapRequest s) =>
      s.status == SwapStatus.awaiting || s.status == SwapStatus.completed;

  /// Request yang sudah diterima (Awaiting exchange / Completed).
  List<SwapRequest> get accepted => requests.where(_isAccepted).toList();

  List<SwapRequest> get others =>
      requests.where((s) => !_isAccepted(s)).toList();

  factory ItemRequestsData.fromJson(Map<String, dynamic> json) {
    final item = json['item'];
    final rows = json['requests'];
    final parsedItem = item is Map
        ? SwapItem.fromJson(Map<String, dynamic>.from(item))
        : null;
    return ItemRequestsData(
      item: parsedItem,
      itemName: json['item_name']?.toString() ?? parsedItem?.name ?? '',
      cycle: json['cycle']?.toString() ?? '',
      requests: rows is List
          ? rows
                .whereType<Map>()
                .map((e) => SwapRequest.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
    );
  }
}
