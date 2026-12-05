# ADR 0004 — Autenticação do pareamento

- **Status:** Aceita e implementada (segredo de 128 bits, código com TTL/uso único/rate limit, `sessionToken`, `deviceId` e `sequence`).
- **Contexto:** a interface afirma “conexão protegida”, mas QR Code e código de 6 dígitos são segredos transportáveis e o WebSocket local é cleartext.
- **Decisão:** QR Code contém segredo aleatório de 128 bits; o código de 6 dígitos é uma credencial curta com TTL, uso único e rate limit. O handshake troca `sessionToken`, presente nas mensagens seguintes, com `deviceId` e proteção contra replay por `sequence`.
- **Consequências:** o protocolo já nasce compatível com tokens de curta duração do Relay. A limitação do `ws://` local deve ser documentada ao usuário.
