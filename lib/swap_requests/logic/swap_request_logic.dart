import '../models/swap_request.dart';

/// Aturan tampilan Swap Request yang disalin dari swap_requests/views.py,
/// supaya hasil di aplikasi sama dengan website.

const _bulan = [
  '',
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Waktu Indonesia Barat (UTC+7), seperti timezone.get_fixed_timezone(7 * 60).
DateTime toWib(DateTime value) => value.toUtc().add(const Duration(hours: 7));

/// views.format_tanggal: "4 Desember 2026".
String formatTanggal(DateTime? value) {
  if (value == null) return '';
  final wib = toWib(value);
  return '${wib.day} ${_bulan[wib.month]} ${wib.year}';
}

/// Jam di detail: "14.05" (strftime('%H.%M')).
String formatWaktu(DateTime? value) {
  if (value == null) return '';
  final wib = toWib(value);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(wib.hour)}.${two(wib.minute)}';
}

/// Tab "Request masuk" (masuk) dan "Request kamu" (kamu).
enum SwapTab { masuk, kamu }

/// INCOMING_FILTERS / OUTGOING_FILTERS (urutan sama dengan website).
const incomingFilters = <(String, String)>[
  ('', 'Semua status'),
  (SwapStatus.pending, 'Pending'),
  (SwapStatus.awaiting, 'Awaiting exchange'),
  (SwapStatus.completed, 'Completed'),
  (SwapStatus.rejected, 'Rejected'),
];

const outgoingFilters = <(String, String)>[
  ('', 'Semua status'),
  (SwapStatus.pending, 'Pending'),
  (SwapStatus.rejected, 'Rejected'),
  (SwapStatus.awaiting, 'Awaiting exchange'),
  (SwapStatus.completed, 'Completed'),
];

List<(String, String)> filtersFor(SwapTab tab) =>
    tab == SwapTab.kamu ? outgoingFilters : incomingFilters;

/// STATUS_PRIORITY: urutan status terpenting untuk ringkasan per pakaian.
const statusPriority = [
  SwapStatus.completed,
  SwapStatus.awaiting,
  SwapStatus.pending,
  SwapStatus.rejected,
];

/// Satu baris ringkasan di banner ("Masuk aktif :", "Keluar aktif :").
class SummaryRow {
  const SummaryRow(this.label, this.pending, this.awaiting);

  final String label;
  final int pending;
  final int awaiting;

  int get total => pending + awaiting;
}

/// Request yang diterima pengguna (pengguna = pemilik pakaian).
List<SwapRequest> incomingOf(List<SwapRequest> all) =>
    all.where((s) => s.isOwner).toList();

/// Request yang dikirim pengguna.
List<SwapRequest> outgoingOf(List<SwapRequest> all) =>
    all.where((s) => s.isRequester).toList();

/// request_summary_rows di views._index_context.
List<SummaryRow> summaryRows(List<SwapRequest> all) {
  int count(List<SwapRequest> list, String status) =>
      list.where((s) => s.status == status).length;
  final incoming = incomingOf(all);
  final outgoing = outgoingOf(all);
  return [
    SummaryRow(
      'Masuk aktif :',
      count(incoming, SwapStatus.pending),
      count(incoming, SwapStatus.awaiting),
    ),
    SummaryRow(
      'Keluar aktif :',
      count(outgoing, SwapStatus.pending),
      count(outgoing, SwapStatus.awaiting),
    ),
  ];
}

/// Jumlah perubahan status yang belum dilihat (context_processors.swap_request_unread_count).
int unreadTotal(List<SwapRequest> all) =>
    all.fold(0, (sum, swap) => sum + swap.unreadCount);

/// Urutan terbaru dulu (order_by('-created_at', '-pk')).
List<SwapRequest> newestFirst(Iterable<SwapRequest> list) {
  final sorted = list.toList();
  sorted.sort((a, b) {
    final byDate = (b.createdAt ?? DateTime(0)).compareTo(
      a.createdAt ?? DateTime(0),
    );
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  });
  return sorted;
}

/// Kelompok request masuk untuk satu pakaian (satu siklus listing).
class IncomingGroup {
  const IncomingGroup({
    required this.item,
    required this.name,
    required this.cycleParam,
    required this.requests,
    required this.summary,
    required this.topStatus,
    required this.topLabel,
    required this.returnedToWardrobe,
  });

  final SwapItem? item;
  final String name;

  /// Nilai ?cycle= untuk halaman request per pakaian.
  final String cycleParam;
  final List<SwapRequest> requests;

  /// "2 pending · 1 rejected"
  final String summary;

  /// Status yang ditampilkan di badge (Rejected kalau listing dikembalikan).
  final String topStatus;
  final String topLabel;

