/// Konfigurasi kredensial Supabase yang disuntikkan saat compile/build
/// menggunakan `--dart-define` atau `--dart-define-from-file`.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Alias kompatibilitas
  static String get anonKey => publishableKey;

  /// Bernilai true jika URL dan Key valid sudah disediakan.
  static bool get isConfigured =>
      url.trim().isNotEmpty &&
      publishableKey.trim().isNotEmpty &&
      !url.contains('YOUR_PROJECT_ID') &&
      !publishableKey.contains('YOUR_SUPABASE_ANON_KEY');
}
