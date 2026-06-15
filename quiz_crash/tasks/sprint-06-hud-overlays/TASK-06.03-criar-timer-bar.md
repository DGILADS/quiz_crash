# TASK-06.03: Criar TimerBar widget

- **Arquivo(s):** `lib/presentation/widgets/timer_bar.dart`
- **Descrição:** `TimerBar extends StatelessWidget`. Props: `double remainingSeconds`, `double totalSeconds`. Visual: Container altura 20px, largura 760px. Preenchimento = remaining/total como fracao. Cor: azul (>10s), amarelo (5-10s), vermelho pulsante (0-5s). Animacao pulsar nos ultimos 5s.
- **Entrada:** Nenhuma
- **Saída:** Barra de timer regressiva visual
- **Critério de Aceite:** Barra preenche 100% no inicio. Reduz proporcionalmente. Ultimos 5s: vermelha pulsante.
- **Depende de:** Nenhuma
- **Esforço:** M
