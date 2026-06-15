# TASK-06.07: Criar FeedbackOverlay

- **Arquivo(s):** `lib/presentation/overlays/feedback_overlay.dart`
- **Descrição:** Widget overlay breve (1s) mostrando ✓ ou ✗. Props: `bool isCorrect`, `VoidCallback onComplete`. Visual: icone grande centralizado ✓ verde ou ✗ vermelho. Animacao: escala 0.5→1.2→1.0 em 300ms, fade out 500ms. Auto-destroi apos 800ms.
- **Entrada:** Nenhuma
- **Saída:** Feedback visual de acerto/erro
- **Critério de Aceite:** `isCorrect: true` → ✓ verde animado. `false` → ✗ vermelho. Remove apos ~1s.
- **Depende de:** Nenhuma
- **Esforço:** M
