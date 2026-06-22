// Entry point do app Quiz Crash.
//
// Delega para [core.main] por convenção Flutter: o entry point top-level
// faz apenas a chamada, enquanto a inicialização real (Flame, bindings,
// runApp) fica em [core/main.dart]. Isso mantém o entry point limpo
// e facilita testar a inicialização isoladamente.
import 'package:quiz_crash/core/main.dart' as core;

Future<void> main() async => core.main();


