
import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../services/favorite_service.dart';

class FavoriteButton extends StatefulWidget {
  final int productId;

  const FavoriteButton({
    super.key,
    required this.productId,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool isFavorite = false;
  bool isLoading = true;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    loadFavoriteStatus();
  }

  Future<void> loadFavoriteStatus() async {
    try {
      final result = await FavoriteService.checkFavorite(
        widget.productId,
      );

      if (!mounted) return;

      setState(() {
        isFavorite = result;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> toggleFavorite() async {
    if (isProcessing) return;

    setState(() => isProcessing = true);

    try {
      final result = await FavoriteService.toggleFavorite(
        widget.productId,
      );

      if (!mounted) return;

      setState(() {
        isFavorite = result;
        isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result
                ? 'Ditambahkan ke Favorite ❤️'
                : 'Dihapus dari Favorite',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isProcessing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: isLoading || isProcessing
          ? null
          : toggleFavorite,
      tooltip: isFavorite
          ? 'Hapus dari Favorite'
          : 'Tambah ke Favorite',
      icon: isProcessing || isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.darkPink,
              ),
            )
          : Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: AppTheme.darkPink,
              size: 25,
            ),
    );
  }
}
