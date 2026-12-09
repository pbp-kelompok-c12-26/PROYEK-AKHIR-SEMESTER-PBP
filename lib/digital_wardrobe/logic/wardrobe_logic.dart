/// Aturan bisnis modul Digital Wardrobe yang dijalankan di aplikasi.
///
/// Semua fungsi di sini murni (tanpa Flutter/HTTP) supaya mudah diuji, dan
/// masing-masing meniru kode Django yang disebut di komentarnya. Validasi tetap
/// dilakukan ulang oleh server (serializer DRF); di sini hanya supaya pengguna
/// langsung melihat pesan yang sama dengan form website tanpa menunggu server.
library;

import '../models/choices.dart';
import '../models/clothing_item.dart';
import '../models/wardrobe_context.dart';

// ======================================================================
// FILTER, CARI, URUTKAN (views.index)
// ======================================================================

/// Filter tab Pakaian. Nilai default sama dengan parameter URL di views.index.
class WardrobeFilter {
  const WardrobeFilter({
    this.show = 'all',
    this.category = '',
    this.query = '',
    this.sort = 'newest',
    this.limit = WardrobeChoices.pageSize,
  });

  /// 'all' (Semua pakaian) atau 'idle' (Jarang dipakai).
  final String show;
  final String category;
  final String query;
  final String sort;

  /// Jumlah kartu yang ditampilkan (bertambah 12 setiap "Muat lebih banyak").
  final int limit;

  /// Sama dengan `is_filtered` di views.index.
  bool get isFiltered =>
      query.trim().isNotEmpty || category.isNotEmpty || show == 'idle';

  WardrobeFilter copyWith({
    String? show,
    String? category,
    String? query,
    String? sort,
    int? limit,
  }) {
    return WardrobeFilter(
      show: show ?? this.show,
      category: category ?? this.category,
      query: query ?? this.query,
      sort: sort ?? this.sort,
      limit: limit ?? this.limit,
    );
  }
}

/// Terapkan filter seperti views.index: idle -> kategori -> cari nama/deskripsi -> urutkan.
/// Nilai yang tidak dikenal diabaikan (sama seperti `if category in dict(...)`).
List<ClothingItem> filterItems(
  List<ClothingItem> items,
  WardrobeFilter filter,
) {
  var result = items;
  if (filter.show == 'idle') {
    result = result.where((item) => item.isIdle).toList();
  }
  if (WardrobeChoices.categories.containsKey(filter.category)) {
    result = result.where((item) => item.category == filter.category).toList();
  }
  final query = filter.query.trim().toLowerCase();
  if (query.isNotEmpty) {
    // Q(name__icontains=q) | Q(description__icontains=q)
    result = result
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              item.description.toLowerCase().contains(query),
        )
        .toList();
  }
  final sorted = [...result];
  switch (WardrobeChoices.sorts.containsKey(filter.sort)
      ? filter.sort
      : 'newest') {
    case 'oldest':
      sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    case 'name':
      sorted.sort((a, b) {
        final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return byName != 0 ? byName : a.name.compareTo(b.name);
      });
    default:
      sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  return sorted;
}

// ======================================================================
// STATUS PAKAIAN DI OUTFIT (ClothingItem.status_label & with_tiles)
// ======================================================================

const statusSwappedAway = 'Pakaian tidak tersedia';
const statusDeleted = 'Sudah dihapus dari lemari';
const statusListed = 'Sedang ditawarkan';

/// Label status pakaian di outfit ('' kalau ada di lemari).
/// Urutan pengecekan sama dengan models.py: swap > dihapus > ditawarkan.
String itemStatusLabel(
  int itemId, {
  required Set<int> wardrobeIds,
  required WardrobeContext context,
}) {
  if (context.swappedAwayIds.contains(itemId)) return statusSwappedAway;
  if (wardrobeIds.contains(itemId)) return '';
  if (context.listedItemIds.contains(itemId)) return statusListed;
  return statusDeleted;
}

/// Ringkasan isi outfit untuk kartu & detail (views.with_tiles).
class OutfitSummary {
  const OutfitSummary({
    required this.statuses,
    required this.listedTotal,
    required this.deletedTotal,
    required this.unavailableTotal,
  });

  /// Label status per pakaian, urut sama dengan outfit.items.
  final List<String> statuses;
  final int listedTotal;
  final int deletedTotal;
  final int unavailableTotal;

