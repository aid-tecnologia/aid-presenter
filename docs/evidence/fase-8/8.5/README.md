# Evidências — Fase 8.5 (expiração, reconexão e fallback)

## Resultados

- Configurado um endereço de Relay inválido (`10.255.255.1`), o DISPLAY exibiu a mensagem amigável **“Servidor do Relay não respondeu”** e o botão **Usar conexão local**, que leva à tela de dispositivos (Wi-Fi/Hotspot/Bluetooth). Evidência: `01-fallback-usar-conexao-local.png`.
- Com o servidor fora por alguns minutos na rodada anterior, o HOST chegou a `Estado: failed` e também exibiu o botão de fallback.
- Na sala `NQBFMK`, o DISPLAY estava `connected` (`02-display-conectado-antes.png`). O Wi-Fi foi desativado por 4 s e reativado: o app passou por `disconnected` e voltou sozinho a `connected` em ~12 s, com `SYNC_STATE` recebido. Evidência: `03-display-reconectado.png`.
- Após a correção das tentativas silenciosas, o logcat do tablet registrou **0 exceções não tratadas** durante a reconexão (antes eram 13).

## Mudanças no servidor

- Conexões WebSocket são encerradas quando a sessão expira (verificação a cada 5 s).
- O token do DISPLAY passa a valer até o fim da sessão após o primeiro `connect`, permitindo reconectar sem precisar de um novo código.

## Comandos

```bash
cd relay && ./gradlew test    # testes de expiração/token passando
cd mobile && flutter test     # 32 testes passando (inclui FallbackPolicy)
```

## Encaminhamento registrado na data

O corte 8.6 (configuração por ambiente, `wss://`, URL base e preparação para deploy) já foi concluído.
