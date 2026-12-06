/// Model data modul Outfit Calendar, mengikuti `OutfitScheduleSerializer`
/// di backend Django (`/api/outfit-calendar/schedules/`).
library;

/// Satu pakaian di dalam jadwal.
///
/// `name` adalah *snapshot* nama pakaian saat dijadwalkan, jadi riwayat tetap
/// terbaca walaupun pakaiannya sudah diubah atau dihapus dari lemari.
class ScheduledItem {
  const ScheduledItem({
    required this.id,
    required this.name,
    required this.isDeleted,
    this.clothingItemId,
    this.image = '',
    this.categoryLabel = '',
    this.sizeLabel = '',
    this.statusLabel = '',
    this.isSwappedAway = false,
  });

  factory ScheduledItem.fromJson(Map<String, dynamic> json) {
    return ScheduledItem(
      id: json['id'] as int,
      clothingItemId: json['clothing_item_id'] as int?,
      name: json['name'] as String? ?? '',
      isDeleted: json['is_deleted'] as bool? ?? false,
      image: json['image'] as String? ?? '',
      categoryLabel: json['category_label'] as String? ?? '',
      sizeLabel: json['size_label'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      isSwappedAway: json['is_swapped_away'] as bool? ?? false,
    );
  }

  final int id;
  final int? clothingItemId;
  final String name;

  /// Pakaiannya sudah dihapus permanen (clothing_item = NULL).
  final bool isDeleted;

  /// Foto pakaian sekarang ('' kalau tidak ada / sudah dihapus permanen).
  final String image;
  final String categoryLabel;
  final String sizeLabel;

  /// item_status_badge.html: "Pakaian tidak tersedia", "Sudah dihapus dari
  /// lemari", "Sedang ditawarkan", atau ''.
  final String statusLabel;
  final bool isSwappedAway;
}

/// Satu jadwal outfit di satu tanggal (1 tanggal = maksimal 1 jadwal).
class OutfitSchedule {
  const OutfitSchedule({
    required this.id,
    required this.date,
    required this.displayName,
    required this.note,
    required this.items,
    this.outfitId,
  });

  factory OutfitSchedule.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = json['worn_items'] as List<dynamic>? ?? [];
    return OutfitSchedule(
      id: json['id'] as int,
      // Django mengirim tanggal sebagai teks "YYYY-MM-DD".
      date: DateTime.parse(json['date'] as String),
      outfitId: json['outfit_id'] as int?,
      displayName: json['display_name'] as String? ?? 'Outfit',
      note: json['note'] as String? ?? '',
      items: rawItems
          .map((item) => ScheduledItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final DateTime date;

  /// `null` kalau outfit-nya sudah dihapus dari lemari.
  final int? outfitId;

  /// Nama outfit sekarang, atau nama snapshot kalau outfit sudah dihapus.
  final String displayName;
  final String note;
  final List<ScheduledItem> items;

  bool get outfitDeleted => outfitId == null;

  /// Kolase kotak kalender (views.index `s.thumbs`): maks. 4 foto pakaian
  /// yang masih ada dan punya gambar.
  List<String> get thumbs => [
    for (final item in items)
      if (item.clothingItemId != null && item.image.isNotEmpty) item.image,
  ].take(4).toList();
}

/// Outfit milik user (diambil dari `/api/digital-wardrobe/outfits/`).
/// Dipakai untuk pilihan di form dan foto kolase di kotak kalender.
class OutfitOption {
  const OutfitOption({
    required this.id,
    required this.name,
    this.itemImages = const {},
  });

  factory OutfitOption.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = json['items'] as List<dynamic>? ?? [];
    final images = <int, String>{};
    for (final raw in rawItems) {
      final item = raw as Map<String, dynamic>;
      final image = item['image'] as String?;
      if (image != null && image.isNotEmpty) images[item['id'] as int] = image;
    }
    return OutfitOption(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Outfit',
      itemImages: images,
    );
  }

  final int id;
  final String name;

  /// id pakaian -> URL foto pakaian.
  final Map<int, String> itemImages;
}

/// Ubah tanggal ke format yang diterima `DateField` Django: "2026-12-04".
String toApiDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

const _dayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Singkatan hari untuk kepala kalender, sama dengan `HARI` di views.py.
const weekdayShortNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

/// Contoh: "4 Desember 2026" (format_tanggal tanpa hari).
String formatDate(DateTime date) =>
    '${date.day} ${monthNames[date.month - 1]} ${date.year}';

/// Contoh: "Jumat, 4 Desember 2026".
String formatLongDate(DateTime date) {
  return '${_dayNames[date.weekday - 1]}, ${date.day} '
      '${monthNames[date.month - 1]} ${date.year}';
}
