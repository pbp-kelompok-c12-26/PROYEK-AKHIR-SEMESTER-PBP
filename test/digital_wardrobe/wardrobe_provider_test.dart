import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_cache.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/clothing_item.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/wardrobe_context.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/state/wardrobe_provider.dart';

import 'fake_repository.dart';
import 'fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  WardrobeProvider build(FakeRepository repository) => WardrobeProvider(
    repository: repository,
    cache: WardrobeCache(),
    ownerKey: () => 'sesi-test',
    searchDebounce: const Duration(milliseconds: 350),
  );

  test('load mengisi data dari server', () async {
    final provider = build(
      FakeRepository(itemsData: [item(id: 1), item(id: 2)]),
    );
    await provider.load();
    expect(provider.hasData, isTrue);
    expect(provider.items.length, 2);
    expect(provider.error, isNull);
  });

  test('hapus pakaian: kartu hilang sebelum server menjawab', () async {
    final repository = FakeRepository(
      itemsData: [
        item(id: 1, name: 'Kaos'),
        item(id: 2),
      ],
    );
    final provider = build(repository);
    await provider.load();

    repository.deleteGate = Completer<void>();
    final pending = provider.deleteItem(provider.itemById(1)!);
    expect(provider.isRemoving('item-1'), isTrue);
    expect(provider.items.map((i) => i.id), [
      2,
    ], reason: 'optimistic UI: hilang sebelum server menjawab');

    repository.deleteGate!.complete();
    expect(await pending, '"Kaos" sudah dihapus dari lemarimu.');
    expect(provider.isRemoving('item-1'), isFalse);
    expect(provider.itemById(1), isNull);
  });

  test('hapus gagal: kartu kembali normal dan error diteruskan', () async {
    final repository = FakeRepository(itemsData: [item(id: 1)]);
    final provider = build(repository);
    await provider.load();

    repository.deleteError = const ApiException(
      409,
      'Pakaian sedang dipakai dalam swap request aktif.',
    );
    await expectLater(
      provider.deleteItem(provider.itemById(1)!),
      throwsA(isA<ApiException>()),
    );
    expect(provider.isRemoving('item-1'), isFalse);
    expect(provider.itemById(1), isNotNull);
  });

  test('hapus gagal: pakaian kembali ke posisi semula (rollback)', () async {
    final repository = FakeRepository(
      itemsData: [item(id: 1), item(id: 2), item(id: 3)],
    );
    final provider = build(repository);
    await provider.load();

    repository.deleteGate = Completer<void>();
    repository.deleteError = const NetworkException();
    final pending = provider.deleteItem(provider.itemById(2)!);
    expect(provider.items.map((i) => i.id), [1, 3]);

    repository.deleteGate!.complete();
    await expectLater(pending, throwsA(isA<NetworkException>()));
    expect(provider.items.map((i) => i.id), [1, 2, 3]);
  });

  test('hapus outfit: langsung hilang, kembali kalau server menolak', () async {
    final repository = FakeRepository(
      itemsData: [item(id: 1)],
      outfitsData: [
        outfit(id: 5, name: 'Casual', itemIds: [1]),
        outfit(id: 6, name: 'Formal', itemIds: [1]),
      ],
    );
    final provider = build(repository);
    await provider.load();

    repository.deleteGate = Completer<void>();
    repository.deleteError = const ApiException(500, 'Server bermasalah.');
    final pending = provider.deleteOutfit(provider.outfitById(5)!);
    expect(provider.outfitById(5), isNull, reason: 'optimistic UI');
    expect(provider.isRemoving('outfit-5'), isTrue);

    repository.deleteGate!.complete();
    await expectLater(pending, throwsA(isA<ApiException>()));
    expect(provider.outfits.map((o) => o.id), [5, 6]);
    expect(provider.isRemoving('outfit-5'), isFalse);
  });

  test('pakaian di outfit -> pesan arsip', () async {
    final repository = FakeRepository(
      itemsData: [item(id: 1, name: 'Kaos')],
      outfitsData: [
        outfit(id: 5, name: 'Casual', itemIds: [1]),
      ],
    );
    final provider = build(repository);
    await provider.load();
    expect(
      await provider.deleteItem(provider.itemById(1)!),
      contains('tetap tampil dengan status "Sudah dihapus dari lemari"'),
    );
  });

  test('pakaian terkunci swap request tidak bisa dihapus / dipilih', () async {
    final repository = FakeRepository(
      itemsData: [item(id: 1), item(id: 2), item(id: 3)],
      contextData: const WardrobeContext(lockedItemIds: {2}),
    );
    final provider = build(repository);
    await provider.load();

    expect(
      provider.deleteItem(provider.itemById(2)!),
      throwsA(isA<ApiException>()),
    );

    provider.toggleSelectMode();
    provider.toggleSelected(2);
    expect(provider.selected, isEmpty);
    provider.toggleSelectAll();
    expect(provider.selected, {1, 3});
    expect(provider.allVisibleSelected, isTrue);

    final message = await provider.deleteSelected();
    expect(message, '2 pakaian dihapus dari lemarimu.');
    expect(provider.items.map((i) => i.id), [2]);
    expect(provider.selectMode, isFalse);
  });

  test(
    'ganti filter mengembalikan jumlah kartu ke 12; muat lebih banyak +12',
    () async {
      final repository = FakeRepository(
        itemsData: [for (var i = 1; i <= 30; i++) item(id: i, name: 'Item $i')],
      );
      final provider = build(repository);
      await provider.load();

      expect(provider.visibleItems.length, 12);
      provider.loadMore();
      expect(provider.visibleItems.length, 24);
      provider.setSort('name');
      expect(provider.filter.limit, 12);
      expect(provider.visibleItems.length, 12);
    },
  );

  test('pencarian memakai debounce (filter baru jalan setelah jeda)', () async {
    final provider = WardrobeProvider(
      repository: FakeRepository(
        itemsData: [
          item(id: 1, name: 'Kaos'),
          item(id: 2, name: 'Rok'),
        ],
      ),
      cache: WardrobeCache(),
      searchDebounce: const Duration(milliseconds: 80),
    );
    await provider.load();

    provider.setQueryDebounced('r');
    provider.setQueryDebounced(
      'ro',
    ); // ketikan berikutnya membatalkan timer sebelumnya
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(provider.filteredItems.length, 2, reason: 'jeda belum lewat');
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(provider.filter.query, 'ro');
    expect(provider.filteredItems.map((i) => i.id), [2]);
  });

  test('hasil refresh yang basi tidak menimpa perubahan lokal', () async {
    final repository = _SlowRepository(itemsData: [item(id: 1), item(id: 2)]);
    final provider = build(repository);
    await provider.load();

    final gate = Completer<void>();
    repository.gate =
        gate; // dipakai (lalu dikosongkan) oleh fetchItems berikutnya
    final staleRefresh = provider
        .refresh(); // mulai memuat (masih berisi pakaian 1)
    await provider.deleteItem(provider.itemById(1)!);
    gate.complete();
    await staleRefresh;
    await Future<void>.delayed(Duration.zero);

    expect(provider.itemById(1), isNull);
  });
}

class _SlowRepository extends FakeRepository {
  _SlowRepository({required super.itemsData});

  Completer<void>? gate;

  @override
  Future<List<ClothingItem>> fetchItems() async {
    final snapshot = itemsData;
    final wait = gate;
    gate = null;
    await wait?.future;
    return snapshot;
  }
}
