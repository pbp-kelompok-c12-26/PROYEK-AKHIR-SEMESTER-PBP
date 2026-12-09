import 'package:flutter/material.dart';

import '../digital_wardrobe/data/wardrobe_api.dart';
import '../digital_wardrobe/wardrobe_theme.dart';
import '../digital_wardrobe/widgets/holo.dart';
import '../theme/pink_theme.dart';
import 'app_nav.dart';

/// True kalau server menjawab 404: datanya sudah dihapus atau tidak ada.
bool isNotFoundError(Object error) =>
    error is ApiException && error.status == 404;

/// Halaman "item tidak tersedia", sama dengan templates/404.html di Django.
///
/// Dipakai halaman detail ketika server menjawab 404, misalnya item swap,
/// swap request, atau jadwal outfit yang sudah dihapus.
class NotFoundView extends StatelessWidget {
  const NotFoundView({
    this.title = 'Item ini sudah tidak tersedia',
    this.text =
        'Item yang kamu cari mungkin sudah dihapus oleh pemiliknya, sudah '
        'ditukar, atau tautannya salah. Yuk, cari pakaian lain yang masih '
        'tersedia.',
    super.key,
  });

  final String title;
  final String text;

  /// Tutup semua halaman di atas AppShell lalu buka tab Jelajahi.
  static void openExplore(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppNav.selectTab?.call(0);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    return Center(
      child: ConstrainedBox(
        // max-width: 34rem
        constraints: const BoxConstraints(maxWidth: 544),
        child: Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: context.sw.surface(WdColors.white),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: WdColors.pink.withValues(alpha: 0.3)),
            boxShadow: WdShadows.card,
          ),
          child: Column(
            children: [
              // Garis gradasi di atas kartu (berry -> pink -> plum).
              Container(
                height: 4,
                decoration: const BoxDecoration(gradient: WdGradients.hero),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 40 : 24,
                  wide ? 36 : 28,
                  wide ? 40 : 24,
                  wide ? 40 : 32,
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/burhan_onboarding.png',
                      width: 176,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: 20),
                    const _Eyebrow(),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: WdText.title.copyWith(
                        fontSize: wide ? 30 : 25,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 416),
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: WdText.body.copyWith(
                          color: WdColors.slate,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    _Actions(wide: wide),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label kecil "404 · TIDAK TERSEDIA" (.sw-notfound__eyebrow).
class _Eyebrow extends StatelessWidget {
  const _Eyebrow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: WdColors.blush,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        '404 · TIDAK TERSEDIA',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.3,
          color: WdColors.berry,
        ),
      ),
    );
  }
}

/// Tombol "Jelajahi pakaian lain" (utama) dan "Kembali" (garis).
/// Bertumpuk di layar sempit, berdampingan mulai 640px.
class _Actions extends StatelessWidget {
  const _Actions({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final explore = HoloButton(
      label: 'Jelajahi pakaian lain',
      height: 44,
      expand: !wide,
      onPressed: () => NotFoundView.openExplore(context),
    );
    final back = SizedBox(
      height: 44,
      width: wide ? null : double.infinity,
      child: OutlinedButton(
        onPressed: () => Navigator.of(context).maybePop(),
        style: OutlinedButton.styleFrom(
          foregroundColor: WdColors.navy,
          backgroundColor: context.sw.surface(WdColors.white),
          side: BorderSide(color: WdColors.navy.withValues(alpha: 0.15)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: const Text('Kembali'),
      ),
    );
    if (wide) {
      // Wrap: kalau teks tombol terlalu panjang, tombol kedua turun ke bawah.
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [explore, back],
      );
    }
    return Column(children: [explore, const SizedBox(height: 12), back]);
  }
}
