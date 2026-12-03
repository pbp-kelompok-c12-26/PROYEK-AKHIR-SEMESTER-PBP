import 'package:flutter/material.dart';

import '../data/wardrobe_api.dart';
import 'common.dart';

/// Jalankan aksi tulis (hapus, hapus banyak, dst.) lalu tampilkan hasilnya
/// sebagai toast, seperti http.js di website:
/// sukses -> pesan dari server/view, gagal -> pesan error, offline -> pesan koneksi.
/// Mengembalikan true kalau aksi berhasil.
Future<bool> runWardrobeAction(
  BuildContext context,
  Future<String> Function() action,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  void toast(String message) => showWardrobeToastOn(messenger, message);

  try {
    final message = await action();
    toast(message);
    return true;
  } on SessionExpiredException catch (error) {
    // Navigasi ke Login diurus WardrobeProvider.onSessionExpired.
    toast(error.message);
  } on NetworkException {
    toast('Gagal menyimpan. Periksa koneksi lalu coba lagi.');
  } on ApiException catch (error) {
    toast(error.message);
  } catch (_) {
    toast('Terjadi kesalahan. Coba lagi.');
  }
  return false;
}
