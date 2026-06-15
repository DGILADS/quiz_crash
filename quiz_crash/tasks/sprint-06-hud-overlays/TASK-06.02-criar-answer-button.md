# TASK-06.02: Criar AnswerButton widget

- **Arquivo(s):** `lib/presentation/widgets/answer_button.dart`
- **Descrição:** `AnswerButton extends StatelessWidget`. Props: `String label`, `int index`, `VoidCallback onTap`, `bool? isCorrect`. Visual: Container borda arredondada 12px, fundo cinza escuro (neutro)/verde (correto)/vermelho (errado). Texto centralizado 18px. Prefixo "A)", "B)", "C)", "D)".
- **Entrada:** Nenhuma
- **Saída:** Widget de botao de resposta reutilizavel
- **Critério de Aceite:** `isCorrect: true` → fundo verde. `isCorrect: false` → fundo vermelho.
- **Depende de:** Nenhuma
- **Esforço:** P
