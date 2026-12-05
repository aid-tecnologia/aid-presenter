# Evidências da Fase 1

Dispositivo: Moto Z3 Play (Android 9, API 28). Persistência validada após reinstalação do APK. O teste explícito sem internet foi realizado posteriormente e está registrado em `../fase-2/`.

## Resultados

1. **Importação via SAF** — `sample.pdf` (3 páginas) e uma imagem PNG importados de `Download/`. O PDF recebeu miniatura da primeira página e contagem correta. Evidência: `01-biblioteca-importada.png`.
2. **Renomear/excluir** — arquivo duplicado excluído com confirmação; imagem renomeada para `Abertura_do_evento.png`.
3. **Visualização** — abertura da imagem em tela cheia e do PDF no visualizador.
4. **Apresentação** — criada com PDF (intervalo 1–2) e imagem; salva localmente. Evidência: `02-apresentacao-com-intervalo.png`.
5. **Persistência** — após reinstalar o APK, os 2 arquivos continuam na biblioteca e a apresentação aparece em “Apresentações recentes” com nome, ordem e intervalo preservados. Evidências: `03-apresentacao-recente.png` e `04-apresentacao-reaberta.png`.

## Pendências registradas na data e situação atual

- Golden tests das telas da biblioteca/criação — concluídos em `mobile/test/golden/screens_golden_test.dart`, incluindo seleção múltipla, renomear e adicionar arquivos.
- Confirmação manual do arraste de reordenação — continua pendente; a lógica de ordenação é coberta por teste unitário e a validação manual está listada no plano consolidado.
