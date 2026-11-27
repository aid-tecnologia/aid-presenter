# AID Presenter Relay

Servidor Relay da Fase 8. Roda localmente ou em servidor, com salas e tokens em memória, e retransmite mensagens do protocolo v1 entre HOST e DISPLAY.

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

As variáveis `PORT` e `HOST` são opcionais e permitem trocar porta/interface sem alterar código:

```bash
PORT=9090 HOST=127.0.0.1 ./gradlew run
```

Também é possível gerar uma distribuição e executá-la diretamente:

```bash
./gradlew installDist
PORT=8080 ./build/install/aid-relay/bin/aid-relay
```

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
| Token do DISPLAY para entrar | 5 minutos |
| Token do DISPLAY após conectar | até o fim da sessão (permite reconectar) |
| Sessão autorizada | 8 horas |
| Limpeza periódica | 30 segundos |
| Verificação de expiração em WebSocket | 5 segundos |

Os TTLs espelham o protocolo local (`SessionManager` do app). As salas ficam em memória: persistência em PostgreSQL e storage compatível com S3 são evoluções futuras e **não alteram o contrato do protocolo**.

## Deploy

### Docker

```bash
docker build -t aid-relay .
docker run -d -p 8080:8080 --name aid-relay aid-relay
```

### TLS / `wss://`

O Relay não termina TLS: use um reverse proxy (ex.: nginx/Caddy) com certificado. O app converte automaticamente `http://` → `ws://` e `https://` → `wss://`, então basta informar a URL pública no campo **Endereço do Relay**:

```bash
https://relay.example.com
```

Exemplo de configuração nginx: `deploy/nginx.conf.example`. Ela inclui os cabeçalhos `Upgrade`/`Connection` e timeouts longos para o WebSocket.

### Configuração do app

No HOST e no DISPLAY, o campo **Endereço do Relay** aceita `http(s)://host:porta` e fica salvo no dispositivo. Sem barra final é o formato recomendado; barras finais são removidas automaticamente.

### Verificação

```bash
curl https://relay.example.com/health
# {"status":"ok","uptimeSeconds":...}
```
