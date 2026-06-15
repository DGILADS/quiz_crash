# TASK-03.07: Verificar baseline — Data layer funcional

- **Arquivo(s):** Nenhum (verificacao)
- **Descrição:** `dart analyze lib/data/` → 0 errors. Criar test rapido que chama `GameContextFactory.create()` e loga o config. Verificar que 30 perguntas carregam.
- **Entrada:** TASK-03.01 ate TASK-03.06
- **Saída:** Data layer compilando e funcional
- **Critério de Aceite:** Factory cria contexto com 30 perguntas, 5 fases, sem crash
- **Depende de:** TASK-03.06
- **Esforço:** P
