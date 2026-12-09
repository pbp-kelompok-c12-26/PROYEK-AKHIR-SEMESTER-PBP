import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../config.dart';
import '../../services/auth_state.dart';

/// Klien HTTP untuk endpoint DRF (/api/... dan /auth/...) yang dipakai semua modul.
///
/// Autentikasi memakai token (Tutorial 10): setiap request membawa header
/// `Authorization: Token <key>` dari [AuthState]. Token tidak butuh CSRF, jadi
/// POST/PUT/PATCH/DELETE dan multipart (upload foto) bisa dikirim langsung.
/// Error server diubah menjadi [ApiException], [NetworkException], atau
/// [SessionExpiredException] supaya semua modul menanganinya dengan cara sama.
class WardrobeApi {
  WardrobeApi(this.auth, {http.Client? client})
    : _client = client ?? http.Client();

  final AuthState auth;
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
  }) async {
    await auth.init();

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
    httpRequest.headers.addAll({
      'Accept': 'application/json',
      ...auth.authHeaders,
    });

    final http.Response response;
    try {
      final streamed = await _client.send(httpRequest).timeout(_timeout);
      response = await http.Response.fromStream(streamed).timeout(_timeout);
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    final data = _decode(response);
    final status = response.statusCode;
    if (status >= 200 && status < 300) return data;

    // 401: token tidak ada, salah, atau sudah dicabut (logout di perangkat lain).
    if (status == 401) throw const SessionExpiredException();
    throw ApiException.fromResponse(status, data);
  }

  static dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }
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

/// Sesi login sudah habis (DRF membalas 401: token tidak ada atau tidak berlaku).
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
