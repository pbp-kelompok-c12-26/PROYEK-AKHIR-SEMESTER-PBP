import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/items_for_swap/models/item_for_swap.dart';
import 'package:swapdrobe_mobile/items_for_swap/repositories/items_for_swap_repository.dart';
import 'package:swapdrobe_mobile/items_for_swap/screens/my_items_for_swap_page.dart';
import 'package:swapdrobe_mobile/widgets/location_input.dart';

Map<String, dynamic> listingJson({
  required int id,
  required String name,
  String status = 'available',
  String postedAt = '2026-12-01T03:00:00Z',
  int requests = 0,
  bool locked = false,
}) => {
  'id': id,
  'clothing_item': {
    'id': 100 + id,
    'name': name,
    'category': 'top',
    'size_label': 'M',
    'image': '',
    'condition': 'good',
    'color': 'neutral',
  },
  'owner': 'stephanie',
  'owner_name': 'Stephanie',
  'owner_full_name': 'stephanie',
  'owner_picture': null,
  'meeting_location': 'Stasiun UI, Kota Depok, Jawa Barat',
  'meeting_city': 'Kota Depok',
  'meeting_province': 'Jawa Barat',
  'meeting_place': 'Stasiun UI',
  'reason': '',
  'status': status,
  'photo_url': '',
  'meeting_area': 'Kota Depok',
  'request_count': requests,
  'posted_at': postedAt,
  'is_liked': false,
  'like_count': 0,
  'has_locking_request': locked,
  'clothing_labels': {
    'category': 'Atasan',
    'condition': 'Baik',
    'color': 'Netral',
    'gender': 'Unisex',
    'gender_value': 'unisex',
  },
};

class _FakeRepository extends ItemsForSwapRepository {
  _FakeRepository(this.data) : super(WardrobeApi(CookieRequest()));

  List<ItemForSwap> data;

  @override
  Future<List<ItemForSwap>> fetchMyListings() async => data;
}

Widget _app(_FakeRepository repository) => MaterialApp(
  home: Scaffold(
    body: MyItemsForSwapPage(request: CookieRequest(), repository: repository),
  ),
);

void main() {
  test('ItemForSwap membaca label pakaian dan data pemilik', () {
    final listing = ItemForSwap.fromJson(
      listingJson(id: 1, name: 'Kemeja Linen', requests: 2),
    );
    expect(listing.clothingItem.categoryLabel, 'Atasan');
    expect(listing.clothingItem.conditionLabel, 'Baik');
    expect(listing.ownerName, 'Stephanie');
    expect(listing.statusLabel, 'Available');
    expect(listing.requestCount, 2);
  });

  test('Pencarian lokasi sama dengan location_autocomplete.js', () {
    final locations = [
      WilayahLocation(
        code: '3276',
        label: 'Kota Depok, Jawa Barat',
        city: 'Kota Depok',
        province: 'Jawa Barat',
      ),
      WilayahLocation(
        code: '3201',
        label: 'Kabupaten Bogor, Jawa Barat',
        city: 'Kabupaten Bogor',
        province: 'Jawa Barat',
      ),
    ];
    expect(searchLocations(locations, 'd'), isEmpty);
    expect(searchLocations(locations, 'dep').single.code, '3276');
    // Awal nama kota (tanpa "Kota"/"Kabupaten") diurutkan paling atas.
    expect(searchLocations(locations, 'bog').first.code, '3201');
    expect(searchLocations(locations, 'jawa').length, 2);
  });

  testWidgets('Item Swap Saya: tab, cari nama, dan tombol Kembalikan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _FakeRepository([
      ItemForSwap.fromJson(listingJson(id: 1, name: 'Kemeja Linen')),
      ItemForSwap.fromJson(
        listingJson(id: 2, name: 'Jaket Denim', locked: true, requests: 1),
      ),
      ItemForSwap.fromJson(
        listingJson(id: 3, name: 'Rok Plisket', status: 'swapped'),
      ),
    ]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Item untuk Swap'), findsOneWidget);
    expect(find.text('Kemeja Linen'), findsOneWidget);
    expect(find.text('Jaket Denim'), findsOneWidget);
    expect(find.text('Rok Plisket'), findsNothing);
    expect(find.text('Kembalikan'), findsOneWidget);
    expect(find.text('Menunggu pertukaran'), findsOneWidget);
    expect(find.text('1 permintaan aktif'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(
      find.text('Tidak ada item yang cocok dengan "zzz".'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.tap(find.text('Swap selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Rok Plisket'), findsOneWidget);
    expect(find.text('Swapped'), findsOneWidget);
    expect(find.text('Kembalikan'), findsNothing);

    await tester.tap(find.text('Item swap aktif'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kembalikan'));
    await tester.pumpAndSettle();
    expect(find.text('Kembalikan ke lemari?'), findsOneWidget);
    expect(
      find.text(
        'Request aktif untuk item ini akan berubah menjadi Rejected. Request Completed tidak terpengaruh.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Kembalikan ke lemari?'), findsNothing);
  });
}
