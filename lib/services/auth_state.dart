import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// State login aplikasi dengan autentikasi token (Tutorial 10).
///
/// - `login` menukar username + password dengan token dari `POST /auth/login/`.
/// - Token dikirim di setiap request API lewat header `Authorization: Token <key>`
///   (lihat [authHeaders], dipakai `WardrobeApi`).
/// - Token disimpan di SharedPreferences supaya pengguna tetap login saat
///   aplikasi dibuka lagi.
/// - `logout` mencabut token di server (`POST /auth/logout/`), lalu menghapusnya
///   dari perangkat.
class AuthState extends ChangeNotifier {
  AuthState({http.Client? client}) : _client = client ?? http.Client();

  /// Kunci SharedPreferences untuk token dan username yang sedang login.
  static const storageKey = 'swapdrobe-auth';

  static const _timeout = Duration(seconds: 25);

  final http.Client _client;
  String? _token;
  String? _username;
  Future<void>? _restoring;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  /// Header untuk request yang butuh login. Kosong kalau belum login (tamu).
  Map<String, String> get authHeaders => {
    if (_token != null) 'Authorization': 'Token $_token',
  };

  /// Muat token yang tersimpan. Aman dipanggil berkali-kali (hanya dibaca sekali).
  Future<void> init() => _restoring ??= _restore();

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(storageKey);
    if (saved == null) return;
    try {
      final data = jsonDecode(saved) as Map<String, dynamic>;
      _token = data['token'] as String?;
      _username = data['username'] as String?;
    } catch (_) {
      await prefs.remove(storageKey); // data rusak: anggap belum login
    }
  }

  /// Login. Mengembalikan isi respons server ({status, message, token, ...}).
  /// Kalau gagal (username/password salah), `status` bernilai false.
  Future<Map<String, dynamic>> login(String username, String password) async {
    final body = await _postJson('/auth/login/', {
      'username': username,
      'password': password,
    });
    final token = body['token'];
    if (body['status'] == true && token is String) {
      await _save(token, '${body['username'] ?? username}');
    }
    return body;
  }

  /// Daftar akun baru (tidak langsung login, sama seperti website).
  Future<Map<String, dynamic>> register(Map<String, String> data) =>
      _postJson('/auth/register/', data);

  /// Keluar: cabut token di server, lalu hapus dari perangkat.
  /// Token tetap dihapus dari perangkat walaupun server tidak bisa dihubungi.
  Future<void> logout() async {
    final current = _token;
    if (current == null) return;
    try {
      await _client
          .post(Uri.parse(apiUrl('/auth/logout/')), headers: authHeaders)
          .timeout(_timeout);
    } catch (_) {
      // Offline: cukup keluar di perangkat ini.
    } finally {
      await clear();
    }
  }

  /// Lupakan token di perangkat tanpa menghubungi server, misalnya saat server
  /// membalas 401 (token sudah dicabut) atau setelah akun dihapus.
  Future<void> clear() async {
    _token = null;
    _username = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
    notifyListeners();
  }

  Future<void> _save(String token, String username) async {
    _token = token;
    _username = username;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode({'token': token, 'username': username}),
    );
    notifyListeners();
  }

  /// POST JSON ke endpoint publik dan kembalikan isi respons (juga untuk 4xx,
  /// karena server mengirim pesan error di body).
  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, String> data,
  ) async {
    final response = await _client
        .post(
          Uri.parse(apiUrl(path)),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(data),
        )
        .timeout(_timeout);
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Bukan JSON (mis. halaman error server).
    }
    return {
      'status': false,
      'message': 'Server sedang bermasalah. Coba lagi nanti.',
    };
  }
}
