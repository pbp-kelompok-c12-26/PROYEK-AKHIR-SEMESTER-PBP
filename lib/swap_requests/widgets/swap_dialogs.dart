import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';
import '../../theme/pink_theme.dart';

/// Pop-up "Yakin?" untuk aksi penting (partials/confirm_dialog.html).
/// [danger] = tombol berry (hapus/tolak), selain itu tombol hologram navy.
Future<bool> showSwapConfirmDialog(
  BuildContext context, {
  required String text,
  String yesLabel = 'Ya, lanjutkan',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: WdColors.navyAlpha(0.4),
    builder: (context) => Dialog(
      backgroundColor: context.sw.surface(WdColors.white),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Yakin?',
                style: WdText.title.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Text(text, style: WdText.body),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _PillButton(
                    label: 'Batal',
                    outline: true,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  const SizedBox(width: 8),
                  if (danger)
                    _PillButton(
                      label: yesLabel,
                      color: WdColors.berry,
                      onTap: () => Navigator.of(context).pop(true),
                    )
                  else
                    HoloButton(
                      label: yesLabel,
                      round: true,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Dialog konfirmasi hapus banyak (dialog.sr-bulk-confirm di bulk_toolbar.html).
Future<bool> showBulkDeleteDialog(
  BuildContext context, {
  required int count,
  required String effect,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xFF181B36).withValues(alpha: 0.48),
    builder: (context) => Dialog(
      backgroundColor: context.sw.surface(WdColors.white),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: WdColors.navyAlpha(0.08)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 464),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KONFIRMASI',
                style: WdText.tiny.copyWith(
                  fontSize: 10.4,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.7,
                  color: WdColors.plum,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Yakin?',
                style: WdText.title.copyWith(
                  fontSize: 22,
                  height: 28.8 / 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Kamu akan menghapus '),
                    TextSpan(
                      text: '$count request',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: WdColors.navy,
                      ),
                    ),
                    const TextSpan(text: ' yang dipilih.'),
                  ],
                ),
                style: WdText.body.copyWith(fontSize: 14.4, height: 24 / 14.4),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F5FB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: WdColors.plum.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  effect,
                  style: WdText.small.copyWith(
                    fontSize: 12.5,
                    height: 20 / 12.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _PillButton(
                    label: 'Batal',
                    outline: true,
                    height: 44,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  const SizedBox(width: 10),
                  _PillButton(
                    label: 'Ya, lanjutkan',
                    height: 44,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB53D68), Color(0xFFBD456D)],
                    ),
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.onTap,
    this.outline = false,
    this.color,
    this.gradient,
    this.height = 40,
  });

  final String label;
  final VoidCallback onTap;
  final bool outline;
  final Color? color;
  final Gradient? gradient;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: outline ? WdColors.white : color,
            gradient: outline ? null : gradient,
            borderRadius: BorderRadius.circular(999),
            border: outline
                ? Border.all(color: WdColors.navyAlpha(0.25))
                : null,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: WdText.button.copyWith(
                fontWeight: outline ? FontWeight.w600 : FontWeight.w700,
                color: outline ? WdColors.navy : WdColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
