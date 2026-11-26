# Evidências da Fase 0

## Ambiente

| Dispositivo | Modelo | Android | API | Papel no teste |
|---|---|---|---|---|
| `0047002629` | Moto Z3 Play | 9 | 28 | HOST (celular) |
| `080221190336793` | M8 4G | 10 | 29 | DISPLAY (tablet) |

Ambos na rede `192.168.18.0/24`, sem dependência de internet para a comunicação local.

## Resultados

1. **Servidor local + foreground service** — HOST iniciou `ws://192.168.18.19:37235`, QR Code gerado, serviço `LocalServerService` ativo com notificação persistente. App minimizado (tela inicial) e servidor continuou respondendo. Evidência: `01-servidor-e-qrcode.png`.
2. **Pareamento/rede local (POC)** — tablet conectou ao endereço do HOST e recebeu `echo:PING_REMOTE` com o app do celular em segundo plano. Evidência: `02-conexao-remota-tablet.png`.
3. **PDF** — `pdfrx` abriu o PDF de 3 páginas e renderizou a página 2 corretamente no tablet. Evidência: `03-renderizacao-pdf.png`.
4. **Integridade** — teste automatizado confirmou que a cópia para storage privado preserva o SHA-256.

## Observações

- O foreground service foi validado em Android 9; a política de tipos de serviço em versões mais recentes (API 34+) ainda deve ser revisitada.
- A autenticação, os eventos do protocolo e a transferência HTTP real entram nas Fases 3 e 4; o POC usou apenas echo.
- A importação via SAF entra na Fase 1; o POC de integridade usou um arquivo de asset.
