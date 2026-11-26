# Evidências da Fase 2

Dispositivo: Moto Z3 Play (Android 9, API 28).

## Resultados

- A apresentação salva na Fase 1 foi aberta pelo botão “Apresentar” da tela inicial.
- O motor derivou 3 slides do PDF com intervalo 1–2 e da imagem (`SlideRef`), restaurando o índice salvo.
- A página do PDF foi renderizada em tela cheia com proporção preservada via `PdfPageRenderer`. Evidência: `01-slide-pdf.png`.
- `wakelock_plus` foi ativado ao entrar na apresentação.
- Testes unitários cobrem avanço, retrocesso, troca de arquivo, `goto`, pausa e `applySync`.

## Pendência

A barra de controles visuais não foi exibida corretamente no Moto Z3 Play durante a validação. A lógica de navegação está implementada e testada, mas a interface da tela de apresentação precisa de ajuste antes de considerar a Fase 2 totalmente validada em dispositivo.
