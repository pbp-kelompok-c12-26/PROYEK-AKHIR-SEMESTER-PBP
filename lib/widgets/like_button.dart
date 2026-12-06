import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../digital_wardrobe/wardrobe_theme.dart';

const _heartPath =
    'M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 '
    '7.78l1.06 1.06L12 21l7.78-7.55 1.06-1.06a5.5 5.5 0 0 0 0-7.78Z';

/// Warna latar tombol saat disukai ([data-liked="true"] .sw-like__btn).
const likedPink = Color(0xFFD50959);

/// Ikon hati website: garis navy, isi gradasi pink-putih-biru saat disukai.
class LikeHeart extends StatelessWidget {
  const LikeHeart({required this.liked, this.size = 28, super.key});

  final bool liked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = liked ? 'url(#g)' : 'none';
    return SvgPicture.string(
      '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
      '<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1">'
      '<stop offset="0%" stop-color="#F6A9C4"/>'
      '<stop offset="52%" stop-color="#FFF9FB"/>'
      '<stop offset="100%" stop-color="#A9C8FF"/>'
      '</linearGradient></defs>'
      '<path d="$_heartPath" fill="$fill" stroke="#171F63" stroke-width="1.65" '
      'stroke-linecap="round" stroke-linejoin="round"/></svg>',
      width: size,
      height: size,
    );
  }
}

/// Tombol like bundar di pojok foto (home/partials/like_button.html, .sw-like).
/// [compact] = .sw-like--compact (36px, ikon 24px).
class LikeButton extends StatelessWidget {
  const LikeButton({
    required this.liked,
    required this.onPressed,
    required this.itemName,
    this.compact = false,
    super.key,
  });

  final bool liked;
  final VoidCallback? onPressed;
  final String itemName;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 36.0 : 44.0;
    return Semantics(
      button: true,
      toggled: liked,
      label: liked ? 'Hapus $itemName dari pakaian disukai' : 'Sukai $itemName',
      child: Material(
        color: liked ? likedPink : WdColors.white,
        shape: const CircleBorder(),
        elevation: 0,
        shadowColor: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: WdColors.navyAlpha(0.05), spreadRadius: 1),
              ],
            ),
            alignment: Alignment.center,
            child: LikeHeart(liked: liked, size: compact ? 24 : 28),
          ),
        ),
      ),
    );
  }
}

/// Website menampilkan tombol like hanya untuk listing available milik orang
/// lain, atau listing yang sudah disukai.
bool canShowLike({
  required bool available,
  required bool isMine,
  required bool liked,
}) => (available && !isMine) || liked;
