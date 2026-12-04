import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/main.dart';

/// Cookie sesi tersimpan seperti yang ditulis pbp_django_auth setelah login.
void mockSavedSession() {
  SharedPreferences.setMockInitialValues({
    'cookies': jsonEncode({
      'sessionid': {'name': 'abc', 'value': 'abc', 'expireTimestamp': null},
    }),
  });
}

void main() {
  testWidgets('Tanpa sesi tersimpan, aplikasi membuka halaman Login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke SwapDrobe'), findsOneWidget);
    expect(find.text('Jelajahi'), findsNothing);

    // Validasi form sebelum menghubungi server
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Username wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });

  testWidgets('Halaman Register memeriksa isian sebelum dikirim', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwapDrobeApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun SwapDrobe'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(3), 'Swapdrobe#2026');
    await tester.enterText(fields.at(4), 'beda');
    final submit = find.widgetWithText(FilledButton, 'Daftar');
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

    expect(find.text('Katalog akan muncul di sini'), findsOneWidget);

    await tester.tap(find.text('Lemari'));
    await tester.pumpAndSettle();
    // Modul Digital Wardrobe: tanpa backend (HTTP di test selalu 400) halaman
    // tetap tampil dengan hero dan pesan gagal muat + tombol Coba lagi.
    expect(find.text('Lemari Digital Saya'), findsOneWidget);
    expect(find.text('Lemari belum bisa dimuat'), findsOneWidget);

    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    // Modul Outfit Calendar: tanpa backend, tampil pesan gagal muat.
    expect(find.text('Kalender belum bisa dimuat'), findsOneWidget);

    await tester.tap(find.text('Item Swap'));
    await tester.pumpAndSettle();
    // Modul Items for Swap: tanpa backend, tampil pesan gagal muat.
    expect(find.text('Gagal mengambil data Item Swap'), findsOneWidget);

    await tester.tap(find.text('Request'));
    await tester.pumpAndSettle();
    // Modul Swap Request: banner tetap tampil, data gagal dimuat (tanpa server).
    expect(find.text('Kelola Pertukaranmu'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Permintaan swap belum bisa dimuat'),
      200,
    );
    expect(find.text('Permintaan swap belum bisa dimuat'), findsOneWidget);

    await tester.tap(find.byTooltip('Akun dan profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil akan tampil di sini'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Keluar'), 200);
    expect(find.text('Keluar'), findsOneWidget);
  });
}
