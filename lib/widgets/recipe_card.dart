import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../models/recipe.dart';
import '../models/recommendation_result.dart';
import 'recipe_image.dart';

/// Kartu menu resep yang dapat dipakai dalam mode ringkas (horizontal)
/// maupun mode daftar penuh, termasuk badge kecocokan rekomendasi.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.recommendation,
    this.compact = false,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final RecommendationResult? recommendation;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: compact ? 16 / 9 : 16 / 9,
                  child: RecipeImage(
                    imageAsset: recipe.imageAsset,
                    width: double.infinity,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      recipe.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: isFavorite
                          ? 'Hapus dari favorit'
                          : 'Simpan ke favorit',
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? Colors.redAccent : Colors.black54,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 12 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 4),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MetaPill(
                        icon: Icons.payments_outlined,
                        label: AppFormatters.formatRupiah(recipe.estimatedCost),
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                      ),
                      _MetaPill(
                        icon: Icons.schedule_rounded,
                        label: AppFormatters.formatDuration(
                          recipe.durationMinutes,
                        ),
                        backgroundColor: colorScheme.secondaryContainer,
                        foregroundColor: colorScheme.onSecondaryContainer,
                      ),
                      if (!compact)
                        _MetaPill(
                          icon: Icons.soup_kitchen_outlined,
                          label: recipe.cookingTool,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          foregroundColor: colorScheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                  if (recommendation != null) ...[
                    const SizedBox(height: 10),
                    _RecommendationBadge(result: recommendation!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationBadge extends StatelessWidget {
  const _RecommendationBadge({required this.result});

  final RecommendationResult result;

  @override
  Widget build(BuildContext context) {
    final isComplete = result.isCompleteMatch;
    final hasAnyMatched = result.matchedCount > 0;
    final missingNames =
        result.missingIngredients.map((item) => item.name).join(', ');

    final bgColor = isComplete
        ? const Color(0xFFE8F5E9)
        : hasAnyMatched
            ? const Color(0xFFFFF3E0)
            : Theme.of(context).colorScheme.surfaceContainerHighest;
    final fgColor = isComplete
        ? const Color(0xFF1B5E20)
        : hasAnyMatched
            ? const Color(0xFFE65100)
            : Theme.of(context).colorScheme.onSurfaceVariant;

    final label = isComplete
        ? 'Bahan utama lengkap (${result.matchedCount}/${result.totalEssentialCount})'
        : hasAnyMatched
            ? 'Cocok ${result.matchedCount}/${result.totalEssentialCount} bahan (${result.matchPercentage}%) • Kurang: $missingNames'
            : 'Perlu ${result.totalEssentialCount} bahan utama: $missingNames';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isComplete
                ? Icons.check_circle_rounded
                : hasAnyMatched
                    ? Icons.auto_awesome_rounded
                    : Icons.shopping_basket_outlined,
            size: 16,
            color: fgColor,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: fgColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
