# TASK-02.06: Criar entity — Meteor

- **Arquivo(s):** `lib/domain/entities/meteor.dart`
- **Descrição:** Classe Dart pura (sem freezed). Campos: `double speed`, `double x`, `double y`, `int phase`, `bool hasCollided`. Construtor: `Meteor({this.speed=50, this.x=0, this.y=-50, this.phase=1, this.hasCollided=false})`. Método `reset()`: y=-50, hasCollided=false.
- **Entrada:** Nenhuma
- **Saída:** Classe Meteor mutável
- **Critério de Aceite:** `meteor.reset()` redefine posição e colisão
- **Depende de:** Nenhuma
- **Esforço:** P
