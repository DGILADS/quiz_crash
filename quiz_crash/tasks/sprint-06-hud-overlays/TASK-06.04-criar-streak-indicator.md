# TASK-06.04: Criar StreakIndicator widget

- **Arquivo(s):** `lib/presentation/widgets/streak_indicator.dart`
- **Descrição:** `StreakIndicator extends StatelessWidget`. Props: `int streak`, `double multiplier`. Visual: streak=0 invisivel, streak>=1 texto "🔥 x{streak}" laranja, multiplier>1 texto "{multiplier}x" dourado. Animacao de escala ao incrementar.
- **Entrada:** Nenhuma
- **Saída:** Indicador de streak visual
- **Critério de Aceite:** Streak=0 → invisivel. Streak=3 → "🔥 x3". Multiplier=2.0 → "2.0x".
- **Depende de:** Nenhuma
- **Esforço:** P
