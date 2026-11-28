import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/recommendation_result.dart';

/// Mesin rekomendasi murni untuk memfilter dan memberi peringkat resep
/// berdasarkan budget maksimal, bahan yang dimiliki, alat masak, dan waktu.
class RecommendationEngine {
  const RecommendationEngine._();

  static List<RecommendationResult> recommend({
    required List<Recipe> recipes,
    int? maxBudget,
    Set<String> ownedIngredientIds = const {},
    String? cookingTool,
    int? maxDurationMinutes,
  }) {
    final normalizedTool =
        (cookingTool == null || cookingTool == 'Semua') ? null : cookingTool;

    final filtered = recipes.where((recipe) {
      if (maxBudget != null && recipe.estimatedCost > maxBudget) {
        return false;
      }
      if (normalizedTool != null && recipe.cookingTool != normalizedTool) {
        return false;
      }
      if (maxDurationMinutes != null &&
          recipe.durationMinutes > maxDurationMinutes) {
        return false;
      }
      return true;
    });

    final results = <RecommendationResult>[];
    final hasIngredientFilter = ownedIngredientIds.isNotEmpty;

    for (final recipe in filtered) {
      final essentials = recipe.essentialIngredients;
      final matched = <Ingredient>[];
      final missing = <Ingredient>[];

      for (final item in essentials) {
        final ingredient = item.ingredient ??
            Ingredient(
              id: item.ingredientId,
              name: item.displayName,
              category: 'Lainnya',
              isPantryStaple: false,
            );
        if (ownedIngredientIds.contains(item.ingredientId)) {
          matched.add(ingredient);
        } else {
          missing.add(ingredient);
        }
      }

      if (hasIngredientFilter && matched.isEmpty) {
        continue;
      }

      results.add(
        RecommendationResult(
          recipe: recipe,
          matchedCount: matched.length,
          totalEssentialCount: essentials.length,
          matchedIngredients: matched,
          missingIngredients: missing,
        ),
      );
    }

    results.sort((a, b) {
      if (hasIngredientFilter) {
        final ratioCompare = b.matchRatio.compareTo(a.matchRatio);
        if (ratioCompare != 0) return ratioCompare;

        final countCompare = b.matchedCount.compareTo(a.matchedCount);
        if (countCompare != 0) return countCompare;
      }

      final costCompare =
          a.recipe.estimatedCost.compareTo(b.recipe.estimatedCost);
      if (costCompare != 0) return costCompare;

      return a.recipe.durationMinutes.compareTo(b.recipe.durationMinutes);
    });

    return results;
  }
}
