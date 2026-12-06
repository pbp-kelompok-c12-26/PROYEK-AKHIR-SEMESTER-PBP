import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../config.dart';
import '../wardrobe_theme.dart';
import '../../theme/pink_theme.dart';

/// Lengkapi URL foto dari server.
/// - Path relatif (/media/...) diberi alamat backend.
/// - Foto di domain backend yang ditulis http:// diubah ke https:// kalau backend
///   memakai HTTPS (Android memblokir http biasa).
String mediaUrl(String url) {
  if (url.isEmpty) return '';
  if (url.startsWith('/')) return '$baseUrl$url';
  final base = Uri.tryParse(baseUrl);
  final uri = Uri.tryParse(url);
  if (base != null &&
      uri != null &&
      base.scheme == 'https' &&
      uri.scheme == 'http' &&
      uri.host == base.host) {
    return uri.replace(scheme: 'https').toString();
  }
  return url;
}

/// Foto pakaian dengan cache di perangkat (tetap tampil saat offline).
class WardrobeImage extends StatelessWidget {
  const WardrobeImage({
    required this.url,
    this.fit = BoxFit.cover,
    this.opacity = 1,
    this.semanticLabel,
    super.key,
  });

  final String url;
  final BoxFit fit;
  final double opacity;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved = mediaUrl(url);
    if (resolved.isEmpty) return const _ImagePlaceholder();
    final image = CachedNetworkImage(
      imageUrl: resolved,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, _) => const _ImagePlaceholder(),
      errorWidget: (context, _, _) => const _ImagePlaceholder(broken: true),
    );
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: opacity >= 1 ? image : Opacity(opacity: opacity, child: image),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({this.broken = false});

  final bool broken;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.sw.photo(WdColors.cream),
      child: Center(
        child: Icon(
          broken
              ? Icons.image_not_supported_outlined
              : Icons.checkroom_outlined,
          color: WdColors.navyAlpha(0.2),
          size: 28,
        ),
      ),
    );
  }
}
