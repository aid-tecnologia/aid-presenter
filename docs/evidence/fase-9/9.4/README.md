# Evidências — Fase 9.4 (anotações do apresentador)

## Resultados

- A tela de apresentação passou a ter o botão **Anotações** na barra superior; o ícone muda quando o slide atual tem nota.
- O diálogo **Anotações do slide 1** permite escrever, limpar e concluir. Evidência: `01-dialogo-anotacoes.png`.
- O botão voltar não dispensa o diálogo acidentalmente: após `keyevent 4`, o diálogo permaneceu aberto. Evidência: `02-voltar-protegido.png`.
- A nota digitada persistiu entre execuções do app (`Explicar`), foi editada para `Destacar` e apareceu como overlay escuro sobre o slide. Evidência: `03-nota-sobre-slide.png`.
- As anotações são privadas do apresentador: não entram no envelope do protocolo v1 nem são enviadas ao DISPLAY.

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 44 testes passando
flutter build apk --debug
```

## Nota técnica

Durante a validação, uma versão intermediária usando `showModalBottomSheet` com `isScrollControlled` não exibia o conteúdo nesta tela; a implementação final usa `showDialog` com `PopScope(canPop: false)`, que resolveu o problema e eliminou o erro de framework ao dispensar com o teclado aberto.
