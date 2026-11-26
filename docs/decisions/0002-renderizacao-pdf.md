# ADR 0002 — Renderização de PDF com pdfrx

- **Status:** Aceita para o POC básico; PDF grande e miniatura seguem pendentes para a Fase 1.
- **Contexto:** apresentações combinam PDFs e imagens; o DISPLAY precisa renderizar páginas específicas em tela cheia.
- **Decisão:** usar `pdfrx` (3.1.0) para contagem de páginas, renderização por página e miniaturas.
- **Consequências:** é necessário validar PDFs grandes, arquivos protegidos e consumo de memória antes de fixar a dependência. O contrato do protocolo não depende do renderizador.
