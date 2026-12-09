import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/items_for_swap/models/item_for_swap.dart';
import 'package:swapdrobe_mobile/items_for_swap/repositories/items_for_swap_repository.dart';
import 'package:swapdrobe_mobile/items_for_swap/screens/item_for_swap_detail_page.dart';
import 'package:swapdrobe_mobile/widgets/app_nav.dart';
import 'package:swapdrobe_mobile/widgets/not_found_view.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

/// Repository palsu: detail item swap selalu gagal dengan [error].
class _FailingRepository extends ItemsForSwapRepository {
  _FailingRepository(this.error) : super(WardrobeApi(AuthState()));

  final Object error;

  @override
  Future<ItemForSwapDetail> fetchDetail(int listingId) async => throw error;
}

Future<void> _openDetail(
  WidgetTester tester,
  Object error, {
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ItemForSwapDetailPage(
                    listingId: 7,
                    repository: _FailingRepository(error),
                  ),
                ),
              ),
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('buka'));
  await tester.pumpAndSettle();
}

void main() {
  test('isNotFoundError hanya true untuk 404', () {
    expect(isNotFoundError(const ApiException(404, 'x')), isTrue);
    expect(isNotFoundError(const ApiException(409, 'x')), isFalse);
    expect(isNotFoundError(Exception('x')), isFalse);
  });

  testWidgets(
    'item swap yang sudah dihapus menampilkan halaman tidak tersedia',
    (tester) async {
      await _openDetail(
        tester,
        const ApiException(404, 'Item swap tidak ditemukan.'),
      );

      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text('Item ini sudah tidak tersedia'), findsOneWidget);
      expect(find.text('Jelajahi pakaian lain'), findsOneWidget);
      expect(find.text('Coba lagi'), findsNothing);
    },
  );

  testWidgets('error selain 404 tetap menampilkan tombol Coba lagi', (
    tester,
  ) async {
    await _openDetail(
      tester,
      const ApiException(500, 'Server sedang bermasalah. Coba lagi nanti.'),
    );

    expect(find.byType(NotFoundView), findsNothing);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('Jelajahi pakaian lain menutup detail dan membuka tab Jelajahi', (
    tester,
  ) async {
    int? selected;
    AppNav.selectTab = (index) => selected = index;
    addTearDown(() => AppNav.selectTab = null);
    await _openDetail(tester, const ApiException(404, 'x'));

    await tester.tap(find.text('Jelajahi pakaian lain'));
    await tester.pumpAndSettle();

    expect(selected, 0);
    expect(find.byType(NotFoundView), findsNothing);
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('Kembali menutup halaman detail', (tester) async {
    await _openDetail(tester, const ApiException(404, 'x'));

    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();

    expect(find.text('buka'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 640.0, 1024.0]) {
    testWidgets('halaman tidak tersedia tidak overflow di lebar $width', (
      tester,
    ) async {
      await _openDetail(tester, const ApiException(404, 'x'), width: width);
      expect(tester.takeException(), isNull);
    });
  }
}
