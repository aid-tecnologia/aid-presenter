# ADR 0003 — Modelo de intervalo de páginas e identidade do slide

- **Status:** Aceita e implementada (contadores, `SLIDE_GOTO` e `SYNC_STATE` usam índice absoluto de slide).
- **Contexto:** as specs mostram PDFs contribuindo com intervalos (por exemplo, páginas 1–8), enquanto o modelo inicial só tinha `mediaAssetId` e `position`.
- **Decisão:** `MediaAsset.pageCount` e `PresentationItem.pageStart/pageEnd`. A sequência da apresentação é derivada como `SlideRef(presentationItemId, pageNumber)`.
- **Consequências:** `SLIDE_GOTO`, contadores e `SYNC_STATE` passam a usar índice absoluto de slide, não posição de arquivo. Imagens têm `pageStart = pageEnd = 1`.
