# Evidências da Fase 5

## Resultados

- `ProtocolLimits` centraliza heartbeat (5 s), timeout (15 s), retry (2 s / até 20 tentativas), handshake (5 s), download (30 s) e cache (128 MB).
- O foreground service da Fase 0 foi integrado ao servidor da Fase 4; o ícone de notificação apareceu na barra de status do HOST durante a sessão.
- Botão “Ignorar otimizações de bateria” disponível na tela de sessão do HOST.
- `WifiHostSession` reenvia `SESSION_STARTED`, `PRESENTATION_CHANGED` e `SYNC_STATE` quando o DISPLAY reconecta.
- `WifiDisplayClient` envia heartbeat, monitora timeout, tenta reconectar automaticamente e reautentica com o mesmo token.
- `DisplayCache` aplica LRU com limite de 128 MB, revalida SHA-256 do cache e tenta retransferir até 2 vezes quando o checksum diverge.
- Teste automatizado de reconexão confirmou que um cliente reconectado recebe metadados e `SYNC_STATE` com o índice correto.
- Teste unitário de LRU confirmou remoção do arquivo mais antigo e limpeza explícita.

## Teste em dispositivo

Com HOST e DISPLAY conectados e a apresentação em andamento, o Wi-Fi do tablet foi desligado por 4 segundos e religado. Os logs mostraram: perda detectada, 6 tentativas de reconexão, novo `DEVICE_CONNECTED`, reenvio de `SESSION_STARTED`/`PRESENTATION_CHANGED`/`SYNC_STATE` e recepção de heartbeat. O DISPLAY limpou o aviso de erro, voltou para o slide 1/3 e, ao usar o botão **Próximo** no celular, exibiu o slide 2/3. Evidências: `03-display-reconectado.png` e `04-display-comando-apos-reconexao.png`.

A correção envolveu: aumentar o limite de tentativas para 20, zerar o contador após conexão bem-sucedida, preservar a sequência entre reconexões (`ProtocolSession.adopt`) e limpar o aviso de erro quando qualquer mensagem é recebida.

## Comando

```bash
cd mobile
flutter test --timeout 30s
```

23 testes passando; `flutter analyze` limpo.
