import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import '../explore/screens/explore_page.dart';

/// Tab Jelajahi (beranda website).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WardrobeTheme(
      child: ColoredBox(color: WdColors.cream, child: ExplorePage()),
    );
  }
}
