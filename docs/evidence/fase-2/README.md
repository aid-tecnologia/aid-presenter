# Evidências da Fase 2

Dispositivo: Moto Z3 Play (Android 9, API 28).

## Resultados

- A apresentação salva na Fase 1 foi aberta pelo botão “Apresentar” da tela inicial.
- O motor derivou 3 slides do PDF com intervalo 1–2 e da imagem (`SlideRef`), restaurando o índice salvo.
- A página do PDF foi renderizada em tela cheia com proporção preservada via `PdfPageRenderer`. Evidência: `01-slide-pdf.png`.
- `wakelock_plus` foi ativado ao entrar na apresentação.
- Testes unitários cobrem avanço, retrocesso, troca de arquivo, `goto`, pausa e `applySync`.
- A barra de controles foi corrigida: AppBar simplificada com Anterior/Próximo, grade, pausa, contador `2/3` e cronômetro. O botão Próximo avançou da página 1 para a 2 e o botão Pausa exibiu “Apresentação pausada”. Ao reabrir, a apresentação retomou no slide 2/3, confirmando a persistência do `lastSlideIndex`.

## Teste offline explícito

Wi-Fi e dados móveis foram desligados via `svc wifi disable` / `svc data disable` (`wifi_on = 0`, `mobile_data = 0`), o app foi forçado a parar e reiniciado. A apresentação foi aberta normalmente, retomou no slide 2/3, exibiu a página 2 do PDF e navegou para o slide 3/3 (imagem) sem qualquer rede. Evidências: `03-offline-pdf.png` e `04-offline-imagem.png`. A conectividade foi restaurada ao final (`wifi_on = 1`, `mobile_data = 1`).

## Pendência

Nenhuma para a Fase 2.
