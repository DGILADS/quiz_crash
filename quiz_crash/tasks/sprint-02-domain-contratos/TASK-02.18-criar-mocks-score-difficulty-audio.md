# TASK-02.18: Criar mocks — MockScoreService, MockDifficultyService, MockAudioService

- **Arquivo(s):** `lib/testing/mock_score_service.dart`, `lib/testing/mock_difficulty_service.dart`, `lib/testing/mock_audio_service.dart`
- **Descrição:** MockScoreService: implementa IScoreService com logica real. MockDifficultyService: implementa IDifficultyService com logica real. MockAudioService: implementa IAudioService com metodos vazios (no-op).
- **Entrada:** TASK-02.12, TASK-02.13, TASK-02.14
- **Saída:** 3 mocks compilando
- **Critério de Aceite:** Todos os mocks compilam e sao injetaveis no GameContext
- **Depende de:** TASK-02.12, TASK-02.13, TASK-02.14
- **Esforço:** P (os 3 juntos)
