# Evidências — Fase 9.4c (configuração única do DISPLAY)

## Resultado

`features/display/` passou a ter apenas quatro arquivos:

| Arquivo | Papel |
|---|---|
| `display_connect_page.dart` | única tela de conexão (Wi-Fi / Hotspot / Bluetooth / Relay) |
| `display_session_page.dart` | única tela de exibição |
| `presentation_stage.dart` | palco compartilhado |
| `display_scan_page.dart` | leitura do QR Code do HOST |

Foram removidos `display_entry_page.dart`, `bluetooth_display_page.dart` e `relay_display_page.dart`.

## Validação em dispositivo

- Ao entrar pelo Bluetooth, a tela **Entrar como DISPLAY** abriu com o chip **Bluetooth** selecionado e os pareados listados. Evidência: `01-tela-unica-bluetooth.png`.
- Ao tocar no chip **Relay**, o formulário de endereço e código apareceu no mesmo app bar. Evidência: `02-tela-unica-relay.png`.
- Com a sala `5XP4UC`, o DISPLAY conectou pela tela única e abriu direto `/display/session`, exibindo `Conexoes_que_movemv · SYNC_STATE · 3/3`. Evidência: `03-display-apos-conexao-unica.png`.

## Rotas

- Nova: `/display/connect?transport=wifi|hotspot|bluetooth|relay`.
- Atalhos mantidos: `/display/entry`, `/bluetooth/display`, `/relay/display` (todos apontam para a tela única com o transporte inicial correspondente).

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 46 testes passando
flutter build apk --debug
```
