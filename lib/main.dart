import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'repositories/recipe_repository.dart';
import 'screens/main_shell_screen.dart';
import 'services/local_storage_service.dart';
import 'services/supabase_recipe_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(prefs);

  SupabaseRecipeService? remoteService;
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.publishableKey,
    );
    remoteService = SupabaseRecipeService(Supabase.instance.client);
  }

  final repository = RecipeRepository(
    localStorage: localStorage,
    remoteDataSource: remoteService,
  );
  final appState = AppState(repository: repository);
  await appState.initialize();

  runApp(MasakKosApp(appState: appState));
}

/// Root widget aplikasi Android Masak Kos.
class MasakKosApp extends StatelessWidget {
  const MasakKosApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Masak Kos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: MainShellScreen(appState: appState),
    );
  }
}
