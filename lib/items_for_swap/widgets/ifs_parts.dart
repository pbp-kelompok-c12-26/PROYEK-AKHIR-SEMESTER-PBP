import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/wardrobe_image.dart';

/// Warna & komponen kecil halaman Items for Swap
/// (static/items_for_swap/css/items_for_swap.css).
class IfsColors {
  IfsColors._();

  static const forest = Color(0xFF40794C); // --sw-forest
  static const availableBg = Color(0xFFE3F1E3);
  static const info = Color(0xFFE6F7FD); // .ifs-info
  static const tableHead = Color(0xFF00007A);
  static const blue = Color(0xFF3A5FA8);
  static const grey = Color(0xFFEEEEEE);
  static const greyText = Color(0xFF555555);
  static const red = Color(0xFFD0114F);
  static const sub = Color(0xFF666666);
  static const empty = Color(0xFF777777);
  static const hasRequest = Color(0xFFEEF4FF);
}

/// .ifs-sub
const ifsSub = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 12.8,
  height: 1.4,
  color: IfsColors.sub,
);

/// Tombol/label kecil berbentuk pil di tabel (.ifs-btn.blue/.grey/.red).
class IfsButton extends StatelessWidget {
  const IfsButton.blue({required this.label, this.onTap, super.key})
    : background = IfsColors.blue,
      foreground = Colors.white;
  const IfsButton.grey({required this.label, this.onTap, super.key})
    : background = IfsColors.grey,
      foreground = IfsColors.greyText;
  const IfsButton.red({required this.label, this.onTap, super.key})
    : background = IfsColors.red,
      foreground = Colors.white;

  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.8,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

/// Label status di halaman detail (.ifs-status / .ifs-status--available).
class IfsStatus extends StatelessWidget {
  const IfsStatus({required this.label, required this.available, super.key});

  final String label;
  final bool available;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: available ? IfsColors.availableBg : WdColors.blush,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w700,
          color: available ? IfsColors.forest : WdColors.berry,
        ),
      ),
    );
  }
}

/// Avatar pemilik (.ifs-owner__avatar): foto, atau huruf pertama username di
/// atas gradasi berry -> pink -> plum.
class OwnerAvatar extends StatelessWidget {
  const OwnerAvatar({
    required this.username,
    required this.picture,
    this.size = 40,
    super.key,
  });

  final String username;
  final String? picture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = username.isEmpty ? '?' : username[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [WdColors.berry, WdColors.pink, WdColors.plum],
        ),
        boxShadow: [
          BoxShadow(
            color: WdColors.pink.withValues(alpha: 0.3),
            spreadRadius: 2,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: picture == null || picture!.isEmpty
          ? Text(
              letter,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: WdColors.white,
              ),
            )
          : Image.network(
              mediaUrl(picture!),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Text(
                letter,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  color: WdColors.white,
                ),
              ),
            ),
    );
  }
}

const _months = [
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

/// Format tanggal Django "j F Y" (bahasa Indonesia), mis. "5 Desember 2026".
String formatLongDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';
