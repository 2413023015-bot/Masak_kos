import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';

enum MenuSortOption { cheapest, fastest, newest }

/// Halaman Pilihan Menu lengkap dengan pencarian, filter kategori, alat, durasi, dan urutan.
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.appState,
    required this.onOpenRecipe,
  });

  final AppState appState;
  final ValueChanged<Recipe> onOpenRecipe;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _selectedTool = 'Semua';
  bool _quickOnly = false;
  MenuSortOption _sortOption = MenuSortOption.cheapest;

  static const List<String> _categories = [
    'Semua',
    'Mie & Nasi',
    'Lauk Hemat',
    'Camilan',
    'Tanggal Tua',
  ];

  static const List<String> _tools = [
    'Semua',
    'Kompor',
    'Rice Cooker',
    'Tanpa Masak',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = 'Semua';
      _selectedTool = 'Semua';
      _quickOnly = false;
    });
  }

  List<Recipe> _applyFilters(List<Recipe> source) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = source.where((recipe) {
      if (_selectedCategory != 'Semua' &&
          recipe.category != _selectedCategory) {
        return false;
      }
      if (_selectedTool != 'Semua' && recipe.cookingTool != _selectedTool) {
        return false;
      }
      if (_quickOnly && recipe.durationMinutes > 15) {
        return false;
      }
      if (query.isNotEmpty) {
        final inTitle = recipe.title.toLowerCase().contains(query);
        final inDesc = recipe.description.toLowerCase().contains(query);
        final inIngredients = recipe.ingredients.any(
          (item) => item.displayName.toLowerCase().contains(query),
        );
        if (!inTitle && !inDesc && !inIngredients) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case MenuSortOption.cheapest:
        filtered.sort((a, b) => a.estimatedCost.compareTo(b.estimatedCost));
      case MenuSortOption.fastest:
        filtered.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
      case MenuSortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        if (widget.appState.isLoading && widget.appState.recipes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (widget.appState.errorMessage != null &&
            widget.appState.recipes.isEmpty) {
          return ErrorStateView(
            message: widget.appState.errorMessage!,
            onRetry: () => widget.appState.refresh(),
          );
        }

        final filteredRecipes = _applyFilters(widget.appState.recipes);

        return RefreshIndicator(
          onRefresh: () => widget.appState.refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Cari menu atau bahan (mis. telur, mie, tempe)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    final selected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _selectedCategory = category);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('≤ 15 Menit'),
                      selected: _quickOnly,
                      onSelected: (value) => setState(() => _quickOnly = value),
                    ),
                    const SizedBox(width: 8),
                    ..._tools.map((tool) {
                      final selected = _selectedTool == tool;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(tool == 'Semua' ? 'Semua Alat' : tool),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _selectedTool = tool);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Menampilkan ${filteredRecipes.length} menu',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  DropdownButton<MenuSortOption>(
                    value: _sortOption,
                    underline: const SizedBox.shrink(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sortOption = value);
                      }
                    },
                    items: const [
                      DropdownMenuItem(
                        value: MenuSortOption.cheapest,
                        child: Text('Urutkan: Termurah'),
                      ),
                      DropdownMenuItem(
                        value: MenuSortOption.fastest,
                        child: Text('Urutkan: Tercepat'),
                      ),
                      DropdownMenuItem(
                        value: MenuSortOption.newest,
                        child: Text('Urutkan: Terbaru'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (filteredRecipes.isEmpty)
                EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: 'Menu Tidak Ditemukan',
                  subtitle:
                      'Coba ubah kata kunci atau reset filter kategori dan alat masak.',
                  actionLabel: 'Reset Filter',
                  onAction: _resetFilters,
                )
              else
                ...filteredRecipes.map(
                  (recipe) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: RecipeCard(
                      recipe: recipe,
                      isFavorite: widget.appState.isFavorite(recipe.id),
                      onTap: () => widget.onOpenRecipe(recipe),
                      onToggleFavorite: () =>
                          widget.appState.toggleFavorite(recipe.id),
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
