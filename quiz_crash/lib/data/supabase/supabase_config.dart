import 'package:supabase_flutter/supabase_flutter.dart';

/// Inicialização do Supabase — configura URL e chave anônima.
///
/// Deve ser chamado antes de qualquer operação de autenticação ou
/// consulta remota, idealmente no boot do app (em [core/main.dart]),
/// após o [HiveConfig.init()].
///
/// Uso:
/// ```dart
/// await SupabaseConfig.init(
///   supabaseUrl: 'https://xxx.supabase.co',
///   anonKey: 'eyJhbGci...',
/// );
/// ```
class SupabaseConfig {
  SupabaseConfig._();

  /// Inicializa o Supabase com a URL do projeto e a chave anônima.
  ///
  /// [supabaseUrl] — URL do projeto Supabase (ex: https://xyz.supabase.co).
  /// [publishableKey] — chave anônima (public) do projeto.
  static Future<void> init({
    required String supabaseUrl,
    required String publishableKey,
  }) async {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: publishableKey,
    );
  }
}
