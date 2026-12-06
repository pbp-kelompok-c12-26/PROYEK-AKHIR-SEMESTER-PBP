/// Satu listing Items for Swap (respons /api/items-for-swap/).
class ItemForSwap {
  const ItemForSwap({
    required this.id,
    required this.clothingItem,
    required this.owner,
    required this.meetingLocation,
    required this.meetingCity,
    required this.meetingProvince,
    required this.meetingPlace,
    required this.reason,
    required this.status,
    required this.photoUrl,
    required this.meetingArea,
    required this.requestCount,
    this.postedAt,
    this.ownerName = '',
    this.ownerFullName = '',
    this.ownerPicture,
    this.isLiked = false,
    this.likeCount = 0,
    this.hasLockingRequest = false,
  });

  static const available = 'available';
  static const swapped = 'swapped';

  final int id;
  final ClothingItemSwap clothingItem;

  /// Username pemilik.
  final String owner;
  final String meetingLocation;
  final String meetingCity;
  final String meetingProvince;
  final String meetingPlace;
  final String reason;
  final String status;
  final String photoUrl;
  final String meetingArea;
  final int requestCount;
  final DateTime? postedAt;

  /// Nama profil pemilik (profile.name), dipakai di halaman detail.
  final String ownerName;

  /// get_full_name|default:username, dipakai di tabel Item Swap Saya.
  final String ownerFullName;
  final String? ownerPicture;
  final bool isLiked;
  final int likeCount;

  /// Ada request Awaiting exchange: tidak bisa dikembalikan ke lemari.
  final bool hasLockingRequest;

  bool get isAvailable => status == available;

  /// Teks status seperti get_status_display di website.
  String get statusLabel => isAvailable ? 'Available' : 'Swapped';

  ItemForSwap copyWith({bool? isLiked, int? likeCount}) => ItemForSwap(
    id: id,
    clothingItem: clothingItem,
    owner: owner,
    meetingLocation: meetingLocation,
    meetingCity: meetingCity,
    meetingProvince: meetingProvince,
    meetingPlace: meetingPlace,
    reason: reason,
    status: status,
    photoUrl: photoUrl,
    meetingArea: meetingArea,
    requestCount: requestCount,
    postedAt: postedAt,
    ownerName: ownerName,
    ownerFullName: ownerFullName,
    ownerPicture: ownerPicture,
    isLiked: isLiked ?? this.isLiked,
    likeCount: likeCount ?? this.likeCount,
    hasLockingRequest: hasLockingRequest,
  );

  factory ItemForSwap.fromJson(Map<String, dynamic> json) {
    final labels = json['clothing_labels'] is Map
        ? Map<String, dynamic>.from(json['clothing_labels'] as Map)
        : const <String, dynamic>{};
    final owner = (json['owner'] ?? '').toString();
    return ItemForSwap(
      id: (json['id'] as num).toInt(),
      clothingItem: ClothingItemSwap.fromJson(
        Map<String, dynamic>.from(json['clothing_item'] as Map? ?? {}),
        labels,
      ),
      owner: owner,
      meetingLocation: (json['meeting_location'] ?? '').toString(),
      meetingCity: (json['meeting_city'] ?? '').toString(),
      meetingProvince: (json['meeting_province'] ?? '').toString(),
      meetingPlace: (json['meeting_place'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? available).toString(),
      photoUrl: (json['photo_url'] ?? '').toString(),
      meetingArea: (json['meeting_area'] ?? '').toString(),
      requestCount: (json['request_count'] as num?)?.toInt() ?? 0,
      postedAt: json['posted_at'] == null
          ? null
          : DateTime.tryParse(json['posted_at'].toString())?.toLocal(),
      ownerName: (json['owner_name'] ?? owner).toString(),
      ownerFullName: (json['owner_full_name'] ?? owner).toString(),
      ownerPicture: json['owner_picture']?.toString(),
      isLiked: json['is_liked'] == true,
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      hasLockingRequest: json['has_locking_request'] == true,
    );
  }
}

/// Detail listing + data tambahan halaman detail web (views.detail).
class ItemForSwapDetail {
  const ItemForSwapDetail({
    required this.listing,
    required this.isOwner,
    required this.canRequest,
    required this.others,
    this.existingRequestId,
  });

  final ItemForSwap listing;
  final bool isOwner;
  final bool canRequest;
  final int? existingRequestId;
  final List<ItemForSwap> others;

  factory ItemForSwapDetail.fromJson(Map<String, dynamic> json) {
    return ItemForSwapDetail(
      listing: ItemForSwap.fromJson(json),
      isOwner: json['is_owner'] == true,
      canRequest: json['can_request'] == true,
      existingRequestId: (json['existing_request_id'] as num?)?.toInt(),
      others: [
        for (final other in (json['others'] as List? ?? const []))
          if (other is Map)
            ItemForSwap.fromJson(Map<String, dynamic>.from(other)),
      ],
    );
  }
}

/// Ringkasan pakaian pada listing (ClothingItemSummarySerializer + label).
class ClothingItemSwap {
  const ClothingItemSwap({
    required this.id,
    required this.name,
    required this.category,
    required this.sizeLabel,
    required this.condition,
    required this.color,
    required this.image,
    this.categoryLabel = '',
    this.conditionLabel = '',
    this.colorLabel = '',
    this.gender = '',
    this.genderLabel = '',
  });

  final int id;
  final String name;
  final String category;
  final String sizeLabel;
  final String condition;
  final String color;
  final String image;
  final String categoryLabel;
  final String conditionLabel;
  final String colorLabel;
  final String gender;
  final String genderLabel;

  factory ClothingItemSwap.fromJson(
    Map<String, dynamic> json, [
    Map<String, dynamic> labels = const {},
  ]) {
    String text(Object? value) => (value ?? '').toString();
    return ClothingItemSwap(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: text(json['name']),
      category: text(json['category']),
      sizeLabel: text(json['size_label']),
      condition: text(json['condition']),
      color: text(json['color']),
      image: text(json['image']),
      categoryLabel: text(labels['category'] ?? json['category']),
      conditionLabel: text(labels['condition'] ?? json['condition']),
      colorLabel: text(labels['color'] ?? json['color']),
      gender: text(labels['gender_value']),
      genderLabel: text(labels['gender']),
    );
  }
}

/// Pilihan "Tambahkan pakaian" di form tambah (/api/items-for-swap/candidates/).
class SwapCandidate {
  const SwapCandidate({
    required this.id,
    required this.name,
    required this.label,
    required this.photoUrl,
  });

  final int id;
  final String name;
  final String label;
  final String photoUrl;

  factory SwapCandidate.fromJson(Map<String, dynamic> json) => SwapCandidate(
    id: (json['id'] as num).toInt(),
    name: (json['name'] ?? '').toString(),
    label: (json['label'] ?? json['name'] ?? '').toString(),
    photoUrl: (json['photo_url'] ?? '').toString(),
  );
}
