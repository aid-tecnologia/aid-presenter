# Evidências da Fase 3

## Resultados

- Envelope v1 com `version`, `type`, `sessionId`, `deviceId`, `sessionToken`, `sequence`, `timestamp` e `payload` serializa e desserializa via `MessageCodec`.
- Versão diferente de 1, evento desconhecido, campo obrigatório ausente e JSON inválido são rejeitados com `VERSION_MISMATCH`, `UNKNOWN_EVENT` e `INVALID_MESSAGE`.
- `ProtocolSession` gera segredo de 128 bits, token e código de 6 dígitos; o código é de uso único, expira em 5 minutos e limita a 5 tentativas.
- Handshake `DEVICE_CONNECTED` é aceito; duplicata e sequência menor são rejeitadas; token inválido gera `AUTH_FAILED`; sessão expirada gera `SESSION_EXPIRED`.
- Simulação sem transporte validou: handshake → `SYNC_STATE` (índice 2) → duplicata → fora de ordem → `SLIDE_GOTO` → token inválido.
- Contratos de transporte e transferência de arquivos definidos independentemente do meio.
- Documentação com diagrama de sequência em `protocol/specification/README.md`.

## Comando

```bash
cd mobile
flutter test --timeout 30s
```

Todos os testes passaram (20 no total), incluindo os 4 novos testes do protocolo e 1 de simulação.
