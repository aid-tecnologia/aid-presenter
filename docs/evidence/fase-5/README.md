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

## Teste em dispositivo (parcial)

Com HOST e DISPLAY conectados e a apresentação em andamento, o Wi-Fi do tablet foi desligado por alguns segundos e religado. O HOST voltou a exibir “Tablet conectado”, mas a interface do DISPLAY permaneceu com o aviso “Conexão com o HOST perdida” e não retomou automaticamente o slide. Esse comportamento está registrado como pendente no plano; a lógica de reconexão/sincronização está validada por teste automatizado.

## Comando

```bash
cd mobile
flutter test --timeout 30s
```

23 testes passando; `flutter analyze` limpo.
