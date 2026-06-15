# TASK-00.05: Criar questions_pt.json (30 perguntas)

- **Arquivo(s):** `lib/data/questions_pt.json`
- **Descrição:** Criar JSON com 30 perguntas de ciências em português. 3 categorias: astronomy, biology, physics — 10 cada. 2 dificuldades por categoria: 5 easy, 5 medium. Cada pergunta: id, text, answers[4], correct_index (0-3), category, difficulty, explanation. Todos os correct_index devem ser válidos (0-3). Adicionar caminho no pubspec.yaml assets.
- **Entrada:** Nenhuma
- **Saída:** `questions_pt.json` com 30 perguntas válidas
- **Critério de Aceite:** JSON parseia sem erro. 30 perguntas. Nenhuma pergunta tem correct_index inválido. 3 categorias com 10 perguntas cada.
- **Depende de:** TASK-00.03
- **Esforço:** M