  bool get hasListed => listedTotal > 0;
  bool get hasDeleted => deletedTotal > 0;
  bool get hasUnavailable => unavailableTotal > 0;
}

OutfitSummary summarizeOutfit(
  Outfit outfit, {
  required Set<int> wardrobeIds,
  required WardrobeContext context,
}) {
  final statuses = outfit.items
      .take(WardrobeChoices.maxOutfitItems)
      .map(
        (item) => itemStatusLabel(
          item.id,
          wardrobeIds: wardrobeIds,
          context: context,
        ),
      )
      .toList();
  return OutfitSummary(
    statuses: statuses,
    listedTotal: statuses.where((s) => s == statusListed).length,
    deletedTotal: statuses.where((s) => s == statusDeleted).length,
    unavailableTotal: statuses.where((s) => s == statusSwappedAway).length,
  );
}

/// Teks meta kartu outfit, mis. "4 pakaian · 1 sedang ditawarkan" (outfit_card.html).
String outfitMeta(int itemTotal, OutfitSummary summary) {
  final parts = <String>['$itemTotal pakaian'];
  if (summary.listedTotal > 0) {
    parts.add('${summary.listedTotal} sedang ditawarkan');
  }
  if (summary.deletedTotal > 0) {
    parts.add('${summary.deletedTotal} sudah dihapus');
  }
  if (summary.unavailableTotal > 0) {
    parts.add('${summary.unavailableTotal} tidak tersedia');
  }
  return parts.join(' · ');
}

/// Catatan di halaman detail outfit (outfit_detail.html, bagian "Isi outfit").
String outfitItemsNote(OutfitSummary summary) {
  final notes = <String>[
    if (summary.hasListed)
      'Pakaian berlabel "Sedang ditawarkan" sedang ada di Items for Swap. '
          'Kembalikan ke lemari untuk memakainya lagi.',
    if (summary.hasDeleted)
      'Pakaian berlabel "Sudah dihapus dari lemari" tetap disimpan di outfit ini '
          'sebagai kenangan. Edit outfit kalau mau melepasnya.',
    if (summary.hasUnavailable)
      'Pakaian berlabel "Pakaian tidak tersedia" tetap tercatat di outfit, '
          'tetapi sudah berpindah melalui swap.',
  ];
  return notes.join(' ');
}

// ======================================================================
// PEMAKAIAN PAKAIAN DI OUTFIT (item_detail & dialog hapus)
// ======================================================================

/// Outfit yang memakai pakaian ini (item.outfits.all()), terbaru dulu.
List<Outfit> outfitsUsingItem(int itemId, List<Outfit> outfits) {
  final result = outfits
      .where((outfit) => outfit.items.any((item) => item.id == itemId))
      .toList();
  result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return result;
}

/// Pilihan pakaian di form outfit (OutfitForm.__init__):
/// isi lemari, ditambah pakaian yang sudah ada di outfit yang sedang diedit
/// (meski sedang ditawarkan / sudah dihapus / sudah di-swap), diurutkan per
/// kategori lalu terbaru.
List<OutfitItem> eligibleOutfitItems(
  List<ClothingItem> wardrobe, {
  Outfit? editing,
}) {
  final created = <int, DateTime>{
    for (final item in wardrobe) item.id: item.createdAt,
  };
  final result = <OutfitItem>[for (final item in wardrobe) item.toSummary()];
  if (editing != null) {
    for (final item in editing.items) {
      if (!created.containsKey(item.id)) result.add(item);
    }
  }
  final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  result.sort((a, b) {
    final byCategory = a.category.compareTo(b.category);
    if (byCategory != 0) return byCategory;
    return (created[b.id] ?? epoch).compareTo(created[a.id] ?? epoch);
  });
  return result;
}

// ======================================================================
// PESAN (views.py) & FORMAT TANGGAL
// ======================================================================

const _bulan = [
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

/// Format tanggal Indonesia, mis. "15 Oktober 2026" (views.format_tanggal).
/// Memakai UTC karena TIME_ZONE server = 'UTC', jadi tanggalnya sama dengan website.
String formatTanggal(DateTime? value) {
  if (value == null) return '';
  final date = value.toUtc();
  return '${date.day} ${_bulan[date.month - 1]} ${date.year}';
}

/// "Hari ini" versi server (timezone.localdate() dengan TIME_ZONE = 'UTC').
DateTime serverToday([DateTime? now]) {
  final utc = (now ?? DateTime.now()).toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day);
}

