import 'recipe_ingredient.dart';
import 'recipe_step.dart';

/// Model resep makanan lengkap beserta bahan dan langkah memasak.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.estimatedCost,
    required this.durationMinutes,
    required this.cookingTool,
    required this.category,
    required this.servings,
    required this.createdAt,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String imageAsset;
  final int estimatedCost;
  final int durationMinutes;
  final String cookingTool;
  final String category;
  final int servings;
  final DateTime createdAt;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;

  List<RecipeIngredient> get essentialIngredients =>
      ingredients.where((item) => item.isEssential).toList();

  List<RecipeIngredient> get basicIngredients =>
      ingredients.where((item) => !item.isEssential).toList();

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawIngredients = (json['recipe_ingredients'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(RecipeIngredient.fromJson)
        .toList();

    final rawSteps = (json['recipe_steps'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(RecipeStep.fromJson)
        .toList()
      ..sort((a, b) => a.stepNumber.compareTo(b.stepNumber));

    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      imageAsset: json['image_asset'] as String? ?? '',
      estimatedCost: (json['estimated_cost'] as num).toInt(),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      cookingTool: json['cooking_tool'] as String? ?? 'Kompor',
      category: json['category'] as String? ?? 'Lauk Hemat',
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      ingredients: rawIngredients,
      steps: rawSteps,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_asset': imageAsset,
      'estimated_cost': estimatedCost,
      'duration_minutes': durationMinutes,
      'cooking_tool': cookingTool,
      'category': category,
      'servings': servings,
      'created_at': createdAt.toIso8601String(),
      'recipe_ingredients': ingredients.map((e) => e.toJson()).toList(),
      'recipe_steps': steps.map((e) => e.toJson()).toList(),
    };
  }
}
