import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<http.Request> sent;

  AuthState authWith(http.Response Function(http.Request) handler) {
    sent = [];
    return AuthState(
      client: MockClient((request) async {
        sent.add(request);
        return handler(request);
      }),
    );
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('login berhasil menyimpan token', () async {
    final auth = authWith(
      (_) => http.Response(
        jsonEncode({'status': true, 'token': 'abc', 'username': 'alice'}),
        200,
      ),
    );

    final body = await auth.login('alice', 'rahasia');

    expect(body['status'], isTrue);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.authHeaders, {'Authorization': 'Token abc'});
    expect(jsonDecode(sent.single.body), {
      'username': 'alice',
      'password': 'rahasia',
    });

    // Token tetap ada saat aplikasi dibuka lagi.
    final reopened = AuthState();
    await reopened.init();
    expect(reopened.token, 'abc');
    expect(reopened.username, 'alice');
  });

  test('login gagal tidak menyimpan token', () async {
    final auth = authWith(
      (_) => http.Response(
        jsonEncode({
          'status': false,
          'message': 'Username atau password salah.',
        }),
        401,
      ),
    );

    final body = await auth.login('alice', 'salah');

    expect(body['message'], 'Username atau password salah.');
    expect(auth.isLoggedIn, isFalse);
    expect(auth.authHeaders, isEmpty);
  });

  test('logout mencabut token di server lalu menghapusnya', () async {
    SharedPreferences.setMockInitialValues({
      AuthState.storageKey: jsonEncode({'token': 'abc', 'username': 'alice'}),
    });
    final auth = authWith((_) => http.Response('', 204));
    await auth.init();

    await auth.logout();

    expect(sent.single.method, 'POST');
    expect(sent.single.url.path, '/auth/logout/');
    expect(sent.single.headers['Authorization'], 'Token abc');
    expect(auth.isLoggedIn, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AuthState.storageKey), isNull);
  });
}
