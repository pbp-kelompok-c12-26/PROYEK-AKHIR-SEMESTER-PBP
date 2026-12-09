import 'dart:async';

import 'package:flutter/material.dart';

import '../../digital_wardrobe/wardrobe_theme.dart';
import '../../digital_wardrobe/widgets/holo.dart';

/// Warna token website yang hanya dipakai hero (static/css/base.css).
class _HeroColors {
  static const forest = Color(0xFF40794C); // --sw-forest
  static const mint = Color(0xFFAAD0AE); // --sw-mint
  static const lavender = Color(0xFFC1C7D6); // --sw-lavender
}

/// Hero carousel Jelajahi (templates/home/partials/hero_carousel.html +
/// home.css): 4 slide yang bisa di-swipe, berganti otomatis setiap 6 detik,
/// titik penanda di kiri bawah dan tombol panah di kanan bawah slide.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    required this.onExplore,
    required this.onOffer,
    required this.onWardrobe,
    required this.onCreateOutfit,
    required this.onRequests,
    super.key,
  });

  final VoidCallback onExplore;
  final VoidCallback onOffer;
  final VoidCallback onWardrobe;
  final VoidCallback onCreateOutfit;
  final VoidCallback onRequests;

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
      _goTo(_index + 1);
    });
  }

  void _goTo(int index) {
    final target = (index + _count) % _count;
    _controller.animateToPage(
      target,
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

  List<Widget> _slides(bool wide) => [
    _SwapSlide(
      wide: wide,
      onExplore: widget.onExplore,
      onOffer: widget.onOffer,
    ),
    _LightSlide(
      wide: wide,
      gradient: const [Color(0xFFF6F2E9), Color(0xFFD3E8D3), _HeroColors.mint],
      accent: _HeroColors.forest,
      eyebrow: 'PAKAI LAGI, BAGI CERITA BARU.',
      line1: 'Pakaian Lama,',
      line2: 'Cerita Baru.',
      lead:
          'Simpan semua pakaianmu di lemari digital, lalu beri yang jarang '
          'dipakai kesempatan kedua.',
      button: HoloButton(
        label: 'Buka lemariku',
        trailingIcon: Icons.arrow_forward_rounded,
        fontWeight: FontWeight.w700,
        round: true,
        height: wide ? 44 : 36,
        onPressed: widget.onWardrobe,
      ),
    ),
    _LightSlide(
      wide: wide,
      gradient: const [
        Color(0xFFEEEAF6),
        _HeroColors.lavender,
        Color(0xFF8C90D6),
      ],
      accent: WdColors.plum,
      eyebrow: 'MIX & MATCH',
      line1: 'Padu-padankan',
      line2: 'jadi outfit favorit.',
      lead:
          'Pilih sampai 5 pakaian dari lemarimu, simpan sebagai outfit, lalu '
          'jadwalkan di Kalender Outfit.',
      button: HoloButton(
        label: '+ Buat outfit',
        fontWeight: FontWeight.w700,
        round: true,
        height: wide ? 44 : 36,
        onPressed: widget.onCreateOutfit,
      ),
    ),
    _StepsSlide(wide: wide, onRequests: widget.onRequests),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= WdBreakpoints.sm;
    // Semua slide setinggi slide tertinggi, jadi tingginya diukur dari salinan
    // tak terlihat semua slide yang ditumpuk; PageView mengisi tinggi itu.
    // Mulai 640px min-height 20rem seperti website; di HP tanpa tinggi minimum
    // supaya banner melebar (tidak memanjang ke bawah).
    final minHeight = wide ? 320.0 : 0.0;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59171F63),
            offset: Offset(0, 10),
            blurRadius: 30,
            spreadRadius: -12,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            ExcludeSemantics(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0,
                  child: Stack(
                    children: [
                      for (final slide in _slides(wide))
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: minHeight,
                            minWidth: double.infinity,
                          ),
                          child: slide,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() => _index = index);
                  _restart();
                },
                children: _slides(wide),
              ),
            ),
            // .home-hero__dots: kiri bawah, putih.
            Positioned(
              left: wide ? 40 : 24,
              bottom: 16,
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++)
                    Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                      child: Semantics(
                        button: true,
                        selected: i == _index,
                        label: 'Tampilkan slide ${i + 1}',
                        child: GestureDetector(
                          onTap: () {
                            _goTo(i);
                            _restart();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: i == _index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: WdColors.white.withValues(
                                alpha: i == _index ? 1 : 0.5,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // .home-hero__controls: tombol panah bulat di kanan bawah.
            Positioned(
              right: wide ? 24 : 16,
              bottom: 12,
              child: Row(
                children: [
                  _ArrowButton(
                    size: wide ? 40 : 34,
                    icon: Icons.chevron_left_rounded,
                    label: 'Slide sebelumnya',
                    onTap: () {
                      _goTo(_index - 1);
                      _restart();
                    },
                  ),
                  const SizedBox(width: 8),
                  _ArrowButton(
                    size: wide ? 40 : 34,
                    icon: Icons.chevron_right_rounded,
                    label: 'Slide berikutnya',
                    onTap: () {
                      _goTo(_index + 1);
                      _restart();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// .home-hero__arrow: lingkaran putih (40px, 34px di HP), ikon navy.
class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.size,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final double size;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: WdColors.white.withValues(alpha: 0.9),
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: const Color(0x33000000),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: size * 0.55, color: WdColors.navy),
          ),
        ),
      ),
    );
  }
}

/// Teks gaya website untuk slide.
class _HeroText {
  static TextStyle eyebrow(bool wide, Color color) => TextStyle(
    fontFamily: 'Poppins',
    fontSize: wide ? 12 : 10,
    height: wide ? 16 / 12 : null,
    fontWeight: FontWeight.w600,
    letterSpacing: (wide ? 12 : 10) * (wide ? 0.28 : 0.2),
    color: color,
  );

  /// .home-slide__title / .home-steps__title.
  static TextStyle title(bool wide, Color color) => TextStyle(
    fontFamily: 'Poppins',
    fontSize: wide ? 36 : 22,
    height: wide ? 40 / 36 : 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: (wide ? 36 : 22) * -0.025,
    color: color,
  );

  /// .home-slide__lead.
  static TextStyle lead(bool wide, Color color) => TextStyle(
    fontFamily: 'Poppins',
    fontSize: wide ? 16 : 13,
    height: wide ? 24 / 16 : 18 / 13,
    color: color,
  );

  /// Teks tombol slide (lebih kecil di HP supaya dua tombol muat sebaris).
  static TextStyle button(bool wide) => TextStyle(
    fontFamily: 'Poppins',
    fontSize: wide ? 14 : 12,
    height: wide ? 20 / 14 : 16 / 12,
    fontWeight: FontWeight.w700,
  );

  /// Jarak antarbagian slide: [big] di desktop, versi rapat di HP.
  static double gap(bool wide, double big) => wide ? big : big * 0.6;
}

/// Latar slide: gradasi + cahaya buram (.home-slide__glow-*).
class _SlideBackground extends StatelessWidget {
  const _SlideBackground({
    required this.gradient,
    required this.child,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.glows = const [],
  });

  final List<Color> gradient;
  final Alignment begin;
  final Alignment end;
  final List<_Glow> glows;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: begin, end: end, colors: gradient),
      ),
      child: Stack(
        children: [
          for (final glow in glows)
            Positioned(
              left: glow.left,
              top: glow.top,
              right: glow.right,
              bottom: glow.bottom,
              child: IgnorePointer(
                child: Container(
                  width: glow.size,
                  height: glow.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [glow.color, glow.color.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _Glow {
  const _Glow({
    required this.size,
    required this.color,
    this.left,
    this.top,
    this.right,
    this.bottom,
  });

  final double size;
  final Color color;
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
}

/// Padding .home-slide__grid / .home-steps, isi di tengah secara vertikal.
/// Di HP lebih rapat, dengan ruang bawah untuk titik & tombol panah.
EdgeInsets _slidePadding(bool wide) => wide
    ? const EdgeInsets.symmetric(horizontal: 40, vertical: 32)
    : const EdgeInsets.fromLTRB(20, 20, 20, 58);

/// Ukuran tombol slide: 44px (36px di HP).
Size _buttonSize(bool wide) => Size(0, wide ? 44 : 36);
EdgeInsets _buttonPadding(bool wide) =>
    EdgeInsets.symmetric(horizontal: wide ? 20 : 12);

/// Slide 1: SWAP WHAT YOU HAVE (.home-slide--swap).
class _SwapSlide extends StatelessWidget {
  const _SwapSlide({
    required this.wide,
    required this.onExplore,
    required this.onOffer,
  });

  final bool wide;
  final VoidCallback onExplore;
  final VoidCallback onOffer;

  @override
  Widget build(BuildContext context) {
    final buttonText = _HeroText.button(wide);
    return _SlideBackground(
      gradient: const [WdColors.berry, Color(0xFFC65A86), Color(0xFF8F86D6)],
      glows: const [
        _Glow(size: 288, color: Color(0x40FFFFFF), left: -64, top: -96),
        _Glow(size: 320, color: Color(0x809FB4F0), right: 40, bottom: -112),
      ],
      child: Padding(
        padding: _slidePadding(wide),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SWAPDROBE · TUKAR, BUKAN BELI',
                style: _HeroText.eyebrow(wide, const Color(0xCCFFFFFF)),
              ),
              SizedBox(height: _HeroText.gap(wide, 16)),
              Text(
                'Swap what you have.\nRefresh your wardrobe.',
                style: _HeroText.title(wide, WdColors.white),
              ),
              SizedBox(height: _HeroText.gap(wide, 16)),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Text(
                  'Atur lemari, rencanakan outfit, dan tukar pakaian. '
                  'Semua dalam satu tempat.',
                  style: _HeroText.lead(wide, const Color(0xE6FFFFFF)),
                ),
              ),
              SizedBox(height: _HeroText.gap(wide, 20)),
              Wrap(
                spacing: wide ? 12 : 8,
                runSpacing: wide ? 12 : 8,
                children: [
                  // .home-slide__btn-white
                  FilledButton(
                    onPressed: onExplore,
                    style: FilledButton.styleFrom(
                      backgroundColor: WdColors.white,
                      foregroundColor: WdColors.berry,
                      shape: const StadiumBorder(),
                      minimumSize: _buttonSize(wide),
                      padding: _buttonPadding(wide),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: buttonText,
                      elevation: 1,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Mulai jelajahi'),
                        SizedBox(width: wide ? 8 : 6),
                        Icon(Icons.arrow_forward_rounded, size: wide ? 16 : 14),
                      ],
                    ),
                  ),
                  // .home-slide__btn-outline
                  OutlinedButton(
                    onPressed: onOffer,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: WdColors.white,
                      side: const BorderSide(
                        color: Color(0xCCFFFFFF),
                        width: 2,
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: _buttonSize(wide),
                      padding: _buttonPadding(wide),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: buttonText,
                    ),
                    child: const Text('Tawarkan bajumu'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 2 & 3: latar terang, judul dua baris navy + warna aksen.
class _LightSlide extends StatelessWidget {
  const _LightSlide({
    required this.wide,
    required this.gradient,
    required this.accent,
    required this.eyebrow,
    required this.line1,
    required this.line2,
    required this.lead,
    required this.button,
  });

  final bool wide;
  final List<Color> gradient;
  final Color accent;
  final String eyebrow;
  final String line1;
  final String line2;
  final String lead;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final title = _HeroText.title(wide, WdColors.navy);
    return _SlideBackground(
      gradient: gradient,
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      glows: const [
        _Glow(size: 288, color: Color(0x99FFFFFF), right: 120, top: -80),
      ],
      child: Padding(
        padding: _slidePadding(wide),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: _HeroText.eyebrow(wide, accent)),
              SizedBox(height: _HeroText.gap(wide, 12)),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$line1\n'),
                    TextSpan(
                      text: line2,
                      style: title.copyWith(color: accent),
                    ),
                  ],
                ),
                style: title,
              ),
              SizedBox(height: _HeroText.gap(wide, 12)),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Text(
                  lead,
                  style: _HeroText.lead(wide, const Color(0xCC171F63)),
                ),
              ),
              SizedBox(height: _HeroText.gap(wide, 20)),
              button,
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 4: CARA KERJA (.home-slide--steps).
class _StepsSlide extends StatelessWidget {
  const _StepsSlide({required this.wide, required this.onRequests});

  final bool wide;
  final VoidCallback onRequests;

  static const _steps = [
    ('Simpan di lemari', 'Foto & catat pakaianmu'),
    ('Tawarkan', 'Pilih yang mau ditukar'),
    ('Tukar', 'Sepakati & ketemuan COD'),
  ];

  // .home-step__num--1/2/3: [latar, teks]
  static const _numColors = [
    (WdColors.blush, WdColors.berry),
    (WdColors.lilac, WdColors.plum),
    (_HeroColors.mint, _HeroColors.forest),
  ];

  /// Nomor langkah berwarna (.home-step__num).
  Widget _number(int i, double size) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _numColors[i].$1,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        '${i + 1}',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: size * 0.4,
          fontWeight: FontWeight.w800,
          color: _numColors[i].$2,
        ),
      ),
    );
  }

  /// Versi HP: kartu kecil (nomor di atas teks) supaya 3 langkah muat
  /// sebaris dan banner tidak memanjang ke bawah.
  Widget _compactStep(int i) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: WdColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WdColors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _number(i, 26),
          const SizedBox(height: 6),
          Text(
            _steps[i].$1,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w700,
              color: WdColors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _steps[i].$2,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              height: 14 / 10,
              color: Color(0xBFFFFFFF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(int i) {
    if (!wide) return _compactStep(i);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WdColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WdColors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          _number(i, 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _steps[i].$1,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w700,
                    color: WdColors.white,
                  ),
                ),
                Text(
                  _steps[i].$2,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    height: 16 / 12,
                    color: Color(0xBFFFFFFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SlideBackground(
      gradient: const [WdColors.navy, Color(0xFF2A2F82), WdColors.plum],
      glows: const [
        _Glow(size: 384, color: Color(0x66C9A6E8), right: 0, top: -96),
      ],
      child: Padding(
        padding: _slidePadding(wide),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CARA KERJA', style: _HeroText.eyebrow(wide, WdColors.pink)),
              SizedBox(height: _HeroText.gap(wide, 8)),
              Text(
                '3 langkah, lemari makin hidup.',
                style: _HeroText.title(wide, WdColors.white),
              ),
              SizedBox(height: _HeroText.gap(wide, 20)),
              // .home-steps__list: 3 kolom (di HP berupa kartu kecil).
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 896),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < _steps.length; i++) ...[
                        if (i > 0) SizedBox(width: wide ? 12 : 8),
                        Expanded(child: _step(i)),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: _HeroText.gap(wide, 20)),
              // .home-slide__btn-pink
              FilledButton(
                onPressed: onRequests,
                style: FilledButton.styleFrom(
                  backgroundColor: WdColors.pink,
                  foregroundColor: WdColors.navy,
                  shape: const StadiumBorder(),
                  minimumSize: _buttonSize(wide),
                  padding: _buttonPadding(wide),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: _HeroText.button(wide),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Lihat permintaan swap'),
                    SizedBox(width: wide ? 8 : 6),
                    Icon(Icons.arrow_forward_rounded, size: wide ? 16 : 14),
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
