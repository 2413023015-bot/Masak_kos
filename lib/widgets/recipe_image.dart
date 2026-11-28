import 'package:flutter/material.dart';

/// Menampilkan gambar resep dari aset lokal dengan fallback aman bila gagal dimuat.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.imageAsset,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String imageAsset;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (imageAsset.isEmpty) {
      return _FallbackImage(
        width: width,
        height: height,
        colorScheme: colorScheme,
      );
    }

    return Image.asset(
      imageAsset,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return _FallbackImage(
          width: width,
          height: height,
          colorScheme: colorScheme,
        );
      },
    );
  }
}

class _FallbackImage extends StatelessWidget {
  const _FallbackImage({
    required this.width,
    required this.height,
    required this.colorScheme,
  });

  final double? width;
  final double? height;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: colorScheme.primaryContainer.withValues(alpha: 0.5),
      child: Center(
        child: Icon(
          Icons.restaurant_menu_rounded,
          size: 40,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}
