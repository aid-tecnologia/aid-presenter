# Evidências — Fase 9.4b (uma única tela de DISPLAY)

## Antes

Três telas de DISPLAY (`DisplaySessionPage`, `BluetoothDisplayPage`, `RelayDisplayPage`), cada uma com sua própria lógica de mensagens, cache e renderização — embora já compartilhassem o `PresentationStage`.

## Depois

Uma única tela: **`/display/session` → `DisplaySessionPage`**.

- `DisplayTransportSource` é o contrato mínimo implementado por Wi-Fi, Bluetooth e Relay.
- A tela de configuração de cada transporte apenas conecta e registra o transporte em `activeDisplayTransportProvider`, depois navega para `/display/session`.
- `DisplaySessionPage` trata `PRESENTATION_CHANGED`, `SLIDE_NEXT`, `SLIDE_PREVIOUS`, `SLIDE_GOTO`, `SYNC_STATE`, `TRANSFER_PROGRESS`, `TRANSFER_COMPLETE`, pausa e erro — independente da origem.
- Arquivos vêm do `DisplayCache`; somente no Wi-Fi há download complementar do HOST.

## Validação em dispositivo

| Transporte | Configuração | Tela exibida |
|---|---|---|
| Relay | `01-relay-configuracao.png` | `02-relay-display-unico.png` — `Conexoes_que_movemv · SYNC_STATE · 1/3`, depois slide em tela cheia com `3/3` |
| Bluetooth | `03-bluetooth-configuracao.png` | `04-bluetooth-mesma-tela.png` — **a mesma** `/display/session`, com `Conexoes_que_movemv · 1/3` |

O Wi-Fi/Hotspot já usava `/display/session` e agora também registra o transporte ativo antes de navegar.

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 46 testes passando
flutter build apk --debug
```
