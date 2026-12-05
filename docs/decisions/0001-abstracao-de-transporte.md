# ADR 0001 — Abstração de transporte e contrato de mensagens

- **Status:** Aceita e implementada nos quatro transportes (Wi‑Fi, Hotspot, Bluetooth, Relay).
- **Contexto:** Wi-Fi local, Hotspot, Bluetooth e Relay terão meios diferentes de conexão, mas devem enviar os mesmos comandos.
- **Decisão:** `PresentationTransport` expõe `connect(ConnectionRequest)`, `send`, `messages`, `connectionState`, `capabilities` e `dispose`. A transferência de arquivos fica em `FileTransfer`, com eventos de progresso.
- **Consequências:** o motor de apresentação não conhece o meio; Bluetooth pode degradar funções não suportadas via `capabilities`. O contrato precisa permanecer compatível com o Relay.
