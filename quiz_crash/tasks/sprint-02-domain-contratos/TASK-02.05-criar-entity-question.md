# TASK-02.05: Criar entity — Question

- **Arquivo(s):** `lib/domain/entities/question.dart`
- **Descrição:** Usar `@freezed` para gerar campos: `String id`, `String text`, `List<String> answers`, `int correctIndex`, `Category category`, `Difficulty difficulty`, `String explanation`, `String? hint`. Executar `dart run build_runner build`. `fromJson` deve validar `answers.length == 4` e `correctIndex >= 0 && < 4`.
- **Entrada:** TASK-02.01, TASK-02.02
- **Saída:** Classe Question imutável com fromJson/copyWith gerados
- **Critério de Aceite:** `Question.fromJson(json)` funciona. `question.answers.length == 4`. `copyWith(text: "novo")` retorna nova instância.
- **Depende de:** TASK-02.01, TASK-02.02
- **Esforço:** M
