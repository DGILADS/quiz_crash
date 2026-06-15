# TASK-05.08: Aplicar colorFilter no meteoro por fase

- **Arquivo(s):** `lib/presentation/game/components/meteor_component.dart` (editar)
- **Descrição:** Ao receber `phase` no `reset()`, aplicar colorFilter: Fase 1: cinza, Fase 2: orange, Fase 3: red, Fase 4: deepOrange, Fase 5: white. Usar `ColorFilter.mode(cor, BlendMode.srcATop)`. Armazenar `_paint.colorFilter`.
- **Entrada:** TASK-05.01
- **Saída:** Meteoro muda de cor conforme fase
- **Critério de Aceite:** Fase 1: cinza. Fase 3: vermelho.
- **Depende de:** TASK-05.01
- **Esforço:** P
