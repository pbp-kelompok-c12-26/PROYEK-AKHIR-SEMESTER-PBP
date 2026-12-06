import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';
import 'screens/public_profile_screen.dart';

/// Profil publik pengguna (`/accounts/u/<username>/`).
Future<void> openPublicProfile(BuildContext context, String username) {
  if (username.isEmpty) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          WardrobeTheme(child: PublicProfileScreen(username: username)),
    ),
  );
}
