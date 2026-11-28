import 'ingredient.dart';

/// Relasi bahan dalam satu resep beserta takaran dan status bahan utama.
class RecipeIngredient {
  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.ingredientId,
    required this.quantityText,
    required this.isEssential,
    this.ingredient,
  });

  final String id;
  final String recipeId;
  final String ingredientId;
  final String quantityText;
  final bool isEssential;
  final Ingredient? ingredient;

  String get displayName => ingredient?.name ?? 'Bahan';

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    final nestedIngredient = json['ingredients'] ?? json['ingredient'];
    return RecipeIngredient(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      ingredientId: json['ingredient_id'] as String,
      quantityText: json['quantity_text'] as String? ?? '',
      isEssential: json['is_essential'] as bool? ?? true,
      ingredient: nestedIngredient is Map<String, dynamic>
          ? Ingredient.fromJson(nestedIngredient)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipe_id': recipeId,
      'ingredient_id': ingredientId,
      'quantity_text': quantityText,
      'is_essential': isEssential,
      if (ingredient != null) 'ingredients': ingredient!.toJson(),
    };
  }
}
