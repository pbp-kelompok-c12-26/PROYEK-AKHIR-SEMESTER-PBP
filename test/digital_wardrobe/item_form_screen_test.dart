import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_cache.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/models/clothing_item.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/screens/item_form_screen.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/state/wardrobe_provider.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/wardrobe_theme.dart';

import 'fake_repository.dart';
import 'fixtures.dart';

/// Repository palsu yang mencatat isi form yang dikirim saat simpan.
class _SavingRepository extends FakeRepository {
  _SavingRepository(ClothingItem item) : super(itemsData: [item]);

  Map<String, String>? sentFields;
  UploadFile? sentImage;

  @override
  Future<ClothingItem> saveItem({
    int? id,
    required Map<String, String> fields,
    UploadFile? image,
  }) async {
    sentFields = fields;
    sentImage = image;
    return itemsData.first;
  }
}

/// Repository palsu yang menahan simpan sampai [gate] diselesaikan.
class _SlowSavingRepository extends FakeRepository {
  _SlowSavingRepository(ClothingItem item) : super(itemsData: [item]);

  final gate = Completer<void>();

  @override
  Future<ClothingItem> saveItem({
    int? id,
    required Map<String, String> fields,
    UploadFile? image,
  }) async {
    await gate.future;
    return itemsData.first;
  }
}

Future<_SavingRepository> _openEditForm(
  WidgetTester tester,
  ClothingItem item,
) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repository = _SavingRepository(item);
  final provider = WardrobeProvider(
    repository: repository,
    cache: WardrobeCache(),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: ChangeNotifierProvider<WardrobeProvider>.value(
        value: provider,
        child: WardrobeTheme(child: ItemFormScreen(item: item)),
      ),
    ),
  );
  await tester.pump();
  return repository;
}

Future<void> _tapSave(WidgetTester tester) async {
  final button = find.text('Simpan perubahan');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('edit tanpa ganti foto tetap bisa disimpan', (tester) async {
    final json = itemJson(id: 1)
      ..['image'] = 'https://example.com/media/wardrobe/items/kemeja.jpg';
    final repository = await _openEditForm(tester, ClothingItem.fromJson(json));

    await _tapSave(tester);

    expect(find.text('Foto pakaian wajib diunggah.'), findsNothing);
    expect(repository.sentFields?['name'], 'Kemeja linen krem');
    expect(repository.sentImage, isNull); // foto lama tidak diganti
  });

  testWidgets('edit tidak memaksa foto baru walau URL foto lama kosong', (
    tester,
  ) async {
    final repository = await _openEditForm(tester, item(id: 1));

    await _tapSave(tester);

    expect(find.text('Foto pakaian wajib diunggah.'), findsNothing);
    expect(repository.sentFields, isNotNull);
    expect(repository.sentImage, isNull);
  });

  testWidgets('tombol back dikunci selama menyimpan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final data = item(id: 1);
    final repository = _SlowSavingRepository(data);
    final provider = WardrobeProvider(
      repository: repository,
      cache: WardrobeCache(),
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Halaman bawah'))),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        MaterialPageRoute<String>(
          builder: (_) => ChangeNotifierProvider<WardrobeProvider>.value(
            value: provider,
            child: WardrobeTheme(child: ItemFormScreen(item: data)),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await _tapSave(tester);
    // Back sistem (Android) saat request masih berjalan: form tidak tertutup.
    await navigator.maybePop();
    await tester.pump();
    expect(find.byType(ItemFormScreen), findsOneWidget);

    // Setelah server menjawab, hanya form yang tertutup.
    repository.gate.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ItemFormScreen), findsNothing);
    expect(find.text('Halaman bawah'), findsOneWidget);
  });
}
