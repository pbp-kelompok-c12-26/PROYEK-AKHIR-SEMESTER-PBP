import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_cache.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/wardrobe_context.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/screens/outfit_detail_screen.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/screens/wardrobe_home_screen.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/state/wardrobe_provider.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/wardrobe_theme.dart';

import 'fake_repository.dart';
import 'fixtures.dart';

Future<WardrobeProvider> pumpWardrobe(
  WidgetTester tester,
  FakeRepository repository, {
  Size size = const Size(800, 2600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final provider = WardrobeProvider(
    repository: repository,
    cache: WardrobeCache(),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ChangeNotifierProvider<WardrobeProvider>.value(
          value: provider,
          child: const WardrobeTheme(child: WardrobeHomeScreen()),
        ),
      ),
    ),
  );
  await provider.load();
  await tester.pumpAndSettle();
  return provider;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  FakeRepository sample() => FakeRepository(
    itemsData: [
      item(id: 1, name: 'Kaos putih', createdAt: '2026-11-03T00:00:00Z'),
      item(
        id: 2,
        name: 'Jaket denim',
        category: 'outerwear',
        isIdle: true,
        createdAt: '2026-11-02T00:00:00Z',
      ),
      item(
        id: 3,
        name: 'Sneakers',
        category: 'footwear',
        createdAt: '2026-11-01T00:00:00Z',
      ),
    ],
    outfitsData: [
      outfit(id: 9, name: 'Casual Kampus', itemIds: [1, 3, 99]),
    ],
    contextData: const WardrobeContext(lockedItemIds: {3}, listedItemIds: {50}),
  );

  testWidgets('Lemari menampilkan hero, statistik, dan kartu pakaian', (
    tester,
  ) async {
    await pumpWardrobe(tester, sample());

    expect(find.text('Lemari Digital Saya'), findsOneWidget);
    expect(find.text('Koleksi pakaian kamu'), findsOneWidget);
    expect(find.text('Kaos putih'), findsOneWidget);
    expect(find.text('Sepatu · EU 40 · Like New'), findsOneWidget);
    expect(find.text('Menampilkan 3 dari 3 pakaian'), findsOneWidget);
    // Pakaian di swap request aktif dikunci (sama dengan item_card.html).
    expect(find.text('Pakaian sedang ditawarkan'), findsOneWidget);
  });

  testWidgets('Filter "Jarang dipakai" dan pencarian dengan debounce', (
    tester,
  ) async {
    await pumpWardrobe(tester, sample());

    await tester.tap(find.text('Jarang dipakai'));
    await tester.pumpAndSettle();
    expect(find.text('Jaket denim'), findsOneWidget);
    expect(find.text('Kaos putih'), findsNothing);

    await tester.tap(find.text('Semua pakaian'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada pakaian yang cocok'), findsOneWidget);

    await tester.tap(find.text('Hapus filter'));
    await tester.pumpAndSettle();
    expect(find.text('Menampilkan 3 dari 3 pakaian'), findsOneWidget);
  });

  testWidgets('Hapus pakaian lewat dialog konfirmasi lalu tampil toast', (
    tester,
  ) async {
    await pumpWardrobe(tester, sample());

    final deleteButtons = find.text('Hapus');
    await tester.tap(deleteButtons.first);
    await tester.pumpAndSettle();
    expect(find.text('Yakin hapus pakaian ini?'), findsOneWidget);
    // Kaos putih dipakai di 1 outfit -> catatan arsip muncul.
    expect(find.textContaining('Pakaian ini dipakai di'), findsOneWidget);

    await tester.tap(find.text('Ya, hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Kaos putih'), findsNothing);
    expect(
      find.textContaining('"Kaos putih" sudah dihapus dari lemarimu.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5)); // toast hilang
    await tester.pumpAndSettle();
  });

  testWidgets('Mode Pilih: tekan lama, pilih semua melewati pakaian terkunci', (
    tester,
  ) async {
    final provider = await pumpWardrobe(tester, sample());

    await tester.longPress(find.text('Kaos putih'));
    await tester.pumpAndSettle();
    expect(provider.selectMode, isTrue);

    await tester.tap(find.text('Pilih semua'));
    await tester.pumpAndSettle();
    expect(provider.selected, {1, 2});
    expect(find.text('Batalkan pilihan'), findsOneWidget);

    await tester.tap(find.text('Hapus terpilih'));
    await tester.pumpAndSettle();
    expect(find.text('Yakin hapus 2 pakaian?'), findsOneWidget);
    await tester.tap(find.text('Batal').last);
    await tester.pumpAndSettle();
    expect(provider.items.length, 3);
  });

  testWidgets('Tab Koleksi Outfit menampilkan kartu dan status pakaian', (
    tester,
  ) async {
    await pumpWardrobe(tester, sample());

    await tester.tap(find.text('Koleksi Outfit'));
    await tester.pumpAndSettle();
    expect(find.text('Casual Kampus'), findsOneWidget);
    expect(find.text('3 pakaian · 1 sudah dihapus'), findsOneWidget);
    expect(find.text('Sudah dihapus dari lemari'), findsOneWidget);
  });

  testWidgets('Form tambah pakaian memvalidasi seperti ClothingItemForm', (
    tester,
  ) async {
    await pumpWardrobe(tester, sample());

    await tester.tap(find.text('Tambah pakaian'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah penghuni lemari digitalmu'), findsOneWidget);

    await tester.tap(find.text('Tambah ke lemari'));
    await tester.pumpAndSettle();
    expect(find.text('Foto pakaian wajib diunggah.'), findsOneWidget);
    expect(find.text('Wajib diisi.'), findsWidgets);
  });

  testWidgets('Lemari kosong dan tampilan HP tidak overflow', (tester) async {
    await pumpWardrobe(
      tester,
      FakeRepository(itemsData: const []),
      size: const Size(390, 844),
    );
    expect(find.text('Lemarimu masih kosong'), findsOneWidget);
    expect(find.text('Tambah pakaian pertama'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tampilan HP dengan data tidak overflow', (tester) async {
    await pumpWardrobe(tester, sample(), size: const Size(390, 844));
    expect(find.text('Kaos putih'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Banner muncul kalau status modul lain gagal dimuat', (
    tester,
  ) async {
    final repository = sample()
      ..contextData = const WardrobeContext(complete: false);
    await pumpWardrobe(tester, repository);
    expect(find.textContaining('belum termuat'), findsOneWidget);
  });

  testWidgets('Detail outfit menunggu lemari dimuat, bukan "tidak ditemukan"', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final provider = WardrobeProvider(
      repository: sample(),
      cache: WardrobeCache(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<WardrobeProvider>.value(
          value: provider,
          child: const WardrobeTheme(child: OutfitDetailScreen(outfitId: 9)),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Outfit tidak ditemukan'), findsNothing);

    await provider.load();
    await tester.pump();
    expect(find.text('Casual Kampus'), findsWidgets);
    expect(find.text('Outfit tidak ditemukan'), findsNothing);
  });
}
