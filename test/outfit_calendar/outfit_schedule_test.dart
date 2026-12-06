import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/outfit_calendar/models/outfit_schedule.dart';

void main() {
  test('OutfitSchedule.fromJson membaca data dari API', () {
    final schedule = OutfitSchedule.fromJson({
      'id': 5,
      'date': '2026-12-04',
      'outfit_id': 3,
      'outfit_name': 'Outfit Kuliah',
      'display_name': 'Outfit Kuliah',
      'note': 'presentasi',
      'worn_items': [
        {
          'id': 1,
          'clothing_item_id': 10,
          'name': 'Kemeja Putih',
          'is_deleted': false,
        },
        {
          'id': 2,
          'clothing_item_id': null,
          'name': 'Celana Bahan',
          'is_deleted': true,
        },
      ],
      'created_at': '2026-12-01T10:00:00Z',
      'updated_at': '2026-12-01T10:00:00Z',
    });

    expect(schedule.id, 5);
    expect(schedule.date, DateTime(2026, 12, 4));
    expect(schedule.outfitId, 3);
    expect(schedule.outfitDeleted, isFalse);
    expect(schedule.note, 'presentasi');
    expect(schedule.items, hasLength(2));
    expect(schedule.items.last.isDeleted, isTrue);
    expect(schedule.items.last.name, 'Celana Bahan');
  });

  test('Outfit yang sudah dihapus tetap memakai nama snapshot', () {
    final schedule = OutfitSchedule.fromJson({
      'id': 6,
      'date': '2026-11-30',
      'outfit_id': null,
      'outfit_name': 'Santai',
      'display_name': 'Santai',
      'note': '',
      'worn_items': [],
    });

    expect(schedule.outfitDeleted, isTrue);
    expect(schedule.displayName, 'Santai');
  });

  test('toApiDate memakai format YYYY-MM-DD', () {
    expect(toApiDate(DateTime(2026, 1, 5)), '2026-01-05');
    expect(toApiDate(DateTime(2026, 12, 31, 23, 59)), '2026-12-31');
  });

  test('formatLongDate menampilkan nama hari dan bulan bahasa Indonesia', () {
    expect(formatLongDate(DateTime(2026, 12, 4)), 'Jumat, 4 Desember 2026');
  });

  test('OutfitOption menyimpan foto pakaian untuk kolase kalender', () {
    final outfit = OutfitOption.fromJson({
      'id': 3,
      'name': 'Outfit Kuliah',
      'items': [
        {
          'id': 10,
          'name': 'Kemeja Putih',
          'image': 'https://cdn.example/kemeja.jpg',
        },
        {'id': 11, 'name': 'Celana Bahan', 'image': null},
      ],
    });

    expect(outfit.name, 'Outfit Kuliah');
    expect(outfit.itemImages, {10: 'https://cdn.example/kemeja.jpg'});
  });

  test('Kolase kalender memakai foto pakaian di jadwal (maks. 4)', () {
    final schedule = OutfitSchedule.fromJson({
      'id': 9,
      'date': '2026-12-06',
      'outfit_id': null,
      'display_name': 'Outfit lama',
      'note': '',
      'worn_items': [
        for (var i = 1; i <= 6; i++)
          {
            'id': i,
            'clothing_item_id': i == 2 ? null : i,
            'name': 'Baju $i',
            'is_deleted': i == 2,
            'image': i == 3 ? '' : '/media/$i.jpg',
            'category_label': 'Atasan',
            'size_label': 'M',
            'status_label': '',
            'is_swapped_away': false,
          },
      ],
    });
    // Outfit sudah dihapus pun foto tetap tampil; pakaian terhapus/tanpa foto dilewati.
    expect(schedule.outfitDeleted, isTrue);
    expect(schedule.thumbs, [
      '/media/1.jpg',
      '/media/4.jpg',
      '/media/5.jpg',
      '/media/6.jpg',
    ]);
    expect(schedule.items.first.categoryLabel, 'Atasan');
    expect(formatDate(schedule.date), '6 Desember 2026');
  });
}
