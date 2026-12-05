# AID Presenter — aplicativo Flutter

Aplicativo Android para controlar apresentações em modo **HOST** (celular) e
exibi-las em modo **DISPLAY** (tablet), por Wi-Fi local, Hotspot, Bluetooth ou
Relay. O identificador é `com.aidtecnologia.aid_presenter` e o `minSdk` é 26.

## Preparar e executar

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

Para gerar o APK de desenvolvimento:

```bash
flutter build apk --debug
```

## Estrutura

- `lib/app/` — bootstrap, providers e rotas.
- `lib/domain/` — entidades, contratos de repositórios e casos de uso.
- `lib/features/` — biblioteca, apresentação, HOST, DISPLAY e Configurações.
- `lib/infrastructure/` — transportes, renderização de PDF, cache e plataforma.
- `lib/shared/` — modelos e protocolo v1 compartilhados.
- `test/unit/`, `test/widget/`, `test/integration/` e `test/golden/` — testes.

## Goldens

Os goldens de telas ficam em `test/golden/goldens/`. Para atualizar uma
referência depois de uma mudança visual intencional:

```bash
flutter test test/golden/screens_golden_test.dart --update-goldens
```

Revise as imagens alteradas antes de commitar. Referências geradas no macOS
podem apresentar diferenças de rasterização em outros sistemas operacionais.

## E2E em dispositivos reais

O fluxo Wi-Fi HOST/DISPLAY é reproduzível com dois aparelhos na mesma rede:

```bash
python3 tool/e2e_wifi.py --build --install
```

O script usa `adb` e `uiautomator`, extrai um pareamento novo a cada execução e
guarda screenshots/logcats em `build/e2e_wifi/<timestamp>/`. Consulte
`../docs/evidence/e2e-wifi/README.md` para os requisitos e a última validação.

A documentação de arquitetura e as decisões técnicas estão em `../docs/`.
