
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../items_for_swap/screens/my_items_for_swap_page.dart';

class ItemsForSwapScreen extends StatelessWidget {
  const ItemsForSwapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final request = Provider.of<CookieRequest>(context);

    return MyItemsForSwapPage(
      request: request,
    );
  }
}
