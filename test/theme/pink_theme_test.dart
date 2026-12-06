import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapdrobe_mobile/digital_wardrobe/wardrobe_theme.dart';
import 'package:swapdrobe_mobile/main.dart';
import 'package:swapdrobe_mobile/theme/pink_theme.dart';
import 'package:swapdrobe_mobile/widgets/theme_toggle.dart';

void main() {
  group('SwPalette', () {
    test('tema standar tidak mengubah warna asli', () {
      const p = SwPalette.light;
      expect(p.isPink, isFalse);
      expect(p.surface(WdColors.white), WdColors.white);
      expect(p.page(WdColors.cream), WdColors.cream);
      expect(p.info(const Color(0xFFEEF4FF)), const Color(0xFFEEF4FF));
    });

    test('tema pink memakai warna theme-pink.css', () {
      const p = SwPalette.pink;
      expect(p.isPink, isTrue);
      expect(p.page(WdColors.cream), PinkColors.page);
      expect(p.surface(WdColors.white), PinkColors.surface);
      expect(p.border(WdColors.navyAlpha(0.1)), PinkColors.border);
      expect(p.input(WdColors.white), PinkColors.raised);
      expect(p.info(const Color(0xFFEEF4FF)), PinkColors.info);
      expect(p.photo(WdColors.cream), PinkColors.photo);
      expect(p.menu(WdColors.white), PinkColors.menu);
    });

    test('lerp dipakai untuk animasi pergantian tema', () {
      final mid = SwPalette.light.lerp(SwPalette.pink, 0.5);
      expect(mid.amount, 0.5);
      expect(mid.surface(WdColors.white), isNot(WdColors.white));
      expect(mid.surface(WdColors.white), isNot(PinkColors.surface));
    });
  });

  group('ThemeController', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test(
      'membaca dan menyimpan pilihan dengan kunci yang sama seperti web',
      () async {
        SharedPreferences.setMockInitialValues({'swapdrobe-theme': 'pink'});
        final controller = ThemeController.instance;
        await controller.load();
        expect(controller.isPink, isTrue);

        await controller.setPink(false);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('swapdrobe-theme'), 'light');

        await controller.toggle();
        expect(controller.isPink, isTrue);
        expect(prefs.getString('swapdrobe-theme'), 'pink');
        await controller.setPink(false);
      },
    );

    test('nilai tersimpan selain "pink" berarti tema standar', () async {
      SharedPreferences.setMockInitialValues({'swapdrobe-theme': 'gelap'});
      await ThemeController.instance.load();
      expect(ThemeController.instance.isPink, isFalse);
    });
  });

  group('buildTheme', () {
    test('tema standar sama seperti sebelumnya', () {
      final theme = SwapDrobeApp.buildTheme(pink: false);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFFFFAFC));
      expect(theme.appBarTheme.backgroundColor, const Color(0xFFFFFAFC));
      expect(theme.inputDecorationTheme.fillColor, Colors.white);
      expect(theme.extension<SwPalette>()!.isPink, isFalse);
    });

    test('tema pink mengganti latar halaman, header, dan input', () {
      final theme = SwapDrobeApp.buildTheme(pink: true);
      expect(theme.scaffoldBackgroundColor, PinkColors.page);
      expect(theme.appBarTheme.backgroundColor, PinkColors.header);
      expect(theme.inputDecorationTheme.fillColor, PinkColors.raised);
      expect(theme.extension<SwPalette>()!.isPink, isTrue);
    });
  });

  testWidgets('ThemeToggle mengganti tema dan label aksesibilitas', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController.instance;
    await controller.setPink(false);

    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: controller,
        builder: (context, pink, _) => MaterialApp(
          theme: SwapDrobeApp.buildTheme(pink: pink),
          home: Scaffold(
            appBar: AppBar(actions: const [ThemeToggle()]),
            body: Builder(
              builder: (context) => Container(
                key: const ValueKey('card'),
                color: context.sw.surface(WdColors.white),
              ),
            ),
          ),
        ),
      ),
    );

    Color cardColor() =>
        tester.widget<Container>(find.byKey(const ValueKey('card'))).color!;

    expect(find.byTooltip('Aktifkan tema pink'), findsOneWidget);
    expect(cardColor(), WdColors.white);

    await tester.tap(find.byKey(const ValueKey('theme-toggle')));
    await tester.pumpAndSettle();

    expect(controller.isPink, isTrue);
    expect(find.byTooltip('Matikan tema pink'), findsOneWidget);
    expect(cardColor(), PinkColors.surface);

    await tester.tap(find.byKey(const ValueKey('theme-toggle')));
    await tester.pumpAndSettle();
    expect(controller.isPink, isFalse);
    expect(cardColor(), WdColors.white);
  });
}
