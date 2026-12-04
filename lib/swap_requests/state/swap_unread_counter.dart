import 'package:flutter/foundation.dart';

import '../data/swap_request_repository.dart';
import '../logic/swap_request_logic.dart';

/// Jumlah perubahan status Swap Request yang belum dilihat, untuk badge merah
/// di tab "Request" (sama dengan badge .sw-nav__badge di navbar website).
///
/// Nilainya diperbarui setiap daftar request dimuat ulang, dan saat tab Request
/// dibuka dari bottom navigation.
class SwapUnreadCounter extends ValueNotifier<int> {
  SwapUnreadCounter._() : super(0);

  static final instance = SwapUnreadCounter._();

  bool _loading = false;

  /// Ambil ulang daftar request lalu hitung notifikasi yang belum dilihat.
  /// Error diabaikan: badge hanya informasi tambahan.
  Future<void> refresh(SwapRequestRepository repository) async {
    if (_loading) return;
    _loading = true;
    try {
      value = unreadTotal(await repository.fetchAll());
    } catch (_) {
      // Offline / sesi habis: biarkan angka terakhir.
    } finally {
      _loading = false;
    }
  }
}
