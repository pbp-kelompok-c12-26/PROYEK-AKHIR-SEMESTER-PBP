import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/wardrobe_theme.dart';
import 'package:swapdrobe_mobile/swap_requests/models/swap_request.dart';
import 'package:swapdrobe_mobile/swap_requests/screens/swap_requests_home_screen.dart';
import 'package:swapdrobe_mobile/swap_requests/state/swap_unread_counter.dart';

import 'fixtures.dart';

Widget _app(FakeSwapRepository repository) => MaterialApp(
  home: Scaffold(
    body: WardrobeTheme(child: SwapRequestsHomeScreen(repository: repository)),
  ),
);

/// Layar tinggi supaya seluruh daftar ter-render tanpa scroll.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Tab Request masuk menampilkan kelompok per pakaian', (
    tester,
  ) async {
    _tallScreen(tester);
    final repository = FakeSwapRepository([
      swap(id: 1, unread: 2),
      swap(id: 2, status: SwapStatus.rejected),
      swap(id: 3, role: 'requester', requestedName: 'Jaket Denim'),
    ]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Kelola Pertukaranmu'), findsOneWidget);
    expect(find.text('Kemeja Linen'), findsOneWidget);
    expect(find.text('2 request masuk'), findsOneWidget);
    expect(find.text('1 pending · 1 rejected'), findsOneWidget);
    expect(SwapUnreadCounter.instance.value, 2);

    await tester.tap(find.text('Request kamu'));
    await tester.pumpAndSettle();
    expect(find.text('Kamu menawarkan pakaian:'), findsOneWidget);
    expect(find.text('Tawaran 3'), findsOneWidget);
  });

  testWidgets('Filter status tanpa hasil menampilkan pesan kosong', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(FakeSwapRepository([swap(id: 1)])));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada request masuk dengan status ini.'),
      findsOneWidget,
    );
  });

  testWidgets('Hapus banyak meminta konfirmasi lalu memanggil server', (
    tester,
  ) async {
    _tallScreen(tester);
    final repository = FakeSwapRepository([
      swap(id: 1, role: 'requester'),
      swap(id: 2, role: 'requester', status: SwapStatus.awaiting),
    ]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request kamu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih request'));
    await tester.pumpAndSettle();
    expect(find.text('Awaiting exchange tidak bisa dipilih.'), findsOneWidget);

    await tester.tap(find.text('Pilih semua'));
    await tester.pumpAndSettle();
    // Awaiting exchange tidak ikut terpilih.
    expect(find.text('1 dipilih'), findsOneWidget);

    await tester.tap(find.text('Hapus pilihan'));
    await tester.pumpAndSettle();
    expect(find.text('KONFIRMASI'), findsOneWidget);
    await tester.tap(find.text('Ya, lanjutkan'));
    await tester.pumpAndSettle();

    expect(repository.deletedIds, [1]);
    expect(
      find.text('1 swap request diproses sesuai statusnya.'),
      findsOneWidget,
    );
  });
}
