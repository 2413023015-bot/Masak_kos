import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';

/// Halaman Favorit yang menampilkan daftar resep tersimpan lokal di perangkat.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.appState,
    required this.onOpenRecipe,
    required this.onBrowseMenu,
  });

  final AppState appState;
  final ValueChanged<Recipe> onOpenRecipe;
  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final favorites = appState.favoriteRecipes;

        if (appState.isLoading && appState.recipes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (favorites.isEmpty) {
          return EmptyStateView(
            icon: Icons.favorite_border_rounded,
            title: 'Belum Ada Resep Favorit',
            subtitle:
                'Simpan resep andalanmu dengan mengetuk ikon hati agar mudah dibuka lagi kapan saja.',
            actionLabel: 'Jelajahi Pilihan Menu',
            onAction: onBrowseMenu,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          itemCount: favorites.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final recipe = favorites[index];
            return RecipeCard(
              recipe: recipe,
              isFavorite: true,
              onTap: () => onOpenRecipe(recipe),
              onToggleFavorite: () => appState.toggleFavorite(recipe.id),
            );
          },
        );
      },
    );
  }
}