/// Pesan sukses hapus pakaian (views.item_delete).
String itemDeletedMessage(String name, {required bool archived}) {
  if (archived) {
    return '"$name" sudah dihapus dari lemarimu. Di outfit & Kalender Outfit, '
        'pakaian ini tetap tampil dengan status "Sudah dihapus dari lemari".';
  }
  return '"$name" sudah dihapus dari lemarimu.';
}

/// Pesan sukses hapus outfit (views.outfit_delete).
String outfitDeletedMessage(String name, {required int upcomingRemoved}) {
  final note = upcomingRemoved > 0
      ? ' $upcomingRemoved jadwal mendatang di Kalender Outfit ikut dihapus.'
      : '';
  return 'Outfit "$name" sudah dihapus. Pakaiannya tetap ada di lemarimu.$note';
}

const listedMessageTemplate =
    '"{name}" sedang ditawarkan di Items for Swap. Kelola dari Item Swap Saya, '
    'atau kembalikan dulu ke lemari.';

String lockedEditMessage(String name) =>
    '"$name" sedang dipakai dalam swap request, jadi belum bisa diedit. '
    'Batalkan request terlebih dahulu.';

String lockedDeleteMessage(String name) =>
    '"$name" sedang dipakai dalam swap request. Batalkan request terlebih '
    'dahulu sebelum menghapusnya.';

/// Validasi jumlah pilihan hapus banyak (views.item_bulk_delete). '' = valid.
String validateBulkSelection(int count) {
  if (count == 0) return 'Pilih minimal 1 pakaian yang ingin dihapus.';
  if (count > WardrobeChoices.bulkDeleteLimit) {
    return 'Maksimal ${WardrobeChoices.bulkDeleteLimit} pakaian sekali hapus.';
  }
  return '';
}

// ======================================================================
// VALIDASI FORM (ClothingItemForm & OutfitForm)
// ======================================================================

const requiredMessage = 'Wajib diisi.';
const maxNameLength = 100; // max_length=100 di model

/// Isian form pakaian sebelum dikirim.
class ItemFormInput {
  const ItemFormInput({
    required this.name,
    required this.category,
    required this.size,
    required this.shoeSize,
    required this.gender,
    required this.condition,
    required this.color,
    required this.hasExistingImage,
    this.imageName,
    this.imageBytes,
    this.imageMimeType,
  });

  final String name;
  final String category;
  final String size;
  final String shoeSize;
  final String gender;
  final String condition;
  final String color;
  final bool hasExistingImage;
  final String? imageName;
  final int? imageBytes;
  final String? imageMimeType;

  bool get isFootwear => category == 'footwear';
}

/// Validasi foto (ClothingItemForm.clean_image): maks. 5 MB dan JPG/PNG
/// (dicek tipe file DAN ekstensinya). '' = valid.
String validateImageFile({
  required String name,
  required int bytes,
  String? mimeType,
}) {
  if (bytes <= 0) return 'File foto kosong atau rusak. Pilih foto lain.';
  if (bytes > WardrobeChoices.maxImageBytes) {
    return 'Ukuran foto maksimal 5 MB.';
  }
  final lower = name.toLowerCase();
  final extOk =
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png');
  final mime = imageMimeFor(name, mimeType);
  if (!extOk || mime == null) return 'Format foto harus JPG atau PNG.';
  return '';
}

/// MIME yang dikirim ke server (ALLOWED_IMAGE_TYPES) atau null kalau tidak didukung.
String? imageMimeFor(String name, String? mimeType) {
  if (mimeType == 'image/jpeg' || mimeType == 'image/png') return mimeType;
  if (mimeType != null && mimeType.isNotEmpty) return null;
  final lower = name.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return null;
}

