import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';

/// Kontrak pengambilan data katalog resep dan bahan dari sumber jarak jauh.
abstract class RemoteRecipeDataSource {
  Future<List<Recipe>> fetchRecipes();
  Future<List<Ingredient>> fetchIngredients();
}

/// Implementasi pengambilan data katalog resep dan bahan melalui Supabase.
class SupabaseRecipeService implements RemoteRecipeDataSource {
  SupabaseRecipeService(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Recipe>> fetchRecipes() async {
    final response = await _client
        .from('recipes')
        .select('''
          id,
          title,
          description,
          image_asset,
          estimated_cost,
          duration_minutes,
          cooking_tool,
          category,
          servings,
          created_at,
          recipe_ingredients (
            id,
            recipe_id,
            ingredient_id,
            quantity_text,
            is_essential,
            ingredients (
              id,
              name,
              category,
              is_pantry_staple
            )
          ),
          recipe_steps (
            id,
            recipe_id,
            step_number,
            instruction
          )
        ''')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(Recipe.fromJson)
        .toList();
  }

  @override
  Future<List<Ingredient>> fetchIngredients() async {
    final response = await _client
        .from('ingredients')
        .select('id, name, category, is_pantry_staple')
        .order('name', ascending: true);

    return (response as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(Ingredient.fromJson)
        .toList();
  }
}
