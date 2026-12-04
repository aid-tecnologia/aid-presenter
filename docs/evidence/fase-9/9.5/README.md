# Evidências — Fase 9.5 (cronômetro avançado)

## Resultados

- A tela de apresentação passou a exibir uma barra de cronômetro com **tempo total** e **tempo do slide atual**, atualizados a cada segundo. Evidência: `01-cronometro-rodando.png` (`00:08 · Slide 00:08`).
- Pausar a apresentação congela os dois tempos e mostra o selo **Pausado**; após 5 s o valor continuava em `00:23`. Evidência: `02-pausa-congela.png`.
- O botão de alertas abre a configuração de **intervalo recorrente** e **limite total**. Evidência: `03-alertas-configurados.png`.
- Com o intervalo em **1 minuto**, o alerta disparou em `03:00` com a mensagem **“Tempo decorrido: 03:00.”** na tela e vibração. Evidência: `04-alerta-disparado.png`.
- As preferências (`alertIntervalMinutes: 1`) e o tempo por slide (`slide_timing: {0: 323}`) ficaram persistidos no `SharedPreferences` do aplicativo.

## Como funciona

- `PresentationTimer` acumula tempo por injeção de `tick(DateTime)`, o que permite testar a lógica sem timers reais.
- A pausa do motor (`PresentationEngine.togglePause`) é refletida no cronômetro: os dois tempos param juntos.
- Trocar de slide move o acumulador para o novo índice; o tempo total continua somando.
- Alertas:
  - **intervalo**: dispara a cada N minutos, sem repetir o mesmo limiar;
  - **limite total**: dispara uma única vez ao atingir o tempo planejado.
- `PresentationTimerBar` é compartilhada pela apresentação local e pelos HOSTs Wi-Fi, Bluetooth e Relay.
- O tempo por slide é salvo a cada 10 s e ao sair da tela, deixando a base pronta para o histórico da Fase 9.6.

## Testes

```bash
cd mobile
flutter analyze     # limpo
flutter test        # 60 testes passando
```

Testes novos:

- `test/unit/presentation_timer_test.dart`: acúmulo total/slide, pausa, troca de slide, alertas sem duplicação, formatação.
- `test/unit/presentation_timing_repository_test.dart`: persistência do tempo por slide e das preferências de alerta.

## Observação

A validação em dispositivo foi feita no **M8 4G** com uma apresentação de 1 slide. A separação de tempo por slide foi coberta por teste unitário; os três HOSTs usam o mesmo widget `PresentationTimerBar`.