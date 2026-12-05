# Evidência — Teste E2E Wi-Fi local (HOST/DISPLAY) em dispositivos reais

**Data:** 2026-12-04
**Build:** `flutter build apk --debug` instalado via `adb install -r` nos dois aparelhos.

## Dispositivos

| Papel | Aparelho | Android | IP (Wi-Fi) |
|---|---|---|---|
| **HOST** | Moto Z3 Play (`0047002629`) | 9 (API 28) | `192.168.18.19` |
| **DISPLAY** | M8 4G (`080221190336793`) | 10 (API 29) | `192.168.18.51` |

Ambos na mesma rede Wi-Fi local (`192.168.18.0/24`), sem uso de internet ou Relay.

## Fluxo executado

1. **HOST** abriu **Dispositivos → Wi-Fi local → Criar sessão (HOST)**.
   Servidor local no ar em `ws://192.168.18.19:43313/ws`; QR Code e payload de
   pareamento exibidos (URL + `sessionId` + `token` + código de 6 dígitos).
2. **DISPLAY** abriu **Dispositivos → Wi-Fi local → Entrar como DISPLAY** e
   conectou informando manualmente URL, ID da sessão e token.
3. **Handshake**: o HOST passou a exibir **"Tablet conectado — Todos os displays
   mostram o mesmo slide."** (contador de displays = 1).
4. **HOST → Iniciar apresentação**: metadados enviados; o DISPLAY sincronizou e
   abriu a apresentação `Conexoes_que_movemv` em **"Slide 2 de 3"**.
5. **Próximo**: HOST passou a `3 / 3` (`Abertura_do_evento.png`) e o DISPLAY para
   **"Slide 3 de 3"**.
6. **Anterior**: HOST voltou a `2 / 3` (`sample.pdf`, página 2) e o DISPLAY para
   **"Slide 2 de 3"**.
7. **Pausar**: o DISPLAY exibiu o overlay **"Apresentação pausada"**; o botão do
   HOST virou **"Retomar"**.
8. **Retomar**: overlay de pausa removido no DISPLAY; botão voltou a **"Pausar"**.
9. **Encerrar**: HOST retornou à home; o DISPLAY exibiu **"Apresentação encerrada"**
   com o botão **"Voltar ao início"**.

## Resultado

✅ Todos os passos concluídos. Navegação, pausa/retomada e encerramento
sincronizados entre os dois dispositivos reais pela rede local.

Sem erros de Flutter nos logs de nenhum dos aplicativos durante o fluxo.

## Arquivos

- `01_host_home.png` — home do HOST com a apresentação existente.
- `04_host_control.png` — controle do HOST (`2 / 3`, `sample.pdf`).
- `05_display_session.png` — DISPLAY exibindo o slide sincronizado.
- `06_display_ended.png` — DISPLAY após "Encerrar".
- `host_logcat.txt` / `display_logcat.txt` — logs filtrados pelo PID dos apps.

## Reprodução automatizada

O fluxo acima está automatizado em `mobile/tool/e2e_wifi.py` (adb +
`uiautomator`, sem dependências externas). O script reextrai um `qrPayload`
novo a cada execução, preenche os campos do DISPLAY, sincroniza os slides e
valida Próximo/Anterior/Pausar/Retomar/Encerrar pelos rótulos de
acessibilidade — sem coordenadas fixas.

```bash
# apps já instalados nos dois aparelhos
python3 mobile/tool/e2e_wifi.py

# compilando e instalando o debug APK antes
python3 mobile/tool/e2e_wifi.py --build --install
```

As evidências de cada execução (screenshots + logcat) vão para
`mobile/build/e2e_wifi/<timestamp>/`, fora do controle de versão.

## Revalidação — 2026-12-05

O APK debug com a tela de Configurações (spec 08) e o prefetch do próximo slide
foi compilado e instalado nos dois aparelhos. A execução `20261205-101604`
passou de ponta a ponta:

- HOST e DISPLAY conectados por Wi-Fi local e apresentação sincronizada em
  **Slide 2 de 3**;
- **Próximo → Slide 3 de 3** e **Anterior → Slide 2 de 3** confirmados;
- pausa, retomada e encerramento confirmados no DISPLAY;
- nenhum `E/flutter` ou `FATAL EXCEPTION` nos logs coletados pelo script.

Screenshots e logcats dessa execução estão versionados em
`20261205-101604/`. O preenchimento manual foi tornado mais estável: o script
usa TAB para percorrer os campos com o teclado aberto, sem BACK (que podia sair
da tela quando o IME já estava fechado), e valida os quatro campos visíveis.

Uma repetição posterior não iniciou porque o shell/screencap do Moto Z3 ficou
inacessível via USB e o serial desapareceu após `adb reconnect`; não houve
falha funcional observada no app nessa tentativa.

## Observações / limites do teste

- O título `qrPayload`/token não foi versionado por ser credencial efêmera de sessão.
- Durante a execução, o app HOST entrou acidentalmente no modo **Rabisco em tela
  cheia** (rota própria, fundo preto); retornado por "Voltar". Não afetou o teste.
- Conexão USB do Moto Z3 caiu uma vez e foi reconectada; a sessão foi refeita.
