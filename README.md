# AID Presenter

Aplicativo Android que transforma um celular em controlador de apresentações (**HOST**) e um tablet em tela de exibição (**DISPLAY**).

- `specs/` — fonte da verdade visual e funcional (38 imagens).
- `implementation-plan.md` — plano de implementação por fases, com testes, validação e entregáveis.
- `mobile/` — aplicativo Flutter.
- `docs/` — arquitetura e decisões técnicas (ADRs).
- `protocol/` — especificação do protocolo HOST/DISPLAY.
- `relay/` — serviço de internet (fase futura).

## Estado atual

**Fase 0 — Fundação Flutter** em andamento: projeto criado, tema Material 3 com os tokens das specs, roteamento com GoRouter, shell responsivo, Riverpod, CI e testes iniciais. As provas de conceito em dispositivo real (foreground service, PDF e pareamento) ainda dependem de um celular e um tablet conectados.

## Executar

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

O identificador Android é `com.aidtecnologia.aid_presenter`, com `minSdk = 26`.
