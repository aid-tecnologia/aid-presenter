# ADR 0008 — Múltiplos displays

- **Status:** Aceito para Wi-Fi e Hotspot. Bluetooth e Relay permanecem ponto a ponto.
- **Contexto:** eventos e salas grandes pedem mais de uma tela exibindo a mesma apresentação. A Fase 9.8 pede uma decisão documentada e uma POC em dispositivo real antes de prometer o recurso. O protocolo v1 já é estável e não pode quebrar compatibilidade com DISPLAYs existentes.

## Opções avaliadas

| Opção | Avaliação |
|---|---|
| Broadcast no HOST Wi-Fi/Hotspot, mantendo o protocolo v1 | O HOST já aceita conexões simultâneas de vários clientes. Basta guardar um socket por `deviceId` e enviar cada comando a todos. Nenhum campo novo no envelope. |
| Protocolo v2 com sessão por display e sincronização de estado própria | Quebraria a compatibilidade com os DISPLAYs já entregues e adicionaria complexidade sem ganho para o caso "espelhar o mesmo slide". |
| Um socket primário e replicação via servidor externo | Exigiria infraestrutura e sairia do requisito de funcionamento local/offline. |

## Decisão

Adicionar múltiplos DISPLAYs **apenas sobre Wi-Fi e Hotspot**, onde o HOST já expõe um servidor WebSocket e HTTP.

- `WifiHostSession` passa a manter um `Map<String, WebSocketChannel>` por `deviceId` e **transmite** cada `PresentationMessage` a todos os sockets.
- Cada DISPLAY recebe, no próprio socket e apenas ao se conectar, a sequência de boas-vindas: `SESSION_STARTED`, `PRESENTATION_CHANGED` e `SYNC_STATE` com o slide atual.
- Um DISPLAY que reconecta com o mesmo `deviceId` tem o socket anterior fechado; o novo socket assume o lugar e recebe a boas-vindas.
- O `deviceId` do DISPLAY deixa de ser fixo `DISPLAY` e passa a ser único (`DISPLAY-<uuid>`), permitindo distinguir conexões.
- As sequências de mensagens são rastreadas **por dispositivo** (`Map<deviceId, ...>`), evitando que a numeração de um DISPLAY invalide a de outro.
- Limite de **8 displays simultâneos** (`ProtocolLimits.maxConnectedDisplays`); conexões além do limite são recusadas com `policyViolation`.
- Nenhum campo é adicionado ao envelope do protocolo v1: o formato das mensagens permanece o mesmo.

Bluetooth continua RFCOMM ponto a ponto e o Relay continua com uma única sessão DISPLAY por vez (`SessionRegistry` guarda um socket por papel). Essas limitações são intencionais e estão registradas em `implementation-plan.md`.

## Consequências

- Refletir o mesmo slide em várias telas funciona offline, sem Relay e sem alterar o protocolo.
- O HOST mostra "Tablet conectado" ou "N tablets conectados" e reforça que todos veem o mesmo slide.
- Reconexões individuais não derrubam os demais displays.
- Todos os displays mostram sempre o **mesmo** slide: não há telas independentes nem conteúdo diferente por tela.
- Como um comando é replicado para todos, um DISPLAY lento não bloqueia os outros; a escrita em cada socket é isolada.
- O HOST não diferencia papéis nem apresenta telas distintas por dispositivo.

## Validação

POC em rede local: M8 4G como HOST (`ws://192.168.18.51:39087/ws`) e **dois** DISPLAYs — um Moto Z3 Play real e uma sonda Dart (`DISPLAY-PROBE`) no macOS. O HOST exibiu **"2 tablets conectados / Todos os displays mostram o mesmo slide."**; ao avançar para o slide 2/4, o palco do Moto e a sonda receberam o mesmo comando (`SLIDE_GOTO {"index":1}`). Evidências em `docs/evidence/fase-9/9.8/`.
