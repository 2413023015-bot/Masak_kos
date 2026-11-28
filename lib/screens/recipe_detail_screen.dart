import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../models/recipe.dart';
import '../models/recipe_ingredient.dart';
import '../state/app_state.dart';
import '../widgets/recipe_image.dart';

/// Halaman detail resep lengkap dengan checklist interaktif bahan dan langkah memasak.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.appState,
  });

  final Recipe recipe;
  final AppState appState;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<String> _checkedIngredientIds = <String>{};
  final Set<int> _checkedSteps = <int>{};

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final essentials = recipe.essentialIngredients;
    final basics = recipe.basicIngredients;

    final totalIngredients = recipe.ingredients.length;
    final doneIngredients = _checkedIngredientIds.length;
    final totalSteps = recipe.steps.length;
    final doneSteps = _checkedSteps.length;
    final allStepsDone = totalSteps > 0 && doneSteps == totalSteps;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(imageAsset: recipe.imageAsset),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black38,
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              ListenableBuilder(
                listenable: widget.appState,
                builder: (context, _) {
                  final isFav = widget.appState.isFavorite(recipe.id);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton.filledTonal(
                      tooltip:
                          isFav ? 'Hapus dari favorit' : 'Simpan ke favorit',
                      onPressed: () =>
                          widget.appState.toggleFavorite(recipe.id),
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav ? Colors.redAccent : null,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    recipe.category,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  recipe.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  recipe.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                _InfoGrid(recipe: recipe),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Daftar Bahan',
                  trailing: '$doneIngredients/$totalIngredients siap',
                ),
                const SizedBox(height: 6),
                Text(
                  'Centang bahan yang sudah kamu siapkan di kos.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                if (essentials.isNotEmpty) ...[
                  Text(
                    'Bahan Utama',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...essentials.map(_buildIngredientTile),
                ],
                if (basics.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Bumbu Dasar & Pelengkap',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...basics.map(_buildIngredientTile),
                ],
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Cara Membuat',
                  trailing: '$doneSteps/$totalSteps langkah',
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: totalSteps == 0 ? 0 : doneSteps / totalSteps,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 12),
                ...recipe.steps.map((step) {
                  final checked = _checkedSteps.contains(step.stepNumber);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    color: checked
                        ? colorScheme.secondaryContainer.withValues(alpha: 0.35)
                        : Colors.white,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        setState(() {
                          if (checked) {
                            _checkedSteps.remove(step.stepNumber);
                          } else {
                            _checkedSteps.add(step.stepNumber);
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: checked
                                  ? colorScheme.secondary
                                  : colorScheme.primaryContainer,
                              foregroundColor: checked
                                  ? Colors.white
                                  : colorScheme.onPrimaryContainer,
                              child: checked
                                  ? const Icon(Icons.check_rounded, size: 16)
                                  : Text(
                                      '${step.stepNumber}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                step.instruction,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.45,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: checked
                                      ? colorScheme.onSurfaceVariant
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Checkbox(
                              value: checked,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _checkedSteps.add(step.stepNumber);
                                  } else {
                                    _checkedSteps.remove(step.stepNumber);
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (allStepsDone)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.celebration_rounded,
                          color: Color(0xFF2E7D32),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Mantap! Semua langkah selesai. Selamat makan!',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF1B5E20),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientTile(RecipeIngredient item) {
    final checked = _checkedIngredientIds.contains(item.id);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: CheckboxListTile(
        value: checked,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        title: Text(
          item.displayName,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            decoration: checked ? TextDecoration.lineThrough : null,
            color: checked ? colorScheme.onSurfaceVariant : null,
          ),
        ),
        subtitle: item.quantityText.isNotEmpty
            ? Text(
                item.quantityText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            : null,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _checkedIngredientIds.add(item.id);
            } else {
              _checkedIngredientIds.remove(item.id);
            }
          });
        },
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InfoCard(
            icon: Icons.payments_outlined,
            label: 'Estimasi',
            value: AppFormatters.formatRupiah(recipe.estimatedCost),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _InfoCard(
            icon: Icons.schedule_rounded,
            label: 'Waktu',
            value: AppFormatters.formatDuration(recipe.durationMinutes),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _InfoCard(
            icon: Icons.soup_kitchen_outlined,
            label: 'Alat',
            value: recipe.cookingTool,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _InfoCard(
            icon: Icons.restaurant_outlined,
            label: 'Porsi',
            value: '${recipe.servings} porsi',
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.trailing,
  });

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            trailing,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
