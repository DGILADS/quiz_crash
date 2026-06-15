# TASK-03.06: Criar GameContextFactory

- **Arquivo(s):** `lib/core/game_context_factory.dart`
- **Descrição:** `GameContextFactory` com metodo estatico `create(Locale locale)`: 1) Carregar game_config.json → GameConfig.fromJson → validate(). 2) Criar JsonQuizRepository, carregar questions. 3) Criar TimerServiceImpl, ScoreServiceImpl, DifficultyServiceImpl, AudioServiceImpl. 4) Retornar GameContext. Se JSON invalido ou questions vazio: lanca excecao.
- **Entrada:** TASK-03.01 a TASK-03.05, TASK-02.15
- **Saída:** Factory que orquestra inicializacao assincrona completa
- **Critério de Aceite:** `await GameContextFactory.create(Locale('pt'))` retorna GameContext populado. JSON invalido lanca excecao.
- **Depende de:** TASK-03.01, TASK-03.02, TASK-03.03, TASK-03.04, TASK-03.05, TASK-02.15
- **Esforço:** M
