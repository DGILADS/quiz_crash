/// Arquivo de exemplo para configuração de ambiente.
///
/// PARA USAR:
///   1. Copie este arquivo para env.dart:    cp env.example.dart env.dart
///   2. Preencha SUPABASE_URL e SUPABASE_ANON_KEY com seus valores reais
///   3. Adicione 'lib/env.dart' ao .gitignore para não versionar as chaves
///
/// Os valores abaixo são EXEMPLO — substitua pelos seus.
class AppEnv {
  AppEnv._();

  /// URL do projeto Supabase (ex: https://xxxxxxxxxxxx.supabase.co)
  static const String supabaseUrl = 'rtbhkjdhewkxveoqwmjv';

  /// Chave anônima (publishable key) do Supabase
  /// Encontrada em: Project Settings → API → anon public key
  static const String supabaseAnonKey = 'sb_publishable_LPS6F-dvOGwEo_EhYoClHw_gtpmPhp5';
}
