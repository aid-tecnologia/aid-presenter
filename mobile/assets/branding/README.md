# Identidade visual — AID Presenter

A marca usa o azul primário do design system (`#2563EB`) e representa um
smartphone HOST controlando slides em um DISPLAY, com conexão sem fio. O símbolo
não contém texto para permanecer legível em tamanhos pequenos e poder ser usado
em diferentes idiomas.

## Arquivos-fonte

- `aid_presenter_logo.svg` — fonte vetorial editável.
- `aid_presenter_logo_source.png` — arte quadrada em 1024×1024.
- `aid_presenter_icon_512.png` — exportação em 512×512 para divulgação/loja.

Estes arquivos são mantidos no repositório como fonte de branding, mas não são
empacotados no Flutter em runtime.

## Launcher Android

Os PNGs em `android/app/src/main/res/mipmap-*` e os adaptive icons em
`mipmap-anydpi-v26/` são gerados a partir da mesma arte. Há variantes normal e
redonda, além da cor de fundo `#2563EB`.

Para regenerar todos os tamanhos depois de alterar o desenho no script:

```bash
cd mobile
python3 tool/generate_app_icon.py
```

O gerador requer Pillow (`python3 -m pip install Pillow`) e não faz parte do
build nem do aplicativo instalado.
