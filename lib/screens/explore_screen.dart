import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import '../explore/screens/explore_page.dart';
import '../theme/pink_theme.dart';

/// Tab Jelajahi (beranda website).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Krem di tema standar; transparan di tema pink supaya gradasi halaman
    // terlihat, sama seperti halaman lain (context.sw.page).
    return WardrobeTheme(
      child: ColoredBox(
        color: context.sw.page(WdColors.cream),
        child: const ExplorePage(),
      ),
    );
  }
}
