import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/main.dart';
import 'package:swapdrobe_mobile/widgets/site_nav_bar.dart';
import 'package:swapdrobe_mobile/widgets/splash_screen.dart';
import 'package:swapdrobe_mobile/widgets/theme_toggle.dart';
import 'package:swapdrobe_mobile/services/auth_state.dart';

/// Token login tersimpan seperti yang ditulis AuthState setelah login.
void mockSavedSession() {
  SharedPreferences.setMockInitialValues({
    AuthState.storageKey: jsonEncode({'token': 'abc', 'username': 'alice'}),
  });
}

void main() {
  testWidgets('Splash tampil sekitar 2 detik, lalu membuka halaman Login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pump();

    // Logo + nama aplikasi tampil, tanpa tagline.
    expect(find.text('SwapDrobe'), findsOneWidget);
    expect(find.byType(SwapDrobeSplash), findsOneWidget);

    // Masih splash di tengah animasi.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(SwapDrobeSplash), findsOneWidget);
    expect(find.text('Selamat datang kembali!'), findsNothing);

    // Animasi selesai + fade ke halaman berikutnya.
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.byType(SwapDrobeSplash), findsNothing);
    expect(find.text('Selamat datang kembali!'), findsOneWidget);
  });

  testWidgets('Splash membuka beranda kalau sesi login tersimpan', (
    tester,
  ) async {
    mockSavedSession();
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pump();
    expect(find.byType(SwapDrobeSplash), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(SwapDrobeSplash), findsNothing);
    expect(find.byType(SiteNavBar), findsOneWidget);
    expect(find.text('Selamat datang kembali!'), findsNothing);
  });

  testWidgets('Tanpa sesi tersimpan, aplikasi membuka halaman Login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali!'), findsOneWidget);
    expect(find.text('Jelajahi'), findsNothing);
    // Tombol tema pink juga ada di halaman Login, seperti header website.
    expect(find.byType(ThemeToggle), findsOneWidget);

    // Validasi form sebelum menghubungi server
    await tester.ensureVisible(find.byKey(const ValueKey('acc-submit')));
    await tester.tap(find.byKey(const ValueKey('acc-submit')));
    await tester.pump();
    expect(find.text('Username wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('Halaman Register memeriksa isian sebelum dikirim', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.textContaining('Daftar sekarang', findRichText: true),
    );
    await tester.tapOnText(find.textRange.ofSubstring('Daftar sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai cerita baru.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(3), 'Swapdrobe#2026');
    await tester.enterText(fields.at(4), 'beda');
    final submit = find.byKey(const ValueKey('acc-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Username wajib diisi.'), findsOneWidget);
    expect(find.text('Nomor HP wajib diisi.'), findsOneWidget);
    expect(
      find.text('Pilih domisili dari daftar rekomendasi.'),
      findsOneWidget,
    );
    expect(find.text('Password tidak sama.'), findsOneWidget);
  });

  testWidgets('Dengan sesi tersimpan, navigasi membuka tiap modul', (
    tester,
  ) async {
    mockSavedSession();
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pumpAndSettle();

    // Modul Jelajahi: hero carousel + katalog (tanpa server: gagal muat).
    // (Ada salinan tak terlihat semua slide untuk mengukur tinggi hero.)
    expect(
      find.text('Swap what you have.\nRefresh your wardrobe.'),
      findsWidgets,
    );
    // Header & footer website.
    expect(find.byTooltip('Menu akun'), findsOneWidget);
    expect(find.text('TENTANG APLIKASI', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Temukan pakaian barumu.', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Katalog belum bisa dimuat', skipOffstage: false),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('site-nav-1')));
    await tester.tap(find.byKey(const ValueKey('site-nav-1')));
    await tester.pumpAndSettle();
    // Modul Digital Wardrobe: tanpa backend (HTTP di test selalu 400) halaman
    // tetap tampil dengan hero dan pesan gagal muat + tombol Coba lagi.
    expect(find.text('Lemari Digital Saya'), findsOneWidget);
    expect(find.text('Lemari belum bisa dimuat'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('site-nav-2')));
    await tester.tap(find.byKey(const ValueKey('site-nav-2')));
    await tester.pumpAndSettle();
    // Modul Outfit Calendar: tanpa backend, tampil pesan gagal muat.
    expect(find.text('Kalender belum bisa dimuat'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('site-nav-3')));
    await tester.tap(find.byKey(const ValueKey('site-nav-3')));
    await tester.pumpAndSettle();
    // Modul Items for Swap: banner tetap tampil, data gagal dimuat.
    expect(find.text('Item untuk Swap'), findsOneWidget);
    expect(
      find.text('Item swap belum bisa dimuat', skipOffstage: false),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('site-nav-4')));
    await tester.tap(find.byKey(const ValueKey('site-nav-4')));
    await tester.pumpAndSettle();
    // Modul Swap Request: banner tetap tampil, data gagal dimuat (tanpa server).
    expect(find.text('Kelola Pertukaranmu'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Permintaan swap belum bisa dimuat'),
      200,
      // Gulir halaman (vertikal), bukan navbar yang bisa digeser ke samping.
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.text('Permintaan swap belum bisa dimuat'), findsOneWidget);

    // Menu akun di header: Pengaturan Profil/Akun, Log Out, dan kartu profil
    // yang membuka Profil Saya.
    await tester.tap(find.byTooltip('Menu akun'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan Profil/Akun'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
    await tester.tap(find.textContaining('items for swap', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Profil Saya'), findsOneWidget);
  });

  testWidgets('Tombol Lanjutkan Tanpa Akun membuka aplikasi sebagai tamu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pumpAndSettle();

    final guest = find.byKey(const ValueKey('acc-guest'));
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await tester.pumpAndSettle();
    expect(find.byType(SiteNavBar), findsOneWidget);

    // Modul yang butuh login tidak dimuat untuk tamu
    await tester.ensureVisible(find.byKey(const ValueKey('site-nav-1')));
    await tester.tap(find.byKey(const ValueKey('site-nav-1')));
    await tester.pumpAndSettle();
    expect(find.text('Masuk untuk membuka Lemari Saya'), findsOneWidget);

    // Ikon hati (Disukai) butuh akun: tampil modal Login atau Daftar Akun.
    await tester.tap(find.byTooltip('Pakaian yang kamu sukai'));
    await tester.pumpAndSettle();
    expect(find.text('Login atau Daftar Akun'), findsOneWidget);
    await tester.tap(find.text('Lanjutkan tanpa akun'));
    await tester.pumpAndSettle();
    expect(find.text('Login atau Daftar Akun'), findsNothing);

    // Tamu: header menampilkan tombol Sign In, bukan menu akun.
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byTooltip('Menu akun'), findsNothing);
  });
}