/// Error per field ({nama field Django: pesan}); kosong = valid.
Map<String, String> validateItemForm(ItemFormInput input) {
  final errors = <String, String>{};
  if (input.imageName == null) {
    if (!input.hasExistingImage) {
      errors['image'] = 'Foto pakaian wajib diunggah.';
    }
  } else {
    final message = validateImageFile(
      name: input.imageName!,
      bytes: input.imageBytes ?? 0,
      mimeType: input.imageMimeType,
    );
    if (message.isNotEmpty) errors['image'] = message;
  }

  final name = input.name.trim();
  if (name.isEmpty) {
    errors['name'] = requiredMessage;
  } else if (name.length > maxNameLength) {
    errors['name'] = 'Maksimal $maxNameLength karakter.';
  }

  for (final entry in {
    'category': WardrobeChoices.categories,
    'gender': WardrobeChoices.genders,
    'condition': WardrobeChoices.conditions,
    'color': WardrobeChoices.colors,
  }.entries) {
    final value = switch (entry.key) {
      'category' => input.category,
      'gender' => input.gender,
      'condition' => input.condition,
      _ => input.color,
    };
    if (value.isEmpty) {
      errors[entry.key] = requiredMessage;
    } else if (!entry.value.containsKey(value)) {
      errors[entry.key] = 'Pilihan tidak valid.';
    }
  }

  // ClothingItemForm.clean(): ukuran yang wajib tergantung kategori.
  if (input.isFootwear) {
    final raw = input.shoeSize.trim();
    if (raw.isEmpty) {
      errors['shoe_size'] = 'Wajib diisi untuk sepatu.';
    } else {
      final value = int.tryParse(raw);
      if (value == null) {
        errors['shoe_size'] = 'Ukuran sepatu harus berupa angka.';
      } else if (value < WardrobeChoices.shoeSizeMin) {
        errors['shoe_size'] =
            'Ukuran sepatu minimal ${WardrobeChoices.shoeSizeMin}.';
      } else if (value > WardrobeChoices.shoeSizeMax) {
        errors['shoe_size'] =
            'Ukuran sepatu maksimal ${WardrobeChoices.shoeSizeMax}.';
      }
    }
  } else if (input.category.isNotEmpty) {
    if (input.size.isEmpty) {
      errors['size'] = requiredMessage;
    } else if (!WardrobeChoices.sizes.containsKey(input.size)) {
      errors['size'] = 'Pilihan tidak valid.';
    }
  }
  return errors;
}

/// Validasi form outfit (OutfitForm.clean_items & nama wajib).
Map<String, String> validateOutfitForm({
  required String name,
  required int selectedCount,
}) {
  final errors = <String, String>{};
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    errors['name'] = requiredMessage;
  } else if (trimmed.length > maxNameLength) {
    errors['name'] = 'Maksimal $maxNameLength karakter.';
  }
  if (selectedCount == 0) {
    errors['item_ids'] = 'Pilih minimal 1 pakaian.';
  } else if (selectedCount > WardrobeChoices.maxOutfitItems) {
    errors['item_ids'] =
        'Satu outfit maksimal ${WardrobeChoices.maxOutfitItems} pakaian.';
  }
  return errors;
}

// ======================================================================
// KOLASE OUTFIT (.wd-collage--N di wardrobe.css)
// ======================================================================

/// Posisi satu foto di kolase (grid 6 kolom x 2 baris).
class CollageCell {
  const CollageCell(this.column, this.row, this.columnSpan, this.rowSpan);

  final int column;
  final int row;
  final int columnSpan;
  final int rowSpan;
}

/// Susunan kolase untuk 1–5 pakaian, sama dengan CSS .wd-collage--1 s.d. --5.
List<CollageCell> collageLayout(int count) {
  switch (count.clamp(0, WardrobeChoices.maxOutfitItems)) {
    case 0:
      return const [];
    case 1:
      return const [CollageCell(0, 0, 6, 2)];
    case 2:
      return const [CollageCell(0, 0, 3, 2), CollageCell(3, 0, 3, 2)];
    case 3:
      return const [
        CollageCell(0, 0, 4, 2),
        CollageCell(4, 0, 2, 1),
        CollageCell(4, 1, 2, 1),
      ];
    case 4:
      return const [
        CollageCell(0, 0, 3, 1),
        CollageCell(3, 0, 3, 1),
        CollageCell(0, 1, 3, 1),
        CollageCell(3, 1, 3, 1),
      ];
    default:
      return const [
        CollageCell(0, 0, 3, 1),
        CollageCell(3, 0, 3, 1),
        CollageCell(0, 1, 2, 1),
        CollageCell(2, 1, 2, 1),
        CollageCell(4, 1, 2, 1),
      ];
  }
}
