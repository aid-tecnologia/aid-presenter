# Evidências — Fase 9.6 (histórico de apresentações)

## Resultados

- O histórico registra cada sessão encerrada com nome da apresentação, data/hora de início, duração, slide alcançado e total de slides.
- A tela **Histórico** lista as sessões da mais recente para a mais antiga. Evidência: `02-lista-historico.png`.
- Busca por nome e filtro por período (**Todas / Hoje / 7 dias / 30 dias**). Evidências: `03-filtro-busca.png` e `04-filtro-hoje.png`.
- **Retomar** abre a apresentação novamente no último slide salvo e inicia uma nova sessão. Evidência: `05-retomar.png`.
- Exclusão individual e limpeza total com confirmação. Evidências: `06-excluir.png` e `07-vazio.png`.
- A Home ganhou o bloco **Histórico recente** com as três últimas sessões e atalho **Ver tudo**. Evidência: `01-home-historico.png`.

## Como funciona

- Nova tabela Drift `presentation_session_entries` (schema v2), com migração automática de bancos v1 — validada instalando sobre a versão anterior no M8 4G.
- `startedAt`/`endedAt` são gravados em milissegundos para ordenação precisa.
- `DriftPresentationHistoryRepository`:
  - `startSession` encerra qualquer sessão ativa anterior (protege contra queda do app);
  - `updateSlide` guarda o último slide a cada navegação;
  - `finishSession` grava o fim e o slide final.
- `PresentationScreen` e `HostControlPage` iniciam a sessão ao carregar o motor e a finalizam ao sair ou encerrar.
- Sessões sem o último slide são marcadas como **Interrompidas**; ao alcançar o último slide, **Concluídas**.
- Se a apresentação original foi excluída, o botão **Retomar** fica desabilitado.

## Testes

```bash
cd mobile
flutter analyze     # limpo
flutter test        # 65 testes passando
```

Novos testes em `test/unit/presentation_history_test.dart`:

- início, atualização de slide e encerramento;
- encerramento automático da sessão ativa anterior;
- marcação de sessão concluída;
- exclusão individual e limpeza total;
- emissão do stream do histórico.

## Observação

A validação foi feita no **M8 4G**. A gravação de sessão no HOST Wi-Fi usa o mesmo padrão da tela de apresentação local. Os HOSTs Bluetooth/Relay permanecem fluxos manuais específicos; uma eventual consolidação adicional no motor é trabalho futuro, não uma pendência do fluxo Wi-Fi entregue.