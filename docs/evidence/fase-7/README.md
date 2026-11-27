# Evidências da Fase 7

## Resultados

- A opção Bluetooth na tela de conexão deixou de ser “Em breve” e agora exibe “COMANDOS POR RFCOMM”. Evidência: `01-bluetooth-disponivel.png`.
- A folha de instruções orienta: parear os dispositivos no Android, iniciar o servidor no celular, enviar a apresentação e selecionar o celular pareado no tablet. Slides e comandos trafegam pelo próprio Bluetooth. Evidência: `02-instrucoes-pareamento.png`.
- A tela `Bluetooth HOST` iniciou o servidor RFCOMM no Moto Z3 Play; o logcat registrou `RFCOMM_CreateConnection` com o UUID SPP padrão. Evidência: `03-host-bluetooth.png`.
- `BluetoothTransport` implementa `PresentationTransport`, declara `supportsFileTransfer = true` e usa mensagens de uma linha com limite de 4 KB.
- ADR 0006 registra a decisão: Bluetooth como transporte autônomo de comandos e arquivos.

## Pareamento e permissão

Após o pareamento manual pelo usuário, o HOST vê `M8_4G` e o DISPLAY vê `Moto Z3 Play`. Inicialmente a lista no app ainda vinha vazia porque a checagem de `BLUETOOTH_CONNECT` (permissão introduzida no Android 12) era feita também no Android 10; a verificação agora só ocorre em API 31+. A tela `Bluetooth DISPLAY` passou a listar o celular pareado corretamente.

## Validação dos comandos

Com pareamento manual, o usuário iniciou o servidor no celular e selecionou o celular pareado no tablet. Ambos exibiram `Estado: connected`; o HOST registrou `Último comando: SLIDE_GOTO` e o DISPLAY exibiu `Estado: connected · SLIDE_GOTO` com o contador atualizado. Evidências: `04-host-connected.png` e `05-display-contador.png`.

Após alguns segundos o link RFCOMM caiu (o HOST passou a exibir `disconnected`). Para reduzir esse comportamento, o HOST passou a enviar heartbeat a cada 10 s e o DISPLAY tenta reconectar automaticamente ao último MAC pareado (até 10 tentativas com intervalo de 3 s).

## Comando

```bash
cd mobile
flutter test --timeout 30s
```

25 testes passando; `flutter analyze` limpo.

## Apresentação autônoma por Bluetooth

Para atender ao requisito de que cada conexão funcione sem depender da outra, o HOST agora envia a apresentação completa pelo RFCOMM: `PRESENTATION_CHANGED` com os metadados, blocos de 2 KB em base64 (`TRANSFER_PROGRESS`) e `TRANSFER_COMPLETE` por arquivo. O DISPLAY remonta os blocos, valida SHA-256, grava no cache e renderiza os slides usando o descriptor recebido. `BluetoothTransport.supportsFileTransfer` passou a `true`.

Durante a validação, o DISPLAY abria a tela sem mostrar o celular pareado embora o `bondedDevices()` nativo retornasse 1 dispositivo. A causa era o layout da lista (`ListView` horizontal dentro de `SizedBox(height: 64)`), que não renderizava o botão; a seleção foi movida para uma seção visível no topo com `Wrap`. Evidência: `06-display-dispositivos.png`.

## Estado da conexão ao reabrir a tela

Durante a validação da transferência, o tablet exibia `connected · HEARTBEAT` e o slide recebido, enquanto o celular mostrava `idle` porque a tela HOST tinha sido fechada e reaberta: o `StreamBuilder` usava `initialData: idle` e o evento `connected` já havia sido emitido (stream broadcast não repete eventos antigos). `BluetoothTransport` agora retém `lastConnectionState` e ambas as telas o usam como estado inicial. Evidência: `07-host-connected-reentry.png`.

## Transferência de arquivos validada

A apresentação **Conexoes_que_movemv** foi enviada pelo RFCOMM: o tablet renderizou `AID POC - pagina 1` e exibiu `963f0f88-aa07-4589-9813-f2f8a2eed43e recebido e validado`, com ambos os lados em `connected`. Evidência: `08-display-slide-bluetooth.png`.
