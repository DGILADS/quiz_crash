# Quiz Crash — Task Index

**98 tarefas** | **9 sprints** | **~101h estimadas**

---

## Sprint 0 — Setup (8 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 00.01 | Criar projeto Flutter | `sprint-00-setup/TASK-00.01-criar-projeto-flutter.md` | P |
| 00.02 | Configurar pubspec.yaml dependências | `sprint-00-setup/TASK-00.02-configurar-pubspec-dependencias.md` | P |
| 00.03 | Criar estrutura de diretórios | `sprint-00-setup/TASK-00.03-criar-estrutura-diretórios.md` | P |
| 00.04 | Criar game_config.json | `sprint-00-setup/TASK-00.04-criar-game-config-json.md` | P |
| 00.05 | Criar questions_pt.json (30 perguntas) | `sprint-00-setup/TASK-00.05-criar-questions-pt-json.md` | M |
| 00.06 | Criar questions_en.json placeholder | `sprint-00-setup/TASK-00.06-criar-questions-en-json.md` | P |
| 00.07 | Criar assets placeholder | `sprint-00-setup/TASK-00.07-criar-assets-placeholder.md` | P |
| 00.08 | Verificar baseline — flutter run | `sprint-00-setup/TASK-00.08-verificar-baseline-flutter-run.md` | P |

## Sprint 1 — Core + Engine (7 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 01.01 | Criar core/constants.dart | `sprint-01-core-engine/TASK-01.01-criar-constants.md` | P |
| 01.02 | Criar core/app.dart | `sprint-01-core-engine/TASK-01.02-criar-app.md` | P |
| 01.03 | Criar core/main.dart | `sprint-01-core-engine/TASK-01.03-criar-main.md` | P |
| 01.04 | Criar QuizCrashGame (FlameGame) | `sprint-01-core-engine/TASK-01.04-criar-quiz-crash-game.md` | P |
| 01.05 | Criar BackgroundComponent | `sprint-01-core-engine/TASK-01.05-criar-background-component.md` | P |
| 01.06 | Criar EarthComponent | `sprint-01-core-engine/TASK-01.06-criar-earth-component.md` | P |
| 01.07 | Verificar baseline — engine render | `sprint-01-core-engine/TASK-01.07-verificar-baseline-engine-render.md` | P |

## Sprint 2 — Domain + Contratos (19 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 02.01 | Criar enum Category | `sprint-02-domain-contratos/TASK-02.01-criar-enum-category.md` | P |
| 02.02 | Criar enum Difficulty | `sprint-02-domain-contratos/TASK-02.02-criar-enum-difficulty.md` | P |
| 02.03 | Criar enum GamePhase | `sprint-02-domain-contratos/TASK-02.03-criar-enum-game-phase.md` | P |
| 02.04 | Criar enum GameEvent | `sprint-02-domain-contratos/TASK-02.04-criar-enum-game-event.md` | P |
| 02.05 | Criar entity Question (freezed) | `sprint-02-domain-contratos/TASK-02.05-criar-entity-question.md` | M |
| 02.06 | Criar entity Meteor | `sprint-02-domain-contratos/TASK-02.06-criar-entity-meteor.md` | P |
| 02.07 | Criar entity QuizResult | `sprint-02-domain-contratos/TASK-02.07-criar-entity-quiz-result.md` | P |
| 02.08 | Criar entity Player (freezed) | `sprint-02-domain-contratos/TASK-02.08-criar-entity-player.md` | M |
| 02.09 | Criar entity GameConfig (freezed) | `sprint-02-domain-contratos/TASK-02.09-criar-entity-game-config.md` | M |
| 02.10 | Criar contrato IQuizRepository | `sprint-02-domain-contratos/TASK-02.10-criar-contrato-iquizrepository.md` | P |
| 02.11 | Criar contrato ITimerService | `sprint-02-domain-contratos/TASK-02.11-criar-contrato-itimerservice.md` | P |
| 02.12 | Criar contrato IScoreService | `sprint-02-domain-contratos/TASK-02.12-criar-contrato-iscoreervice.md` | P |
| 02.13 | Criar contrato IDifficultyService | `sprint-02-domain-contratos/TASK-02.13-criar-contrato-idifficultyservice.md` | P |
| 02.14 | Criar contrato IAudioService | `sprint-02-domain-contratos/TASK-02.14-criar-contrato-iaudioservice.md` | P |
| 02.15 | Criar GameContext (contratos) | `sprint-02-domain-contratos/TASK-02.15-criar-game-context.md` | P |
| 02.16 | Criar MockQuizRepository | `sprint-02-domain-contratos/TASK-02.16-criar-mock-quiz-repository.md` | P |
| 02.17 | Criar MockTimerService | `sprint-02-domain-contratos/TASK-02.17-criar-mock-timer-service.md` | P |
| 02.18 | Criar mocks score/difficulty/audio | `sprint-02-domain-contratos/TASK-02.18-criar-mocks-score-difficulty-audio.md` | P |
| 02.19 | Verificar baseline — domain compila | `sprint-02-domain-contratos/TASK-02.19-verificar-baseline-domain-compila.md` | P |

