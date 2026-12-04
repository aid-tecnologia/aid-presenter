# Evidências — Fase 9.7 (acessibilidade e golden tests)

## Resultados

### Semântica

- O palco de apresentação anuncia **“Slide X de Y”** em vez de apenas `X/Y`; a pausa é uma região viva (“Apresentação pausada”) e erros também são anunciados.
- O cronômetro expõe um rótulo falado, por exemplo **“Tempo total 8 segundos. Tempo do slide 8 segundos.”**, em vez de `00:08`.
- A barra da apresentação anuncia **“Slide 1 de 1, Nova apresentação”**.
- Botões só de ícone ganharam rótulos: **Sair da seleção** na biblioteca, **Alertas de tempo**, **Controles**, **Histórico**, **Configurações**, **Retomar**, **Remover do histórico**.
- Evidência da árvore de acessibilidade no aparelho: `semantica-dispositivo.txt`.

### Contraste (WCAG AA)

- O verde de sucesso passou de `#10B981` (2,54:1) para `#047857` (5,48:1 sobre branco), corrigindo o status **Concluída** no histórico.
- O cabeçalho do palco passou de preto a 53% para preto a 80%, e o cronômetro de 68% para 88%, mantendo texto branco legível mesmo sobre slides claros.
- Campos de texto ganharam contorno `#64748B` (4,76:1) em vez de `#E2E8F0` (1,23:1).
- Teste unitário percorre todos os pares de tokens e exige **≥ 4,5:1** para texto e **≥ 3:1** para contorno.

### Texto ampliado

- Home e Histórico foram reorganizados com `Wrap` e largura flexível; nenhum overflow com texto a **200%** nos testes de widget.
- No aparelho (API 29), o maior valor aceito pelo sistema é **1,3×**; as telas foram validadas nesse nível sem cortes (`02-home-texto-130.png` e `03-historico-texto-130.png`).
- O botão de alertas do cronômetro mantém alvo de toque de **48 × 48 dp**.

### Fonte

- O `Roboto-Regular.ttf` embarcado agora está registrado no `pubspec.yaml` sob a família `Inter`, garantindo a mesma renderização em todos os aparelhos e nos goldens.

### Golden tests

- `test/golden/goldens/` guarda as referências de Home vazia, Histórico vazio, palco pausado e cronômetro.
- Os testes carregam Roboto e Material Icons para que ícones e texto sejam fiéis.
- Regenerar: `flutter test test/golden --update-goldens`.
- Goldens são sensíveis à plataforma/fonte; foram gerados e validados no macOS. Em outra plataforma, revise as imagens antes de atualizar.

## Testes

```bash
cd mobile
flutter analyze     # limpo
flutter test        # 89 testes passando
```

Novos arquivos:

- `test/unit/accessibility_contrast_test.dart` — contraste WCAG e `formatSpokenDuration`.
- `test/widget/accessibility_test.dart` — semântica do palco, região viva, cronômetro, texto a 200% e alvo de toque Android.
- `test/golden/accessibility_golden_test.dart` — quatro goldens.

## Observação

O **TalkBack não está instalado** no M8 4G de teste. A árvore de acessibilidade foi inspecionada com `uiautomator`, que expõe os mesmos `content-desc` consumidos pelo TalkBack. A leitura falada em si fica pendente de um aparelho com TalkBack disponível.
