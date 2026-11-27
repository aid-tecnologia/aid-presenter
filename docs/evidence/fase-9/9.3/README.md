# Evidências — Fase 9.3 (importação de PPTX no app)

## Resultados

- A biblioteca passou a exibir o aviso permanente: *“PPTX é convertido em PDF com fidelidade parcial: cores de tema e imagens com transparência podem mudar.”* Evidência: `01-aviso-fidelidade.png`.
- No M8 4G, o arquivo `teste-pptx.pptx` (31 KB) foi selecionado pelo SAF em **Downloads** e importado. Apareceu na biblioteca como **teste-pptx.pdf · PDF · 1 páginas · 7 KB**. Evidência: `02-pptx-importado.png`.
- Ao abrir o item, o PDF convergido renderizou o slide com texto e a linha em azul, coerente com a fidelidade documentada na POC (sem o destaque vermelho). Evidência: `03-pdf-renderizado.png`.
- Um SnackBar alerta após a importação de PPTX sobre a possibilidade de mudança de aparência.

## Comandos

```bash
cd mobile
flutter analyze      # limpo
flutter test         # 40 testes passando
flutter build apk --debug
```

## Notas

- O arquivo convertido segue o mesmo pipeline de PDF: `SlideAssetDescriptor`, `DisplayCache`, `PdfPageRenderer` e todos os transportes (Wi-Fi, Hotspot, Bluetooth, Relay). Nenhum campo novo entrou no protocolo v1.
- O celular Moto Z3 Play estava com tela de PIN no momento da validação; a validação em dispositivo foi feita no tablet.
