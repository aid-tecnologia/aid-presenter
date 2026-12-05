# Evidências — Fase 8.2 (transporte e ingresso no app)

## Resultados

- A opção **Internet** na tela de dispositivos deixou de ser “Em breve” e agora abre a folha **Conectar pelo Relay**, com **Criar sessão (HOST)** e **Entrar como DISPLAY**. Evidência: `01-internet-opcao.png`.
- No Moto Z3 Play, **Criar sala e conectar** criou a sala `G5LTGF`, exibiu o código em destaque com botão de copiar e passou ao estado `connected`. Evidência: `02-host-sala-criada.png`.
- No M8 4G, ao informar `G5LTGF` e tocar em **Entrar na sala**, o estado passou a `connected` no mesmo servidor. Evidência: `03-display-conectado.png`.
- O endereço do Relay (`http://192.168.18.75:8080`) é exibido nas duas telas, pode ser alterado e fica persistido em `SharedPreferences`.
- `RelayTransport` implementa `PresentationTransport`, declara `supportsFileTransfer = true` e converte o esquema automaticamente (`http` → `ws`, `https` → `wss`).

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 31 testes passando
flutter build apk --debug
```

```bash
cd relay
./gradlew run        # servidor em 192.168.18.75:8080
```

## Limitações deste corte, superadas posteriormente

Na data deste corte, a conexão WebSocket estava estabelecida, mas o app ainda não enviava comandos nem arquivos pelo Relay. Comandos/SYNC_STATE foram entregues no corte 8.3 e transferência de arquivos no corte 8.4.

## Encaminhamento registrado na data

O corte 8.3 e os demais cortes da Fase 8 já foram concluídos; estas limitações não representam o estado atual.
