# Evidências — Fase 8.6 (preparação para deploy)

## Resultados

- `./gradlew installDist` gerou a distribuição executável em `build/install/aid-relay/bin/aid-relay`.
- Executando a distribuição com `PORT=8099`, `GET http://localhost:8099/health` respondeu `{"status":"ok","uptimeSeconds":20}`, confirmando configuração por variável de ambiente.
- `RelayEndpoints.webSocketUri` converte `http://` → `ws://` e `https://` → `wss://`, preservando host, porta e parâmetros `role`/`token`. Testes unitários cobrem ambos os casos.
- O app aceita a URL pública no campo **Endereço do Relay** (ex.: `https://relay.example.com`), persiste a valor e remove barras finais automaticamente.
- `Dockerfile` multi-stage (Gradle 9.5/JDK 17 → JRE 17) e exemplo de reverse proxy nginx com TLS em `relay/deploy/nginx.conf.example`.

## Comandos

```bash
cd relay
./gradlew installDist
PORT=8099 ./build/install/aid-relay/bin/aid-relay
curl http://localhost:8099/health

./gradlew test

cd ../mobile
flutter analyze
flutter test         # 34 testes passando
```

## Estado da Fase 8

Todos os seis cortes entregues. HOST e DISPLAY já trocam comandos, sincronização e arquivos pelo Relay, com expiração, reconexão e fallback. A validação foi feita com os dois aparelhos na mesma rede com acesso à internet; o mesmo servidor publicado com `wss://` atende a redes distintas sem alteração no app.

Itens adiados sem quebrar o contrato: URLs assinadas e storage compatível com S3 (os arquivos trafegam pelo próprio WebSocket, com SHA-256 validado no DISPLAY).
