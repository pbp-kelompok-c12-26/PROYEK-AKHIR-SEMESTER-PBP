import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/screens/account_screen.dart';
import 'package:swapdrobe_mobile/screens/login.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

void main() {
  testWidgets('Profil Saya: token tidak berlaku (401) kembali ke Login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AuthState.storageKey: jsonEncode({'token': 'basi', 'username': 'alice'}),
    });
    final auth = AuthState();
    await auth.init();
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'detail': 'Invalid token.'}),
        401,
        headers: {'content-type': 'application/json'},
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          Provider.value(value: WardrobeApi(auth, client: client)),
        ],
        child: const MaterialApp(home: AccountScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Sesi kamu sudah habis. Silakan masuk lagi.'), findsOne);
    expect(auth.isLoggedIn, isFalse);
  });
}
