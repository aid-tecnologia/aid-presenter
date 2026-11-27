# AID Presenter Relay

Servidor Relay da Fase 8. Neste corte (8.1) ele roda localmente, com salas e tokens em memória, e retransmite mensagens do protocolo v1 entre HOST e DISPLAY.

## Requisitos

- JDK 17+
- Gradle Wrapper incluído (não é preciso instalar Gradle)

## Executar

```bash
cd relay
./gradlew run
```

O servidor escuta em `http://0.0.0.0:8080`. Para rodar em outra porta:

```bash
PORT=9090 ./gradlew run
```

A variável `PORT` é opcional e permite trocar a porta sem alterar código.

## Testes

```bash
./gradlew test
```

## API

### `GET /health`

```json
{"status":"ok","uptimeSeconds":22}
```

### `POST /rooms`

Cria uma sala e devolve o código (6 caracteres), o token do HOST e o `sessionToken` do protocolo.

```json
{
  "code": "G3LL66",
  "sessionId": "b17da723-...",
  "sessionToken": "3f17dced...",
  "hostToken": "e065ae40...",
  "expiresAt": "2026-11-27T11:01:49Z"
}
```

### `POST /rooms/{code}/authorize`

Autoriza o DISPLAY e devolve o token de curta duração dele.

```json
{
  "sessionId": "b17da723-...",
  "sessionToken": "3f17dced...",
  "displayToken": "1b4a371e...",
  "expiresAt": "2026-11-27T18:56:50Z"
}
```

Erros: `404` sala inexistente, `410` código expirado, `409` sala já autorizada.

### WebSocket `/ws?role=host|display&token=...`

Valida o token e associa a conexão à sala. Mensagens de texto com o envelope v1 são retransmitidas **sem alteração** para a outra extremidade. Envelopes inválidos são descartados; tokens inválidos/expirados encerram a conexão com `VIOLATED_POLICY`.

## TTLs

| Item | Valor |
|---|---|
| Código da sala | 5 minutos |
| Token do DISPLAY | 5 minutos |
| Sessão autorizada | 8 horas |
| Limpeza periódica | 30 segundos |

Os TTLs espelham o protocolo local (`SessionManager` do app). Persistência e storage compatível com S3 entram nos cortes 8.5/8.6.
