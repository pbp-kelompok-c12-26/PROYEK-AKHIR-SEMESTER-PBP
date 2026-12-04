import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import '../swap_requests/screens/swap_requests_home_screen.dart';

/// Tab "Request" di AppShell: modul Swap Request (halaman Permintaan Swap).
class SwapRequestsScreen extends StatelessWidget {
  const SwapRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WardrobeTheme(child: SwapRequestsHomeScreen());
  }
}
