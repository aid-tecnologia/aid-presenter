# Evidências da Fase 4

## Ambiente

- HOST: Moto Z3 Play (Android 9, API 28), IP `192.168.18.19`.
- DISPLAY: M8 4G (Android 10, API 29), mesma rede `192.168.18.0/24`.

## Resultados

1. O HOST iniciou o servidor WebSocket e exibiu QR Code, código de 6 dígitos, endereço e dados de pareamento. Evidência: `01-host-conectado.png` (estado “Tablet conectado”).
2. O DISPLAY informou endereço, ID da sessão, token e código manualmente e entrou em “Aguardando apresentação”. Evidência: `02-display-aguardando.png`.
3. O HOST iniciou a apresentação: o DISPLAY recebeu os metadados, baixou os arquivos via HTTP com SHA-256 e exibiu o slide 3/3 (imagem). Evidência: `03-display-imagem.png`.
4. O botão **Anterior** no celular moveu o tablet para o slide 2/3 (página 2 do PDF), com download e renderização remotos. Evidência: `04-display-pdf-remoto.png`.
5. O botão **Pausar** no celular exibiu “Apresentação pausada” no tablet. Evidência: `05-display-pausado.png`.
6. Teste de integração automatizado validou o mesmo fluxo sem dispositivos: handshake, `PRESENTATION_CHANGED`, download verificado e `SLIDE_GOTO`.

## Pendências registradas na data e situação atual

- Integração automática do foreground service — concluída na Fase 5.
- Eventos/progresso de transferência na interface — concluídos; a revalidação e2e está em `../e2e-wifi/`.
- Cronômetro, prévia do próximo slide e barra de progresso na tela de controle HOST — concluídos.
- Rótulos “em breve” para Hotspot/Bluetooth/Internet — removidos nas Fases 6–8. O comportamento “Usar este dispositivo como controle HOST” da spec 09 continua sendo decisão de produto no plano consolidado.
- Desde a revalidação de 2026-12-05, Configurações (spec 08) e prefetch do próximo arquivo no DISPLAY também estão implementados.
