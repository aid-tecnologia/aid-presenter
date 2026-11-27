# Protocolo AID Presenter v1

Contrato de mensagens entre HOST (celular que controla) e DISPLAY (tablet que exibe). O protocolo é independente do transporte: Wi-Fi local, Hotspot, Bluetooth e Relay usam o mesmo envelope.

## Envelope

```json
{
  "version": 1,
  "type": "SLIDE_GOTO",
  "sessionId": "session-123",
  "deviceId": "host-pixel-8-pro",
  "sessionToken": "<token recebido no handshake>",
  "sequence": 19,
  "timestamp": 1795600000,
  "payload": { "index": 3 }
}
```

- `timestamp` é informativo; a ordem é determinada por `sequence`.
- `sessionToken` é o segredo trocado no pareamento e deve acompanhar toda mensagem após o handshake.
- `version` diferente de 1 é rejeitada com `VERSION_MISMATCH`.

## Eventos

| Evento | Uso |
|---|---|
| SESSION_CREATED | HOST cria a sessão e o segredo de pareamento |
| DEVICE_CONNECTED / DEVICE_DISCONNECTED | Handshake e desconexão |
| SESSION_STARTED / SESSION_ENDED | Ciclo de vida da apresentação |
| SESSION_EXPIRED | TTL da sessão/código encerrado |
| PRESENTATION_CHANGED | Troca de apresentação |
| PRESENTATION_PAUSED / PRESENTATION_RESUMED | Pausa e retomada |
| SLIDE_NEXT / SLIDE_PREVIOUS / SLIDE_GOTO | Navegação na sequência unificada |
| SYNC_STATE | Restauração do índice após reconexão |
| TRANSFER_PROGRESS / TRANSFER_COMPLETE / TRANSFER_ERROR | Progresso de arquivos |
| HEARTBEAT | Verificação de vida |
| ERROR / AUTH_FAILED | Falhas |

## Pareamento e autenticação

1. O HOST gera um segredo aleatório de **128 bits** e um código de **6 dígitos** derivado por SHA-256 do par `(sessionId, secret)`.
2. O QR Code contém o segredo; o código de 6 dígitos é uma credencial curta com validade de 5 minutos, no máximo 5 tentativas e uso único. O **token da sessão** vale por 8 horas (ou até o encerramento), para não expirar durante uma apresentação longa ou um pareamento manual demorado.
3. O DISPLAY envia `DEVICE_CONNECTED` com `deviceId` e `sessionToken`.
4. Mensagens com token inválido/ausente são rejeitadas com `AUTH_FAILED`.
5. `sequence` repetida ou menor que a última aplicada é rejeitada (duplicata/fora de ordem).
6. O `ws://` local é cleartext; o contrato já aceita `wss://` no Relay.

## Fluxo principal

```mermaid
sequenceDiagram
    participant H as HOST (celular)
    participant D as DISPLAY (tablet)
    H->>H: SESSION_CREATED (segredo 128 bits + código)
    D->>H: QR Code / código de 6 dígitos
    H->>H: valida código (TTL, tentativas, uso único)
    D->>H: DEVICE_CONNECTED (deviceId, sessionToken)
    H->>D: SESSION_STARTED + PRESENTATION_CHANGED
    H->>D: SLIDE_NEXT / SLIDE_GOTO (sequence++)
    D->>H: HEARTBEAT
    Note over H,D: perda de conexão
    D->>H: DEVICE_CONNECTED (reautenticação)
    H->>D: SYNC_STATE (índice do último slide)
```

## Tratamento de erros

| Código | Estado na UI |
|---|---|
| PAIRING_FAILED | Falha na conexão |
| CONNECTION_LOST | Conexão perdida / reconexão automática |
| AUTH_REJECTED / AUTH_FAILED | Pareamento pendente / acesso negado |
| VERSION_MISMATCH | Falha na conexão |
| TRANSFER_FAILED | Falha na transferência |
| CORRUPT_FILE | Falha na validação SHA-256 |
| SESSION_EXPIRED | Sessão encerrada |

## Implementação Dart

- `lib/shared/protocols/presentation_message.dart` — envelope e eventos tipados.
- `lib/shared/protocols/message_codec.dart` — JSON e validação.
- `lib/shared/protocols/session_manager.dart` — pareamento, TTL, replay e sincronização.
- `lib/shared/protocols/transport_contract.dart` — contratos de transporte e transferência.
