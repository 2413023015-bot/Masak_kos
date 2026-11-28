import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../widgets/state_views.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'menu_screen.dart';
import 'recipe_detail_screen.dart';
import 'recommendation_screen.dart';

/// Kerangka navigasi utama dengan 4 tab Bottom Navigation Material 3.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'Masak Kos',
    'Pilihan Menu',
    'Rekomendasi Masak',
    'Favorit Saya',
  ];

  void _openRecipeDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          recipe: recipe,
          appState: widget.appState,
        ),
      ),
    );
  }

  void _switchTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          ListenableBuilder(
            listenable: widget.appState,
            builder: (context, _) {
              if (widget.appState.isSyncing) {
                return const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return IconButton(
                tooltip: 'Sinkronkan resep',
                onPressed: () => widget.appState.refresh(),
                icon: const Icon(Icons.refresh_rounded),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          ListenableBuilder(
            listenable: widget.appState,
            builder: (context, _) => OfflineStatusBanner(
              isOfflineCache: widget.appState.isUsingOfflineCache,
              hasSupabaseConfig: widget.appState.hasSupabaseConfig,
              onRetry: () => widget.appState.refresh(),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                HomeScreen(
                  appState: widget.appState,
                  onOpenRecipe: _openRecipeDetail,
                  onNavigateToTab: _switchTab,
                ),
                MenuScreen(
                  appState: widget.appState,
                  onOpenRecipe: _openRecipeDetail,
                ),
                RecommendationScreen(
                  appState: widget.appState,
                  onOpenRecipe: _openRecipeDetail,
                ),
                FavoritesScreen(
                  appState: widget.appState,
                  onOpenRecipe: _openRecipeDetail,
                  onBrowseMenu: () => _switchTab(1),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _switchTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu_rounded),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Rekomendasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorit',
          ),
        ],
      ),
    );
  }
}
