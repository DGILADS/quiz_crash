# TASK-00.04: Criar game_config.json

- **Arquivo(s):** `lib/data/game_config.json`
- **Descrição:** Criar JSON com config completo do jogo conforme schema v3. Incluir: screen (800x600), 5 fases com time/meteor_speed/score_multiplier/min_net_correct/difficulty. Incluir score (base_points, streak_bonus, max_streak, max_multiplier). Incluir penalty (wrong_answer_time_loss=3, wrong_answer_net_loss=0.5). Incluir debounce (answer_tap_ms=300, pause_button_ms=500). Adicionar caminho no pubspec.yaml assets.
- **Entrada:** Nenhuma
- **Saída:** `game_config.json` válido
- **Critério de Aceite:** `dart run` lê o JSON e decodifica sem erro de parse
- **Depende de:** TASK-00.03
- **Esforço:** P
