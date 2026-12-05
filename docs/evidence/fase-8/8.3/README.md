# Evidências — Fase 8.3 (comandos e sincronização pelo Relay)

## Resultados

- Com HOST e DISPLAY conectados à sala `QK3XHF`, o HOST exibiu `Último comando: SLIDE_NEXT · Slide 3` após três toques em **Próximo**. Evidência: `01-host-comandos.png`.
- O DISPLAY recebeu os comandos, atualizou para `Slide 3` e exibiu `Última mensagem: SYNC_STATE`. O slide foi renderizado do cache local. Evidência: `02-display-sync.png`.
- O comando **Ir para slide** com índice 1 levou o DISPLAY a `Slide 1` e renderizou `AID POC - pagina 2`. Evidência: `03-display-goto.png`.
- O HOST envia `SYNC_STATE` após cada comando e a cada 10 s, garantindo que um DISPLAY que entrou depois receba o índice atual mesmo tendo perdido comandos anteriores.

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 31 testes passando
flutter build apk --debug
```

## Limitação deste corte, superada posteriormente

Na data deste corte, o slide exibido no DISPLAY vinha do cache local (Wi-Fi/Bluetooth). A transferência de arquivos em blocos pelo próprio Relay, com validação SHA-256, foi entregue no corte 8.4.

## Encaminhamento registrado na data

O corte 8.4 e os demais cortes da Fase 8 já foram concluídos; esta limitação não representa o estado atual.
