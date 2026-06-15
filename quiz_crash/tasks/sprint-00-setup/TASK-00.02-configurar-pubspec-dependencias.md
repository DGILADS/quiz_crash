# TASK-00.02: Configurar pubspec.yaml com dependências

- **Arquivo(s):** `pubspec.yaml`
- **Descrição:** Adicionar `flame: 1.22.0` como dependência. Adicionar `dev_dependencies`: `flutter_test`, `flame_test`, `flutter_lints`, `freezed: ^2.5.0`, `json_serializable: ^6.8.0`, `build_runner: ^2.4.0`. Executar `flutter pub get`.
- **Entrada:** Projeto scaffold da TASK-00.01
- **Saída:** pubspec.yaml com dependências resolvidas
- **Critério de Aceite:** `flutter pub get` executa sem erro. `dart analyze` reporta 0 issues.
- **Depende de:** TASK-00.01
- **Esforço:** P
