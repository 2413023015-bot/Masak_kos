import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../repositories/recommendation_engine.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';

/// Halaman Rekomendasi gabungan: user bisa mengatur budget maksimal,
/// mencentang bahan yang ada di kos, atau mengombinasikan keduanya.
class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({
    super.key,
    required this.appState,
    required this.onOpenRecipe,
  });

  final AppState appState;
  final ValueChanged<Recipe> onOpenRecipe;

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _ingredientSearchController =
      TextEditingController();

  int? _maxBudget;
  final Set<String> _ownedIngredientIds = <String>{};
  String _selectedTool = 'Semua';
  bool _quickOnly = false;
  String _ingredientQuery = '';

  static const List<int> _budgetPresets = [5000, 10000, 15000, 20000];
  static const List<String> _tools = [
    'Semua',
    'Kompor',
    'Rice Cooker',
    'Tanpa Masak',
  ];

  @override
  void dispose() {
    _budgetController.dispose();
    _ingredientSearchController.dispose();
    super.dispose();
  }

  void _selectBudget(int? budget) {
    setState(() {
      _maxBudget = budget;
      if (budget == null) {
        _budgetController.clear();
      } else {
        _budgetController.text = '$budget';
      }
    });
  }

  void _resetAll() {
    setState(() {
      _maxBudget = null;
      _budgetController.clear();
      _ownedIngredientIds.clear();
      _selectedTool = 'Semua';
      _quickOnly = false;
      _ingredientSearchController.clear();
      _ingredientQuery = '';
    });
  }

  List<Ingredient> _availableIngredients() {
    if (widget.appState.ingredients.isNotEmpty) {
      return widget.appState.ingredients;
    }

    final map = <String, Ingredient>{};
    for (final recipe in widget.appState.recipes) {
      for (final item in recipe.ingredients) {
        if (item.ingredient != null) {
          map[item.ingredientId] = item.ingredient!;
        }
      }
    }
    return map.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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

        final allIngredients = _availableIngredients()
            .where((item) => !item.isPantryStaple)
            .toList();
        final query = _ingredientQuery.trim().toLowerCase();
        final visibleIngredients = query.isEmpty
            ? allIngredients
            : allIngredients
                .where((item) => item.name.toLowerCase().contains(query))
                .toList();

        final groupedIngredients = <String, List<Ingredient>>{};
        for (final ingredient in visibleIngredients) {
          groupedIngredients
              .putIfAbsent(ingredient.category, () => [])
              .add(ingredient);
        }

        final recommendations = RecommendationEngine.recommend(
          recipes: widget.appState.recipes,
          maxBudget: _maxBudget,
          ownedIngredientIds: _ownedIngredientIds,
          cookingTool: _selectedTool,
          maxDurationMinutes: _quickOnly ? 15 : null,
        );

        final hasActiveFilter = _maxBudget != null ||
            _ownedIngredientIds.isNotEmpty ||
            _selectedTool != 'Semua' ||
            _quickOnly;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '1. Punya Budget Berapa?',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (hasActiveFilter)
                          TextButton(
                            onPressed: _resetAll,
                            child: const Text('Reset Semua'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Bebas'),
                          selected: _maxBudget == null,
                          onSelected: (_) => _selectBudget(null),
                        ),
                        ..._budgetPresets.map((amount) {
                          final label = '≤ Rp${amount ~/ 1000}rb';
                          return ChoiceChip(
                            label: Text(label),
                            selected: _maxBudget == amount,
                            onSelected: (_) => _selectBudget(amount),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                        setState(() {
                          _maxBudget =
                              digits.isEmpty ? null : int.tryParse(digits);
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Atau ketik budget maksimal (Rp)',
                        hintText: 'Contoh: 12000',
                        prefixText: 'Rp ',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Filter Cepat Alat & Waktu',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('≤ 15 Menit'),
                          selected: _quickOnly,
                          onSelected: (v) => setState(() => _quickOnly = v),
                        ),
                        ..._tools.map((tool) {
                          return ChoiceChip(
                            label: Text(tool == 'Semua' ? 'Semua Alat' : tool),
                            selected: _selectedTool == tool,
                            onSelected: (_) =>
                                setState(() => _selectedTool = tool),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '2. Bahan Apa yang Ada di Kos?',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (_ownedIngredientIds.isNotEmpty)
                          Chip(
                            label: Text('${_ownedIngredientIds.length} dipilih'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bumbu dasar seperti garam, minyak goreng, dan air otomatis dianggap tersedia.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _ingredientSearchController,
                      onChanged: (value) =>
                          setState(() => _ingredientQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Cari bahan (mis. telur, tempe, mie)...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _ingredientQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _ingredientSearchController.clear();
                                  setState(() => _ingredientQuery = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final entry in groupedIngredients.entries) ...[
                      Text(
                        entry.key,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: entry.value.map((ingredient) {
                          final selected =
                              _ownedIngredientIds.contains(ingredient.id);
                          return FilterChip(
                            label: Text(ingredient.name),
                            selected: selected,
                            onSelected: (isSelected) {
                              setState(() {
                                if (isSelected) {
                                  _ownedIngredientIds.add(ingredient.id);
                                } else {
                                  _ownedIngredientIds.remove(ingredient.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Hasil Rekomendasi (${recommendations.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (_ownedIngredientIds.isNotEmpty)
                  Text(
                    'Urut: Kecocokan',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (recommendations.isEmpty)
              EmptyStateView(
                icon: Icons.soup_kitchen_outlined,
                title: 'Belum Ada Menu yang Cocok',
                subtitle:
                    'Coba naikkan batas budget, kurangi filter alat/waktu, atau tambah pilihan bahan.',
                actionLabel: 'Reset Filter',
                onAction: _resetAll,
              )
            else
              ...recommendations.map(
                (result) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RecipeCard(
                    recipe: result.recipe,
                    recommendation: _ownedIngredientIds.isNotEmpty
                        ? result
                        : null,
                    isFavorite: widget.appState.isFavorite(result.recipe.id),
                    onTap: () => widget.onOpenRecipe(result.recipe),
                    onToggleFavorite: () =>
                        widget.appState.toggleFavorite(result.recipe.id),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
