import 'dart:async';

import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';

/// Hero carousel Jelajahi (templates/home/partials/hero_carousel.html):
/// 4 slide, berganti otomatis setiap 6 detik.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    required this.onExplore,
    required this.onOffer,
    required this.onWardrobe,
    required this.onCreateOutfit,
    super.key,
  });

  final VoidCallback onExplore;
  final VoidCallback onOffer;
  final VoidCallback onWardrobe;
  final VoidCallback onCreateOutfit;

  static const interval = Duration(seconds: 6);

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  static const _count = 4;
  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    _timer = Timer.periodic(HeroCarousel.interval, (_) {
      if (!mounted || !_controller.hasClients) return;
      _goTo((_index + 1) % _count);
    });
  }

  void _goTo(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      _Slide(
        gradient: const [WdColors.berry, Color(0xFFC65A86), Color(0xFF8F86D6)],
        eyebrow: 'SWAPDROBE · TUKAR, BUKAN BELI',
        title: 'Swap what you have.\nRefresh your wardrobe.',
        lead: 'Atur lemari, rencanakan outfit, dan tukar pakaian. Semua dalam satu tempat.',
        stickers: const ['Like New', 'EU 38', 'Unisex', 'Available'],
        actions: [
          _HeroAction(
            'Mulai jelajahi',
            widget.onExplore,
            primary: true,
            arrow: true,
          ),
          _HeroAction('Tawarkan bajumu', widget.onOffer),
        ],
      ),
      _Slide(
        gradient: const [
          Color(0xFFF6F2E9),
          Color(0xFFD3E8D3),
          Color(0xFFAAD0AE),
        ],
        dark: true,
        eyebrowColor: const Color(0xFF2F5D3A),
        eyebrow: 'PAKAI LAGI, BAGI CERITA BARU.',
        title: 'Pakaian Lama,\nCerita Baru.',
        lead: 'Simpan semua pakaianmu di lemari digital, lalu beri yang jarang dipakai kesempatan kedua.',
        actions: [
          _HeroAction(
            'Buka lemariku',
            widget.onWardrobe,
            primary: true,
            arrow: true,
          ),
        ],
      ),
      _Slide(
        gradient: const [
          Color(0xFFEEEAF6),
          Color(0xFFC1C7D6),
          Color(0xFF8C90D6),
        ],
        dark: true,
        eyebrow: 'MIX & MATCH',
        title: 'Padu-padankan\njadi outfit favorit.',
        lead: 'Pilih sampai 5 pakaian dari lemarimu, simpan sebagai outfit, lalu jadwalkan di Kalender Outfit.',
        stickers: const ['Casual Kampus', '5 pakaian', '5/5 dipilih'],
        actions: [
          _HeroAction('+ Buat outfit', widget.onCreateOutfit, primary: true),
        ],
      ),
      const _Slide(
        gradient: [WdColors.navy, Color(0xFF2A2F82), WdColors.plum],
        eyebrow: 'CARA KERJA',
        title: '3 langkah, lemari makin hidup.',
        steps: [
          ('Simpan di lemari', 'Foto & catat pakaianmu'),
          ('Tawarkan', 'Pilih yang mau ditukar'),
          ('Tukar', 'Sepakati & ketemuan COD'),
        ],
      ),
    ];

    // .home-slide: min-height 22rem dan tumbuh mengikuti isi. PageView butuh
    // tinggi tetap, jadi di layar sempit (teks lebih banyak baris) dibuat lebih
    // tinggi supaya isi slide tidak terpotong.
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final height =
        (width < 400 ? 365.0 : (width < 640 ? 350.0 : 340.0)) *
        textScale.clamp(1.0, 1.3);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: height,
            child: PageView(
              controller: _controller,
              onPageChanged: (index) {
                setState(() => _index = index);
                _restart();
              },
              children: slides,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _count; i++)
              GestureDetector(
                onTap: () => _goTo(i),
                child: Semantics(
                  label: 'Slide ${i + 1}',
                  selected: i == _index,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? WdColors.navy
                          : WdColors.navyAlpha(0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroAction {
  const _HeroAction(
    this.label,
    this.onTap, {
    this.primary = false,
    this.arrow = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool primary;

  /// Ikon panah di kanan label (website: Mulai jelajahi →, Buka lemariku →).
  final bool arrow;
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.gradient,
    required this.eyebrow,
    required this.title,
    this.lead = '',
    this.dark = false,
    this.eyebrowColor,
    this.stickers = const [],
    this.actions = const [],
    this.steps = const [],
  });

  final List<Color> gradient;
  final String eyebrow;
  final String title;
  final String lead;

  /// Teks navy di atas latar terang (slide 2 & 3).
  final bool dark;
  final Color? eyebrowColor;
  final List<String> stickers;
  final List<_HeroAction> actions;
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? WdColors.navy : WdColors.white;
    // Stiker ada di ilustrasi .home-slide__art yang disembunyikan di bawah 768px.
    final showStickers =
        stickers.isNotEmpty && MediaQuery.sizeOf(context).width >= 768;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: WdText.eyebrow.copyWith(
                color: eyebrowColor ?? fg.withValues(alpha: 0.85),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: WdText.heroTitle.copyWith(color: fg, fontSize: 26),
            ),
            if (lead.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                lead,
                style: WdText.body.copyWith(color: fg.withValues(alpha: 0.9)),
              ),
            ],
            if (steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: WdColors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: WdText.body.copyWith(
                            color: WdColors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              steps[i].$1,
                              style: WdText.body.copyWith(
                                color: WdColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              steps[i].$2,
                              style: WdText.small.copyWith(
                                color: WdColors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const Spacer(),
            if (showStickers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sticker in stickers)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: WdColors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          sticker,
                          style: WdText.tiny.copyWith(
                            color: WdColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            if (actions.isNotEmpty)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [for (final action in actions) _actionButton(action)],
              ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(_HeroAction action) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(action.label),
        if (action.arrow) ...[
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ],
    );
    const padding = EdgeInsets.symmetric(horizontal: 20);
    if (!action.primary) {
      // .home-slide__btn-outline: garis putih 2px, latar transparan.
      return OutlinedButton(
        onPressed: action.onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: WdColors.white,
          side: BorderSide(
            color: WdColors.white.withValues(alpha: 0.8),
            width: 2,
          ),
          shape: const StadiumBorder(),
          minimumSize: const Size(0, 44),
          padding: padding,
          textStyle: WdText.button,
        ),
        child: child,
      );
    }
    // Slide terang: tombol navy (.sw-btn-holo). Slide gelap: putih, teks berry
    // (.home-slide__btn-white).
    return FilledButton(
      onPressed: action.onTap,
      style: FilledButton.styleFrom(
        backgroundColor: dark ? WdColors.btnNavy : WdColors.white,
        foregroundColor: dark ? WdColors.white : WdColors.berry,
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 44),
        padding: padding,
        textStyle: WdText.button,
      ),
      child: child,
    );
  }
}
