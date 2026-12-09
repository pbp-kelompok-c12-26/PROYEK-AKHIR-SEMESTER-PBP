import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/items_for_swap/repositories/items_for_swap_repository.dart';
import 'package:swapdrobe_mobile/outfit_calendar/data/calendar_repository.dart';
import 'package:swapdrobe_mobile/outfit_calendar/models/outfit_schedule.dart';
import 'package:swapdrobe_mobile/outfit_calendar/screens/schedule_form_screen.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

import '../digital_wardrobe/fixtures.dart';

/// Edge case CRUD: jadwal yang outfit-nya sudah dihapus, dan like yang
/// mengirim status tujuan (bukan toggle).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<http.Request> sent;

  WardrobeApi api(Future<http.Response> Function(http.Request) handler) {
    SharedPreferences.setMockInitialValues({
      AuthState.storageKey: jsonEncode({'token': 'tok', 'username': 'alice'}),
    });
    sent = [];
    return WardrobeApi(
      AuthState(),
      client: MockClient((request) {
        sent.add(request);
        return handler(request);
      }),
    );
  }

  Map<String, dynamic> scheduleJson({int? outfitId, String note = ''}) => {
    'id': 5,
    'date': '2026-12-01',
    'outfit_id': outfitId,
    'display_name': 'Kampus',
    'note': note,
    'worn_items': [
      {'id': 11, 'clothing_item_id': 1, 'name': 'Kemeja', 'image': ''},
    ],
  };

  test('update tanpa outfit tidak mengirim outfit_id', () async {
    final repo = CalendarRepository(
      api((_) async => jsonResponse(scheduleJson(note: 'Baru'))),
    );
    await repo.update(
      5,
      date: DateTime(2026, 12, 1),
      outfitId: null,
      note: 'Baru',
    );

    final body = jsonDecode(sent.single.body) as Map<String, dynamic>;
    expect(sent.single.method, 'PATCH');
    expect(body.containsKey('outfit_id'), isFalse);
    expect(body['note'], 'Baru');
  });

  test('update dengan outfit tetap mengirim outfit_id', () async {
    final repo = CalendarRepository(
      api((_) async => jsonResponse(scheduleJson(outfitId: 3))),
    );
    await repo.update(5, date: DateTime(2026, 12, 1), outfitId: 3, note: '');
    expect(jsonDecode(sent.single.body)['outfit_id'], 3);
  });

  testWidgets('jadwal yang outfit-nya dihapus tetap bisa disimpan', (
    tester,
  ) async {
    final repo = CalendarRepository(
      api((request) async {
        if (request.method == 'GET') return jsonResponse([]);
        return jsonResponse(scheduleJson(note: 'Kondangan'));
      }),
    );
    OutfitSchedule? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await Navigator.of(context).push<OutfitSchedule>(
                MaterialPageRoute(
                  builder: (_) => ScheduleFormScreen(
                    existing: OutfitSchedule.fromJson(scheduleJson()),
                    repository: repo,
                  ),
                ),
              );
            },
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.text('Kampus (outfit sudah dihapus)'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kondangan');
    await tester.ensureVisible(find.text('Simpan perubahan'));
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('This field is required.'), findsNothing);
    final patch = sent.singleWhere((request) => request.method == 'PATCH');
    expect(jsonDecode(patch.body).containsKey('outfit_id'), isFalse);
    expect(saved?.note, 'Kondangan');
  });

  test('setLike mengirim status tujuan, bukan toggle', () async {
    final repo = ItemsForSwapRepository(
      api((_) async => jsonResponse({'liked': true, 'like_count': 1})),
    );
    final result = await repo.setLike(9, like: true);

    expect(sent.single.url.path, '/api/home/items-for-swap/9/like/');
    expect(jsonDecode(sent.single.body), {'liked': true});
    expect(result.liked, isTrue);
    expect(result.likeCount, 1);
  });
}
