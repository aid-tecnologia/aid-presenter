# ADR 0007 — Suporte a PPTX

- **Status:** Aceito para POC; POC concluída no corte 9.2 e integração limitada entregue no corte 9.3. Produção com fidelidade ampliada permanece pendente de decisão.
- **Contexto:** o app já apresenta PDFs e imagens, com renderização, cache, transporte e protocolo próprios. A Fase 9 pede suporte a PowerPoint sem quebrar o contrato do protocolo v1 nem exigir internet.

## Opções avaliadas (nov/2026)

| Opção | Licença | Avaliação |
|---|---|---|
| `quds_office_engine` 1.5.1 | MIT | Dart puro, sem `dart:ui`/nativo. Abre PPTX (formas, tabelas, notas, layouts/mestres, placeholders, cores de tema, ordem de slides) e exporta Office → PDF 1.7 com fontes subsets. Compatível com Dart 3.12+ (projeto usa 3.14). |
| `office_viewer` + `office_viewer_engine_dart` | MIT | Dart puro, view-only baseado em tiles; não se integra ao pipeline de PDF do app e é muito recente (0 stars). |
| `flutter_pptx` 0.1.3 | MIT (repositório) | Apenas **criação** de PPTX a partir de markdown/widgets; desatualizado (2023). |
| Syncfusion Flutter PPTX | — | Não existe pacote publicado; Syncfusion cobre PDF/DocIO/XlsIO, não PPTX. |
| LibreOffice no dispositivo | GPL/LGPL | Inválido para apps Android comuns: dependência nativa pesada e compatibilidade de licença com distribuição na Play Store. |
| Conversão na nuvem | — | Viola o requisito de funcionamento offline e introduce dependência do Relay. |

## Decisão

Adotar **conversão de PPTX para PDF no dispositivo** usando `OfficePdfExport` de `quds_office_engine` no momento da importação. O arquivo convertido passa a ser uma apresentação de páginas PDF como qualquer outra: mesmo `SlideAssetDescriptor`, `DisplayCache`, `PdfPageRenderer` e transportes (Wi-Fi, Hotspot, Bluetooth, Relay).

Nenhum campo novo é adicionado ao envelope do protocolo v1: o DISPLAY continua recebendo apenas o PDF convertido e seu SHA-256.

## Consequências

- A apresentação funciona offline e em todos os transportes já validados, sem trabalho adicional de protocolo.
- A fidelidade não é idêntica ao PowerPoint: SmartArt não é implementado; apenas um subconjunto de DrawingML (formas e traços) é desenhado; alinhamento/ancoragem de texto herdados de layout/mestre são parciais; animações e transições não viram páginas.
- Animações e transições **não serão prometidas** como suportadas nesta fase.
- A exportação com fontes subsets exige uma fonte TrueType embarcada no app (com licença compatível, ex.: SIL OFL 1.1). Isso entra no corte 9.2.
- Conversão acontece uma única vez na importação e o resultado é validado por SHA-256, mantendo o custo fora do caminho de apresentação.

## Validação da POC e decisão pendente

A POC do corte 9.2 foi concluída com arquivos de referência do Apache POI e está documentada em `docs/evidence/fase-9/9.2/`. A conversão offline gerou PDFs válidos, mas a fidelidade é parcial: texto e tabelas básicas funcionam; cores de tema, imagens com transparência e SmartArt não são confiáveis.

A integração limitada e explícita foi entregue no corte 9.3, sem prometer paridade visual com PowerPoint. A decisão ainda aberta é investir em produção/fidelidade ampliada, não repetir a POC.
