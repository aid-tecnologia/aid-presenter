# Evidências — Fase 9.4d (monitor e rabisco ao vivo)

## Resultados

- As telas HOST (Wi-Fi, Bluetooth e Relay) passaram a exibir um **monitor do slide atual** com o mesmo conteúdo que o DISPLAY mostra. Evidência: `01-monitor-host.png`.
- Desenhando sobre o monitor, o traço amarelo aparece imediatamente no HOST e no DISPLAY. Evidências: `02-rabisco-host.png` e `03-rabisco-display.png`.
- O cabeçalho do DISPLAY passa a mostrar `INK_STROKE · 3/3` enquanto o traço está ativo, confirmando a chegada do evento pelo Relay.
- Após 7 s, o traço desapareceu automaticamente nos dois aparelhos. Evidência: `04-rabisco-expirado.png`.

## Como funciona

- Novo evento aditivo `INK_STROKE` no protocolo v1: `strokeId`, `color`, `width`, `ttlMs`, `timestamp`, `done` e `points` normalizados (0..1). Clientes antigos ignoram o evento; o Relay repassa qualquer `type`.
- `InkController` guarda os traços, envia snapshots a cada atualização e os remove após 5 s com fade nos últimos 40% da vida.
- `InkCanvas` desenha com `CustomPainter`: interativo no HOST, somente leitura no DISPLAY.
- Botão **Limpar rabisco** (ícone de vassoura) apaga o traço atual imediatamente.

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 49 testes passando
flutter build apk --debug
```

## Observação

A validação em dispositivo foi feita pelo Relay. As telas HOST Wi-Fi e Bluetooth usam o mesmo `HostInkPreview` e seus caminhos de envio já existentes (`sendInk` e `_sendPayload`); os testes de integração desses transportes continuam passando.
