import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import 'ifs_parts.dart';
import '../../theme/pink_theme.dart';

/// Pop-up "Kembalikan ke lemari?".
///
/// [fromDetail] = gaya .ifs-return-dialog di halaman detail; selain itu gaya
/// .ifs-dialog di tabel Item Swap Saya (catatan dan tombolnya sedikit berbeda).
Future<bool> confirmReturnToWardrobe(
  BuildContext context, {
  required String name,
  bool fromDetail = false,
}) async {
  final result = await _showIfsDialog(
    context,
    maxWidth: fromDetail ? 384 : 420,
    radius: 16,
    padding: const EdgeInsets.all(24),
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Kembalikan ke lemari?',
          style: WdText.title.copyWith(
            fontWeight: fromDetail ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          fromDetail
              ? '“$name” akan dihapus dari daftar swap dan kembali ke lemari pribadimu.'
              : '"$name" akan dihapus dari daftar swap dan kembali ke lemari pribadimu.',
          style: WdText.body,
        ),
        const SizedBox(height: 8),
        Text(
          fromDetail
              ? 'Request yang masih aktif untuk item ini akan berubah menjadi Rejected. Request Completed tidak terpengaruh.'
              : 'Request aktif untuk item ini akan berubah menjadi Rejected. Request Completed tidak terpengaruh.',
          style: fromDetail ? WdText.small : ifsSub,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: fromDetail
              ? [
                  _PillButton(
                    label: 'Batal',
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  const SizedBox(width: 8),
                  _PillButton(
                    label: 'Ya, kembalikan',
                    color: WdColors.berry,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ]
              : [
                  IfsButton.grey(
                    label: 'Batal',
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  const SizedBox(width: 8),
                  IfsButton.red(
                    label: 'Ya, kembalikan',
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ],
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Pop-up "Publish ke items for swap?" (form.html, .ifs-publish-dialog).
Future<bool> confirmPublish(
  BuildContext context, {
  required String name,
}) async {
  final result = await _showIfsDialog(
    context,
    maxWidth: 416,
    radius: 24,
    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
    shadow: [
      BoxShadow(
        color: WdColors.navyAlpha(0.45),
        offset: const Offset(0, 24),
        blurRadius: 48,
        spreadRadius: -20,
      ),
    ],
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Publish ke items for swap?',
          style: WdText.title.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          '"$name" akan hilang dari lemarimu dan tampil untuk pengguna lain. '
          'Kamu masih bisa mengembalikannya nanti.',
          style: WdText.body.copyWith(height: 22 / 14),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 10,
          runSpacing: 10,
          children: [
            _PillButton(
              label: 'Batal',
              height: 44,
              minWidth: 104,
              borderAlpha: 0.2,
              onTap: () => Navigator.of(context).pop(false),
            ),
            SizedBox(
              height: 44,
              child: HoloButton(
                label: 'Publish',
                round: true,
                height: 44,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<bool?> _showIfsDialog(
  BuildContext context, {
  required double maxWidth,
  required double radius,
  required EdgeInsets padding,
  required WidgetBuilder builder,
  List<BoxShadow>? shadow,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: WdColors.navyAlpha(0.4),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Container(
              decoration: BoxDecoration(
                color: context.sw.surface(WdColors.white),
                borderRadius: BorderRadius.circular(radius),
                boxShadow: shadow ?? WdShadows.dialog,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(padding: padding, child: builder(context)),
              ),
            ),
          ),
        ),
      ),
    ),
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
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.onTap,
    this.color,
    this.height = 40,
    this.minWidth = 0,
    this.borderAlpha = 0.15,
  });

  final String label;
  final VoidCallback onTap;
  final Color? color;
  final double height;
  final double minWidth;
  final double borderAlpha;

  @override
  Widget build(BuildContext context) {
    final filled = color != null;
    return Material(
      color: color ?? WdColors.white,
      shape: StadiumBorder(
        side: filled
            ? BorderSide.none
            : BorderSide(color: WdColors.navyAlpha(borderAlpha)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth, minHeight: height),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: WdText.button.copyWith(
                  fontWeight: FontWeight.w700,
                  color: filled ? WdColors.white : WdColors.navy,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
