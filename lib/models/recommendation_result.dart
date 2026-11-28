import 'ingredient.dart';
import 'recipe.dart';

/// Hasil evaluasi rekomendasi untuk satu resep berdasarkan budget dan bahan.
class RecommendationResult {
  const RecommendationResult({
    required this.recipe,
    required this.matchedCount,
    required this.totalEssentialCount,
    required this.matchedIngredients,
    required this.missingIngredients,
  });

  final Recipe recipe;
  final int matchedCount;
  final int totalEssentialCount;
  final List<Ingredient> matchedIngredients;
  final List<Ingredient> missingIngredients;

  /// Persentase kecocokan bahan utama (0.0 sampai 1.0).
  double get matchRatio =>
      totalEssentialCount == 0 ? 1.0 : matchedCount / totalEssentialCount;

  int get matchPercentage => (matchRatio * 100).round();

  bool get isCompleteMatch =>
      totalEssentialCount > 0 && missingIngredients.isEmpty;
}
