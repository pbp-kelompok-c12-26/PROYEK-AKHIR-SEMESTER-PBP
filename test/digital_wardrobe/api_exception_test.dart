import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';

void main() {
  group('ApiException.fromResponse', () {
    test('format standar: error field dari "errors"', () {
      final error = ApiException.fromResponse(400, {
        'ok': false,
        'code': 400,
        'error': 'validation_error',
        'detail': 'Periksa kembali isian yang ditandai.',
        'errors': {
          'shoe_size': ['Wajib diisi untuk sepatu.'],
          'message': ['Pesan terlalu panjang.'],
        },
      });
      expect(error.fieldErrors, {
        'shoe_size': 'Wajib diisi untuk sepatu.',
        'message': 'Pesan terlalu panjang.',
      });
      expect(error.message, 'Periksa kembali isian yang ditandai.');
    });

    test('format standar: non_field_errors jadi pesan utama', () {
      final error = ApiException.fromResponse(400, {
        'ok': false,
        'code': 400,
        'error': 'validation_error',
        'detail': 'Pilih minimal 1 pakaian.',
        'errors': {
          'non_field_errors': ['Pilih minimal 1 pakaian.'],
        },
      });
      expect(error.fieldErrors, isEmpty);
      expect(error.message, 'Pilih minimal 1 pakaian.');
    });

    test('format standar: konflik & throttle memakai detail', () {
      final conflict = ApiException.fromResponse(409, {
        'ok': false,
        'code': 409,
        'error': 'conflict',
        'detail': 'Pakaian sedang dipakai dalam swap request aktif.',
        'errors': <String, dynamic>{},
      });
      expect(
        conflict.message,
        'Pakaian sedang dipakai dalam swap request aktif.',
      );

      final throttled = ApiException.fromResponse(429, {
        'ok': false,
        'code': 429,
        'error': 'throttled',
        'detail': 'Terlalu banyak permintaan. Coba lagi dalam 12 detik.',
        'errors': <String, dynamic>{},
      });
      expect(throttled.message, contains('12 detik'));
    });

    test('format lama tetap didukung', () {
      final error = ApiException.fromResponse(400, {
        'size': ['Wajib diisi.'],
      });
      expect(error.fieldErrors, {'size': 'Wajib diisi.'});
      final legacy = ApiException.fromResponse(400, {
        'ok': false,
        'message': 'Maksimal 50 pakaian sekali hapus.',
      });
      expect(legacy.message, 'Maksimal 50 pakaian sekali hapus.');
    });
  });
}
