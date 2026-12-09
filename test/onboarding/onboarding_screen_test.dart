import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/data/wardrobe_api.dart';
import 'package:swapdrobe_mobile/onboarding/onboarding_screen.dart';

import 'fake_onboarding_repository.dart';

import 'package:swapdrobe_mobile/services/auth_state.dart';

Future<void> _open(
  WidgetTester tester,
  FakeOnboardingRepository repository, {
  Size size = const Size(800, 2400),
}) async {
  SharedPreferences.setMockInitialValues({});
  // Layar tinggi supaya semua tombol terlihat, dan animasi dimatikan
  // (sama dengan prefers-reduced-motion) supaya pumpAndSettle selesai.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
        Provider(create: (context) => WardrobeApi(context.read<AuthState>())),
      ],
      child: MaterialApp(home: OnboardingScreen(repository: repository)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Alur lengkap: Mulai, isi profil, pilih ukuran, Selesai', (
    tester,
  ) async {
    final repository = FakeOnboardingRepository();
    await _open(tester, repository);

    expect(find.text('SELAMAT DATANG'), findsOneWidget);
    expect(find.text('Pakai lagi, bagi cerita baru'), findsOneWidget);
    expect(find.text('♥ Pre-loved, still lovely'), findsOneWidget);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(find.text('LANGKAH 1 DARI 2'), findsOneWidget);
    // Form terisi dari data tersimpan (display name default = username)
    expect(find.widgetWithText(TextField, 'fanny'), findsOneWidget);
    expect(find.text('Upload fotomu'), findsOneWidget);
    // Kembali di kiri, Lanjut di kanan (.home-onb-nav: justify-content: space-between)
    expect(tester.getCenter(find.text('Kembali')).dx, lessThan(400));
    expect(tester.getCenter(find.text('Lanjut')).dx, greaterThan(400));

    await tester.enterText(find.byType(TextField).first, 'Fanny');
    await tester.tap(find.text('Y2K'));
    await tester.tap(find.text('Casual'));
    await tester.pump();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(repository.sentProfile, {
      'display_name': 'Fanny',
      'bio': '',
      // Urutan mengikuti STYLE_CHOICES, bukan urutan klik
      'preferred_styles': ['casual', 'y2k'],
    });
    expect(find.text('LANGKAH 2 DARI 2'), findsOneWidget);

    await tester.tap(find.text('M'));
    await tester.tap(find.text('38'));
    await tester.pump();
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect(repository.sentSizes, {
      'preferred_clothing_sizes': ['M'],
      'preferred_shoe_sizes': [38],
    });
    expect(
      find.text('Profilmu sudah siap, Fanny! Selamat menjelajah.'),
      findsOneWidget,
    );
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('Error dari server tampil di bawah field', (tester) async {
    final repository = FakeOnboardingRepository()
      ..profileError = const ApiException(
        400,
        'Periksa kembali isian yang ditandai.',
        fieldErrors: {'display_name': 'This field is required.'},
      );
    await _open(tester, repository);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '');
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('This field is required.'), findsOneWidget);
    expect(find.text('LANGKAH 1 DARI 2'), findsOneWidget);
  });

  testWidgets('Kembali membuang isian yang belum disimpan, seperti website', (
    tester,
  ) async {
    await _open(tester, FakeOnboardingRepository());

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Nama Baru');
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('SELAMAT DATANG'), findsOneWidget);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'fanny'), findsOneWidget);
  });

  testWidgets('Lewati langsung menyelesaikan onboarding', (tester) async {
    final repository = FakeOnboardingRepository();
    await _open(tester, repository);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(repository.skipped, isTrue);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('Tampilan HP kecil tidak overflow di semua langkah', (
    tester,
  ) async {
    await _open(tester, FakeOnboardingRepository(), size: const Size(360, 740));
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Mulai'));
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('LANGKAH 2 DARI 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
