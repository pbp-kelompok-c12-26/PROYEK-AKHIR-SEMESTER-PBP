import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../config.dart';

/// Klien HTTP untuk endpoint DRF (/api/...) dengan sesi login yang sama
/// dengan [CookieRequest] (pbp_django_auth).
///
/// Kenapa tidak memakai CookieRequest.post langsung?
/// - API DRF memakai SessionAuthentication, sehingga request POST/PUT/PATCH/DELETE
///   WAJIB membawa token CSRF (header X-CSRFToken). Di HTTPS, Django juga
///   mengecek header Referer. CookieRequest tidak mengirim keduanya.
/// - CookieRequest hanya punya GET/POST, sedangkan API memakai PATCH & DELETE
///   serta multipart/form-data untuk upload foto.
/// Cookie sesi tetap diambil dari dan disimpan ke CookieRequest, jadi login,
/// logout, dan modul lain tetap memakai sesi yang sama.
class WardrobeApi {
  WardrobeApi(this.request, {http.Client? client})
    : _client = client ?? http.Client();

  final CookieRequest request;
  final http.Client _client;

  static const _timeout = Duration(seconds: 25);

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> sendJson(String method, String path, Object body) =>
      _send(method, path, jsonBody: body);

  Future<dynamic> sendMultipart(
    String method,
    String path, {
    required Map<String, String> fields,
    UploadFile? file,
  }) => _send(method, path, fields: fields, file: file);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? jsonBody,
    Map<String, String>? fields,
    UploadFile? file,
    bool retried = false,
  }) async {
    await request.init();
    final unsafe = method != 'GET';
    if (unsafe) await _ensureCsrfToken();

    final http.BaseRequest httpRequest;
    final uri = Uri.parse(apiUrl(path));
    if (fields != null) {
      final multipart = http.MultipartRequest(method, uri)
        ..fields.addAll(fields);
      if (file != null) {
        multipart.files.add(
          http.MultipartFile.fromBytes(
            file.field,
            file.bytes,
            filename: file.filename,
            contentType: MediaType.parse(file.mimeType),
          ),
        );
      }
      httpRequest = multipart;
    } else {
      final plain = http.Request(method, uri);
      if (jsonBody != null) {
        plain.headers['Content-Type'] = 'application/json; charset=UTF-8';
        plain.body = jsonEncode(jsonBody);
      }
      httpRequest = plain;
    }
    httpRequest.headers.addAll(_headers(unsafe: unsafe));

    final http.Response response;
    try {
      _enableBrowserCredentials();
      final streamed = await _client.send(httpRequest).timeout(_timeout);
      response = await http.Response.fromStream(streamed).timeout(_timeout);
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
    await _absorbCookies(response);

    final data = _decode(response);
    final status = response.statusCode;
    if (status >= 200 && status < 300) return data;

    final detail = _detail(data);
    if (status == 401 || (status == 403 && _isAuthError(detail))) {
      throw const SessionExpiredException();
    }
    if (status == 403 && detail.contains('CSRF') && !retried) {
      // Token CSRF basi (mis. setelah login ulang di perangkat lain): ambil baru, ulangi sekali.
      request.cookies.remove('csrftoken');
      return _send(
        method,
        path,
        jsonBody: jsonBody,
        fields: fields,
        file: file,
        retried: true,
      );
    }
    throw ApiException.fromResponse(status, data);
  }

  Map<String, String> _headers({required bool unsafe}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
    };
    final cookie = request.headers['cookie'];
    if (cookie != null && cookie.isNotEmpty && !kIsWeb) {
      headers['Cookie'] = cookie;
    }
    if (unsafe) {
      final token = request.cookies['csrftoken']?.value;
      if (token != null) headers['X-CSRFToken'] = token;
      // Django memeriksa Referer untuk request HTTPS tanpa header Origin.
      if (!kIsWeb) headers['Referer'] = '$baseUrl/';
    }
    return headers;
  }

  /// Token CSRF dikirim Django sebagai cookie `csrftoken` saat login.
  /// Kalau belum ada (sesi lama), buka halaman Lemari website sekali supaya
  /// Django mengirim cookie tersebut.
  Future<void> _ensureCsrfToken() async {
    if (request.cookies['csrftoken'] != null) return;
    try {
      _enableBrowserCredentials();
      final response = await _client
          .get(
            Uri.parse(apiUrl('/digital-wardrobe/')),
            headers: _headers(unsafe: false),
          )
          .timeout(_timeout);
      await _absorbCookies(response);
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }

  /// Simpan cookie baru (sessionid/csrftoken) ke CookieRequest, dengan cara yang
  /// sama seperti pbp_django_auth, supaya modul lain ikut memakai cookie terbaru.
  Future<void> _absorbCookies(http.BaseResponse response) async {
    var raw = response.headers['set-cookie'];
    if (raw == null || raw.isEmpty) return;
    raw = raw.replaceAll(RegExp(r'expires=.+?;', caseSensitive: false), '');
    var changed = false;
    for (final part in raw.split(',')) {
      final pair = part.split(';').first.split('=');
      if (pair.length != 2) continue;
      final name = pair[0].trim();
      if (name != 'csrftoken' && name != 'sessionid') continue;
      final value = pair[1].trim();
      if (value.isEmpty) {
        request.cookies.remove(name);
      } else {
        request.cookies[name] = Cookie(name, value, null);
      }
      changed = true;
    }
    if (!changed) return;
    request.headers['cookie'] = request.cookies.entries
        .map((entry) => '${entry.key}=${entry.value.value}')
        .join(';');
    await request.persist(jsonEncode(request.cookies));
  }

  void _enableBrowserCredentials() {
    if (!kIsWeb) return;
    // Sama dengan pbp_django_auth: di Flutter Web cookie dikirim oleh browser.
    final dynamic client = _client;
    try {
      client.withCredentials = true;
    } catch (_) {
      // Client bukan BrowserClient (mis. saat test): abaikan.
    }
  }

  static dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  static String _detail(dynamic data) =>
      data is Map && data['detail'] != null ? '${data['detail']}' : '';

  static bool _isAuthError(String detail) =>
      detail.contains('credentials') || detail.contains('Authentication');
}

