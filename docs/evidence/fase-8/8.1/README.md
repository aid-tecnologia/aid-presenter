# Evidências — Fase 8.1 (núcleo do Relay)

## Resultados

- Projeto `relay/` criado com Gradle Wrapper 9.5.0, Kotlin 2.4.21 e Ktor 3.6.2 (Netty).
- `GET /health` responde `{"status":"ok","uptimeSeconds":22}` com o servidor rodando em `0.0.0.0:8080`.
- `POST /rooms` retorna código de 6 caracteres, `sessionId`, `sessionToken` e `hostToken`.
- `POST /rooms/{code}/authorize` retorna `displayToken` com TTL de 5 min e `sessionToken` igual ao do HOST.
- Código inválido retorna `404`; código expirado retorna `410`; segunda autorização retorna `409`.
- Gateway WebSocket `/ws` valida token e papel, retransmite o envelope v1 **byte a byte** entre HOST e DISPLAY (ambas as direções), descarta envelopes inválidos e encerra conexões com token inválido usando `VIOLATED_POLICY`.
- Limpeza periódica remove salas expiradas (teste unitário com relógio controlado).
- Variável `PORT` troca a porta de escuta sem alterar código.

## Comandos

```bash
cd relay
./gradlew test     # 15 testes passando
./gradlew run      # servidor em http://0.0.0.0:8080
```

## Conectividade

O Mac que hospeda o Relay está em `192.168.18.75`. Ambos os dispositivos responderam ao ping:

- Moto Z3 Play (HOST): 64 bytes, ttl=64, ~176 ms
- M8 4G (DISPLAY): 64 bytes, ttl=64, ~188 ms

Isso confirma que os aparelhos conseguem alcançar o servidor local. Na data deste corte, a conexão efetiva do app ao Relay ainda seria validada no corte 8.2.

## Encaminhamento registrado na data

O corte 8.2 (`RelayTransport`, criação de sala e autorização) já foi concluído, assim como os cortes posteriores da Fase 8.
