import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/logic/wardrobe_logic.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/wardrobe_context.dart';

import 'fixtures.dart';

void main() {
  group('filterItems (views.index)', () {
    final items = [
      item(id: 1, name: 'kaos putih', createdAt: '2026-10-01T00:00:00Z'),
      item(
        id: 2,
        name: 'Celana jeans',
        category: 'bottom',
        description: 'Bahan denim tebal',
        isIdle: true,
        createdAt: '2026-11-01T00:00:00Z',
      ),
      item(
        id: 3,
        name: 'Sneakers',
        category: 'footwear',
        createdAt: '2026-09-01T00:00:00Z',
      ),
    ];

    test('urutan default terbaru dulu', () {
      expect(filterItems(items, const WardrobeFilter()).map((i) => i.id), [
        2,
        1,
        3,
      ]);
    });

    test('Terlama dan Nama A–Z', () {
      expect(
        filterItems(
          items,
          const WardrobeFilter(sort: 'oldest'),
        ).map((i) => i.id),
        [3, 1, 2],
      );
      expect(
        filterItems(items, const WardrobeFilter(sort: 'name')).map((i) => i.id),
        [2, 1, 3],
      );
    });

    test('Jarang dipakai hanya pakaian idle', () {
      expect(
        filterItems(items, const WardrobeFilter(show: 'idle')).map((i) => i.id),
        [2],
      );
    });

    test('cari di nama ATAU deskripsi, tidak peka huruf besar/kecil', () {
      expect(
        filterItems(
          items,
          const WardrobeFilter(query: 'DENIM'),
        ).map((i) => i.id),
        [2],
      );
      expect(
        filterItems(
          items,
          const WardrobeFilter(query: 'Kaos'),
        ).map((i) => i.id),
        [1],
      );
    });

    test('kategori dikenal memfilter, kategori asing diabaikan', () {
      expect(
        filterItems(
          items,
          const WardrobeFilter(category: 'footwear'),
        ).map((i) => i.id),
        [3],
      );
      expect(
        filterItems(items, const WardrobeFilter(category: 'xyz')).length,
        3,
      );
    });

    test('is_filtered sama dengan website', () {
      expect(const WardrobeFilter().isFiltered, isFalse);
      expect(const WardrobeFilter(sort: 'name').isFiltered, isFalse);
      expect(const WardrobeFilter(show: 'idle').isFiltered, isTrue);
      expect(const WardrobeFilter(query: ' x ').isFiltered, isTrue);
    });
  });

  group('status pakaian di outfit (ClothingItem.status_label)', () {
    const context = WardrobeContext(listedItemIds: {2}, swappedAwayIds: {3});

    test('urutan: swap > dihapus > ditawarkan', () {
      expect(itemStatusLabel(1, wardrobeIds: {1}, context: context), '');
      expect(
        itemStatusLabel(2, wardrobeIds: {1}, context: context),
        statusListed,
      );
      expect(
        itemStatusLabel(3, wardrobeIds: {1, 3}, context: context),
        statusSwappedAway,
      );
      expect(
        itemStatusLabel(4, wardrobeIds: {1}, context: context),
        statusDeleted,
      );
    });

    test('ringkasan kartu outfit', () {
      final summary = summarizeOutfit(
        outfit(id: 1, name: 'Campur', itemIds: [1, 2, 3, 4]),
        wardrobeIds: {1},
        context: context,
      );
      expect(
        outfitMeta(4, summary),
        '4 pakaian · 1 sedang ditawarkan · 1 sudah dihapus · 1 tidak tersedia',
      );
      expect(outfitItemsNote(summary), contains('Sedang ditawarkan'));
    });
  });

  group('validasi form pakaian (ClothingItemForm)', () {
    ItemFormInput input({
      String name = 'Kemeja',
      String category = 'top',
      String size = 'M',
      String shoeSize = '',
      bool hasImage = true,
      String? imageName,
      int? imageBytes,
    }) => ItemFormInput(
      name: name,
      category: category,
      size: size,
      shoeSize: shoeSize,
      gender: 'unisex',
      condition: 'good',
      color: 'neutral',
      hasExistingImage: hasImage,
      imageName: imageName,
      imageBytes: imageBytes,
    );

    test('isian lengkap valid', () {
      expect(validateItemForm(input()), isEmpty);
    });

    test('foto wajib saat tambah', () {
      expect(
        validateItemForm(input(hasImage: false))['image'],
        'Foto pakaian wajib diunggah.',
      );
    });

    test('foto maks. 5 MB dan harus JPG/PNG', () {
      expect(
        validateItemForm(
          input(imageName: 'a.jpg', imageBytes: 6 * 1024 * 1024),
        )['image'],
        'Ukuran foto maksimal 5 MB.',
      );
      expect(
        validateItemForm(input(imageName: 'a.gif', imageBytes: 100))['image'],
        'Format foto harus JPG atau PNG.',
      );
      expect(
        validateItemForm(input(imageName: 'a.PNG', imageBytes: 100)),
        isEmpty,
      );
    });

    test('foto 0 byte ditolak', () {
      expect(
        validateItemForm(input(imageName: 'a.jpg', imageBytes: 0))['image'],
        'File foto kosong atau rusak. Pilih foto lain.',
      );
    });

    test('nama & pilihan wajib diisi', () {
      final errors = validateItemForm(input(name: '  ', category: ''));
      expect(errors['name'], 'Wajib diisi.');
      expect(errors['category'], 'Wajib diisi.');
    });

    test('sepatu wajib ukuran EU 20–50, pakaian lain wajib ukuran', () {
      expect(validateItemForm(input(size: ''))['size'], 'Wajib diisi.');
      expect(
        validateItemForm(input(category: 'footwear', size: ''))['shoe_size'],
        'Wajib diisi untuk sepatu.',
      );
      expect(
        validateItemForm(
          input(category: 'footwear', shoeSize: '19'),
        )['shoe_size'],
        'Ukuran sepatu minimal 20.',
      );
      expect(
        validateItemForm(
          input(category: 'footwear', shoeSize: '51'),
        )['shoe_size'],
        'Ukuran sepatu maksimal 50.',
      );
      expect(
        validateItemForm(input(category: 'footwear', size: '', shoeSize: '38')),
        isEmpty,
      );
    });
  });

  test('validasi outfit 1–5 pakaian (OutfitForm.clean_items)', () {
    expect(
      validateOutfitForm(name: 'A', selectedCount: 0)['item_ids'],
      'Pilih minimal 1 pakaian.',
    );
    expect(
      validateOutfitForm(name: 'A', selectedCount: 6)['item_ids'],
      'Satu outfit maksimal 5 pakaian.',
    );
    expect(
      validateOutfitForm(name: '', selectedCount: 1)['name'],
      'Wajib diisi.',
    );
    expect(validateOutfitForm(name: 'A', selectedCount: 5), isEmpty);
  });

  test('hapus banyak: minimal 1, maksimal 50', () {
    expect(
      validateBulkSelection(0),
      'Pilih minimal 1 pakaian yang ingin dihapus.',
    );
    expect(validateBulkSelection(51), 'Maksimal 50 pakaian sekali hapus.');
    expect(validateBulkSelection(3), '');
  });

  test('kolase memenuhi grid 6x2 untuk 1–5 pakaian', () {
    for (var count = 1; count <= 5; count++) {
      final area = collageLayout(count)
          .map((cell) => cell.columnSpan * cell.rowSpan)
          .reduce((a, b) => a + b);
      expect(area, 12, reason: '$count pakaian');
    }
  });

  test('tanggal Indonesia memakai UTC seperti server', () {
    expect(
      formatTanggal(DateTime.parse('2026-10-15T23:30:00Z')),
      '15 Oktober 2026',
    );
    // 16 Okt 05:00 WIB masih 15 Okt di UTC (TIME_ZONE server = UTC).
    expect(
      formatTanggal(DateTime.parse('2026-10-16T05:00:00+07:00')),
      '15 Oktober 2026',
    );
    expect(formatTanggal(null), '');
  });

  test('pilihan form outfit: per kategori lalu terbaru, termasuk pakaian lama di outfit', () {
    final wardrobe = [
      item(id: 1, category: 'top', createdAt: '2026-10-01T00:00:00Z'),
      item(id: 2, category: 'bottom', createdAt: '2026-10-02T00:00:00Z'),
      item(id: 3, category: 'top', createdAt: '2026-11-01T00:00:00Z'),
    ];
    final editing = outfit(id: 9, name: 'Lama', itemIds: [1, 99]);
    final ids = eligibleOutfitItems(
      wardrobe,
      editing: editing,
    ).map((i) => i.id).toList();
    expect(ids, [2, 3, 1, 99]);
  });

  test('pesan hapus sama dengan views.py', () {
    expect(
      itemDeletedMessage('Kaos', archived: false),
      '"Kaos" sudah dihapus dari lemarimu.',
    );
    expect(
      itemDeletedMessage('Kaos', archived: true),
      contains('"Sudah dihapus dari lemari"'),
    );
    expect(
      outfitDeletedMessage('Casual', upcomingRemoved: 2),
      'Outfit "Casual" sudah dihapus. Pakaiannya tetap ada di lemarimu. '
      '2 jadwal mendatang di Kalender Outfit ikut dihapus.',
    );
  });
}