/// File foto yang diunggah lewat multipart/form-data.
class UploadFile {
  const UploadFile({
    required this.field,
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final String field;
  final List<int> bytes;
  final String filename;
  final String mimeType;
}

/// Gagal terhubung ke server (offline / timeout).
class NetworkException implements Exception {
  const NetworkException();

  String get message =>
      'Tidak bisa terhubung ke server. Periksa koneksi internetmu.';

  @override
  String toString() => message;
}

/// Sesi login sudah habis (DRF membalas 401/403 tanpa kredensial).
class SessionExpiredException implements Exception {
  const SessionExpiredException();

  String get message => 'Sesi kamu sudah habis. Silakan masuk lagi.';

  @override
  String toString() => message;
}

/// Server menolak request (400 validasi, 404, 409 konflik, dst.).
class ApiException implements Exception {
  const ApiException(this.status, this.message, {this.fieldErrors = const {}});

  final int status;
  final String message;

  /// Error per field serializer, mis. {'shoe_size': 'Wajib diisi untuk sepatu.'}.
  final Map<String, String> fieldErrors;

  factory ApiException.fromResponse(int status, dynamic data) {
    final fields = <String, String>{};
    String? message;
    void addField(Object? key, Object? value) {
      if (value is List && value.isNotEmpty) {
        fields['$key'] = '${value.first}';
      } else if (value is String) {
        fields['$key'] = value;
      }
    }

    if (data is Map) {
      final errors = data['errors'];
      if (data['ok'] == false && errors is Map) {
        // Format standar API: {ok, code, error, detail, errors: {field: [..]}}
        // (PROJECTS/api_errors.py di backend).
        errors.forEach(addField);
        final nonField = fields.remove('non_field_errors');
        final detail = data['detail'];
        message = fields.isEmpty && detail != null ? '$detail' : nonField;
      } else {
        // Format lama: error field di tingkat atas.
        final detail = data['detail'] ?? data['message'];
        if (detail != null) {
          message = detail is List ? detail.join(' ') : '$detail';
        }
        data.forEach((key, value) {
          if (key == 'detail' || key == 'message' || key == 'ok') return;
          addField(key, value);
        });
        final nonField = fields.remove('non_field_errors');
        message ??= nonField;
      }
    }
    message ??= fields.isNotEmpty
        ? 'Periksa kembali isian yang ditandai.'
        : switch (status) {
            404 => 'Data tidak ditemukan.',
            409 => 'Data sedang dipakai di modul lain.',
            429 => 'Terlalu banyak permintaan. Coba lagi sebentar lagi.',
            >= 500 => 'Server sedang bermasalah. Coba lagi nanti.',
            _ => 'Gagal memproses permintaan. Coba lagi.',
          };
    return ApiException(status, message, fieldErrors: fields);
  }

  @override
  String toString() => message;
}
