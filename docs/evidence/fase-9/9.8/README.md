# Evidências — Fase 9.8 (múltiplos displays)

POC de múltiplos displays sobre Wi-Fi local, com o protocolo v1 inalterado.

## Montagem

- **HOST:** M8 4G (`080221190336793`, API 29), Wi-Fi em `192.168.18.51`, servidor em `ws://192.168.18.51:39087/ws`.
- **DISPLAY 1:** Moto Z3 Play (`0047002629`), conectado pelo modo manual (URL/sessão/token).
- **DISPLAY 2:** sonda Dart `multi_display_probe.dart` (`DISPLAY-PROBE`) rodando no macOS.
- Apresentação “Nova apresentação” com 4 slides (`teste-pptx.pdf` 1 página + `aid-sample.pdf` 3 páginas).

## Resultados

- O HOST exibiu **“2 tablets conectados / Todos os displays mostram o mesmo slide.”** (`host-two-displays.png`).
- Cada DISPLAY recebeu a boas-vindas no próprio socket: `SESSION_STARTED`, `PRESENTATION_CHANGED` (com os dois PDFs) e o estado atual (`probe-display.log`, linhas 24–25).
- Ao avançar para o **slide 2/4**:
  - HOST: `2 / 4 · aid-sample.pdf · Página 1 de 3`, preview “AID POC - pagina 1” (`host-control-slide2.png`).
  - Moto: `Slide 2 de 4` com o mesmo conteúdo (`moto-display-slide2.png`).
  - Sonda: `SLIDE_GOTO {"index":1}` (`probe-display.log`, linha 31).
- Os dois displays acompanham o mesmo slide; o heartbeat continua chegando à sonda durante a apresentação.

## Correção de bug encontrada na validação

A tela de controle abria em branco e sem responder a toques quando havia um PDF com preview. O log do aparelho mostrou:

```
BoxConstraints forces an infinite width.
additionalConstraints: BoxConstraints(w=Infinity, 48.0<=h<=Infinity)
creator: ConstrainedBox ← _InputPadding ← OutlinedButton ← Row ← Padding ← Column
```

Causa: o tema define `minimumSize: Size.fromHeight(48)` (largura infinita) para os botões. Um botão **dentro de um `Row`** recebe largura ilimitada do `Row`, a restrição vira infinita e a asserção de layout corrompe a árvore de renderização da página inteira. Corrigido fixando `minimumSize: Size(0, 48)` no botão “Rabiscar” (`HostInkPreview`) e nos botões de dispositivo pareado (`DisplayConnectPage`), que ficam dentro de um `Wrap`. Regressão coberta por `test/widget/host_ink_preview_test.dart`.

Também nesta rodada:

- `PdfPageRenderer` passou a **cachear** o PNG por (arquivo, página, largura) e a converter pixels → PNG em um **isolate**, evitando recriar o futuro a cada `build` e bloquear o isolate de UI.
- `PresentationTimerBar` guarda o `ScaffoldMessenger` no ciclo de vida e ignora alertas quando a rota está saindo, evitando `ScaffoldMessenger.of` após o `dispose`.

## Testes

```bash
cd mobile
flutter analyze     # limpo
flutter test        # 92 testes passando
```

Novos testes:

- `test/integration/wifi_host_display_test.dart` — dois DISPLAYs recebem os mesmos comandos, ink e a saída de um deles não afeta o outro.
- `test/unit/protocol_session_test.dart` — sequências independentes por `deviceId`.
- `test/widget/host_ink_preview_test.dart` — regressão do botão em `Row` com o tema padrão.

## Limitações registradas

- Múltiplos displays valem apenas para **Wi-Fi e Hotspot**. **Bluetooth** continua ponto a ponto e o **Relay** continua com um DISPLAY por sessão.
- Todos os displays mostram o **mesmo** slide; não há telas independentes.
- Limite de **8** displays simultâneos.
