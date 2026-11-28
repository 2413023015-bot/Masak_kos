import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';

/// Penyimpanan lokal untuk cache katalog offline dan daftar resep favorit.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _recipesKey = 'cached_recipes_v1';
  static const String _ingredientsKey = 'cached_ingredients_v1';
  static const String _lastSyncedKey = 'cached_last_synced_v1';
  static const String _favoritesKey = 'favorite_recipe_ids_v1';

  List<Recipe> getCachedRecipes() {
    final raw = _prefs.getString(_recipesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Recipe.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveRecipes(List<Recipe> recipes) async {
    final encoded = jsonEncode(recipes.map((e) => e.toJson()).toList());
    await _prefs.setString(_recipesKey, encoded);
  }

  List<Ingredient> getCachedIngredients() {
    final raw = _prefs.getString(_ingredientsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Ingredient.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveIngredients(List<Ingredient> ingredients) async {
    final encoded = jsonEncode(ingredients.map((e) => e.toJson()).toList());
    await _prefs.setString(_ingredientsKey, encoded);
  }

  DateTime? getLastSyncedAt() {
    final raw = _prefs.getString(_lastSyncedKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveLastSyncedAt(DateTime timestamp) async {
    await _prefs.setString(_lastSyncedKey, timestamp.toIso8601String());
  }

  Set<String> getFavoriteIds() {
    final list = _prefs.getStringList(_favoritesKey) ?? const [];
    return list.toSet();
  }

  Future<void> saveFavoriteIds(Set<String> ids) async {
    await _prefs.setStringList(_favoritesKey, ids.toList());
  }
}
