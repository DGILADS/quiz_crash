# TASK-04.09: Criar InputHandler com debounce

- **Arquivo(s):** `lib/presentation/game/input_handler.dart`
- **Descrição:** `InputHandler extends Component with HasGameRef<QuizCrashGame>`. `onTapAnswer(int index)` com debounce 300ms: se tempo desde ultimo tap < 300ms, ignorar. `onTapPause()` debounce 500ms. `onTapResume()` debounce 500ms. `onTapRestart()` debounce 500ms. Campo `int? pendingAnswerIndex`.
- **Entrada:** TASK-04.01
- **Saída:** InputHandler com protecao contra double-tap
- **Critério de Aceite:** Dois taps em < 300ms → so o primeiro processado. Tap apos 400ms → processado.
- **Depende de:** TASK-04.01
- **Esforço:** M
