
class ItemForSwap {
  final int id;
  final ClothingItemSwap clothingItem;
  final String meetingLocation;
  final String meetingCityCode;
  final String meetingCity;
  final String meetingProvince;
  final String meetingPlace;
  final String reason;
  final String status;
  final int requestCount;
  final DateTime? postedAt;

  const ItemForSwap({
    required this.id,
    required this.clothingItem,
    required this.meetingLocation,
    required this.meetingCityCode,
    required this.meetingCity,
    required this.meetingProvince,
    required this.meetingPlace,
    required this.reason,
    required this.status,
    required this.requestCount,
    this.postedAt,
  });

  factory ItemForSwap.fromJson(Map<String, dynamic> json) {
    return ItemForSwap(
      id: json['id'] as int,
      clothingItem: ClothingItemSwap.fromJson(
        Map<String, dynamic>.from(json['clothing_item'] ?? {}),
      ),
      meetingLocation: json['meeting_location'] ?? '',
      meetingCityCode: json['meeting_city_code'] ?? '',
      meetingCity: json['meeting_city'] ?? '',
      meetingProvince: json['meeting_province'] ?? '',
      meetingPlace: json['meeting_place'] ?? '',
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'available',
      requestCount: json['request_count'] ?? 0,
      postedAt: json['posted_at'] == null
          ? null
          : DateTime.tryParse(json['posted_at']),
    );
  }
}

class ClothingItemSwap {
  final int id;
  final String name;
  final String category;
  final String categoryLabel;
  final String size;
  final String sizeLabel;
  final String? shoeSize;
  final String gender;
  final String condition;
  final String color;
  final String description;
  final String image;

  const ClothingItemSwap({
    required this.id,
    required this.name,
    required this.category,
    required this.categoryLabel,
    required this.size,
    required this.sizeLabel,
    this.shoeSize,
    required this.gender,
    required this.condition,
    required this.color,
    required this.description,
    required this.image,
  });

  factory ClothingItemSwap.fromJson(Map<String, dynamic> json) {
    return ClothingItemSwap(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      categoryLabel: json['category_label'] ?? '',
      size: json['size'] ?? '',
      sizeLabel: json['size_label'] ?? '',
      shoeSize: json['shoe_size']?.toString(),
      gender: json['gender'] ?? '',
      condition: json['condition'] ?? '',
      color: json['color'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
    );
  }
}
