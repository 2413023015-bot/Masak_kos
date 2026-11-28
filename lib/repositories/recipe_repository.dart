import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_recipe_service.dart';

class CachedCatalogData {
  const CachedCatalogData({
    required this.recipes,
    required this.ingredients,
    required this.lastSyncedAt,
  });

  final List<Recipe> recipes;
  final List<Ingredient> ingredients;
  final DateTime? lastSyncedAt;
}

/// Menggabungkan cache lokal (`SharedPreferences`) dan sinkronisasi Supabase.
class RecipeRepository {
  RecipeRepository({
    required this.localStorage,
    this.remoteDataSource,
  });

  final LocalStorageService localStorage;
  final RemoteRecipeDataSource? remoteDataSource;

  bool get hasRemoteSource => remoteDataSource != null;

  CachedCatalogData loadCachedData() {
    return CachedCatalogData(
      recipes: localStorage.getCachedRecipes(),
      ingredients: localStorage.getCachedIngredients(),
      lastSyncedAt: localStorage.getLastSyncedAt(),
    );
  }

  Future<CachedCatalogData> syncFromRemote() async {
    final remote = remoteDataSource;
    if (remote == null) {
      throw StateError(
        'Konfigurasi Supabase belum diisi. Menampilkan data cache lokal jika tersedia.',
      );
    }

    final results = await Future.wait([
      remote.fetchRecipes(),
      remote.fetchIngredients(),
    ]);

    final recipes = results[0] as List<Recipe>;
    final ingredients = results[1] as List<Ingredient>;
    final syncedAt = DateTime.now();

    await localStorage.saveRecipes(recipes);
    await localStorage.saveIngredients(ingredients);
    await localStorage.saveLastSyncedAt(syncedAt);

    return CachedCatalogData(
      recipes: recipes,
      ingredients: ingredients,
      lastSyncedAt: syncedAt,
    );
  }

  Set<String> loadFavoriteIds() => localStorage.getFavoriteIds();

  Future<void> saveFavoriteIds(Set<String> ids) =>
      localStorage.saveFavoriteIds(ids);
}
