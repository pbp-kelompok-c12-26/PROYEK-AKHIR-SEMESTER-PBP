import 'package:flutter/material.dart';

import '../wardrobe_theme.dart';
import '../../theme/pink_theme.dart';

/// Pop-up konfirmasi hapus pakaian (partials/delete_modal.html, kind = item).
/// [outfitCount] > 0 menampilkan catatan bahwa pakaian tetap tampil di outfit.
Future<bool> confirmDeleteItem(
  BuildContext context, {
  required String name,
  required int outfitCount,
}) {
  return _showDeleteDialog(
    context,
    title: 'Yakin hapus pakaian ini?',
    body: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: name, style: _nameStyle),
          const TextSpan(text: ' akan dihapus dari lemarimu.'),
        ],
      ),
      style: WdText.body,
    ),
    notes: [
      if (outfitCount > 0)
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Pakaian ini dipakai di '),
              TextSpan(text: '$outfitCount', style: _bold),
              const TextSpan(
                text:
                    ' outfit. Setelah dihapus, pakaian tetap tampil di outfit & '
                    'Kalender Outfit dengan status ',
              ),
              const TextSpan(text: '"Sudah dihapus dari lemari"', style: _bold),
              const TextSpan(text: '.'),
            ],
          ),
          style: _noteStyle,
        ),
    ],
  );
}

/// Pop-up konfirmasi hapus outfit (delete_modal.html, kind = outfit), termasuk
/// peringatan jadwal Kalender Outfit (mendatang ikut terhapus, riwayat tetap).
Future<bool> confirmDeleteOutfit(
  BuildContext context, {
  required String name,
  required int upcoming,
  required int history,
}) {
  return _showDeleteDialog(
    context,
    title: 'Yakin hapus outfit ini?',
    body: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: name, style: _nameStyle),
          const TextSpan(
            text: ' akan dihapus permanen. Pakaian di dalamnya tetap ada di lemarimu.',
          ),
        ],
      ),
      style: WdText.body,
    ),
    notes: [
      if (upcoming > 0 || history > 0)
        Text.rich(
          TextSpan(
            children: [
              if (upcoming > 0) ...[
                const TextSpan(text: 'Outfit ini terjadwal di '),
                TextSpan(text: '$upcoming', style: _bold),
                const TextSpan(
                  text:
                      ' jadwal mendatang di Kalender Outfit. Jadwal tersebut ',
                ),
                const TextSpan(text: 'ikut terhapus', style: _bold),
                const TextSpan(text: '.'),
              ],
              if (upcoming > 0 && history > 0) const TextSpan(text: '\n'),
              if (history > 0) ...[
                const TextSpan(text: 'Ada '),
                TextSpan(text: '$history', style: _bold),
                const TextSpan(
                  text: ' riwayat pemakaian yang tetap tersimpan di Kalender Outfit dengan status ',
                ),
                const TextSpan(text: '"Outfit sudah dihapus"', style: _bold),
                const TextSpan(text: '.'),
              ],
            ],
          ),
          style: _noteStyle,
        ),
    ],
  );
}

/// Pop-up konfirmasi hapus banyak (partials/bulk_delete.html).
Future<bool> confirmBulkDelete(BuildContext context, {required int count}) {
  return _showDeleteDialog(
    context,
    title: 'Yakin hapus $count pakaian?',
    body: const Text(
      'Pakaian terpilih akan dihapus dari lemarimu.',
      style: WdText.body,
    ),
    notes: [
      const Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text:
                  'Pakaian yang sudah dipakai di outfit atau Kalender Outfit tetap '
                  'tampil di sana dengan status ',
            ),
            TextSpan(text: '"Sudah dihapus dari lemari"', style: _bold),
            TextSpan(text: '.'),
          ],
        ),
        style: _noteStyle,
      ),
    ],
  );
}

const _bold = TextStyle(fontWeight: FontWeight.w700);
final _nameStyle = WdText.body.copyWith(
  color: WdColors.navy,
  fontWeight: FontWeight.w600,
);
const _noteStyle = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 14,
  height: 20 / 14,
  color: WdColors.navy,
);

Future<bool> _showDeleteDialog(
  BuildContext context, {
  required String title,
  required Widget body,
  List<Widget> notes = const [],
}) async {
  final confirmed = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: WdColors.navyAlpha(0.4), // .wd-dialog__backdrop
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) =>
        _DeleteDialog(title: title, body: body, notes: notes),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
  return confirmed ?? false;
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({
    required this.title,
    required this.body,
    required this.notes,
  });

  final String title;
  final Widget body;
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Material(
              color: context.sw.surface(WdColors.white),
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              elevation: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(boxShadow: WdShadows.dialog),
                child: Stack(
                  children: [
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(gradient: WdGradients.stripe),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(title, style: WdText.title),
                          const SizedBox(height: 16),
                          body,
                          for (final note in notes) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: WdColors.blush,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: note,
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _DialogButton(
                                label: 'Batal',
                                onTap: () => Navigator.of(context).pop(false),
                              ),
                              const SizedBox(width: 8),
                              _DialogButton(
                                label: 'Ya, hapus',
                                danger: true,
                                autofocus: true,
                                onTap: () => Navigator.of(context).pop(true),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.onTap,
    this.danger = false,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool danger;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        autofocus: autofocus,
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: danger ? WdColors.berry : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: danger ? null : Border.all(color: WdColors.navyAlpha(0.2)),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: WdText.button.copyWith(
                color: danger ? WdColors.white : WdColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
