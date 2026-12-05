# AID Presenter

Aplicativo Android que transforma um celular em controlador de apresentações (**HOST**) e um tablet em tela de exibição (**DISPLAY**).

- `specs/` — fonte da verdade visual e funcional (38 imagens).
- `implementation-plan.md` — plano de implementação por fases, com testes, validação e entregáveis.
- `mobile/` — aplicativo Flutter.
- `docs/` — arquitetura e decisões técnicas (ADRs).
- `protocol/` — especificação do protocolo HOST/DISPLAY.
- `relay/` — serviço Relay da fase 8, com deploy via Docker/nginx.

## Estado atual

Fases 0–9.8 entregues: biblioteca e importação (imagem/PDF/PPTX→PDF),
motor de apresentação, protocolo v1, Wi‑Fi local, Hotspot, Bluetooth, Relay,
anotações/rabisco, cronômetro, histórico, Configurações (spec 08), prefetch do
próximo slide, acessibilidade, múltiplos displays e e2e Wi‑Fi validado em
dispositivos reais.

Pendências principais: ampliar os golden tests, validar em dispositivo real
(PDF grande, apresentação longa, reconexão, Wi‑Fi “sem internet”, tela bloqueada),
decidir a produção do PPTX (ADR 0007) e definir as specs 09/12. O detalhamento e
a rastreabilidade ficam em `implementation-plan.md`.

## Executar

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

O identificador Android é `com.aidtecnologia.aid_presenter`, com `minSdk = 26`.
