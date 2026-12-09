import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/account/screens/public_profile_screen.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/wardrobe_theme.dart';
import 'package:swapdrobe_mobile/explore/widgets/auth_required_dialog.dart';
import 'package:swapdrobe_mobile/swap_requests/logic/swap_request_logic.dart';
import 'package:swapdrobe_mobile/swap_requests/widgets/request_row.dart';
import 'package:swapdrobe_mobile/swap_requests/widgets/swap_parts.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

import 'fixtures.dart';

/// Lebar layar HP kecil (360 x 800).
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Kartu "Dikembalikan ke lemari" tidak keluar batas di HP', (
    tester,
  ) async {
    _phone(tester);
    final group = groupIncoming([
      swap(id: 1, status: 'rejected', returned: true),
    ]).single;
    expect(group.returnedToWardrobe, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WardrobeTheme(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: IncomingGroupRow(group: group, onSeeAll: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lihat semua request'), findsOneWidget);
    expect(tester.takeException(), isNull); // tidak ada RenderFlex overflow
  });

  testWidgets('Modal login di HP: tombol bertumpuk seperti website', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAuthRequiredDialog(context),
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    final guest = tester.getRect(find.text('Lanjutkan tanpa akun'));
    final login = tester.getRect(find.text('Log In'));
    expect(login.top, greaterThan(guest.bottom)); // Log In di bawah
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Lanjutkan tanpa akun'));
    await tester.pumpAndSettle();
    expect(find.text('Login atau Daftar Akun'), findsNothing);
  });

  testWidgets('Foto profil di Swap Request membuka profil orang itu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AuthState.storageKey: jsonEncode({'token': 'tok', 'username': 'zahran'}),
    });
    final auth = AuthState();
    await auth.init();
    final client = MockClient((_) async => http.Response('{}', 404));
    final other = swap(id: 1).other;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          Provider.value(value: WardrobeApi(auth, client: client)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Center(child: SwapAvatar(party: other)),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SwapAvatar));
    await tester.pumpAndSettle();

    final screen = tester.widget<PublicProfileScreen>(
      find.byType(PublicProfileScreen),
    );
    expect(screen.username, 'budi');
  });
}
