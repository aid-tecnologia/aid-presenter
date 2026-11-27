# ADR 0006 — Bluetooth Classic (RFCOMM/SPP)

- **Status:** Aceito como transporte de comandos; arquivos grandes continuam por Wi-Fi.
- **Contexto:** oferecer controle sem rede Wi-Fi compartilhada, conforme a Fase 7 do plano.
- **Decisão:** implementar RFCOMM/SPP nativo em Kotlin (`BluetoothService`) com UUID SPP padrão, exposto ao Dart por MethodChannel + EventChannels. `BluetoothTransport` implementa `PresentationTransport` com `supportsFileTransfer = false`.
- **Consequências:**
  - Funciona apenas para comandos e metadados; arquivos devem ser transferidos antes por Wi-Fi ou já estar no cache do DISPLAY.
  - Pareamento manual é necessário antes da conexão (sem descoberta automática nesta POC).
  - Em Android 12+, será necessário solicitar `BLUETOOTH_CONNECT`/`BLUETOOTH_SCAN` em runtime; os dispositivos atuais usam API 28/29.
