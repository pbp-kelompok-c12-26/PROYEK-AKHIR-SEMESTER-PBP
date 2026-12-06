import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/account/account_repository.dart';
import 'package:swapdrobe_mobile/explore/explore_repository.dart';
import 'package:swapdrobe_mobile/explore/widgets/catalog_card.dart';
import 'package:swapdrobe_mobile/items_for_swap/models/item_for_swap.dart';

Map<String, dynamic> listingJson({
  String status = 'available',
  bool liked = false,
}) => {
  'id': 7,
  'owner': 'bob',
  'owner_name': 'Bobby',
  'status': status,
  'meeting_location': 'Kota Depok, Jawa Barat',
  'meeting_area': 'Kota Depok',
  'request_count': 2,
  'is_liked': liked,
  'like_count': 1,
  'clothing_item': {'id': 3, 'name': 'Kemeja Linen', 'size_label': 'M'},
  'clothing_labels': {'category': 'Atasan', 'condition': 'Baik'},
};

void main() {
  test(
    'CatalogFilters: query string & status aktif sama dengan read_filters',
    () {
      const empty = CatalogFilters();
      expect(empty.active, isFalse);
      expect(empty.toQuery(), {'sort': 'rekomendasi'});

      final filters = empty.copyWith(
        q: 'kemeja',
        shoeMin: '38',
        sort: 'terbaru',
      );
      expect(filters.active, isTrue);
      expect(filters.toQuery(), {
        'q': 'kemeja',
        'shoe_min': '38',
        'sort': 'terbaru',
      });
      // Mengganti urutan saja tidak membuat filter "aktif".
      expect(empty.copyWith(sort: 'kondisi').active, isFalse);
    },
  );

  test('CatalogPage.fromJson membaca hasil paginasi', () {
    final page = CatalogPage.fromJson({
      'count': 13,
      'page': 2,
      'num_pages': 2,
      'has_next': false,
      'user_name': 'Alice',
      'shoe_error': '',
      'results': [listingJson()],
    });
    expect(page.count, 13);
    expect(page.numPages, 2);
    expect(page.userName, 'Alice');
    expect(page.results.single.clothingItem.name, 'Kemeja Linen');
  });

  test('ProfileEditData.fromJson membaca pilihan chip', () {
    final data = ProfileEditData.fromJson({
      'username': 'alice',
      'display_name': 'Alice',
      'preferred_shoe_sizes': [40],
      'choices': {
        'styles': [
          {'value': 'casual', 'label': 'Casual'},
        ],
        'shoe_sizes': [
          {'value': '40', 'label': '40'},
        ],
      },
    });
    expect(data.shoeSizes, ['40']);
    expect(data.styleChoices.single.label, 'Casual');
    expect(data.clothingSizeChoices, isEmpty);
  });

  Future<void> pumpCard(
    WidgetTester tester,
    ItemForSwap listing, {
    VoidCallback? onRequest,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 360,
              child: CatalogCard(
                listing: listing,
                onLike: () {},
                onDetail: () {},
                onRequest: onRequest ?? () {},
                onOwner: () {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('Kartu katalog tersedia: tag, meta, dan tombol Ajukan swap', (
    tester,
  ) async {
    var requested = false;
    await pumpCard(
      tester,
      ItemForSwap.fromJson(listingJson()),
      onRequest: () => requested = true,
    );
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('2 request'), findsOneWidget);
    expect(find.text('bob'), findsOneWidget);
    expect(find.text('Lihat detail'), findsOneWidget);
    await tester.tap(find.text('Ajukan swap'));
    expect(requested, isTrue);
  });

  testWidgets('Kartu katalog sudah ditukar', (tester) async {
    await pumpCard(
      tester,
      ItemForSwap.fromJson(listingJson(status: 'swapped')),
    );
    expect(find.text('Pakaian ini sudah ditukar'), findsOneWidget);
    expect(find.text('Ajukan swap'), findsNothing);
    expect(find.text('Lihat detail'), findsNothing);
  });
}
