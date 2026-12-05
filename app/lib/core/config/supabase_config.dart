/// Configuration Supabase injectée à la compilation via `--dart-define`.
///
/// Exemple :
/// ```bash
/// flutter run \
///   --dart-define=SUPABASE_URL=https://votre-projet.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=votre-cle-anon
/// ```
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _legacyAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static String get publishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _legacyAnonKey;

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
