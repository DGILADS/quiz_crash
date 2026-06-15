# TASK-02.01: Criar enum — Category

- **Arquivo(s):** `lib/domain/enums/category.dart`
- **Descrição:** Criar `enum Category { astronomy, biology, physics }`. Adicionar `String get label` com "Astronomia", "Biologia", "Fisica". Adicionar factory `Category.fromString(String value)` case-insensitive.
- **Entrada:** Nenhuma
- **Saída:** Enum Category com label e factory
- **Critério de Aceite:** `Category.fromString("astronomy") == Category.astronomy`. `Category.astronomy.label == "Astronomia"`. Input inválido lança ArgumentError.
- **Depende de:** Nenhuma
- **Esforço:** P
