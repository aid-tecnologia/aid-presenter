# Evidências — Fase 9.2 (POC de conversão PPTX → PDF)

## Arquivos de referência

Três PPTX reais do conjunto de testes do Apache POI (licença Apache 2.0), com 11–31 KB cada: `table_test.pptx`, `picture-transparency.pptx` e `text-highlight.pptx`.

## Resultado

| Arquivo | Páginas no PDF | Fidelidade observada |
|---|---|---|
| `table_test.pptx` | 1 | Geometria da tabela preservada (linhas/colunas). Células vazias no arquivo de origem. |
| `text-highlight.pptx` | 1 | Texto presente e legível. **Cores de destaque/tema não preservadas** (tudo em preto/azul padrão). |
| `picture-transparency.pptx` | 4 | **Fidelidade baixa**: páginas quase vazias, com apenas um pequeno retângulo preto na primeira. Imagens com transparência não foram reproduzidas. |

Evidências visuais: `converted/*.png` (pré-visualização da primeira página de cada PDF gerado) e `converted/*.pdf` (PDFs convertidos).

## Conclusão da POC

A conversão funciona **offline, em Dart puro**, gera PDF 1.7 válido com uma página por slide e não exige mudança no protocolo. Porém a fidelidade é **parcial**:

- ✅ texto e hierarquia visual básica;
- ✅ geometria de tabelas e formas;
- ⚠️ cores de tema/destaque e alinhamento herdado de layout/mestre são parciais;
- ❌ imagens com transparência e SmartArt não confiáveis;
- ❌ animações e transições não viram páginas (já fora do escopo declarado no ADR 0007).

Isso confirma as limitações já listadas no ADR 0007. A recomendação técnica é seguir com **suporte limitado e explícito**, não prometendo paridade visual com PowerPoint.

## Comandos

```bash
cd mobile
flutter test test/unit/pptx_conversion_test.dart   # 4 testes passando
dart run tool/pptx_poc.dart ../docs/evidence/fase-9/9.2/converted
```

## Dependências e licenças

- `quds_office_engine` 1.5.1 — MIT.
- Fonte embarcada `Roboto-Regular.ttf` — Apache 2.0 (cópia do SDK Flutter + licença em `assets/fonts/Roboto_LICENSE.txt`).
- Fixtures — Apache POI, Apache 2.0.

## Situação posterior

A integração limitada foi entregue no corte 9.3, mantendo explícitas as restrições de fidelidade. A decisão de investir em produção/fidelidade ampliada continua aberta no ADR 0007 e no plano consolidado.
