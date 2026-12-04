import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/swap_requests/logic/swap_request_logic.dart';
import 'package:swapdrobe_mobile/swap_requests/models/swap_request.dart';

import 'fixtures.dart';

void main() {
  group('SwapRequest.fromJson', () {
    test('membaca field utama, label pakaian, dan profil', () {
      final s = SwapRequest.fromJson(
        swapJson(id: 7, role: 'requester', unread: 2),
      );
      expect(s.code, 'SR-0007');
      expect(s.isRequester, isTrue);
      expect(s.other.username, 'zahran');
      expect(s.other.displayName, 'Zahran');
      expect(s.unreadCount, 2);
      expect(
        s.requestedItem!.overviewMeta,
        'Atasan · M · Good · Netral · Unisex',
      );
      expect(s.offeredItem!.formMeta, 'Bawahan · L · Like New');
      // Fallback aturan model kalau server belum mengirim can_edit dkk.
      expect(s.canEdit, isTrue);
      expect(s.canRespond, isFalse);
      expect(s.canDelete, isTrue);
    });

    test('Awaiting exchange tidak bisa dihapus', () {
      expect(swap(id: 1, status: SwapStatus.awaiting).canDelete, isFalse);
    });
  });

  group('logic', () {
    test('formatTanggal & formatWaktu memakai WIB', () {
      final date = DateTime.parse('2026-12-01T18:05:00Z');
      expect(formatTanggal(date), '2 Desember 2026');
      expect(formatWaktu(date), '01.05');
    });

    test('summaryRows menghitung request aktif masuk & keluar', () {
      final rows = summaryRows([
        swap(id: 1, status: SwapStatus.pending),
        swap(id: 2, status: SwapStatus.awaiting),
        swap(id: 3, status: SwapStatus.rejected),
        swap(id: 4, role: 'requester', status: SwapStatus.pending),
      ]);
      expect(rows[0].label, 'Masuk aktif :');
      expect((rows[0].pending, rows[0].awaiting, rows[0].total), (1, 1, 2));
      expect((rows[1].pending, rows[1].awaiting, rows[1].total), (1, 0, 1));
    });

    test('groupIncoming mengelompokkan per pakaian & siklus listing', () {
      final groups = groupIncoming([
        swap(id: 1, status: SwapStatus.pending, unread: 1),
        swap(id: 2, status: SwapStatus.rejected),
        swap(id: 3, status: SwapStatus.pending, cycle: '9:lain'),
        swap(id: 4, requestedId: 11, requestedName: 'Rok', returned: true),
      ]);
      expect(groups, hasLength(3));
      final first = groups.firstWhere(
        (g) => g.name == 'Kemeja Linen' && g.cycleParam.startsWith('5:'),
      );
      expect(first.total, 2);
      expect(first.summary, '1 pending · 1 rejected');
      expect(first.topLabel, 'Pending');
      expect(first.unreadCount, 1);
      final returned = groups.firstWhere((g) => g.name == 'Rok');
      expect(returned.topLabel, 'Dikembalikan ke lemari');
      expect(returned.topStatus, SwapStatus.rejected);
    });

    test('request tanpa siklus memakai token legacy', () {
      final groups = groupIncoming([swap(id: 1, cycle: '')]);
      expect(groups.single.cycleParam, 'legacy');
    });

    test('teks hapus mengikuti peran & status', () {
      expect(
        deleteConfirmText(swap(id: 1, role: 'requester')),
        'Ajuan ini akan dihapus untuk kamu dan penerima.',
      );
      expect(
        deleteButtonLabel(swap(id: 1, role: 'requester')),
        'Batalkan request',
      );
      expect(deleteButtonLabel(swap(id: 1)), 'Hapus dari daftarku');
      expect(bulkDeleteMessage(2), '2 swap request diproses sesuai statusnya.');
    });

    test('showConfirmations hanya untuk status yang relevan', () {
      expect(showConfirmations(swap(id: 1)), isFalse);
      expect(
        showConfirmations(swap(id: 1, status: SwapStatus.awaiting)),
        isTrue,
      );
      expect(
        showConfirmations(swap(id: 1, status: SwapStatus.rejected)),
        isFalse,
      );
    });
  });
}