  /// Badge kuning "Dikembalikan ke lemari" (.sr-status--returned).
  final bool returnedToWardrobe;

  int get total => requests.length;
  int get unreadCount => requests.fold(0, (sum, s) => sum + s.unreadCount);
}

/// Pengelompokan "Request masuk" per pakaian & siklus listing (views._index_context).
List<IncomingGroup> groupIncoming(List<SwapRequest> incoming) {
  final grouped = <String, List<SwapRequest>>{};
  for (final swap in newestFirst(incoming)) {
    final itemId = swap.requestedItem?.id;
    final String key;
    if (swap.listingCycleKey.isNotEmpty) {
      key = 'cycle|$itemId|${swap.listingCycleKey}';
    } else if (itemId != null) {
      key = 'legacy|$itemId';
    } else {
      key = 'deleted|${swap.requestedItemName}';
    }
    grouped.putIfAbsent(key, () => []).add(swap);
  }
  return grouped.values.map((swaps) {
    final counts = <String, int>{};
    for (final s in swaps) {
      counts[s.status] = (counts[s.status] ?? 0) + 1;
    }
    final top = statusPriority.firstWhere(
      (status) => (counts[status] ?? 0) > 0,
      orElse: () => SwapStatus.rejected,
    );
    final returned = swaps.any((s) => s.returnedToWardrobe);
    final first = swaps.first;
    return IncomingGroup(
      item: first.requestedItem,
      name: first.requestedItemName,
      cycleParam: first.listingCycleKey.isNotEmpty
          ? first.listingCycleKey
          : 'legacy',
      requests: swaps,
      summary: statusPriority
          .where((status) => (counts[status] ?? 0) > 0)
          .map(
            (status) =>
                '${counts[status]} ${SwapStatus.label(status).toLowerCase()}',
          )
          .join(' · '),
      topStatus: returned ? SwapStatus.rejected : top,
      topLabel: returned ? 'Dikembalikan ke lemari' : SwapStatus.label(top),
      returnedToWardrobe: returned,
    );
  }).toList();
}

/// Teks dialog konfirmasi hapus di detail (data-confirm di detail.html).
String deleteConfirmText(SwapRequest swap) {
  if (swap.status == SwapStatus.pending && swap.isOwner) {
    return 'Request akan ditolak dan dihapus dari daftar masukmu. '
        'Pengirim tetap melihat status Rejected.';
  }
  if (swap.status == SwapStatus.pending && swap.isRequester) {
    return 'Ajuan ini akan dihapus untuk kamu dan penerima.';
  }
  return 'Request akan dihapus dari daftarmu saja.';
}

/// Label tombol hapus di detail.
String deleteButtonLabel(SwapRequest swap) =>
    swap.status == SwapStatus.pending && swap.isRequester
    ? 'Batalkan request'
    : 'Hapus dari daftarku';

/// Teks efek di dialog hapus banyak (bulk_delete.js).
String bulkDeleteEffect(SwapTab tab) => tab == SwapTab.masuk
    ? 'Request Pending yang masuk akan ditolak; status lain hanya dihapus dari daftar kamu.'
    : 'Request Pending yang kamu kirim akan dihapus untuk kedua pihak; status lain hanya dihapus dari daftar kamu.';

/// Pesan hasil hapus banyak (views.bulk_delete).
String bulkDeleteMessage(int processed) => processed > 0
    ? '$processed swap request diproses sesuai statusnya.'
    : 'Tidak ada request terpilih yang bisa dihapus. Awaiting exchange tidak dapat dihapus.';

/// Pesan setelah konfirmasi penyelesaian disimpan (views.confirm).
String confirmResultMessage(SwapRequest swap) {
  switch (swap.status) {
    case SwapStatus.completed:
      return 'Pertukaran selesai! Pakaian barumu sudah masuk ke Lemari Saya.';
    case SwapStatus.rejected:
      return 'Pertukaran dibatalkan. Request lain untuk pakaian ini tetap bisa diproses.';
    default:
      return 'Pilihan tersimpan. Menunggu pihak lain memilih Selesai swap.';
  }
}

/// Panel "Konfirmasi Penyelesaian" tampil? (views._detail_context.show_confirmations)
bool showConfirmations(SwapRequest swap) =>
    swap.status == SwapStatus.awaiting ||
    swap.status == SwapStatus.completed ||
    (swap.status == SwapStatus.rejected &&
        (swap.requesterConfirmation.isNotEmpty ||
            swap.ownerConfirmation.isNotEmpty));

/// Teks pilihan konfirmasi ("Selesai swap", "Batalkan swap", atau kosong).
String confirmationLabel(String value) => SwapConfirm.choices[value] ?? '';
