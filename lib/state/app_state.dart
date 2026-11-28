import 'package:flutter/foundation.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';

/// State utama aplikasi yang mengelola katalog resep, status offline/sinkronisasi,
/// serta daftar resep favorit lokal.
class AppState extends ChangeNotifier {
  AppState({required this.repository});

  final RecipeRepository repository;

  List<Recipe> _recipes = const [];
  List<Ingredient> _ingredients = const [];
  Set<String> _favoriteIds = <String>{};
  bool _isLoading = true;
  bool _isSyncing = false;
  bool _isUsingOfflineCache = false;
  String? _errorMessage;
  DateTime? _lastSyncedAt;

  List<Recipe> get recipes => _recipes;
  List<Ingredient> get ingredients => _ingredients;
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isUsingOfflineCache => _isUsingOfflineCache;
  String? get errorMessage => _errorMessage;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  bool get hasSupabaseConfig => repository.hasRemoteSource;

  List<Recipe> get cheapestRecipes {
    final copy = List<Recipe>.from(_recipes);
    copy.sort((a, b) => a.estimatedCost.compareTo(b.estimatedCost));
    return copy;
  }

  List<Recipe> get fastestRecipes {
    final copy = List<Recipe>.from(_recipes);
    copy.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
    return copy;
  }

  List<Recipe> get newestRecipes {
    final copy = List<Recipe>.from(_recipes);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  List<Recipe> get favoriteRecipes =>
      _recipes.where((recipe) => _favoriteIds.contains(recipe.id)).toList();

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  Future<void> initialize() async {
    _favoriteIds = repository.loadFavoriteIds();
    final cached = repository.loadCachedData();

    if (cached.recipes.isNotEmpty) {
      _recipes = cached.recipes;
      _ingredients = cached.ingredients;
      _lastSyncedAt = cached.lastSyncedAt;
      _isLoading = false;
      notifyListeners();
      await refresh(silent: true);
    } else {
      _isLoading = true;
      notifyListeners();
      await refresh(silent: false);
    }
  }

  Future<void> refresh({bool silent = false}) async {
    _isSyncing = true;
    if (!silent) {
      _errorMessage = null;
    }
    notifyListeners();

    try {
      final fresh = await repository.syncFromRemote();
      _recipes = fresh.recipes;
      _ingredients = fresh.ingredients;
      _lastSyncedAt = fresh.lastSyncedAt;
      _isUsingOfflineCache = false;
      _errorMessage = null;
    } catch (error) {
      if (_recipes.isNotEmpty) {
        _isUsingOfflineCache = true;
        _errorMessage = null;
      } else {
        _isUsingOfflineCache = false;
        _errorMessage = _friendlyErrorMessage(error);
      }
    } finally {
      _isLoading = false;
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String recipeId) async {
    final updated = Set<String>.from(_favoriteIds);
    if (updated.contains(recipeId)) {
      updated.remove(recipeId);
    } else {
      updated.add(recipeId);
    }
    _favoriteIds = updated;
    notifyListeners();
    await repository.saveFavoriteIds(updated);
  }

  String _friendlyErrorMessage(Object error) {
    if (!hasSupabaseConfig) {
      return 'Konfigurasi Supabase belum diisi. Jalankan dengan --dart-define SUPABASE_URL dan SUPABASE_ANON_KEY.';
    }
    return 'Gagal memuat resep dari server. Periksa koneksi internet Anda lalu coba lagi.';
  }
}
