import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/config.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_repository.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

import 'fixtures.dart';

/// Token login tersimpan seperti hasil AuthState.login.
void mockSession() {
  SharedPreferences.setMockInitialValues({
    AuthState.storageKey: jsonEncode({'token': 'tok123', 'username': 'alice'}),
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<http.Request> sent;

  WardrobeRepository repo(
    Future<http.Response> Function(http.Request) handler,
  ) {
    sent = [];
    final client = MockClient((request) {
      sent.add(request);
      return handler(request);
    });
    return WardrobeRepository(WardrobeApi(AuthState(), client: client));
  }

  test('GET membawa header token dan membaca daftar pakaian', () async {
    mockSession();
    final repository = repo(
      (_) async => jsonResponse([itemJson(id: 1), itemJson(id: 2)]),
    );
    final items = await repository.fetchItems();

    expect(items.map((i) => i.id), [1, 2]);
    expect(sent.single.method, 'GET');
    expect(sent.single.url.toString(), apiUrl('/api/digital-wardrobe/items/'));
    expect(sent.single.headers['Authorization'], 'Token tok123');
  });

  test('DELETE cukup membawa token (tanpa CSRF/cookie)', () async {
    mockSession();
    final repository = repo((_) async => jsonResponse(null, 204));
    await repository.deleteItem(7);

    final request = sent.single;
    expect(request.method, 'DELETE');
    expect(request.url.path, '/api/digital-wardrobe/items/7/');
    expect(request.headers['Authorization'], 'Token tok123');
    expect(request.headers.containsKey('X-CSRFToken'), isFalse);
    expect(request.headers.containsKey('Cookie'), isFalse);
  });

  test(
    'tanpa token tersimpan: request dikirim tanpa header Authorization',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = repo((_) async => jsonResponse([]));
      await repository.fetchItems();
      expect(sent.single.headers.containsKey('Authorization'), isFalse);
    },
  );

  test('tambah pakaian: multipart dengan foto image/jpeg dan field sesuai serializer', () async {
    mockSession();
    final repository = repo(
      (_) async => jsonResponse(itemJson(id: 10, name: 'Jaket'), 201),
    );
    final saved = await repository.saveItem(
      fields: {'name': 'Jaket', 'category': 'outerwear', 'size': 'L'},
      image: const UploadFile(
        field: 'image',
        bytes: [1, 2, 3],
        filename: 'jaket.jpg',
        mimeType: 'image/jpeg',
      ),
    );

    expect(saved.id, 10);
    final request = sent.single;
    expect(request.method, 'POST');
    expect(request.headers['content-type'], startsWith('multipart/form-data'));
    final body = latin1.decode(request.bodyBytes);
    expect(body, contains('name="image"; filename="jaket.jpg"'));
    expect(body, contains('content-type: image/jpeg'));
    expect(body, contains('name="category"'));
  });

  test('edit outfit memakai PATCH JSON dengan item_ids', () async {
    mockSession();
    final repository = repo(
      (_) async =>
          jsonResponse(outfitJson(id: 4, name: 'Baru', itemIds: [1, 2])),
    );
    await repository.saveOutfit(
      id: 4,
      name: 'Baru',
      description: '',
      itemIds: [1, 2],
    );

    expect(sent.single.method, 'PATCH');
    expect(jsonDecode(sent.single.body), {
      'name': 'Baru',
      'description': '',
      'item_ids': [1, 2],
    });
  });

  test('error validasi 400 dipetakan per field', () async {
    mockSession();
    final repository = repo(
      (_) async => jsonResponse({
        'shoe_size': ['Wajib diisi untuk sepatu.'],
      }, 400),
    );
    await expectLater(
      repository.saveItem(id: 1, fields: {'category': 'footwear'}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 400)
            .having(
              (e) => e.fieldErrors['shoe_size'],
              'shoe_size',
              'Wajib diisi untuk sepatu.',
            ),
      ),
    );
  });

  test('409 dari server memakai pesan detail', () async {
    mockSession();
    final repository = repo(
      (_) async => jsonResponse({
        'detail': 'Pakaian sedang dipakai dalam swap request aktif.',
      }, 409),
    );
    await expectLater(
      repository.deleteItem(1),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('swap request'),
        ),
      ),
    );
  });

  test('401 (token salah/dicabut) = sesi habis', () async {
    mockSession();
    final repository = repo(
      (_) async => jsonResponse({'detail': 'Invalid token.'}, 401),
    );
    expect(repository.fetchItems(), throwsA(isA<SessionExpiredException>()));
  });

  test('gagal koneksi = NetworkException', () async {
    mockSession();
    final repository = repo((_) async => throw http.ClientException('offline'));
    expect(repository.fetchOutfits(), throwsA(isA<NetworkException>()));
  });

  test('context disusun dari Swap Request, Items for Swap, dan Kalender Outfit', () async {
    mockSession();
    final repository = repo((request) async {
      switch (request.url.path) {
        case '/api/swap-requests/':
          return jsonResponse([
            {
              'status': 'pending',
              'role': 'requester',
              'requested_item': {'id': 50},
              'offered_item': {'id': 1},
            },
            {
              'status': 'completed',
              'role': 'owner',
              'requested_item': {'id': 2},
              'offered_item': {'id': 60},
            },
            {
              'status': 'completed',
              'role': 'requester',
              'requested_item': {'id': 70},
              'offered_item': {'id': 3},
            },
            {
              'status': 'rejected',
              'role': 'owner',
              'requested_item': {'id': 4},
              'offered_item': {'id': 80},
            },
          ]);
        case '/api/items-for-swap/mine/':
          return jsonResponse([
            {
              'status': 'available',
              'clothing_item': {'id': 5},
            },
            {
              'status': 'swapped',
              'clothing_item': {'id': 6},
            },
          ]);
        default:
          return jsonResponse([
            {
              'outfit_id': 9,
              'date': '2026-12-10',
              'worn_items': [
                {'clothing_item_id': 1},
              ],
            },
            {'outfit_id': 9, 'date': '2026-12-01', 'worn_items': []},
            {'outfit_id': 9, 'date': '2026-12-03', 'worn_items': []},
          ]);
      }
    });
    final context = await repository.fetchContext(
      now: DateTime.utc(2026, 12, 3, 10),
    );

    expect(context.complete, isTrue);
    expect(context.lockedItemIds, {50, 1});
    expect(context.swappedAwayIds, {2, 3});
    expect(context.listedItemIds, {5});
    expect(context.totalForSwap, 1);
    // Hari ini (3 Des) dihitung riwayat, sama dengan date <= today di views.py.
    expect(context.scheduleOf(9).upcoming, 1);
    expect(context.scheduleOf(9).history, 2);
    expect(context.scheduledItemIds, {1});
  });

  test('context tetap ada walau satu modul gagal dimuat', () async {
    mockSession();
    final repository = repo((request) async {
      if (request.url.path == '/api/items-for-swap/mine/') {
        return jsonResponse(null, 500);
      }
      return jsonResponse([]);
    });
    final context = await repository.fetchContext();
    expect(context.complete, isFalse);
    expect(context.listedItemIds, isEmpty);
  });
}
