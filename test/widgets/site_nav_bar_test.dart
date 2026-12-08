import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swapdrobe_mobile/widgets/site_nav_bar.dart';

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  int selected = 0,
  ValueNotifier<int>? badge,
  ValueChanged<int>? onSelected,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        bottomNavigationBar: SiteNavBar(
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
          badgeIndex: 4,
          badgeCount: badge ?? ValueNotifier(0),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('label menu sama dengan navbar website', (tester) async {
    await _pump(tester, width: 1280);
    for (final label in [
      'Jelajahi',
      'Lemari Saya',
      'Kalender Outfit',
      'Item Swap Saya',
      'Permintaan Swap',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('menu aktif berlatar lilac dan teks tebal', (tester) async {
    await _pump(tester, width: 1280, selected: 1);
    final active = tester.widget<Text>(find.text('Lemari Saya'));
    final other = tester.widget<Text>(find.text('Jelajahi'));
    expect(active.style!.fontWeight, FontWeight.w600);
    expect(other.style!.fontWeight, FontWeight.w400);

    final activeBox = tester.widget<Material>(
      find
          .ancestor(
            of: find.text('Lemari Saya'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(activeBox.color, const Color(0xFFE6C4F9));
  });

  testWidgets('menekan menu memanggil onSelected dengan indeksnya', (
    tester,
  ) async {
    int? tapped;
    await _pump(tester, width: 360, onSelected: (i) => tapped = i);
    await tester.tap(find.byKey(const ValueKey('site-nav-3')));
    expect(tapped, 3);
  });

  testWidgets('badge merah muncul di Permintaan Swap', (tester) async {
    final badge = ValueNotifier(0);
    await _pump(tester, width: 360, badge: badge);
    expect(find.text('2'), findsNothing);
    badge.value = 2;
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 640.0, 768.0]) {
    testWidgets('tidak overflow di lebar $width', (tester) async {
      await _pump(tester, width: width, badge: ValueNotifier(12));
      expect(tester.takeException(), isNull);
    });
  }
}
