import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:swapdrobe_mobile/digital_wardrobe/models/clothing_item.dart';

/// Data contoh dengan bentuk JSON yang sama dengan serializer DRF.
Map<String, dynamic> itemJson({
  required int id,
  String name = 'Kemeja linen krem',
  String category = 'top',
  String size = 'M',
  int? shoeSize,
  String gender = 'unisex',
  String condition = 'like_new',
  String color = 'neutral',
  String description = '',
  bool isIdle = false,
  String createdAt = '2026-11-01T10:00:00Z',
  String? lastWorn,
}) {
  return {
    'id': id,
    'user': 'iqbal',
    'name': name,
    'category': category,
    'size': size,
    'shoe_size': shoeSize,
    'gender': gender,
    'condition': condition,
    'color': color,
    'description': description,
    // Kosong supaya widget test tidak memuat gambar dari jaringan.
    'image': '',
    'size_label': category == 'footwear' ? 'EU $shoeSize' : size,
    'is_footwear': category == 'footwear',
    'is_idle': isIdle,
    'is_listed_for_swap': false,
    'last_worn_date': lastWorn,
    'deleted_at': null,
    'created_at': createdAt,
    'updated_at': createdAt,
  };
}

ClothingItem item({
  required int id,
  String name = 'Kemeja linen krem',
  String category = 'top',
  String description = '',
  bool isIdle = false,
  String createdAt = '2026-11-01T10:00:00Z',
}) {
  return ClothingItem.fromJson(
    itemJson(
      id: id,
      name: name,
      category: category,
      description: description,
      isIdle: isIdle,
      createdAt: createdAt,
      shoeSize: category == 'footwear' ? 40 : null,
      size: category == 'footwear' ? '' : 'M',
    ),
  );
}

Map<String, dynamic> outfitJson({
  required int id,
  required String name,
  required List<int> itemIds,
  String createdAt = '2026-11-10T10:00:00Z',
}) {
  return {
    'id': id,
    'name': name,
    'description': '',
    'items': [
      for (final itemId in itemIds)
        {
          'id': itemId,
          'name': 'Pakaian $itemId',
          'category': 'top',
          'size_label': 'M',
          'image': '',
          'condition': 'good',
          'color': 'neutral',
        },
    ],
    'created_at': createdAt,
    'updated_at': createdAt,
  };
}

Outfit outfit({
  required int id,
  required String name,
  required List<int> itemIds,
}) => Outfit.fromJson(outfitJson(id: id, name: name, itemIds: itemIds));

/// Response JSON (UTF-8) untuk MockClient.
http.Response jsonResponse(Object? body, [int status = 200]) {
  return http.Response.bytes(
    body == null ? const [] : utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}
