import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/clothing_item.dart';
import '../models/wardrobe_context.dart';

/// Salinan terakhir isi lemari di perangkat (SharedPreferences), supaya
/// lemari langsung tampil saat aplikasi dibuka dan tetap bisa dilihat saat offline.
///
/// Cache diberi pemilik ([owner] = username yang login). Setelah logout/login akun lain,
/// cache lama tidak dipakai, jadi data user lain tidak pernah tampil.
class WardrobeCache {
  static const _key = 'digital_wardrobe_cache_v1';

  Future<CachedWardrobe?> read(String owner) async {
    if (owner.isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      if (json['owner'] != owner) return null;
      return CachedWardrobe(
        items: (json['items'] as List<dynamic>)
            .map(
              (item) =>
                  ClothingItem.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
        outfits: (json['outfits'] as List<dynamic>)
            .map(
              (item) => Outfit.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
        context: WardrobeContext.fromJson(
          Map<String, dynamic>.from(json['context'] as Map),
        ),
        savedAt: DateTime.tryParse('${json['saved_at']}') ?? DateTime.now(),
      );
    } catch (_) {
      return null; // cache rusak / format lama: abaikan
    }
  }

  Future<void> write(
    String owner, {
    required List<ClothingItem> items,
    required List<Outfit> outfits,
    required WardrobeContext context,
  }) async {
    if (owner.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'owner': owner,
          'saved_at': DateTime.now().toIso8601String(),
          'items': items.map((item) => item.toJson()).toList(),
          'outfits': outfits.map((outfit) => outfit.toJson()).toList(),
          'context': context.toJson(),
        }),
      );
    } catch (_) {
      // Gagal menyimpan cache tidak boleh mengganggu pemakaian lemari.
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {
      // abaikan
    }
  }
}

class CachedWardrobe {
  const CachedWardrobe({
    required this.items,
    required this.outfits,
    required this.context,
    required this.savedAt,
  });

  final List<ClothingItem> items;
  final List<Outfit> outfits;
  final WardrobeContext context;
  final DateTime savedAt;
}
