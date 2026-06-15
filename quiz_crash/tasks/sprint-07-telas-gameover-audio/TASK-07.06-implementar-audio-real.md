# TASK-07.06: Implementar AudioService real

- **Arquivo(s):** `lib/data/services/audio_service_impl.dart` (editar — substituir stub)
- **Descrição:** Carregar assets de audio no `preload()` usando `FlameAudio.audioCache`. `playCorrect()`: `FlameAudio.play('correct.mp3')`, etc. Adicionar try/catch em cada play. Adicionar assets de audio no pubspec.yaml.
- **Entrada:** TASK-03.05, TASK-00.07
- **Saída:** Servico de audio funcional (assets faltando = warning)
- **Critério de Aceite:** `audioService.preload()` completa sem crash. `audioService.playCorrect()` nao lanca excecao.
- **Depende de:** TASK-03.05, TASK-00.07
- **Esforço:** M
