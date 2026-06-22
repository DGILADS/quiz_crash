import 'package:flame/flame.dart' show Flame;
import 'package:flutter/material.dart'
    show Brightness, Color, Colors, WidgetsFlutterBinding, runApp;
import 'package:flutter/services.dart'
    show SystemChrome, SystemUiMode, SystemUiOverlayStyle;
import 'package:flutter_dotenv/flutter_dotenv.dart' show dotenv;

import 'package:quiz_crash/core/app.dart' show QuizCrashApp;
import 'package:quiz_crash/data/hive/hive_config.dart' show HiveConfig;
import 'package:quiz_crash/data/supabase/supabase_config.dart'
    show SupabaseConfig;

/// Inicialização real do app: bindings do Flutter, SystemUI, prefixo do Flame,
/// Hive, Supabase e runApp.
///
/// Separada do entry point top-level (`lib/main.dart`) para manter a
/// superfície de inicialização testável e isolada. O [Flame.images.prefix]
/// é configurado aqui antes de qualquer carregamento de assets, e o
/// [SystemChrome] é configurado para que o canvas do jogo (Fase/Espaço)
/// se estenda sob a status bar do sistema — o HUD é sobreposto à barra
/// do SO para formar uma única faixa unificada no topo da tela.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Hive (persistência local).
  await HiveConfig.init();

  // Carrega variáveis de ambiente do arquivo .env (credenciais do Supabase).
  await dotenv.load();

  // Inicializa Supabase (autenticação + banco PostgreSQL remoto).
  // As chaves vêm do .env — veja o arquivo .env na raiz do projeto.
  // Se o .env não existir ou as chaves estiverem vazias, a inicialização
  // falha silenciosamente e o app opera apenas com Hive local.
  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];
  if (supabaseUrl != null &&
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey != null &&
      supabaseAnonKey.isNotEmpty) {
    await SupabaseConfig.init(
      supabaseUrl: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
  }

  // Edge-to-edge: o canvas do jogo se estende atrás da status bar do
  // sistema. Sem isto, o Flutter reserva uma faixa opaca no topo.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Status bar transparente com ícones claros (brancos) — o canvas escuro
  // do jogo aparece através dela. As chaves `statusBarIconBrightness` e
  // `statusBarBrightness` parecem redundantes, mas cada plataforma
  // interpreta a "brilho" de modo invertido: no iOS a chave refere-se
  // ao brilho da BAR, no Android refere-se ao brilho do CONTEÚDO. A
  // combinação abaixo produz ícones brancos nas duas plataformas.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    // Barra de navegação semi-transparente (0xCC = ~80% opaco) — o
    // canvas do jogo continua parcialmente visível, evitando a sensação
    // de uma faixa preta sólida na base.
    systemNavigationBarColor: Color(0xCC000000),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Define o prefixo de assets do Flame para que Sprite.load('file.png')
  // resolva para 'assets/images/file.png' (a chave real do asset Flutter).
  // Sem este prefixo, o Flame procuraria os assets na raiz do bundle.
  Flame.images.prefix = 'assets/images/';

  runApp(const QuizCrashApp());
}