## Sprint 3 — Data + Implementações (7 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 03.01 | Criar JsonQuizRepository | `sprint-03-data-implementacoes/TASK-03.01-criar-json-quiz-repository.md` | M |
| 03.02 | Criar TimerServiceImpl | `sprint-03-data-implementacoes/TASK-03.02-criar-timer-service-impl.md` | P |
| 03.03 | Criar ScoreServiceImpl | `sprint-03-data-implementacoes/TASK-03.03-criar-score-service-impl.md` | M |
| 03.04 | Criar DifficultyServiceImpl | `sprint-03-data-implementacoes/TASK-03.04-criar-difficulty-service-impl.md` | P |
| 03.05 | Criar AudioServiceImpl (stub) | `sprint-03-data-implementacoes/TASK-03.05-criar-audio-service-stub.md` | P |
| 03.06 | Criar GameContextFactory | `sprint-03-data-implementacoes/TASK-03.06-criar-game-context-factory.md` | M |
| 03.07 | Verificar baseline — data layer | `sprint-03-data-implementacoes/TASK-03.07-verificar-baseline-data-layer.md` | P |

## Sprint 4 — State Machine + Event Bus (12 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 04.01 | Criar EventBus | `sprint-04-state-machine/TASK-04.01-criar-event-bus.md` | P |
| 04.02 | Atualizar IGameState | `sprint-04-state-machine/TASK-04.02-atualizar-igame-state.md` | P |
| 04.03 | Criar LoadingState | `sprint-04-state-machine/TASK-04.03-criar-loading-state.md` | M |
| 04.04 | Criar ErrorState | `sprint-04-state-machine/TASK-04.04-criar-error-state.md` | M |
| 04.05 | Criar MenuState | `sprint-04-state-machine/TASK-04.05-criar-menu-state.md` | P |
| 04.06 | Criar PlayingState | `sprint-04-state-machine/TASK-04.06-criar-playing-state.md` | G |
| 04.07 | Criar PausedState | `sprint-04-state-machine/TASK-04.07-criar-paused-state.md` | P |
| 04.08 | Criar GameOverState | `sprint-04-state-machine/TASK-04.08-criar-gameover-state.md` | P |
| 04.09 | Criar InputHandler (debounce) | `sprint-04-state-machine/TASK-04.09-criar-input-handler.md` | M |
| 04.10 | Integrar State Machine no QuizCrashGame | `sprint-04-state-machine/TASK-04.10-integrar-state-machine.md` | G |
| 04.11 | Adicionar AppLifecycleListener | `sprint-04-state-machine/TASK-04.11-adicionar-app-lifecycle-listener.md` | P |
| 04.12 | Verificar baseline — state machine | `sprint-04-state-machine/TASK-04.12-verificar-baseline-state-machine.md` | P |

