# TASK-08.08: Widget tests — Overlays

- **Arquivo(s):** `test/presentation/overlays/hud_overlay_test.dart`, `test/presentation/overlays/question_overlay_test.dart`, `test/presentation/overlays/feedback_overlay_test.dart`
- **Descrição:** HudOverlay: renderiza timer bar, score, streak. QuestionOverlay: renderiza pergunta + 4 botoes, tap chama callback. FeedbackOverlay: renderiza ✓/✗, desaparece apos timeout.
- **Entrada:** TASK-06.05, TASK-06.06, TASK-06.07
- **Saída:** 6-8 widget tests verdes
- **Critério de Aceite:** `flutter test test/presentation/overlays/` → todos passam
- **Depende de:** TASK-06.05, TASK-06.06, TASK-06.07
- **Esforço:** M
