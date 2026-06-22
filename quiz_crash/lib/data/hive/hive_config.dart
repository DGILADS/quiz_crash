import 'package:hive_flutter/hive_flutter.dart';

import 'models/hive_game_result.dart';
import 'models/hive_player_profile.dart';

/// Inicialização do Hive — registra adaptadores e abre boxes.
///
/// Deve ser chamado antes de qualquer operação de leitura/escrita,
/// idealmente no boot do app (em [core/main.dart]).
///
/// Uso:
/// ```dart
/// await HiveConfig.init();
/// ```
class HiveConfig {
  HiveConfig._();

  /// Inicializa o Hive: `Hive.initFlutter()` + registra adaptadores
  /// + abre as boxes padrão.
  static Future<void> init() async {
    await Hive.initFlutter();

    // Registra adaptadores manuais (sem codegen).
    Hive.registerAdapter(HiveGameResultAdapter());
    Hive.registerAdapter(HivePlayerProfileAdapter());

    // Abre boxes padrão.
    await Hive.openBox<HiveGameResult>('games');
    await Hive.openBox<HivePlayerProfile>('profiles');
    await Hive.openBox('preferences');
  }
}
