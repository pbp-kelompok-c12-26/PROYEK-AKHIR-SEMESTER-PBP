import '../digital_wardrobe/data/wardrobe_api.dart';
import '../items_for_swap/models/item_for_swap.dart';

/// Filter katalog Jelajahi (home.views.read_filters).
class CatalogFilters {
  const CatalogFilters({
    this.q = '',
    this.location = '',
    this.locationLabel = '',
    this.category = '',
    this.gender = '',
    this.size = '',
    this.color = '',
    this.condition = '',
    this.shoeMin = '',
    this.shoeMax = '',
    this.sort = 'rekomendasi',
  });

  final String q;

  /// Kode kab/kota pilihan autocomplete.
  final String location;
  final String locationLabel;
  final String category;
  final String gender;
  final String size;
  final String color;
  final String condition;
  final String shoeMin;
  final String shoeMax;
  final String sort;

  /// views.index `active_filters`
  bool get active => [
    q,
    location,
    category,
    gender,
    size,
    color,
    condition,
    shoeMin,
    shoeMax,
  ].any((v) => v.isNotEmpty);

  CatalogFilters copyWith({
    String? q,
    String? location,
    String? locationLabel,
    String? category,
    String? gender,
    String? size,
    String? color,
    String? condition,
    String? shoeMin,
    String? shoeMax,
    String? sort,
  }) => CatalogFilters(
    q: q ?? this.q,
    location: location ?? this.location,
    locationLabel: locationLabel ?? this.locationLabel,
    category: category ?? this.category,
    gender: gender ?? this.gender,
    size: size ?? this.size,
    color: color ?? this.color,
    condition: condition ?? this.condition,
    shoeMin: shoeMin ?? this.shoeMin,
    shoeMax: shoeMax ?? this.shoeMax,
    sort: sort ?? this.sort,
  );

  Map<String, String> toQuery() => {
    if (q.isNotEmpty) 'q': q,
    if (location.isNotEmpty) 'location': location,
    if (category.isNotEmpty) 'category': category,
    if (gender.isNotEmpty) 'gender': gender,
    if (size.isNotEmpty) 'size': size,
    if (color.isNotEmpty) 'color': color,
    if (condition.isNotEmpty) 'condition': condition,
    if (shoeMin.isNotEmpty) 'shoe_min': shoeMin,
    if (shoeMax.isNotEmpty) 'shoe_max': shoeMax,
    'sort': sort,
  };
}

/// Satu halaman hasil (Paginator 12 item).
class CatalogPage {
  const CatalogPage({
    required this.count,
    required this.page,
    required this.numPages,
    required this.hasNext,
    required this.results,
    this.userName = '',
    this.shoeError = '',
  });

  final int count;
  final int page;
  final int numPages;
  final bool hasNext;
  final List<ItemForSwap> results;
  final String userName;
  final String shoeError;

  factory CatalogPage.fromJson(Map<String, dynamic> json) => CatalogPage(
    count: (json['count'] as num?)?.toInt() ?? 0,
    page: (json['page'] as num?)?.toInt() ?? 1,
    numPages: (json['num_pages'] as num?)?.toInt() ?? 1,
    hasNext: json['has_next'] == true,
    userName: (json['user_name'] ?? '').toString(),
    shoeError: (json['shoe_error'] ?? '').toString(),
    results: [
      for (final raw in json['results'] as List? ?? const [])
        if (raw is Map) ItemForSwap.fromJson(Map<String, dynamic>.from(raw)),
    ],
  );
}

/// /api/home/catalog/ dan /api/home/liked/.
class ExploreRepository {
  ExploreRepository(this.api);

  final WardrobeApi api;

  Future<CatalogPage> fetchCatalog(CatalogFilters filters, {int page = 1}) =>
      _page('/api/home/catalog/', {...filters.toQuery(), 'page': '$page'});

  Future<CatalogPage> fetchLiked({String q = '', int page = 1}) =>
      _page('/api/home/liked/', {if (q.isNotEmpty) 'q': q, 'page': '$page'});

  Future<CatalogPage> _page(String path, Map<String, String> query) async {
    final uri = Uri(path: path, queryParameters: query);
    final data = await api.get(uri.toString());
    if (data is! Map) {
      throw const FormatException('Format data katalog tidak valid.');
    }
    return CatalogPage.fromJson(Map<String, dynamic>.from(data));
  }
}
