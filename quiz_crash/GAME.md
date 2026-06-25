# Quiz Crash — Documentação do Jogo

Documento de design e regras de negócio do Quiz Crash. Cobre a máquina de estados, sistema de fases, regras de pontuação e o comportamento esperado de cada componente visual.

---

## 1. Visão Geral

**Quiz Crash** é um jogo de quiz arcade construído em Flutter com o motor 2D [Flame](https://flame-engine.org/). Um meteoro cai em direção à Terra enquanto o jogador responde perguntas de múltipla escolha. Cada acerto reinicia o meteoro (que volta a cair do topo, mais rápido). Quando o meteoro atinge a Terra **ou** o tempo da fase expira, o jogo termina.

- **Resolução fixa**: 800×600 pixels.
- **Idioma jogável**: português (PT). O array de perguntas em inglês está vazio — cair em `ErrorState`.
- **Idioma de assets de UI**: PT-BR.

---

## 2. Stack e Arquitetura

| Camada | Diretório | Responsabilidade |
|---|---|---|
| `core/` | `lib/core/` | Wiring, event bus, container de dependências (`GameContext`), constantes, entrypoint. |
| `domain/` | `lib/domain/` | Entidades puras (sem dependência de Flutter), contratos (interfaces) e enums. |
| `data/` | `lib/data/` | Implementações concretas: `JsonQuizRepository`, `ScoreServiceImpl`, `DifficultyServiceImpl`, `TimerServiceImpl`, `AudioServiceImpl`. Lê `lib/data/game_config.json` e `lib/data/questions_pt.json`. |
| `presentation/states/` | `lib/presentation/states/` | State machine (`IGameState`). Cada estado encapsula comportamento + overlays + componentes. |
| `presentation/game/` | `lib/presentation/game/` | `QuizCrashGame` (FlameGame) e componentes de mundo (`Meteor`, `Earth`, `Background`, `Particle`, `Explosion`) + `InputHandler`. |
| `presentation/overlays/` | `lib/presentation/overlays/` | Widgets Flutter renderizados sobre o Flame: HUD, pergunta, feedback, pause, menu, game-over, error. |

Princípios:

- **Dependency injection via `GameContext`**: as services são injetadas pelo `GameContextFactory` na inicialização.
- **Event bus FIFO** desacopla input, lógica e UI — todas as transições de estado passam por `GameEventBus.emit()`.
- **Hand-written, no codegen**: `freezed`/`json_serializable` estão em `dev_dependencies` mas entidades e configs são Dart puro.
- **Sprites via Canvas**: todos os componentes visuais (`Background`, `Earth`, `Meteor`, `Explosion`, `Particle`) sobrepõem `render(Canvas)`. Não há sprites compósitos ou animações baseadas em `SpriteAnimation` exceto a explosão.
- **Juice do meteoro**: `MeteorComponent` gira proporcionalmente à velocidade, cresce até +18% de escala e ganha um halo de brilho (`MaskFilter.blur`) cuja opacidade/raio aumentam conforme se aproxima da Terra (`_approachProgress`). Acerto/erro disparam um flash de tela cheia (`ScreenFlashOverlay`, verde/vermelho) via `QuizCrashGame.flashScreen`.

---

## 3. Máquina de Estados

Cada estado implementa `IGameState`:

```dart
void enter(QuizCrashGame game);     // chamado uma vez ao entrar
void exit(QuizCrashGame game);      // chamado uma vez ao sair
void update(double dt, QuizCrashGame game);  // por frame
bool canTransitionTo(GameEvent event);       // guarda de transição
```

### Estados

| Estado | Trigger de entrada | Mostra | Eventos que aceita |
|---|---|---|---|
| `LoadingState` | Boot / Restart | Spinner | `loaded`, `error` |
| `MenuState` | `loaded` bem-sucedido | `MenuScreen` | `start`, `quit` |
| `PlayingState` | `start` | HUD + pergunta + meteoro | `pause`, `gameOver`, `answerSelected` |
| `PausedState` | `pause` | `PauseOverlay` | `resume`, `gameOver`, `quit` |
| `GameOverState` | `gameOver` | Explosão + `GameOverScreen` | `restart`, `quit` |
| `ErrorState` | Falha ao carregar | `ErrorOverlay` | `loaded` (retry), `quit` |

### Diagrama de transições

```
                          ┌─────────────────────────────────┐
                          ▼                                 │
   ┌─────────────┐  loaded   ┌──────────┐  start   ┌──────────────┐
   │ LoadingState│ ────────► │ MenuState│ ───────► │ PlayingState │
   └─────────────┘           └──────────┘          └──────────────┘
         │ error                ▲   ▲                   │  │
         ▼                      │   │                   │  │
   ┌──────────┐  loaded         │   │  quit             │  │
   │ErrorState│ ─────► Menu     │   └───────────────────┘  │
   └──────────┘                 │                          │
        │ quit                  │       ┌──────────────┐  │
        └───────────────────────┘       │ PausedState  │◄─┘ pause
                                        └──────────────┘
                                              │ resume
                                              ▼
                                       (volta ao PlayingState)

   PlayingState ──gameOver──► ┌──────────────┐
                              │ GameOverState│ ──restart──► LoadingState
                              └──────────────┘ ──quit─────► MenuState
```

Eventos `answerSelected` e `phaseUp` **não causam mudança de estado** — são consumidos internamente por `PlayingState`.

---

## 4. Loop Principal

A cada frame, `QuizCrashGame.update(dt)`:

1. **Clamp `dt`** ao intervalo `[0, 1/30]` para evitar saltos absurdos em frames lentos.
2. **Delega** ao estado atual: `_currentState.update(dt, game)`.
3. **Drena o event bus** e processa cada evento em ordem FIFO via `_processEvent`.

`PlayingState.update(dt, game)`:

1. `timerService.tick(dt)` — avança o cronômetro.
2. Se `remaining ≤ 5s` (zona de warning) → toca tick sonoro a cada 1s.
3. Se `timer.isExpired` → emite `GameEvent.gameOver`.
4. Se `inputHandler.pendingAnswerIndex != null` → processa a resposta via `_handleAnswer`.

---

## 5. Fases e Progressão

Configuração em `lib/data/game_config.json` → `phases[]`. A progressão é baseada em `Player.netCorrect` (saldo: `+1.0` por acerto, `-0.5` por erro).

### Tabela atual

| Fase | Tempo | Velocidade meteoro | Multiplicador | `minNetCorrect` | Dificuldade |
|---|---|---|---|---|---|
| 1 | 60s | ×1.0 (50 px/s) | ×1.0 | 0 | easy |
| 2 | 50s | ×1.2 (60 px/s) | ×1.2 | 6 | easy |
| 3 | 40s | ×1.5 (75 px/s) | ×1.5 | 8 | medium |
| 4 | 30s | ×1.8 (90 px/s) | ×2.0 | 8 | medium |
| 5 | 20s | ×2.2 (110 px/s) | ×3.0 | 10 | hard |

### Regras de progressão

- **`DifficultyService.currentPhase(player, config)`** percorre as fases e retorna a maior cujo `minNetCorrect` é satisfeito pelo `netCorrect` do jogador. Plateau na última fase.
- **`DifficultyService.shouldLevelUp(player, config)`** retorna `true` quando a fase atual do serviço é maior que `player.phase`.
- **No level-up** (`PlayingState._handleCorrect`):
  1. `player.phase = currentPhase.number`
  2. `timerService.reset(newPhase.timeSeconds)`
  3. `audioService.playPhaseUp()`
  4. `eventBus.emit(GameEvent.phaseUp)` (evento informativo, sem transição)

### Validações do config (`GameConfig.validate`)

- Pelo menos uma fase.
- Primeira fase deve ter `minNetCorrect == 0`.
- `minNetCorrect` deve ser **não-decrescente** entre fases (caso contrário `AssertionError`).

---

## 6. Sistema de Pontuação

### Fórmula (em `ScoreServiceImpl.calculatePoints`)

```
pontos = floor((basePoints + bonusVelocidade + bonusStreak) × multiplier)
```

| Componente | Valor |
|---|---|
| `basePoints` | 100 (config) |
| `bonusVelocidade` | `floor(remainingRatio × maxTimeBonus)`, clamped em `[0, maxTimeBonus]` |
| `bonusStreak` | `min(streak, maxStreak) × 25` (cap em 5 acertos consecutivos) |
| `multiplier` | `1.0 + (streak/maxStreak) × (maxMultiplier − 1.0)` |
| `maxTimeBonus` | 60 (config) |

### Cálculo do `remainingRatio`

Computado em `PlayingState._handleCorrect`:

```dart
final limit = ctx.timerService.limit;
final remainingRatio =
    limit > 0 ? (ctx.timerService.remaining / limit).clamp(0.0, 1.0) : 0.0;
```

> **Importante**: o `remainingRatio` é a fração do tempo **restante** quando a resposta é registrada. Quanto mais rápido o jogador responde, maior o bônus. Resposta no último segundo dá bônus 0. Resposta instantânea dá bônus máximo (60 pts).

### Multiplicador de fase vs. multiplicador de streak

| Multiplicador | Origem | Efeito |
|---|---|---|
| `phase.scoreMultiplier` | `DifficultyService` | **Aplicado ao score**: combinado com o multiplicador de streak em `ScoreServiceImpl.applyCorrect` (`streakMult × phaseMult`). Fase 1 ×1.0 → fase 5 ×3.0. Também influencia velocidade do meteoro e sensação de fase. |
| `streak multiplier` | `ScoreServiceImpl.calculateMultiplier` | Aplicado sobre `(base + bonusVelocidade + bonusStreak)`. Vai de 1.0 (sem streak) a `maxMultiplier` = 3.0 (streak cheio de 5). |

---

## 7. Penalidades (resposta errada)

Aplicadas em `PlayingState._handleWrong`:

| Penalidade | Valor |
|---|---|
| Tempo perdido | `−5s` (`penalty.wrong_answer_time_loss`) |
| `Player.netCorrect` | `−0.5` |
| `Player.streak` | resetado para 0 |
| Meteoro | shake por 0.3s (offset aleatório ±5 px) |
| Partículas | burst vermelho de 4 partículas |
| Som | `audioService.playWrong()` |

Acerto (`PlayingState._handleCorrect`):

| Efeito | Valor |
|---|---|
| `Player.netCorrect` | `+1.0` |
| `Player.streak` | `+1` (cap em `maxStreak` = 5) |
| Meteoro | removido e respawnado em X aleatório |
| Partículas | burst verde de 8 partículas |
| Som | `audioService.playCorrect()` |
| Possível level-up | se `netCorrect` cruzou o threshold da próxima fase |

---

## 7.5. Power-ups

Sistema gerenciado por `IPowerUpService` (`PowerUpServiceImpl`), injetado no `GameContext`. Estado por-partida (resetado em `PlayingState.enter`). Config em `game_config.json → powerups`.

| Power-up | Asset | Efeito |
|---|---|---|
| **Escudo** (`shield`) | `powerup_shield.png` | Anula um impacto do meteoro: na colisão, `consumeShield()` devolve o meteoro ao topo em vez de game over. |
| **Câmera-lenta** (`slowMo`) | `powerup_slowmo.png` | Por `slowmo_seconds` (6s), aplica `slowmo_factor` (0.5) a meteoro **e** cronômetro via `timeScale` — bullet-time sincronizado. |
| **Pontos 2×** (`doublePoints`) | `powerup_multiplier.png` | Dobra os pontos dos próximos `double_points_answers` (3) acertos. |

- **Concessão**: a cada acerto, `maybeGrant(rng)` concede um power-up aleatório com probabilidade `spawn_chance` (0.22). Toca `playPowerUp()` + floating text.
- **Ativação**: o jogador toca no chip do power-up na barra da HUD (`_PowerUpBar`), que chama `activate(type)`. Chips mostram quantidade ou estado ativo (tempo/uso restante).

## 8. Debounce (anti-duplo-tap)

Configurado em `lib/data/game_config.json` → `debounce`:

| Ação | Threshold | Comportamento |
|---|---|---|
| `answer_tap_ms` | 300ms | Ignora taps repetidos no mesmo botão-resposta. |
| `pause_button_ms` | 500ms | Ignora taps repetidos em pause/resume/restart. |

Implementação em `InputHandler._debounce(lastTap, thresholdMs)`: comparação direta de timestamps em millis.

---

## 9. Componentes Visuais (Flame `PositionComponent`)

### `BackgroundComponent`

- Composto por duas camadas: `background_stars.png` (opaco) + `background_nebula.png` (alpha 0.3).
- Tamanho: viewport inteiro (800×600).
- **Estático**, sem update.

### `EarthComponent`

- Sprite `meteor_earth.png` centralizado horizontalmente em Y=520.
- Tamanho: 200×100.
- **Estático**, sem update. É o "alvo" do meteoro.

### `MeteorComponent` (protagonista visual)

- Tamanho: 64×64.
- **Spawn**: Y=-50 (fora da tela), X aleatório uniforme em `[32, 768]`.
- **Queda**: linear, `y += speed × dt` (sem gravidade, sem easing).
- **Sprite por fase**:
  - Fases 1–3 → `meteor_small.png` (paleta gray/orange/red).
  - Fases 4–5 → `meteor_large.png` (paleta deepOrange/white).
- **Cor por fase** aplicada via `ColorFilter.mode(color, BlendMode.srcATop)`.
- **Shake** (resposta errada): 0.3s, offset aleatório ±5 px em ambos os eixos. Não altera `meteor.y` real — só o `position` visual.
- **Colisão com Terra**: quando `meteor.y >= 490` (`earthY − 30`), emite `GameEvent.gameOver`.
- **Resetado** a cada acerto: volta a Y=-50, novo X aleatório, velocidade da fase atual, `hasCollided = false`.
- **Pausado** quando `game.isPaused == true`.

### `ParticleComponent`

- Container que emite bursts via `burst(position, count, color)`.
- Cada partícula (`_Particle`): velocidade aleatória em direção randômica uniforme (60–180 px/s), vida 0.6s com fade linear.
- Reusa `meteor_small.png` com ColorFilter.
- Verde (8 partículas) no acerto, vermelho (4 partículas) no erro.

### `ExplosionComponent`

- Spritesheet `explosion_spritesheet.png`, 4 frames de 128×128 px, `stepTime = 0.125s`.
- `removeOnFinish: true` — se auto-remove após tocar.
- Posicionado em `game.lastMeteorPosition` (capturado por `PlayingState.exit`).

### `InputHandler`

- Componente Flame que recebe taps dos overlays.
- Expõe `pendingAnswerIndex` que `PlayingState.update` consome uma vez por frame.
- Aplica debounce por tipo de ação (ver seção 8).

---

## 10. Overlays (Flutter widgets sobre o Flame)

| ID | Estado que mostra | Conteúdo |
|---|---|---|
| `hud` | `PlayingState` | `StreakIndicator` (esquerda) + `TimerBar` (centro) + Score (direita). |
| `question` | `PlayingState` | Card central com texto da pergunta + 4 botões em grid 2×2. Animação fade-in + slide-up (350ms). |
| `feedback` | `PlayingState` (após resposta) | ✓ verde ou ✗ vermelho animado (800ms: scale + fade). |
| `pause` | `PausedState` | Texto "Jogo pausado" + botão Resume. |
| `menu` | `MenuState` | Título + botão Jogar. |
| `gameOver` | `GameOverState` | Pontuação final + estatísticas (acertos/erros/streak máximo) + review de respostas erradas + Restart/Menu. |
| `error` | `ErrorState` | Mensagem de erro + botões Retry/Menu. |

---

## 11. Game Over

Duas condições disparam `GameEvent.gameOver`:

1. **`MeteorComponent.update`**: `meteor.y >= 490` → impacto.
2. **`PlayingState.update`**: `timerService.isExpired` → tempo esgotado.

Ambos caem em `GameOverState`, que:

1. Captura o `Player` final via `_resolvePlayerForGameOver()`.
2. Cria e posiciona uma `ExplosionComponent` em `game.lastMeteorPosition`.
3. Toca `audioService.playExplosion()` + `playGameOver()`.
4. Mostra o overlay `gameOver`.

Ações no overlay:

| Botão | Evento |
|---|---|
| Jogar Novamente | `GameEvent.restart` → `LoadingState` |
| Menu | `GameEvent.quit` → `MenuState` |

---

## 12. Lifecycle Hooks

`AppLifecycleListener` registrado em `QuizCrashGame._registerLifecycleListener`:

| Callback | Condição | Ação |
|---|---|---|
| `onHide` | App vai pra background | Se está jogando ou com `PlayingState` salvo → emite `pause`. |
| `onInactive` | App inativo (multitasking switcher) | Mesma lógica do `onHide`. |
| `onShow` | App volta ao foreground | Se está pausado → emite `resume`. |
| `onResume` | App retomado | Mesma lógica do `onShow`. |
| `onDetach` | App encerrado | Emite `quit`. |

> A retenção de `_savedPlayingState` no `_currentState` é necessária para que `PlayingState` possa ser restaurado **sem reinicialização** (preserva posição do meteoro, score, streak, etc.).

---

## 12.5. Progressão Meta (retenção)

Camada persistente entre sessões gerenciada por `IMetaProgressService` (`MetaProgressServiceImpl`), injetada no `GameContext`. Persiste via `MetaStore` — abstração chave-valor com `HiveMetaStore` (box `preferences` do Hive) em produção e in-memory nos testes. **Não usa adapters tipados** (evita migração de schema).

- **XP & Nível**: ao fim de cada partida, `recordGameResult(GameStats)` concede XP = `score/10 + fase×25 + acertos×5` (+bônus de missão). O nível é derivado por `levelFor(xp)`: nível 2 exige 300 XP, cada nível seguinte +150.
- **Missão diária**: "Acerte 20 perguntas hoje". Acumula acertos por data (reseta no dia seguinte); ao concluir, concede +150 XP uma única vez (`claimed`).
- **Conquistas**: avaliadas em `recordGameResult` a partir das estatísticas finais — `firstGame`, `streak5`, `score5000`, `reachPhase5`, `sharpshooter` (enum `Achievement`). Persistidas por `key`.
- **Surfacing**: o resumo (`MetaSummary`) é exibido em `GameOverScreen`/`WinScreen` via `MetaSummaryPanel` (XP ganho, barra de nível, missão, conquistas novas). O `MenuScreen` mostra um selo com nível + progresso da missão. O maior streak da partida é capturado em `PlayingState.exit` → `game.lastMaxStreak`.

## 13. Configuração

Toda a tunagem do jogo vive em `lib/data/game_config.json`:

```jsonc
{
  "screen":         { "width": 800, "height": 600 },
  "phases":         [ /* 5 PhaseConfig */ ],
  "score":          { "base_points", "streak_bonus", "max_streak",
                      "max_multiplier", "max_time_bonus" },
  "penalty":        { "wrong_answer_time_loss", "wrong_answer_net_loss" },
  "debounce":       { "answer_tap_ms", "pause_button_ms" }
}
```

Estruturas Dart correspondentes em `lib/domain/entities/game_config.dart`:

- `ScreenConfig`
- `PhaseConfig`
- `ScoreConfig`
- `PenaltyConfig`
- `DebounceConfig`
- `GameConfig` (validador `validate()`)

---

## 14. Pontos de Atenção

1. **Perguntas**: `questions_pt.json` tem ~150 perguntas; `questions_en.json` ~40. O locale é forçado para `pt` em `core/app.dart`.
2. **Áudio (SFX + BGM, opcional)**: `AudioServiceImpl` envolve cada chamada do `FlameAudio` em try/catch — assets ausentes apenas logam, sem crash. Toca **música de fundo em loop** (`bgm_menu`/`bgm_gameplay_01`/`bgm_game_over`) trocada por estado (Menu/Playing/GameOver), além dos SFX. O **mute** é persistido na box `preferences` do Hive (`audio_muted`) e exposto por um botão na HUD. Som de streak (`sfx_streak`) toca quando a sequência sobe de nível (≥2); clique (`sfx_button_click`) nos botões do menu.
3. **Multiplicador no HUD = real**: o HUD recebe o multiplicador **efetivo** (streak × fase) calculado pelo `IScoreService` real em `game_screen.dart` e passado como prop ao `HudOverlay`/`StreakIndicator`. Não há mais fórmula duplicada no overlay.
4. **`questionPool` embaralhado uma vez** no `enter` do `PlayingState`. Quando o pool esgota, o comportamento depende de `JsonQuizRepository.next()`.
5. **`netCorrect` é a única métrica de progressão**. Score não influencia level-up.
6. **`AppLifecycleListener` é fire-and-forget**: retido apenas para evitar GC.

---

## 15. Comandos Úteis

```bash
flutter pub get
flutter analyze       # zero erros
flutter test          # 85 testes
flutter run -d macos  # ou chrome/android/ios/linux/windows
flutter build apk
flutter build macos
flutter build web
```

---

## 16. Estrutura de Arquivos

```
quiz_crash/
├── lib/
│   ├── main.dart                  → core/main.dart → core/app.dart
│   ├── core/                      app, constants, event bus, GameContext
│   ├── data/                      JSON repository + services
│   ├── domain/                    entities, contracts, enums
│   ├── presentation/              Flame game, states, overlays, screens, widgets
│   └── testing/                   mock services
├── assets/
│   ├── audio/                     .mp3 opcionais
│   ├── fonts/                     Orbitron, Inter, JetBrains Mono
│   └── images/                    (placeholder — tudo é Canvas)
└── test/                          85 testes em 5 subdiretórios
```
