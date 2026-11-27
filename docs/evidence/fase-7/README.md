# Evidências da Fase 7

## Resultados

- A opção Bluetooth na tela de conexão deixou de ser “Em breve” e agora exibe “COMANDOS POR RFCOMM”. Evidência: `01-bluetooth-disponivel.png`.
- A folha de instruções orienta: parear os dispositivos no Android, iniciar o servidor no celular, selecionar o celular pareado no tablet e transferir arquivos grandes antes por Wi-Fi. Evidência: `02-instrucoes-pareamento.png`.
- A tela `Bluetooth HOST` iniciou o servidor RFCOMM no Moto Z3 Play; o logcat registrou `RFCOMM_CreateConnection` com o UUID SPP padrão. Evidência: `03-host-bluetooth.png`.
- `BluetoothTransport` implementa `PresentationTransport`, declara `supportsFileTransfer = false` e usa mensagens de uma linha com limite de 4 KB.
- ADR 0006 registra a decisão: Bluetooth apenas para comandos/metadados; arquivos grandes continuam por Wi-Fi.

## Pendência

Não havia dispositivos pareados (`bondedDevices` vazio) durante a validação, portanto não foi possível concluir a troca de comandos HOST → DISPLAY por Bluetooth. É necessário parear manualmente os dois aparelhos nas configurações do Android e repetir: HOST inicia o servidor, DISPLAY seleciona o celular pareado, HOST envia Próximo/Ir para slide e o DISPLAY deve atualizar o contador.

## Comando

```bash
cd mobile
flutter test --timeout 30s
```

25 testes passando; `flutter analyze` limpo.
