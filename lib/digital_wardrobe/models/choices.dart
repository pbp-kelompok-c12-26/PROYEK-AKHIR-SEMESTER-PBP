/// Pilihan (choices) pakaian, disalin dari digital_wardrobe/models.py.
///
/// Urutan & label harus sama dengan CATEGORY_CHOICES, SIZE_CHOICES, dst. di Django
/// supaya dropdown dan teks di aplikasi sama dengan website.
class WardrobeChoices {
  WardrobeChoices._();

  static const categories = <String, String>{
    'top': 'Atasan',
    'bottom': 'Bawahan',
    'outerwear': 'Luaran',
    'dress': 'Dress',
    'footwear': 'Sepatu',
    'accessory': 'Aksesori',
  };

  static const sizes = <String, String>{
    'XS': 'XS',
    'S': 'S',
    'M': 'M',
    'L': 'L',
    'XL': 'XL',
    'XXL': 'XXL',
    'ALL': 'Satu ukuran',
  };

  static const genders = <String, String>{
    'men': 'Pria',
    'women': 'Wanita',
    'unisex': 'Unisex',
  };

  static const conditions = <String, String>{
    'brand_new': 'Brand New',
    'like_new': 'Like New',
    'good': 'Good',
    'fair': 'Fair',
  };

  static const colors = <String, String>{
    'neutral': 'Netral',
    'earth': 'Earth',
    'bright': 'Bright',
    'pastel': 'Pastel',
  };

  /// Pilihan urutan di Lemari (SORT_OPTIONS di views.py).
  static const sorts = <String, String>{
    'newest': 'Terbaru',
    'oldest': 'Terlama',
    'name': 'Nama A–Z',
  };

  /// Urutan katalog Jelajahi (home.views SORT_OPTIONS).
  static const catalogSorts = <String, String>{
    'rekomendasi': 'Rekomendasi',
    'terbaru': 'Terbaru',
    'terlama': 'Terlama',
    'kondisi': 'Kondisi terbaik',
  };

  /// Placeholder dropdown (ClothingItemForm.PLACEHOLDERS).
  static const placeholders = <String, String>{
    'category': 'Pilih kategori',
    'size': 'Pilih ukuran',
    'gender': 'Pilih gender',
    'condition': 'Pilih kondisi',
    'color': 'Pilih warna',
  };

  static const shoeSizeMin = 20; // ClothingItem.SHOE_SIZE_MIN
  static const shoeSizeMax = 50; // ClothingItem.SHOE_SIZE_MAX
  static const idleAfterDays = 90; // ClothingItem.IDLE_AFTER_DAYS
  static const maxOutfitItems = 5; // Outfit.MAX_ITEMS
  static const maxImageBytes = 5 * 1024 * 1024; // MAX_IMAGE_SIZE (5 MB)
  static const pageSize = 12; // PAGE_SIZE di views.py
  static const bulkDeleteLimit = 50; // BULK_DELETE_LIMIT di views.py

  static String label(Map<String, String> choices, String? value) =>
      choices[value] ?? (value ?? '');
}
