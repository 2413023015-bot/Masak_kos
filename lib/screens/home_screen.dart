import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';

/// Halaman Beranda statis berisi daftar menu Termurah, Tercepat, dan Menu Terbaru.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    required this.onOpenRecipe,
    required this.onNavigateToTab,
  });

  final AppState appState;
  final ValueChanged<Recipe> onOpenRecipe;
  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        if (appState.isLoading && appState.recipes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (appState.errorMessage != null && appState.recipes.isEmpty) {
          return ErrorStateView(
            message: appState.errorMessage!,
            onRetry: () => appState.refresh(),
          );
        }

        if (appState.recipes.isEmpty) {
          return EmptyStateView(
            icon: Icons.restaurant_rounded,
            title: 'Belum Ada Resep',
            subtitle: 'Tarik ke bawah atau tekan muat ulang untuk mengambil resep.',
            actionLabel: 'Muat Ulang',
            onAction: () => appState.refresh(),
          );
        }

        final cheapest = appState.cheapestRecipes.take(5).toList();
        final fastest = appState.fastestRecipes.take(5).toList();
        final newest = appState.newestRecipes.take(5).toList();
        final cardWidth =
            (MediaQuery.sizeOf(context).width * 0.66).clamp(215.0, 275.0);

        return RefreshIndicator(
          onRefresh: () => appState.refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withValues(alpha: 0.82),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Masak Kos Hari Ini',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Temukan ${appState.recipes.length} ide masakan hemat, cepat, dan ramah peralatan kos.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => onNavigateToTab(2),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colorScheme.primary,
                          ),
                          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                          label: const Text('Cari Sesuai Budget & Bahan'),
                        ),
                        OutlinedButton(
                          onPressed: () => onNavigateToTab(1),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          child: const Text('Lihat Semua Menu'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _HomeSectionHeader(
                title: 'Menu Termurah',
                subtitle: 'Ramah dompet tanggal tua',
                onSeeAll: () => onNavigateToTab(1),
              ),
              const SizedBox(height: 10),
              _HorizontalRecipeStrip(
                recipes: cheapest,
                cardWidth: cardWidth,
                appState: appState,
                onOpenRecipe: onOpenRecipe,
              ),
              const SizedBox(height: 22),
              _HomeSectionHeader(
                title: 'Menu Tercepat',
                subtitle: 'Praktis tanpa tunggu lama',
                onSeeAll: () => onNavigateToTab(1),
              ),
              const SizedBox(height: 10),
              _HorizontalRecipeStrip(
                recipes: fastest,
                cardWidth: cardWidth,
                appState: appState,
                onOpenRecipe: onOpenRecipe,
              ),
              const SizedBox(height: 22),
              _HomeSectionHeader(
                title: 'Menu Terbaru',
                subtitle: 'Tambahan resep paling baru',
                onSeeAll: () => onNavigateToTab(1),
              ),
              const SizedBox(height: 10),
              ...newest.map(
                (recipe) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RecipeCard(
                    recipe: recipe,
                    isFavorite: appState.isFavorite(recipe.id),
                    onTap: () => onOpenRecipe(recipe),
                    onToggleFavorite: () =>
                        appState.toggleFavorite(recipe.id),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeSectionHeader extends StatelessWidget {
  const _HomeSectionHeader({
    required this.title,
    required this.subtitle,
    required this.onSeeAll,
  });

  final String title;
  final String subtitle;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          child: const Text('Semua'),
        ),
      ],
    );
  }
}

class _HorizontalRecipeStrip extends StatelessWidget {
  const _HorizontalRecipeStrip({
    required this.recipes,
    required this.cardWidth,
    required this.appState,
    required this.onOpenRecipe,
  });

  final List<Recipe> recipes;
  final double cardWidth;
  final AppState appState;
  final ValueChanged<Recipe> onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 295,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: recipes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final recipe = recipes[index];
          return SizedBox(
            width: cardWidth,
            child: RecipeCard(
              recipe: recipe,
              compact: true,
              isFavorite: appState.isFavorite(recipe.id),
              onTap: () => onOpenRecipe(recipe),
              onToggleFavorite: () => appState.toggleFavorite(recipe.id),
            ),
          );
        },
      ),
    );
  }
}
