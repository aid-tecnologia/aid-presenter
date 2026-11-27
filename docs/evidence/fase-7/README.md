# Evidências da Fase 7

## Resultados

- A opção Bluetooth na tela de conexão deixou de ser “Em breve” e agora exibe “COMANDOS POR RFCOMM”. Evidência: `01-bluetooth-disponivel.png`.
- A folha de instruções orienta: parear os dispositivos no Android, iniciar o servidor no celular, selecionar o celular pareado no tablet e transferir arquivos grandes antes por Wi-Fi. Evidência: `02-instrucoes-pareamento.png`.
- A tela `Bluetooth HOST` iniciou o servidor RFCOMM no Moto Z3 Play; o logcat registrou `RFCOMM_CreateConnection` com o UUID SPP padrão. Evidência: `03-host-bluetooth.png`.
- `BluetoothTransport` implementa `PresentationTransport`, declara `supportsFileTransfer = false` e usa mensagens de uma linha com limite de 4 KB.
- ADR 0006 registra a decisão: Bluetooth apenas para comandos/metadados; arquivos grandes continuam por Wi-Fi.

## Pareamento e permissão

Após o pareamento manual pelo usuário, o HOST vê `M8_4G` e o DISPLAY vê `Moto Z3 Play`. Inicialmente a lista no app ainda vinha vazia porque a checagem de `BLUETOOTH_CONNECT` (permissão introduzida no Android 12) era feita também no Android 10; a verificação agora só ocorre em API 31+. A tela `Bluetooth DISPLAY` passou a listar o celular pareado corretamente.

## Pendência

A troca de comandos ponta a ponta (HOST envia Próximo/Ir para slide → DISPLAY atualiza o contador) não foi concluída por limitações na automação de toque via ADB na folha de opções do celular. O servidor RFCOMM foi criado com sucesso e o cliente já lista o dispositivo pareado; falta apenas repetir a sequência com interação manual na tela.

## Comando

```bash
cd mobile
flutter test --timeout 30s
```

25 testes passando; `flutter analyze` limpo.
