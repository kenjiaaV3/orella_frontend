
import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../screens/favorite/favorite_page.dart';

class FavoriteNavigationButton extends StatelessWidget {
  const FavoriteNavigationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.favorite,
        color: AppTheme.darkPink,
      ),
      title: const Text(
        'My Favorites',
        style: TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: const Text(
        'Lihat produk yang kamu sukai',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FavoritePage(),
          ),
        );
      },
    );
  }
}
