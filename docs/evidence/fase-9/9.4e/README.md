# Evidências — Fase 9.4e (correções do rabisco)

## Problemas relatados e correções

| Problema | Causa | Correção |
|---|---|---|
| Scroll atrapalha o desenho no HOST | `InkCanvas` dentro de `SingleChildScrollView` disputava o gesto de pan | Rabisco passou a abrir a rota `FullscreenInkPage`, sem rolagem; o preview virou somente leitura com botão **Rabiscar** |
| Traço some mais rápido no DISPLAY | TTL dependia do relógio local de cada aparelho | `INK_STROKE` passa a levar `expiresAt` absoluto; ambos usam o mesmo instante |
| Bugs visuais e botões Anterior/Próximo inacessíveis | `Column` com preview 4:3 + `Spacer` estourou 75 px no Bluetooth HOST | Telas HOST passaram a `SingleChildScrollView`, `Spacer` removido; campo de índice invisível substituído por seletor `− / Slide N / +` |

## Validação

- Antes: `01-overflow-antes.png` mostra a faixa amarela `BOTTOM OVERFLOWED BY 75 PIXELS` cobrindo os botões.
- Depois: `02-layout-corrigido.png` mostra a tela sem overflow, com `Anterior`, `Próximo`, `Slide 0`, `Ir para slide` e `Último comando` visíveis.
- `flutter analyze` limpo e 49 testes passando (inclui `expiresAt` na serialização).

## Nota

A validação em dispositivo do desenho em tela cheia usa o mesmo `InkCanvas` já validado no 9.4d; a mudança foi apenas a rota (sem scroll) e o TTL absoluto.
