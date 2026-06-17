import 'package:flame/flame.dart' show Flame;
import 'package:flutter/material.dart' show WidgetsFlutterBinding, runApp;

import 'package:quiz_crash/core/app.dart' show QuizCrashApp;

/// Inicialização real do app: bindings do Flutter, prefixo do Flame e runApp.
///
/// Separada do entry point top-level (`lib/main.dart`) para manter a
/// superfície de inicialização testável e isolada. O [Flame.images.prefix]
/// é configurado aqui antes de qualquer carregamento de assets.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Define o prefixo de assets do Flame para que Sprite.load('file.png')
  // resolva para 'assets/images/file.png' (a chave real do asset Flutter).
  // Sem este prefixo, o Flame procuraria os assets na raiz do bundle.
  Flame.images.prefix = 'assets/images/';

  runApp(const QuizCrashApp());
}
