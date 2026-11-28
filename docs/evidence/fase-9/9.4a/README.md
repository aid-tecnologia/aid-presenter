# Evidências — Fase 9.4a (padronização da visualização DISPLAY)

## Antes

Cada transporte tinha sua própria moldura: o Wi-Fi já usava tela cheia com cabeçalho translúcido, enquanto Bluetooth e Relay mostravam campos de conexão e cards junto do slide (cara de POC).

## Depois

Um único widget `PresentationStage` é usado por `DisplaySessionPage` (Wi-Fi/Hotspot), `BluetoothDisplayPage` e `RelayDisplayPage`:

- slide em tela cheia com `PdfPageRenderer` + `FittedBox`;
- cabeçalho translúcido com nome da apresentação, contador `índice/total` e status do transporte;
- overlays de pausa e erro;
- botão opcional de voltar aos controles.

Bluetooth e Relay entram automaticamente no modo apresentação ao receber `PRESENTATION_CHANGED`. Nos controles, o botão **Exibir apresentação** retoma a tela cheia.

## Validação

- No Relay, o DISPLAY exibiu `Conexoes_que_movemv · Relay · SYNC_STATE · 3/3` com o slide em tela cheia. Evidência: `01-display-stage-relay.png`.
- Ao tocar a seta de voltar, retornou aos controles com o botão **Exibir apresentação** disponível. Evidência: `02-controles-apos-voltar.png`.
- `flutter analyze` limpo e 46 testes passando (incluindo teste de widget do `PresentationStage`).

## Nota

As anotações do apresentador continuam exclusivas da tela HOST local e não aparecem no DISPLAY de nenhum transporte.
