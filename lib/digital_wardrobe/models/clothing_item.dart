import 'choices.dart';

/// Satu pakaian di lemari, sesuai ClothingItemSerializer
/// (GET `/api/digital-wardrobe/items/` dan `/items/<id>/`).
class ClothingItem {
  const ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.size,
    required this.shoeSize,
    required this.gender,
    required this.condition,
    required this.color,
    required this.description,
    required this.imageUrl,
    required this.sizeLabel,
    required this.isIdle,
    required this.isListedForSwap,
    required this.lastWornDate,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String category;
  final String size;
  final int? shoeSize;
  final String gender;
  final String condition;
  final String color;
  final String description;
  final String imageUrl;
  final String sizeLabel;
  final bool isIdle;
  final bool isListedForSwap;
  final DateTime? lastWornDate;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isFootwear => category == 'footwear';
  bool get isDeleted => deletedAt != null;

  String get categoryLabel =>
      WardrobeChoices.label(WardrobeChoices.categories, category);
  String get genderLabel =>
      WardrobeChoices.label(WardrobeChoices.genders, gender);
  String get conditionLabel =>
      WardrobeChoices.label(WardrobeChoices.conditions, condition);
  String get colorLabel => WardrobeChoices.label(WardrobeChoices.colors, color);

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: _asInt(json['id']),
      name: '${json['name'] ?? ''}',
      category: '${json['category'] ?? ''}',
      size: '${json['size'] ?? ''}',
      shoeSize: json['shoe_size'] == null ? null : _asInt(json['shoe_size']),
      gender: '${json['gender'] ?? ''}',
      condition: '${json['condition'] ?? ''}',
      color: '${json['color'] ?? ''}',
      description: '${json['description'] ?? ''}',
      imageUrl: '${json['image'] ?? ''}',
      sizeLabel: '${json['size_label'] ?? '-'}',
      isIdle: json['is_idle'] == true,
      isListedForSwap: json['is_listed_for_swap'] == true,
      lastWornDate: _asDate(json['last_worn_date']),
      deletedAt: _asDate(json['deleted_at']),
      createdAt: _asDate(json['created_at']) ?? DateTime.now().toUtc(),
      updatedAt: _asDate(json['updated_at']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'size': size,
    'shoe_size': shoeSize,
    'gender': gender,
    'condition': condition,
    'color': color,
    'description': description,
    'image': imageUrl,
    'size_label': sizeLabel,
    'is_footwear': isFootwear,
    'is_idle': isIdle,
    'is_listed_for_swap': isListedForSwap,
    'last_worn_date': lastWornDate == null ? null : _dateOnly(lastWornDate!),
    'deleted_at': deletedAt?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  /// Ringkasan untuk ditampilkan di outfit (bentuk ClothingItemSummarySerializer).
  OutfitItem toSummary() => OutfitItem(
    id: id,
    name: name,
    category: category,
    sizeLabel: sizeLabel,
    imageUrl: imageUrl,
    condition: condition,
    color: color,
  );
}

/// Pakaian di dalam outfit, sesuai ClothingItemSummarySerializer
/// (id, name, category, size_label, image, condition, color).
class OutfitItem {
  const OutfitItem({
    required this.id,
    required this.name,
    required this.category,
    required this.sizeLabel,
    required this.imageUrl,
    required this.condition,
    required this.color,
  });

  final int id;
  final String name;
  final String category;
  final String sizeLabel;
  final String imageUrl;
  final String condition;
  final String color;

  String get categoryLabel =>
      WardrobeChoices.label(WardrobeChoices.categories, category);

  factory OutfitItem.fromJson(Map<String, dynamic> json) => OutfitItem(
    id: _asInt(json['id']),
    name: '${json['name'] ?? ''}',
    category: '${json['category'] ?? ''}',
    sizeLabel: '${json['size_label'] ?? '-'}',
    imageUrl: '${json['image'] ?? ''}',
    condition: '${json['condition'] ?? ''}',
    color: '${json['color'] ?? ''}',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'size_label': sizeLabel,
    'image': imageUrl,
    'condition': condition,
    'color': color,
  };
}

/// Outfit (kombinasi 1–5 pakaian), sesuai OutfitSerializer.
class Outfit {
  const Outfit({
    required this.id,
    required this.name,
    required this.description,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String description;
  final List<OutfitItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Outfit.fromJson(Map<String, dynamic> json) => Outfit(
    id: _asInt(json['id']),
    name: '${json['name'] ?? ''}',
    description: '${json['description'] ?? ''}',
    items: (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => OutfitItem.fromJson(Map<String, dynamic>.from(item)))
        .toList(),
    createdAt: _asDate(json['created_at']) ?? DateTime.now().toUtc(),
    updatedAt: _asDate(json['updated_at']) ?? DateTime.now().toUtc(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'items': items.map((item) => item.toJson()).toList(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Outfit copyWith({
    String? name,
    String? description,
    List<OutfitItem>? items,
  }) {
    return Outfit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      items: items ?? this.items,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse('$value') ?? 0;
}

DateTime? _asDate(Object? value) {
  if (value == null) return null;
  final text = '$value';
  if (text.isEmpty) return null;
  // Tanggal tanpa jam ("2026-12-03") dibaca sebagai UTC supaya tidak bergeser.
  if (text.length == 10) return DateTime.tryParse('${text}T00:00:00Z');
  return DateTime.tryParse(text)?.toUtc();
}

String _dateOnly(DateTime date) {
  final d = date.toUtc();
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}
