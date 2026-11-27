# ADR 0006 — Bluetooth Classic (RFCOMM/SPP)

- **Status:** Aceito como transporte autônomo: comandos e transferência de arquivos em blocos pelo próprio RFCOMM.
- **Contexto:** oferecer controle sem rede Wi-Fi compartilhada, conforme a Fase 7 do plano.
- **Decisão:** implementar RFCOMM/SPP nativo em Kotlin (`BluetoothService`) com UUID SPP padrão, exposto ao Dart por MethodChannel + EventChannels. `BluetoothTransport` implementa `PresentationTransport`; `supportsFileTransfer` passou a ser `true` com transferência em blocos de 2 KB codificados em base64, validados por SHA-256 no DISPLAY.
- **Consequências:**
  - A apresentação pode ser realizada apenas por Bluetooth, sem depender de Wi-Fi: o HOST envia metadados, blocos de arquivo e comandos pelo mesmo link.
  - Arquivos muito grandes tornam a transferência lenta; Wi-Fi continua sendo o transporte preferencial quando disponível.
  - Pareamento manual é necessário antes da conexão (sem descoberta automática nesta POC).
  - Em Android 12+, será necessário solicitar `BLUETOOTH_CONNECT`/`BLUETOOTH_SCAN` em runtime; os dispositivos atuais usam API 28/29.
