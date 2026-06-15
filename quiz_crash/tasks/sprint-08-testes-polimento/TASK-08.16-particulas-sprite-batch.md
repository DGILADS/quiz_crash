# TASK-08.16: Particulas ao acertar (otimizacao SpriteBatch)

- **Arquivo(s):** `lib/presentation/game/components/particle_component.dart` (editar)
- **Descrição:** Se >= 10 particulas simultaneas, usar SpriteBatch para 1 draw call. Limite maximo 30 particulas ativas. Object pooling simples para reutilizar objetos.
- **Entrada:** TASK-05.06
- **Saída:** Particulas otimizadas
- **Critério de Aceite:** 30 particulas ativas sem queda de FPS perceptivel
- **Depende de:** TASK-05.06
- **Esforço:** M
