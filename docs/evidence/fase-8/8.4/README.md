# Evidências — Fase 8.4 (transferência de arquivos pelo Relay)

## Resultados

- Antes do teste, os dados do DISPLAY foram limpos (`adb shell pm clear`) e a tela exibia **Aguardando conteúdo em cache…**, provando que não havia slide local. Evidência: `01-display-sem-cache.png`.
- Na sala `QZVJV4`, o HOST exibiu **Transferência concluída** após enviar o descriptor, os blocos de 2 KB e o `TRANSFER_COMPLETE`. Evidência: `02-host-transferencia-concluida.png`.
- O DISPLAY exibiu `963f0f88-aa07-4589-9813-f2f8a2eed43e recebido e validado` e renderizou **AID POC - pagina 1**, com o conteúdo vindo exclusivamente do Relay. Evidência: `03-display-slide-recebido.png`.
- Um `SLIDE_NEXT` enviado depois atualizou o DISPLAY para `Slide 1` / **AID POC - pagina 2**, confirmando que comandos e transferência coexistem no mesmo canal. Evidência: `04-display-comando-apos-transferencia.png`.

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 31 testes passando
flutter build apk --debug
```

```bash
adb -s 080221190336793 shell pm clear com.aidtecnologia.aid_presenter
```

## Encaminhamento registrado na data

O corte 8.5 (TTL, reconexão e fallback) e o corte 8.6 (preparação para deploy) já foram concluídos.