## Sprint 5 — Game Components (9 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 05.01 | Criar MeteorComponent | `sprint-05-game-components/TASK-05.01-criar-meteor-component.md` | M |
| 05.02 | Integrar meteor no PlayingState | `sprint-05-game-components/TASK-05.02-integrar-meteor-playing-state.md` | M |
| 05.03 | Integrar quiz no PlayingState | `sprint-05-game-components/TASK-05.03-integrar-quiz-playing-state.md` | G |
| 05.04 | Criar ExplosionComponent | `sprint-05-game-components/TASK-05.04-criar-explosion-component.md` | M |
| 05.05 | Integrar explosão no GameOver | `sprint-05-game-components/TASK-05.05-integrar-explosion-gameover.md` | P |
| 05.06 | Criar ParticleComponent | `sprint-05-game-components/TASK-05.06-criar-particle-component.md` | M |
| 05.07 | Integrar partículas acerto/erro | `sprint-05-game-components/TASK-05.07-integrar-particles-acerto-erro.md` | P |
| 05.08 | ColorFilter meteoro por fase | `sprint-05-game-components/TASK-05.08-meteor-color-per-phase.md` | P |
| 05.09 | Verificar baseline — gameplay loop | `sprint-05-game-components/TASK-05.09-verificar-baseline-gameplay-loop.md` | P |

## Sprint 6 — HUD + Overlays (10 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 06.01 | Configurar sistema de overlays | `sprint-06-hud-overlays/TASK-06.01-configurar-overlays.md` | P |
| 06.02 | Criar AnswerButton widget | `sprint-06-hud-overlays/TASK-06.02-criar-answer-button.md` | P |
| 06.03 | Criar TimerBar widget | `sprint-06-hud-overlays/TASK-06.03-criar-timer-bar.md` | M |
| 06.04 | Criar StreakIndicator widget | `sprint-06-hud-overlays/TASK-06.04-criar-streak-indicator.md` | P |
| 06.05 | Criar HudOverlay | `sprint-06-hud-overlays/TASK-06.05-criar-hud-overlay.md` | M |
| 06.06 | Criar QuestionOverlay | `sprint-06-hud-overlays/TASK-06.06-criar-question-overlay.md` | M |
| 06.07 | Criar FeedbackOverlay | `sprint-06-hud-overlays/TASK-06.07-criar-feedback-overlay.md` | M |
| 06.08 | Integrar overlays no PlayingState | `sprint-06-hud-overlays/TASK-06.08-integrar-overlays-playing-state.md` | M |
| 06.09 | Configurar GameWidget overlays | `sprint-06-hud-overlays/TASK-06.09-configurar-gamewidget-overlays.md` | P |
| 06.10 | Verificar baseline — HUD visível | `sprint-06-hud-overlays/TASK-06.10-verificar-baseline-hud.md` | P |

## Sprint 7 — Telas + Game Over + Áudio (8 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 07.01 | Criar MenuScreen | `sprint-07-telas-gameover-audio/TASK-07.01-criar-menu-screen.md` | M |
| 07.02 | Criar GameScreen wrapper | `sprint-07-telas-gameover-audio/TASK-07.02-criar-game-screen.md` | P |
| 07.03 | Criar PauseOverlay | `sprint-07-telas-gameover-audio/TASK-07.03-criar-pause-overlay.md` | P |
| 07.04 | Criar GameOverScreen com revisão | `sprint-07-telas-gameover-audio/TASK-07.04-criar-gameover-screen.md` | G |
| 07.05 | Integrar screens nos estados | `sprint-07-telas-gameover-audio/TASK-07.05-integrar-screens-estados.md` | P |
| 07.06 | Implementar AudioService real | `sprint-07-telas-gameover-audio/TASK-07.06-implementar-audio-real.md` | M |
| 07.07 | Integrar áudio nos eventos | `sprint-07-telas-gameover-audio/TASK-07.07-integrar-audio-eventos.md` | P |
| 07.08 | Verificar baseline — fluxo completo | `sprint-07-telas-gameover-audio/TASK-07.08-verificar-fluxo-completo.md` | P |

