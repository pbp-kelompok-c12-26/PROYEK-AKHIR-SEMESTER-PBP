import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../explore/screens/liked_items_page.dart';
import '../explore/widgets/auth_required_dialog.dart';
import 'app_nav.dart';

const _navy = Color(0xFF171F63); // --sw-navy
const _lavender = Color(0xFFC1C7D6); // --sw-lavender

/// Footer website (.sw-footer di templates/base.html): kartu navy berisi
/// logo, deskripsi, tautan JELAJAHI / TUKAR, TENTANG APLIKASI, dan hak cipta.
/// Dipasang di akhir isi yang bisa di-scroll pada tiap halaman utama.
class SiteFooter extends StatelessWidget {
  const SiteFooter({this.sidePadding = true, super.key});

  /// false kalau daftar di atasnya sudah memberi jarak samping 16/24px
  /// (sama dengan jarak samping .sw-footer).
  final bool sidePadding;

  static const _textStyle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14,
    height: 20 / 14,
    color: _lavender,
  );
  static const _headingStyle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 12 * 0.16,
    color: _lavender,
  );
  static const _smallStyle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    height: 16 / 12,
    color: _lavender,
  );

  /// Buka tab AppShell (kembali ke halaman utama dulu kalau sedang di halaman
  /// lain). Selain Jelajahi butuh login, seperti data-auth-required di website.
  static void _openTab(BuildContext context, int index) {
    if (index != 0 && !context.read<CookieRequest>().loggedIn) {
      showAuthRequiredDialog(context);
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
    AppNav.selectTab?.call(index);
  }

  static void _openLiked(BuildContext context) {
    if (!context.read<CookieRequest>().loggedIn) {
      showAuthRequiredDialog(context);
      return;
    }
    openLikedItems(context);
  }

  Widget _link(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Semantics(
        link: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sm = width >= 640;
    final md = width >= 768;

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Swapdrobe',
          child: SvgPicture.asset(
            'assets/images/swapdrobe_logo_white.svg',
            height: sm ? 48 : 44,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'SwapDrobe membantu komunitas menemukan, merawat, dan menukar '
          'pakaian preloved agar bisa dipakai lebih lama.',
          style: _textStyle,
        ),
      ],
    );

    Widget column(String heading, List<Widget> links) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: _headingStyle),
        const SizedBox(height: 2),
        ...links,
      ],
    );

    final jelajahi = column('JELAJAHI', [
      _link('Jelajahi', () => _openTab(context, 0)),
      _link('Lemari Saya', () => _openTab(context, 1)),
      _link('Kalender Outfit', () => _openTab(context, 2)),
      _link('Pakaian Disukai', () => _openLiked(context)),
    ]);
    final tukar = column('TUKAR', [
      _link('Item Swap Saya', () => _openTab(context, 3)),
      _link('Permintaan Swap', () => _openTab(context, 4)),
    ]);
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('TENTANG APLIKASI', style: _headingStyle),
        const SizedBox(height: 12),
        const Text(
          'Platform pertukaran pakaian preloved. Temukan pakaian, ajukan '
          'swap, lalu atur pertukaran dengan pengguna lain.',
          style: _textStyle,
        ),
      ],
    );

    // .sw-footer__cols: 2 kolom berjarak 3rem (4rem mulai 640px).
    final cols = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: jelajahi),
        SizedBox(width: sm ? 64 : 48),
        Expanded(child: tukar),
      ],
    );

    final top = md
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 10, child: brand),
              const SizedBox(width: 32),
              Expanded(flex: 17, child: cols),
              const SizedBox(width: 32),
              Expanded(flex: 8, child: about),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              brand,
              const SizedBox(height: 32),
              cols,
              const SizedBox(height: 32),
              about,
            ],
          );

    const copyright = Text(
      '© 2026 SwapDrobe · Swap what you have, Refresh your wardrobe.',
      style: _smallStyle,
    );
    const credit = Text(
      'Proyek Tengah Semester PBP, Kelompok C-12, Fakultas Ilmu Komputer '
      'Universitas Indonesia.',
      style: _smallStyle,
    );

    return Padding(
      // .sw-footer: jarak 16px (24px mulai 640px) di samping, 24px di bawah;
      // 32px di atasnya adalah padding bawah .sw-main.
      padding: EdgeInsets.fromLTRB(
        sidePadding ? (sm ? 24 : 16) : 0,
        32,
        sidePadding ? (sm ? 24 : 16) : 0,
        24,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: sm ? 40 : 24,
          vertical: sm ? 40 : 32,
        ),
        decoration: BoxDecoration(
          color: _navy,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            top,
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.only(top: 20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0x26FFFFFF))),
              ),
              child: sm
                  ? const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: copyright),
                        SizedBox(width: 16),
                        Flexible(child: credit),
                      ],
                    )
                  : const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [copyright, SizedBox(height: 4), credit],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
