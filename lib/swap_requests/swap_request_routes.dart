import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../digital_wardrobe/wardrobe_theme.dart';
import '../digital_wardrobe/widgets/common.dart';
import '../outfit_calendar/session.dart';
import 'data/swap_request_repository.dart';
import 'screens/item_requests_screen.dart';
import 'screens/swap_request_detail_screen.dart';
import 'screens/swap_request_form_screen.dart';
import 'state/swap_unread_counter.dart';

/// Pintu masuk modul Swap Request untuk modul lain.
///
/// Contoh dari kartu katalog Jelajahi (tombol "Ajukan swap"):
/// ```dart
/// openSwapRequestForm(context, requestedItemId: listing.clothingItem.id);
/// ```
/// `requestedItemId` adalah ID pakaian (ClothingItem), sama dengan
/// `?item=<id>` pada URL /swap-requests/new/ di website.
Future<void> openSwapRequestForm(
  BuildContext context, {
  required int requestedItemId,
}) {
  return Navigator.of(context).push(
    _route(SwapRequestFormScreen.create(requestedItemId: requestedItemId)),
  );
}

/// Buka detail satu swap request.
Future<void> openSwapRequestDetail(BuildContext context, int swapId) {
  return Navigator.of(context)
      .push(_route(SwapRequestDetailScreen(swapId: swapId)));
}

/// Buka halaman "Orang-orang yang tertarik dengan ..." untuk pakaian milikku.
Future<void> openItemRequests(
  BuildContext context, {
  required int itemId,
  String? cycle,
}) {
  return Navigator.of(context)
      .push(_route(ItemRequestsScreen(itemId: itemId, cycle: cycle)));
}

/// Buka form edit request (hanya pengirim, selama Pending).
Future<bool?> openSwapRequestEdit(BuildContext context, int swapId) {
  return Navigator.of(context)
      .push<bool>(_route(SwapRequestFormScreen.edit(swapId: swapId)));
}

MaterialPageRoute<T> _route<T>(Widget screen) =>
    MaterialPageRoute<T>(builder: (_) => WardrobeTheme(child: screen));

/// Navigasi ke tab lain di AppShell (diisi oleh main.dart).
class SwapRequestNav {
  SwapRequestNav._();

  /// Pindah ke tab Jelajahi (tombol "→ Jelajahi pakaian" & "Kembali jelajahi").
  static VoidCallback? openExplore;

  /// Tutup semua halaman Swap Request lalu buka tab Jelajahi.
  static void goToExplore(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    openExplore?.call();
  }

  /// Bertambah setiap tab Request dibuka; halaman daftar memuat ulang datanya.
  static final reloadSignal = ValueNotifier<int>(0);

  static void requestReload() => reloadSignal.value++;
}

/// Repository Swap Request dengan sesi login yang sama (CookieRequest).
SwapRequestRepository swapRepositoryOf(BuildContext context) =>
    SwapRequestRepository(WardrobeApi(context.read<CookieRequest>()));

/// Perbarui badge notifikasi di tab Request.
void refreshSwapBadge(BuildContext context) {
  SwapUnreadCounter.instance.refresh(swapRepositoryOf(context));
}

/// Tangani error aksi/muat: sesi habis -> Login, selain itu toast pesan error.
Future<void> handleSwapError(BuildContext context, Object error) async {
  if (error is SessionExpiredException) {
    await goToLoginAfterSessionExpired(context);
    return;
  }
  if (!context.mounted) return;
  showWardrobeToast(context, swapErrorMessage(error));
}

/// Pesan error yang ditampilkan (sama dengan interactions.js di website).
String swapErrorMessage(Object error) {
  if (error is NetworkException) {
    return 'Koneksi terputus. Request belum berhasil dikirim. Coba lagi.';
  }
  if (error is ApiException) return error.message;
  if (error is SessionExpiredException) return error.message;
  return 'Aksi belum berhasil diproses.';
}