## Sprint 8 — Testes + Polimento (18 tasks)

| # | Task | Arquivo | Esforço |
|---|---|---|---|
| 08.01 | Testes JsonQuizRepository | `sprint-08-testes-polimento/TASK-08.01-testes-json-quiz-repository.md` | M |
| 08.02 | Testes TimerServiceImpl | `sprint-08-testes-polimento/TASK-08.02-testes-timer-service.md` | M |
| 08.03 | Testes ScoreServiceImpl | `sprint-08-testes-polimento/TASK-08.03-testes-score-service.md` | M |
| 08.04 | Testes DifficultyServiceImpl | `sprint-08-testes-polimento/TASK-08.04-testes-difficulty-service.md` | M |
| 08.05 | Testes InputHandler | `sprint-08-testes-polimento/TASK-08.05-testes-input-handler.md` | M |
| 08.06 | Testes EventBus | `sprint-08-testes-polimento/TASK-08.06-testes-event-bus.md` | P |
| 08.07 | Testes State Machine | `sprint-08-testes-polimento/TASK-08.07-testes-state-machine.md` | G |
| 08.08 | Widget tests overlays | `sprint-08-testes-polimento/TASK-08.08-testes-overlays.md` | M |
| 08.09 | Widget tests GameOverScreen | `sprint-08-testes-polimento/TASK-08.09-testes-gameover-screen.md` | M |
| 08.10 | Teste integração fluxo completo | `sprint-08-testes-polimento/TASK-08.10-teste-integracao-fluxo-completo.md` | G |
| 08.11 | Edge case tests | `sprint-08-testes-polimento/TASK-08.11-testes-edge-cases.md` | M |
| 08.12 | Ajuste de balanceamento | `sprint-08-testes-polimento/TASK-08.12-ajuste-balanceamento.md` | M |
| 08.13 | Animação fade entre estados | `sprint-08-testes-polimento/TASK-08.13-animacao-transicao-fade.md` | M |
| 08.14 | Shake meteoro ao errar | `sprint-08-testes-polimento/TASK-08.14-shake-meteoro-erro.md` | P |
| 08.15 | Warning visual timer 5s | `sprint-08-testes-polimento/TASK-08.15-warning-timer-5s.md` | P |
| 08.16 | Partículas SpriteBatch | `sprint-08-testes-polimento/TASK-08.16-particulas-sprite-batch.md` | M |
| 08.17 | Limpeza código + dart analyze | `sprint-08-testes-polimento/TASK-08.17-limpeza-codigo-dart-analyze.md` | M |
| 08.18 | Teste manual final 3x | `sprint-08-testes-polimento/TASK-08.18-teste-manual-final.md` | P |

---

## Resumo

| Sprint | Tasks | P | M | G | Total |
|---|---|---|---|---|---|
| S0 Setup | 8 | 7 | 1 | 0 | ~6h |
| S1 Core | 7 | 7 | 0 | 0 | ~5h |
| S2 Domain | 19 | 16 | 3 | 0 | ~12h |
| S3 Data | 7 | 4 | 3 | 0 | ~9h |
| S4 States | 12 | 7 | 3 | 2 | ~14h |
| S5 Components | 9 | 4 | 4 | 1 | ~12h |
| S6 HUD | 10 | 4 | 6 | 0 | ~12h |
| S7 Screens+Audio | 8 | 4 | 3 | 1 | ~11h |
| S8 Testes+Polish | 18 | 5 | 11 | 2 | ~20h |
| **Total** | **98** | **58** | **34** | **6** | **~101h** |

### Legenda Esforço
- **P** (Pequeno) — ≤ 30 min, 1 arquivo simples
- **M** (Médio) — 1-2h, 1-3 arquivos com lógica
- **G** (Grande) — 2-4h, múltiplos arquivos, integração complexa
