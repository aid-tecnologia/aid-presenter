# AID Presenter — Plano de Implementação

**Projeto:** AID Presenter  
**Organização:** AID Tecnologia  
**Repositório:** `aid-presenter`  
**Aplicativo:** Flutter + Dart  
**Gerenciamento de estado:** Riverpod  
**Navegação:** GoRouter  
**Persistência:** Drift + SQLite  
**Plataforma inicial:** Android (celular e tablet)

---

## 1. Objetivo

Desenvolver um aplicativo Android capaz de transformar um celular em controlador de apresentações (HOST) e um tablet em dispositivo de exibição (DISPLAY).

O aplicativo deverá permitir importar, organizar e apresentar arquivos, controlando remotamente a navegação entre slides.

### Formatos de conteúdo

- PDF.
- Imagens JPG, PNG e WebP.
- PowerPoint PPTX (fase posterior, após prova de conceito).

Uma apresentação poderá combinar imagens e documentos PDF em uma única sequência. Um PDF pode contribuir com um **intervalo de páginas** (por exemplo, páginas 1–8), e cada página selecionada é um slide da sequência unificada.

As telas e os estados em `specs/` são a fonte da verdade para a interface. Qualquer desvio em relação a elas deve ser registrado como decisão explícita.

### Modos de conexão

1. Wi-Fi na mesma rede local.
2. Hotspot criado pelo celular, com conexão manual do tablet.
3. Bluetooth Classic.
4. Internet por meio do Relay centralizado da AID.

### Princípios

- Funcionamento local sem internet.
- Sem cadastro obrigatório.
- Sem dependência do Relay para apresentações locais.
- Separação entre interface, domínio e infraestrutura.
- Protocolo de comunicação independente do transporte.
- Transferência de arquivos separada dos comandos.
- Possibilidade de evolução comercial do Relay sem comprometer o aplicativo local.
- **Autenticação de dispositivos e sessões desde a versão 1 do protocolo**, mesmo nas conexões locais.
- **Servidor local e foreground service tratados como requisitos da fundação**, não como melhoria posterior.
- **Contrato de protocolo estável**: nenhum campo novo pode exigir quebra de compatibilidade com o Relay futuro.

---

## 2. Arquitetura

### Tecnologias

| Componente | Tecnologia |
|---|---|
| Aplicativo | Flutter / Dart |
| Estado | Riverpod |
| Navegação | GoRouter |
| Banco local | Drift / SQLite |
| Preferências | SharedPreferences |
| Comunicação | WebSocket |
| Servidor local | Dart / Shelf, sujeito a POC |
| Renderização PDF | pdfrx, sujeito a validação |
| Importação | File Picker / Storage Access Framework |
| QR Code | qr_flutter |
| Leitura QR | mobile_scanner |
| Proteção de tela | wakelock_plus |
| Relay futuro | Kotlin + Ktor |
| Serviço em primeiro plano | Kotlin/Platform Channels ou plugin dedicado, sujeito a POC |
| Testes de widget/golden | `flutter_test`, sujeito à validação |

As dependências deverão ser verificadas quanto à compatibilidade com as versões atuais do Flutter, manutenção, licenciamento e suporte ao Android antes de serem fixadas. O **SDK alvo e as políticas da Play Store** também devem ser confirmados na versão vigente durante a Fase 0.

### Permissões Android previstas

| Permissão | Uso | Fase |
|---|---|---|
| `INTERNET` | WebSocket HTTP local e, futuramente, Relay | 0/4 |
| `ACCESS_WIFI_STATE` | Obter o endereço IP local do HOST | 4 |
| `CHANGE_WIFI_STATE` | Apenas se a criação de hotspot for automatizada (hoje não é) | 6 |
| `FOREGROUND_SERVICE` + tipo aplicável | Manter o servidor local ativo com app minimizado | 0/4 |
| `POST_NOTIFICATIONS` (Android 13+) | Notificação do foreground service | 0/4 |
| `WAKE_LOCK` | Manter tela ligada durante a apresentação | 2 |
| `CAMERA` | Leitura do QR Code no DISPLAY | 4 |
| SAF / `READ_MEDIA_IMAGES` | Importação de arquivos (preferir SAF, sem acesso amplo) | 1 |
| `NEARBY_DEVICES` / Bluetooth | Descoberta e conexão Bluetooth Classic | 7 |

A lista deverá ser revisada na Fase 0 com base no SDK alvo e nas restrições vigentes de foreground service e de dispositivos próximos.

### Organização do repositório

```text
aid-presenter/
│
├── mobile/
│   ├── android/
│   ├── assets/
│   ├── test/
│   ├── integration_test/
│   └── lib/
│
├── relay/                  # Etapa futura
│
├── protocol/
│   └── specification/
│
├── specs/                  # Fonte da verdade visual (já existente)
│
├── docs/
│   ├── architecture/
│   ├── decisions/
│   ├── protocol/
│   └── implementation/
│
└── README.md
```

### Estrutura interna do aplicativo

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── bootstrap.dart
│
├── core/
│   ├── constants/
│   ├── errors/
│   ├── theme/
│   ├── utils/
│   └── widgets/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
├── data/
│   ├── local/
│   ├── repositories/
│   └── models/
│
├── features/
│   ├── home/
│   ├── library/
│   ├── presentation/
│   ├── host/
│   ├── display/
│   ├── pairing/
│   └── settings/
│
├── infrastructure/
│   ├── transport/
│   │   ├── wifi/
│   │   ├── bluetooth/
│   │   ├── hotspot/
│   │   └── internet/
│   │
│   ├── media/
│   ├── storage/
│   └── platform/
│
├── shared/
│   ├── models/
│   └── protocols/
│
└── main.dart
```

A implementação inicial poderá manter tudo em um único módulo Flutter, preservando a separação lógica. Não é necessário introduzir múltiplos pacotes antes de existir uma necessidade concreta.

---

# 3. Fases de implementação

## Fase 0 — Preparação e fundação

**Objetivo:** preparar o ambiente e estabelecer a base técnica.

### Atividades

- [x] Criar repositório independente `aid-presenter`.
- [x] Criar projeto Flutter em `mobile/`.
- [x] Configurar identificador do aplicativo (`com.aidtecnologia.aid_presenter`).
- [x] Configurar suporte inicial a Android API 26+ (`minSdk = 26`).
- [x] Configurar Material Design 3.
- [x] Configurar tema claro e estrutura de responsividade.
- [x] Instalar Riverpod.
- [x] Instalar GoRouter.
- [x] Configurar análise estática e formatação.
- [x] Configurar testes unitários e de widget.
- [x] Configurar pipeline de CI (analyze, format, test, build).
- [x] Criar documentação arquitetural inicial.
- [x] Criar modelo de decisões técnicas (ADRs).
- [x] Criar tabela de rastreabilidade `spec → feature → teste`.
- [x] Verificar SDK alvo, permissões e restrições de foreground service vigentes (validado em API 28/29; revisar em API 34+).
- [x] Definir a matriz de dispositivos de teste: Moto Z3 Play (API 28) como HOST e M8 4G (API 29) como DISPLAY.

### Provas de conceito obrigatórias

Estas POCs são bloqueantes: se falharem, a arquitetura deverá ser revista antes das fases seguintes.

- [x] **Servidor local em segundo plano:** Shelf/WebSocket ativo no Moto Z3 Play com `ForegroundService` e notificação; servidor continuou respondendo com o app minimizado. Validado também em host (`test/integration/local_server_poc_test.dart`).
- [x] **Renderização de PDF:** `pdfrx` extraiu 3 páginas e renderizou a página 2 no tablet (`assets/pocs/sample.pdf`). Resta validar PDF grande e miniatura na Fase 1.
- [x] **Endereço local e pareamento:** IP do HOST descoberto (`192.168.18.19`), QR Code gerado e conexão do tablet na mesma rede com o HOST em segundo plano. Segredo de sessão virá na Fase 3.
- [x] **Integridade e cópia:** cópia para storage privado com SHA-256 preservado (`test/integration/file_integrity_poc_test.dart`). Importação via SAF na Fase 1.

Evidências em `docs/evidence/fase-0/README.md`.

Os primeiros ADRs deverão cobrir: transporte e contrato de mensagens, renderizador de PDF, modelo de intervalo de páginas, autenticação do pareamento e execução em segundo plano.

### Critério de conclusão

O aplicativo deverá compilar e executar em um celular e em um tablet Android, com navegação básica e estrutura de código estabelecida. As POCs acima deverão ter resultado documentado, incluindo o comportamento com o app minimizado e com a tela bloqueada.

### Testes

- Testes unitários de bootstrap, roteamento e tema.
- Golden test do tema e da navegação básica.
- Execução das POCs em celular e tablet reais, com registro de resultado.
- Pipeline de CI verde (analyze, format, test, build).

### Validação

- Revisão dos ADRs e da matriz de permissões com o SDK alvo vigente.
- Demonstração do app compilando e navegando nos dois dispositivos.
- Cada POC concluída com evidência (captura, log ou vídeo curto) e decisão documentada.

### Entregáveis

- Projeto Flutter em `mobile/`.
- CI configurada e pipeline executando.
- Documentação arquitetural inicial, ADRs, matriz de dispositivos e tabela de rastreabilidade.
- Relatórios das quatro provas de conceito.

---

## Fase 1 — Biblioteca e gerenciamento de arquivos

**Objetivo:** implementar a importação e organização dos conteúdos.

### Funcionalidades

- [x] Importar imagens.
- [x] Importar arquivos PDF.
- [x] Copiar ou manter referências persistentes aos arquivos importados (decisão: copiar para storage privado).
- [x] Copiar o arquivo para storage privado do app e registrar metadados no SQLite.
- [x] Calcular checksum, contar páginas de PDF e gerar miniatura durante a importação.
- [x] Exibir biblioteca de arquivos.
- [x] Exibir miniaturas.
- [x] Visualizar imagens.
- [x] Visualizar PDFs.
- [x] Renomear arquivos na biblioteca.
- [x] Excluir arquivos importados.
- [x] Criar apresentações.
- [x] Adicionar e remover itens de apresentações.
- [x] Selecionar o intervalo de páginas de cada PDF.
- [x] Reordenar itens.
- [x] Derivar a sequência unificada de `SlideRef`.
- [x] Salvar apresentações localmente.

### Modelo de domínio inicial

`MediaAsset`

- id
- name
- type
- localPath
- fileSize
- checksum
- pageCount (PDF; 1 para imagem)
- thumbnailPath
- createdAt

`Presentation`

- id
- name
- createdAt
- updatedAt
- lastSlideIndex

`PresentationItem`

- id
- presentationId
- mediaAssetId
- position
- pageStart
- pageEnd

`SlideRef` (identidade estável de um slide na sequência unificada)

- presentationItemId
- pageNumber

Um slide de imagem sempre tem `pageStart = pageEnd = 1`. A sequência da apresentação é a lista ordenada de `SlideRef` derivada dos itens e de seus intervalos de página.

### Critério de conclusão

O usuário deverá conseguir criar uma apresentação contendo imagens e PDFs, organizar sua sequência e abri-la sem conexão com a internet.

### Testes

- [x] Unitários: sequência de `SlideRef` com intervalos de página (`test/unit/slide_sequence_test.dart`).
- [x] Unitários: persistência de biblioteca/apresentação em SQLite in-memory (`test/unit/database_repository_test.dart`).
- [x] Integração: cópia com SHA-256 preservado (`test/integration/file_integrity_poc_test.dart`).
- [x] Widget: navegação e troca de aba com providers simulados (`test/widget/app_shell_test.dart`).
- [ ] Golden: modais restantes (excluir, transferir, encerrar, pausar) — pendente; seleção múltipla, renomear e adicionar já cobertos em `test/golden/screens_golden_test.dart`.

### Validação

- [x] Importação via SAF no Moto Z3 Play: `sample.pdf` (3 páginas) e imagem PNG, com miniaturas geradas.
- [x] Renomear e excluir arquivo pela interface, com confirmação.
- [x] Visualização de imagem e PDF no dispositivo.
- [x] Apresentação criada com PDF (páginas 1–2) + imagem, salva e reaberta com nome, ordem e intervalo preservados.
- [ ] Reordenação por arraste confirmada manualmente (coberta por teste unitário da sequência).

### Entregáveis

- Biblioteca com importação, filtros, busca, miniaturas, seleção múltipla e ações de arquivo.
- Entidades `MediaAsset`, `Presentation`, `PresentationItem` e `SlideRef` persistidas em Drift/SQLite.
- Visualizador de imagens e PDFs.
- Tela de criação/edição de apresentação com intervalo de páginas e reordenação.
- Testes unitários, de integração e de widget; golden tests pendentes.

---

## Fase 2 — Motor de apresentação

**Objetivo:** criar o mecanismo independente de apresentação e navegação.

### Funcionalidades

- [x] Abrir apresentação.
- [x] Exibir imagem em tela cheia.
- [x] Exibir páginas de PDF (rasterização via pdfrx).
- [x] Avançar e retroceder páginas (motor; controles visuais em ajuste).
- [x] Avançar e retroceder arquivos (motor).
- [x] Ir diretamente para determinado slide (`goto` + grade).
- [x] Exibir contador de slides e cronômetro.
- [x] Preservar proporção dos conteúdos (`FittedBox`/`InteractiveViewer`).
- [x] Suportar orientação de tela adequada (automática).
- [x] Impedir suspensão automática durante a apresentação (`wakelock_plus`).
- [x] Persistir `lastSlideIndex` por apresentação e restaurá-lo ao reabrir.
- [x] Manter em cache o slide atual e o próximo no DISPLAY (Fase 4, com prefetch silencioso do próximo arquivo).
- [x] Restaurar o estado da apresentação após reconexão via `SYNC_STATE` (`_sendWelcome` reenvia metadados e último índice ao DISPLAY que reconecta).

### Abstração de estado

O motor deverá trabalhar com uma sequência unificada de `SlideRef`, sem precisar saber se o conteúdo veio de um PDF ou de uma imagem. A navegação por índice absoluto (`SLIDE_GOTO`) usa essa sequência, não posições de arquivo.

### Critério de conclusão

Uma apresentação completa deverá funcionar no próprio dispositivo, sem qualquer conexão com outro aparelho.

### Testes

- [x] Unitários: sequência de `SlideRef`, `goto`, avanço/retorno entre arquivos (`test/unit/presentation_engine_test.dart`).
- [x] Unitários: restauração de `lastSlideIndex`, pausa e `applySync`.
- [x] Integração: renderização de página de PDF em PNG (`PdfPageRenderer`) e exposição via provider.
- [x] Golden: exibição em tela cheia nos formatos paisagem (spec 11, `presentation_stage_landscape.png`) e retrato (spec 11b, `presentation_stage.png`).

### Validação

- [x] Abrir apresentação no Moto Z3 Play e renderizar PDF/imagem em tela cheia com proporção preservada.
- [x] Confirmar contador e cronômetro na tela de apresentação.
- [x] Confirmar navegação pelos controles visuais no dispositivo: barra simplificada na AppBar com Anterior/Próximo, grade, pausa, contador e cronômetro; avanço de página 1 para 2 e pausa validados no Moto Z3 Play.
- [x] Fechar e reabrir confirmando a retomada no último slide (retomou no slide 2/3).
- [x] Reproduzir com Wi-Fi e dados móveis desligados: app reiniciado, apresentação retomada em 2/3, PDF e imagem exibidos e navegação para 3/3 funcionando sem rede.

### Entregáveis

- Motor de apresentação independente de transporte e de rede (`PresentationEngine`).
- Provider `presentationEngineProvider` com carregamento de apresentação, itens e arquivos.
- Renderizador de página de PDF para exibição (`PdfPageRenderer`).
- Tela de apresentação com wakelock, contador, cronômetro, grade e pausa.
- Testes unitários do motor; golden tests pendentes.

---

## Fase 3 — Protocolo de comunicação

**Objetivo:** estabelecer o contrato entre HOST e DISPLAY antes de implementar os transportes.

### Mensagem padrão

```json
{
  "version": 1,
  "type": "SLIDE_NEXT",
  "sessionId": "session-123",
  "deviceId": "host-pixel-8-pro",
  "sessionToken": "<token recebido no handshake>",
  "sequence": 19,
  "timestamp": 1795600000,
  "payload": {}
}
```

`timestamp` é informativo e não deve ser usado para ordenar mensagens: os relógios dos dispositivos podem divergir. A ordem é determinada por `sequence` e pela base de tempo da sessão. `sessionToken` é o segredo obtido no pareamento e deve estar presente em toda mensagem após o handshake.

### Eventos iniciais

- SESSION_CREATED
- DEVICE_CONNECTED
- DEVICE_DISCONNECTED
- SESSION_STARTED
- SESSION_ENDED
- SESSION_EXPIRED
- PRESENTATION_CHANGED
- PRESENTATION_PAUSED
- PRESENTATION_RESUMED
- SLIDE_NEXT
- SLIDE_PREVIOUS
- SLIDE_GOTO
- SYNC_STATE
- TRANSFER_PROGRESS
- TRANSFER_COMPLETE
- TRANSFER_ERROR
- HEARTBEAT
- ERROR
- AUTH_FAILED

Os eventos `PRESENTATION_PAUSED`/`PRESENTATION_RESUMED` correspondem aos estados “Apresentação pausada” e “Retomar apresentação” das specs. Os eventos `TRANSFER_*` alimentam o indicador de progresso de transferência (por exemplo, 68%) e são independentes do canal de arquivos.

### Autenticação e segurança do pareamento

O QR Code carrega um segredo de sessão aleatório de 128 bits — não é apenas um identificador. O código de 6 dígitos é uma credencial humana curta que o HOST valida contra o segredo da sessão; não pode conter 128 bits por si só e por isso precisa de TTL curto, limite de tentativas e uso único. O segredo completo é trocado no handshake.

- [x] Gerar segredo de sessão no HOST, incluí-lo no QR Code e associá-lo ao código de 6 dígitos gerado.
- [x] Definir TTL do código e expiração da sessão (`SESSION_EXPIRED`).
- [x] Definir o handshake: `DEVICE_CONNECTED` com `deviceId` e troca do `sessionToken`.
- [x] Rejeitar mensagens com token inválido, ausente ou expirado (`AUTH_FAILED`).
- [x] Limitar tentativas de digitação do código (rate limit).
- [x] Rejeitar mensagens com `sequence` repetida ou anterior à última aplicada (replay).
- [x] Registrar explicitamente a limitação do `ws://` local sem criptografia e manter o contrato compatível com `wss://` no Relay.

### Taxonomia de erros

`ERROR` deve carregar um código estável mapeado aos estados das specs:

| Código | Estado na spec |
|---|---|
| `PAIRING_FAILED` | Falha na conexão |
| `CONNECTION_LOST` | Conexão perdida / reconexão automática |
| `AUTH_REJECTED` | Pareamento pendente / acesso negado |
| `VERSION_MISMATCH` | Falha na conexão |
| `TRANSFER_FAILED` | Falha na transferência de arquivo |
| `CORRUPT_FILE` | Falha na validação SHA-256 |
| `SESSION_ENDED` | Apresentação encerrada |

### Atividades

- [x] Definir estrutura das mensagens.
- [x] Definir validação de versões e contrato de capacidades (`TransportCapabilities`); negociação em runtime na Fase 4.
- [x] Definir identificação de sessões.
- [x] Definir identificação dos dispositivos.
- [x] Definir autenticação do pareamento e TTL do código.
- [x] Definir taxonomia de erros.
- [x] Implementar sequência de mensagens.
- [x] Implementar heartbeat (evento e registro de `lastHeartbeatAt`); envio periódico na Fase 4.
- [x] Implementar sincronização de estado (`SYNC_STATE`).
- [x] Implementar tratamento de mensagens duplicadas e fora de ordem.
- [x] Documentar o protocolo com diagrama de sequência dos fluxos HOST e DISPLAY.

### Critério de conclusão

O protocolo deverá ser testado independentemente de qualquer transporte, com testes de serialização, validação e sincronização.

### Testes

- [x] Unitários: serialização, validação de versão e codec (`test/unit/protocol_message_test.dart`).
- [x] Unitários: autenticação, expiração do código, rate limit e rejeição de `sequence` repetida (`test/unit/protocol_session_test.dart`).
- [x] Unitários: sincronização via `SYNC_STATE`, handshake e taxonomia de erros.
- [x] Simulação: par HOST/DISPLAY em memória com mensagens duplicadas, fora de ordem e token inválido (`test/integration/protocol_simulation_test.dart`).

### Validação

- [x] Executar a simulação ponta a ponta sem Wi-Fi, Bluetooth ou Relay.
- [x] Revisar os diagramas de sequência dos fluxos HOST e DISPLAY.
- [x] Confirmar que mensagens inválidas são rejeitadas com o código de erro correto.
- [x] Heartbeat periódico no HOST e no DISPLAY em transporte real (Wi‑Fi via `Timer.periodic`).
- [ ] Negociação de capacidades em runtime (hoje `TransportCapabilities` é estática por transporte).

### Entregáveis

- Especificação do protocolo em `protocol/specification/README.md`, com diagrama Mermaid.
- Codec Dart, modelos tipados de mensagens e eventos.
- `ProtocolSession` com handshake, autenticação, TTL, rate limit e taxonomia de erros.
- Contratos `PresentationTransport` e `FileTransfer` independentes do meio.
- Testes de serialização, sincronização e segurança do protocolo.

---

## Fase 4 — Comunicação local por Wi-Fi

**Objetivo:** implementar o primeiro fluxo completo HOST/DISPLAY.

### HOST

- [x] Iniciar servidor local com foreground service e notificação desde esta fase (`WifiHostSession.start()` aciona `LocalServerServiceApi.start()`).
- [x] Obter e exibir o endereço IP local do HOST.
- [x] Disponibilizar conexão WebSocket.
- [x] Disponibilizar endpoint HTTP para arquivos.
- [x] Gerar código de pareamento com segredo e TTL.
- [x] Gerar QR Code com o segredo de sessão.
- [x] Aceitar conexão do DISPLAY e validar o `sessionToken`.
- [x] Enviar metadados da apresentação.
- [x] Responder aos comandos de navegação, pausa e retomada.
- [x] Publicar progresso de transferência (Wi-Fi via servidor HTTP + barra no HOST; Bluetooth/Relay via `TRANSFER_PROGRESS`).

### DISPLAY

- [x] Ler QR Code ou digitar os dados de pareamento (scanner + campos manuais).
- [x] Conectar ao HOST e enviar `deviceId` no handshake.
- [x] Receber metadados.
- [x] Baixar os arquivos necessários e validar SHA-256.
- [x] Exibir progresso de transferência.
- [x] Armazenar conteúdos em cache.
- [x] Pré-carregar o próximo slide sem alterar o progresso exibido (`display_slide_prefetch.dart`).
- [x] Exibir a apresentação.
- [x] Receber comandos em tempo real, incluindo pausa e retomada.

### Interface

- [x] Criar tela de escolha de conexão (spec 04) com papéis HOST/DISPLAY.
- [x] Hotspot, Bluetooth e Internet disponíveis na tela de conexão (não são mais “em breve”).
- [x] Criar tela de pareamento (spec 05).
- [x] Tela de controle HOST (spec 06): contador, navegação, grade, pausa, encerrar, cronômetro, prévia do slide e barra de progresso entregues.
- [x] Criar tela de navegação por grade (spec 07).
- [x] Criar tela de espera DISPLAY (spec 10).
- [x] Criar tela de exibição em tela cheia (specs 11 e 11b).
- [x] Criar Configurações (spec 08) com preferências persistidas, qualidade de renderização, reconexão, wakelock e limpeza de cache.
- [x] Criar estados básicos de conexão e desconexão.
- [ ] Definir o comportamento de “Usar este dispositivo como controle HOST” (spec 09).
- [x] Criar testes golden das telas e estados críticos (02, 03, 04, 06, 07, 09, 10, 11 e estados de erro).

### Critério de conclusão

Um celular deverá controlar um tablet conectado à mesma rede Wi-Fi, com navegação sincronizada entre os dois dispositivos. A sessão deverá permanecer ativa com o HOST minimizado e com a tela bloqueada, e a transferência de arquivos deverá exibir progresso e validar integridade.

### Testes

- [x] Integração: HOST e DISPLAY trocam handshake, metadados, arquivo e comando (`test/integration/wifi_host_display_test.dart`).
- [x] Integração: download com validação SHA-256 e cache local.
- [x] Unitário: preferências persistidas e prefetch do próximo slide.
- [x] Golden: conexão (04), controle (06), grade (07), Configurações (08), espera DISPLAY (10), tela cheia (11/11b).
- [ ] Golden: pareamento (05) — o QR Code/payload é efêmero (porta, token e código mudam a cada sessão), então não serve como referência estável sem extrair o cartão do fluxo.
- [x] Dispositivo real: Moto Z3 Play (HOST) + M8 4G (DISPLAY) na mesma rede Wi-Fi.

### Validação

- [x] Demonstração completa: QR Code/dados de pareamento → conexão → metadados → download → slide 3/3 (imagem) → navegação remota para 2/3 (PDF página 2) → pausa.
- [x] Retomada e encerramento remotos validados em dispositivo (e2e Wi‑Fi 2026-12-04 e revalidação completa em 2026-12-05, incluindo Configurações e prefetch).
- [x] Eventos de progresso implementados (barra no HOST e `TRANSFER_PROGRESS`), cobertos por teste de integração (`wifi_host_display_test`).
- [x] Não se aplica: os três transportes foram entregues e não exibem mais “em breve”.

### Entregáveis

- HOST e DISPLAY funcionando por Wi-Fi local com protocolo v1.
- Servidor Shelf/WebSocket + endpoint HTTP de arquivos no HOST.
- Cliente DISPLAY com handshake, download verificado e cache.
- Telas de pareamento, controle HOST, espera e exibição do DISPLAY.
- Teste de integração sem dispositivos e evidências em dispositivos reais.

---

## Fase 5 — Robustez e execução em segundo plano

**Objetivo:** garantir estabilidade durante apresentações reais.

### Atividades

- [x] Integrar o foreground service ao servidor da Fase 4 (notificação observada no HOST).
- [x] Orientar o usuário sobre otimização de bateria (botão na tela de sessão).
- [ ] Validar o comportamento quando o Android desprioriza Wi-Fi “sem internet” em favor da rede móvel.
- [x] Implementar recuperação de conexão e nova autenticação da sessão (retry com limite em `ProtocolLimits`).
- [x] Implementar sincronização após reconexão via `SYNC_STATE`.
- [x] Implementar timeout e heartbeat com limites configuráveis (`ProtocolLimits`).
- [x] Tratamento de interrupção de rede em dispositivo: Wi-Fi do tablet interrompido por 4 s, reconexão automática em ~12 s com reautenticação, `SYNC_STATE` e retomada dos comandos.
- [x] Reforçar validação SHA-256 com até 2 tentativas de download.
- [x] Implementar controle de cache com política LRU e limite de 128 MB.
- [x] Implementar limpeza de arquivos temporários (`DisplayCache.clear`).
- [ ] Testar arquivos PDF grandes.
- [ ] Testar apresentações longas.

### Critério de conclusão

Uma interrupção temporária de conexão não deverá exigir que o usuário reinicie toda a apresentação.

### Testes

- [x] Integração: reconexão reenvia metadados e `SYNC_STATE` com o último slide.
- [x] Unitário: cache LRU remove arquivos antigos e suporta limpeza.
- [x] Integração: download valida SHA-256 e tenta retransferir em caso de divergência.
- [ ] Dispositivo real: interrupção de Wi-Fi, troca de rede, app minimizado, tela bloqueada, PDF grande e apresentação longa.
- [ ] Medição do tempo de reconexão até o último slide correto no DISPLAY (meta: até 5 s).

### Validação

- [x] Teste automatizado confirmou que uma nova conexão recebe `PRESENTATION_CHANGED` e `SYNC_STATE` e retoma no índice correto.
- [x] Interrupção real de Wi-Fi no tablet: DISPLAY detectou a perda, tentou reconectar, recebeu `PRESENTATION_CHANGED` + `SYNC_STATE`, limpou o aviso de erro e voltou a seguir os comandos do HOST (slide 2/3).
- [ ] Validar o comportamento quando o Android desprioriza a rede Wi-Fi “sem internet”.

### Entregáveis

- `ProtocolLimits` com heartbeat, timeout, retry e limites de cache.
- `DisplayCache` com LRU de 128 MB e limpeza explícita.
- Foreground service integrado ao HOST e botão de isenção de otimização de bateria.
- Cliente DISPLAY com heartbeat, reconexão automática e reautenticação.

---

## Fase 6 — Hotspot

**Objetivo:** permitir conexão quando não existir uma rede Wi-Fi compartilhada.

### Atividades

- [x] Detectar condições de conectividade (`connectivity_plus` + faixas típicas de hotspot).
- [x] Criar instruções para ativação manual do hotspot.
- [x] Orientar a conexão do tablet à rede criada pelo celular.
- [x] Descobrir o endereço do HOST (já implementado na Fase 4 e incluído no QR Code).
- [x] Permitir conexão por QR Code ou endereço local.
- [x] Testar comunicação e transferência em rede de hotspot real: HOST em 192.168.43.35 e DISPLAY em 192.168.43.243, com download e navegação.

### Observação

A criação automática de hotspot não será requisito inicial, devido às restrições e permissões do Android. Até a entrega desta fase, a opção “Hotspot” na interface deverá ser exibida como disponível apenas com instruções manuais, e o endereço do HOST deverá ser incluído no QR Code/código.

### Critério de conclusão

HOST e DISPLAY deverão funcionar em uma rede criada pelo ponto de acesso do celular.

### Testes

- [x] Unitário: `HotspotTransport` expõe capacidades e delega ao servidor HOST.
- [x] Integração: transporte Wi-Fi compartilhado com QR Code, download e comandos (Fase 4).
- [x] Dispositivo real: hotspot manual ativado no celular e tablet conectado à rede, sem internet.
- [x] Golden: tela de conexão com instruções de hotspot e erro de Bluetooth desativado.

### Validação

- [x] Tela de conexão exibe Wi-Fi local disponível, Hotspot com instruções manuais e Bluetooth/Internet como “em breve” (validado no Moto Z3 Play).
- [x] Ativar o hotspot manualmente, conectar o tablet e executar uma apresentação curta com navegação (slide 1/3 → 2/3).
- [x] Confirmar a descoberta do endereço do HOST na sub-rede criada (`192.168.43.35`) e inclusão no QR Code/dados de pareamento.
- [ ] Validar o fluxo de erro quando o tablet não consegue alcançar o HOST.

### Entregáveis

- `HotspotTransport` integrado ao protocolo existente.
- `ConnectivityInfo` com detecção de Wi-Fi e faixas de hotspot.
- Instruções de ativação manual do hotspot na interface.
- Limitações documentadas: criação automática de hotspot não é possível via shell/app sem permissões especiais; a validação em hotspot real depende de ação manual do usuário.

---

## Fase 7 — Bluetooth Classic

**Objetivo:** oferecer conexão sem depender de uma rede Wi-Fi.

### Atividades

- [x] Realizar prova de conceito de Bluetooth Classic: servidor RFCOMM criado no Moto Z3 Play (log `RFCOMM_CreateConnection`).
- [x] Validar RFCOMM no Android (UUID SPP padrão e escuta via `listenUsingRfcommWithServiceRecord`).
- [x] Desenvolver integração nativa Kotlin via MethodChannel/EventChannels.
- [x] Validar pareamento em dispositivos reais: HOST e DISPLAY listam o outro aparelho pareado após corrigir a checagem de permissão por API.
- [x] Implementar transporte de comandos e arquivos (`BluetoothTransport` com `PresentationTransport`).
- [x] Implementar transferência de arquivos em blocos de 2 KB com base64 e validação SHA-256 no DISPLAY.
- [x] Heartbeat de 10 s no HOST e reconexão automática no DISPLAY adicionados após queda do link RFCOMM observada em dispositivo.

### Diretriz

Bluetooth será prioritariamente utilizado para comandos e metadados. Arquivos grandes deverão ser transferidos previamente ou utilizar outro transporte quando disponível.

A POC da Fase 7 deverá validar cedo RFCOMM, descoberta, pareamento e a experiência de “Bluetooth desativado” da spec 04. Até a entrega, a interface deverá marcar a opção como indisponível/em breve, sem prometer paridade com o Wi-Fi local.

### Critério de conclusão

O celular deverá controlar a navegação do tablet por Bluetooth, sem necessidade de internet ou Wi-Fi compartilhado.

### Testes

- [x] POC: servidor RFCOMM criado em dispositivo real.
- [x] Integração: comando `SLIDE_GOTO` enviado do celular e recebido pelo tablet (`connected` nos dois lados e contador atualizado).
- [x] Unitário: degradação declarada por `TransportCapabilities` (`supportsFileTransfer = false`).
- [x] Golden: estado “Bluetooth desativado” da spec 04 e mensagens de falha.

### Validação

- [x] Com Bluetooth como único meio, o celular controlou o contador do tablet (validação manual do usuário, confirmada por capturas).
- [x] Confirmar que a limitação de arquivos grandes está clara na interface e no ADR; transferência em blocos permite apresentação autônoma por Bluetooth.
- [x] Registrar a decisão da POC: manter Bluetooth como transporte de comandos/metadados, sem transferência de arquivos.

### Entregáveis

- `BluetoothTransport` integrado ao protocolo existente.
- Serviço nativo Kotlin `BluetoothService` (RFCOMM/SPP) com MethodChannel e EventChannels.
- ADR 0006 com viabilidade e limitações.
- Telas HOST/DISPLAY para comandos por Bluetooth; validação final de comandos pendente de pareamento.

---

## Fase 8 — Relay pela internet

**Objetivo:** permitir que HOST e DISPLAY se comuniquem mesmo em redes diferentes.

### Divisão em cortes

A Fase 8 será entregue em cortes incrementais. Cada corte terá testes, validação e entregáveis próprios, permitindo parar em qualquer ponto com algo funcional:

| Corte | Escopo | Entregável |
|---|---|---|
| 8.1 | Servidor Relay Ktor: health check, salas/códigos/tokens em memória, gateway WebSocket com o envelope v1 | `relay/` compilando, testes passando, servidor rodando localmente |
| 8.2 | `RelayTransport` no app e UI: HOST cria sala, DISPLAY informa o código, conexão WebSocket | HOST e DISPLAY conectados ao Relay local em dispositivo |
| 8.3 | Comandos e sincronização pelo Relay (codec da Fase 3, heartbeat, `SYNC_STATE`) | Contador de slides avançando via Relay em dispositivo |
| 8.4 | Transferência de arquivos em blocos pelo WebSocket do Relay | Slide recebido e renderizado no DISPLAY via Relay |
| 8.5 | TTL de sessões/tokens/arquivos, reconexão e fallback para transportes locais | Testes de expiração/fallback e validação em dispositivo |
| 8.6 | Preparação para deploy: config por ambiente, `wss://`, URL base e instruções | Servidor pronto para publicar |

O primeiro corte usa memória e disco local (sem PostgreSQL/S3). Persistência e storage compatível com S3 entram nos cortes 8.5/8.6 **sem alterar o contrato do protocolo**.

### Arquitetura

Backend independente:

- Kotlin.
- Ktor.
- REST.
- WebSocket.
- PostgreSQL, quando necessário.
- Armazenamento temporário compatível com S3.

### Funcionalidades

- [x] Criar serviço Relay.
- [x] Criar gerenciamento de salas.
- [x] Gerar códigos temporários.
- [x] Implementar autorização do DISPLAY.
- [x] Implementar tokens de curta duração.
- [x] Implementar WebSocket Gateway.
- [x] Implementar Session Manager.
- [x] Implementar comunicação entre dispositivos.
- [x] Implementar expiração de sessões.
- [x] Implementar transferência segura de arquivos (TLS via reverse proxy; app usa `wss://`).
- [ ] Implementar URLs assinadas (adiado: arquivos trafegam pelo próprio WebSocket).
- [ ] Implementar armazenamento temporário e TTL em storage compatível com S3 (adiado; TTL em memória já implementado).
- [x] Implementar monitoramento e logs (health check e logs do Ktor).

O Relay deverá reutilizar o protocolo da Fase 3 sem alterar o contrato: `version`, `sessionId`, `deviceId`, `sessionToken`, `sequence` e os mesmos eventos. Tokens de curta duração e URLs assinadas são extensões do modelo de autenticação já definido para o pareamento local.

### Aplicativo

- [x] Implementar transporte Internet.
- [x] Conectar HOST ao Relay.
- [x] Conectar DISPLAY ao Relay.
- [x] Sincronizar sessões.
- [x] Tratar desconexões.
- [x] Implementar fallback para transportes locais.

### Critério de conclusão

Dois dispositivos em redes distintas deverão conseguir estabelecer uma sessão e controlar a mesma apresentação.

### Testes

- Unitários: criação de salas, códigos temporários, autorização do DISPLAY, tokens de curta duração e expiração de sessões.
- Integração: REST e WebSocket do gateway Ktor, URLs assinadas, TTL de arquivos e rejeição de tokens inválidos.
- Integração: fallback do app para transportes locais quando o Relay falha.
- Carga básica: múltiplas salas simultâneas e reconexões.

### Validação

- Conectar HOST e DISPLAY em redes distintas e controlar a mesma apresentação.
- Confirmar que a sessão expira conforme o TTL e que arquivos temporários são removidos.
- Validar logs e monitoramento do serviço.

### Entregáveis

- Serviço Relay em `relay/` (Kotlin + Ktor).
- Gateway WebSocket, Session Manager, gestão de salas/tokens e armazenamento temporário.
- `RelayTransport` no aplicativo com fallback local.
- Testes de integração e resultado da validação em redes distintas.

### 8.1 — Núcleo do servidor Relay

**Objetivo:** ter um servidor Ktor autônomo, rodando localmente, capaz de criar salas, autenticar HOST/DISPLAY e retransmitir mensagens do protocolo v1 entre eles.

#### Funcionalidades

- [x] Projeto Gradle/Kotlin em `relay/` com wrapper e plugin Ktor.
- [x] Endpoint `GET /health` para checagem de disponibilidade.
- [x] `POST /rooms` cria sala com código temporário e token do HOST.
- [x] `POST /rooms/{code}/authorize` emite token de curta duração para o DISPLAY.
- [x] Gateway WebSocket `/ws?role=host|display&token=...` valida token e associa a sala.
- [x] Retransmissão do envelope v1 sem alterar `version`, `sessionId`, `deviceId`, `sessionToken`, `sequence`, `timestamp` e `payload`.
- [x] Rejeição de token inválido/expirado e de sala inexistente.
- [x] Limpeza periódica de salas expiradas.

#### Testes

- Unitários: geração de código, emissão/validação de tokens, expiração de salas.
- Integração (Ktor test host): health, criação de sala, autorização do DISPLAY, WebSocket HOST↔DISPLAY, rejeição de token inválido.

#### Validação

- `./gradlew test` passando em `relay/`.
- `./gradlew run` iniciando o servidor em `http://localhost:8080`.
- `curl` no health e chamadas REST respondendo conforme o contrato.

#### Entregáveis

- Serviço Relay em `relay/` (Kotlin + Ktor), compilando e testado.
- Gateway WebSocket, Session Manager e gestão de salas/tokens em memória.
- Evidências em `docs/evidence/fase-8/8.1/`.

### 8.2 — Transporte e ingresso no app

**Objetivo:** HOST e DISPLAY conseguem criar/entrar em uma sala do Relay e estabelecer a conexão WebSocket em dispositivos reais.

#### Funcionalidades

- [x] `RelayTransport` implementando `PresentationTransport`.
- [x] `POST /rooms` e `POST /rooms/{code}/authorize` pelo transporte.
- [x] Conexão WebSocket com `role` e token, convertendo `http` → `ws` e `https` → `wss`.
- [x] Envio e recebimento do envelope v1 pelo canal.
- [x] Estado de conexão retido para reabertura da tela.
- [x] Tela HOST: cria sala, mostra e copia o código.
- [x] Tela DISPLAY: informa o código e entra na sala.
- [x] Opção “Internet” ativa na tela de dispositivos.
- [x] Endereço do Relay configurável e persistido (padrão local).

#### Testes

- Unitários: capacidades, normalização da URL, criação/autorização de sala e tradução de erros HTTP.

#### Validação

- `flutter analyze` limpo e `flutter test` passando.
- APK instalado nos dois aparelhos; HOST cria sala e conecta; DISPLAY informa o código e conecta.

#### Entregáveis

- `RelayTransport`, providers, rotas e telas HOST/DISPLAY no app.
- Evidências em `docs/evidence/fase-8/8.2/`.

### 8.3 — Comandos e sincronização pelo Relay

**Objetivo:** o HOST controla o índice de slides do DISPLAY usando o mesmo protocolo v1, agora sobre o Relay.

#### Funcionalidades

- [x] HOST envia `SLIDE_NEXT`, `SLIDE_PREVIOUS` e `SLIDE_GOTO` pelo `RelayTransport`.
- [x] HOST envia `SYNC_STATE` após cada comando e a cada 10 s (mantém o vínculo e corrige perdas).
- [x] DISPLAY trata os comandos, guarda o último evento recebido e atualiza o contador.
- [x] DISPLAY renderiza o slide do cache local enquanto a transferência de arquivos pelo Relay não é entregue (8.4).

#### Testes

- Unitários e de integração existentes do protocolo continuam passando com o novo transporte.

#### Validação

- `flutter analyze` limpo e `flutter test` passando.
- Com HOST e DISPLAY na sala `QK3XHF`, três `SLIDE_NEXT` levaram o DISPLAY a `Slide 3` com `Última mensagem: SYNC_STATE`.
- `SLIDE_GOTO` com índice 1 levou o DISPLAY a `Slide 1` e renderizou `AID POC - pagina 2`.

#### Entregáveis

- Comandos e sincronização no app pelo Relay.
- Evidências em `docs/evidence/fase-8/8.3/`.

### 8.4 — Transferência de arquivos pelo Relay

**Objetivo:** o DISPLAY receba a apresentação completa pelo próprio Relay, sem depender de cache vindo de Wi-Fi ou Bluetooth.

#### Funcionalidades

- [x] HOST envia `PRESENTATION_CHANGED` com o descriptor.
- [x] HOST envia arquivos em blocos de 2 KB em base64 (`TRANSFER_PROGRESS`) e `TRANSFER_COMPLETE` por arquivo.
- [x] DISPLAY remonta os blocos, valida SHA-256, grava no `DisplayCache` e renderiza o slide.
- [x] Botão **Iniciar apresentação (envia arquivos)** na tela HOST do Relay.

#### Testes

- Unitários e de integração existentes continuam passando; integridade de arquivos já coberta pelo teste `file_integrity_poc_test.dart`.

#### Validação

- Cache do tablet limpo com `pm clear` antes do teste.
- Sala `QZVJV4`: HOST exibiu `Transferência concluída`; DISPLAY exibiu `963f0f88-… recebido e validado` e renderizou `AID POC - pagina 1`.
- Comando posterior `SLIDE_NEXT` atualizou para `Slide 1` / `AID POC - pagina 2`, confirmando que transferência e comandos coexistem.

#### Entregáveis

- Transferência em blocos pelo Relay no app.
- Evidências em `docs/evidence/fase-8/8.4/`.

### 8.5 — Expiração, reconexão e fallback

**Objetivo:** sessões expiram conforme o TTL, conexões se recuperam de quedas e o usuário tem um caminho de volta aos transportes locais quando o Relay falha.

#### Funcionalidades

- [x] Servidor encerra conexões WebSocket quando a sessão expira (verificação a cada 5 s).
- [x] Token do DISPLAY passa a valer até o fim da sessão após o primeiro connect, permitindo reconexão.
- [x] `RelayTransport` reconecta automaticamente (até 20 tentativas, 2 s entre elas) com tentativas silenciosas.
- [x] Estado `failed` após esgotar as tentativas, sem exceções não tratadas.
- [x] Política `FallbackPolicy` testável oferece **Usar conexão local** quando há falha.
- [x] Telas HOST e DISPLAY exibem o botão de fallback.

#### Testes

- Unitários (Ktor): `markConnected` estende o token do DISPLAY até o fim da sessão; HOST não altera validade.
- Unitários (Flutter): política de fallback para `failed`/erro, e nenhum fallback em `connected`.
- `./gradlew test` e `flutter test` passando.

#### Validação

- Com o servidor fora por alguns minutos, o HOST exibiu `failed` e o botão **Usar conexão local**.
- Wi-Fi do tablet desativado por 4 s: DISPLAY passou a `disconnected` e voltou a `connected` sozinho em ~12 s, com `SYNC_STATE` recebido e nenhuma exceção no logcat.

#### Entregáveis

- Expiração ativa no servidor, reconexão no transporte e fallback nas telas.
- Evidências em `docs/evidence/fase-8/8.5/`.

### 8.6 — Preparação para deploy

**Objetivo:** permitir publicar o Relay em um servidor sem alterar código e sem mudar o contrato do protocolo.

#### Funcionalidades

- [x] Configuração por variáveis de ambiente (`PORT`, `HOST`).
- [x] Distribuição executável via `installDist` e `Dockerfile` multi-stage.
- [x] Conversão automática `http` → `ws` e `https` → `wss` extraída para `RelayEndpoints` e testada.
- [x] URL base configurável e persistida no app para apontar para o servidor publicado.
- [x] Exemplo de reverse proxy nginx com TLS para WebSocket.
- [x] Documentação de deploy e verificação por `/health`.

#### Testes

- Unitários: `RelayEndpoints` gera `ws://` a partir de `http://` e `wss://` a partir de `https://`.
- `./gradlew test` e `flutter test` passando.

#### Validação

- `./gradlew installDist` gera `build/install/aid-relay/bin/aid-relay`.
- Executando a distribuição com `PORT=8099`, `GET /health` respondeu na porta configurada.

#### Entregáveis

- `relay/Dockerfile`, `relay/.env.example`, `relay/deploy/nginx.conf.example`.
- Documentação de deploy no README do Relay.
- Evidências em `docs/evidence/fase-8/8.6/`.

#### Itens adiados (sem impacto no contrato)

- URLs assinadas e storage compatível com S3: os arquivos hoje trafegam pelo próprio WebSocket, com SHA-256 validado no DISPLAY.

---

## Fase 9 — PowerPoint e recursos avançados

**Objetivo:** ampliar os formatos e a experiência de apresentação.

### Divisão em cortes

| Corte | Escopo | Entregável |
|---|---|---|
| 9.1 | Pesquisa de opções/licenças e decisão documentada de PPTX | ADR 0007 com estratégia e limitações |
| 9.2 | POC de conversão PPTX → PDF com arquivos de referência e comparação visual | Conversor provado em teste, com relatório de fidelidade |
| 9.3 | Integração no app: importar `.pptx`, converter para PDF e apresentar | Regressão PDF/imagem intacta + validação em dispositivo |
| 9.4 | Anotações do apresentador (por slide, persistidas) | Testes + validação em dispositivo |
| 9.4a | Padronização da visualização DISPLAY entre transportes | `PresentationStage` compartilhado, validado em dispositivo |
| 9.4b | Consolidação em uma única tela de DISPLAY | `DisplaySessionPage` única; telas de transporte viram configuração |
| 9.4c | Consolidação das configurações em uma tela | `DisplayConnectPage` com seletor de transporte; 3 arquivos removidos |
| 9.4d | Monitor do slide e rabisco ao vivo | Preview no HOST + `INK_STROKE` temporário no DISPLAY |
| 9.4e | Correções de usabilidade do rabisco | Desenho em tela cheia, TTL absoluto e layout sem overflow no HOST |
| 9.5 | Cronômetro avançado (tempo por slide e alertas) | Testes + validação em dispositivo |
| 9.6 | Histórico de apresentações (listar, filtrar, retomar) | Testes + validação em dispositivo |
| 9.7 | Acessibilidade e golden tests (semântica, contraste, regressão) | Testes de acessibilidade e golden passando |
| 9.8 | Múltiplos displays (avaliar viabilidade antes de prometer) | Decisão documentada, POC se viável |

Cada corte terá testes, validação e entregáveis próprios. A estratégia de PPTX será decidida antes de qualquer promessa de compatibilidade com animações/transições.

### PowerPoint

- [x] Pesquisar opções de renderização PPTX.
- [x] Avaliar bibliotecas e licenças.
- [x] Realizar prova de conceito (conversão PPTX → PDF com 3 arquivos de referência).
- [x] Validar fidelidade visual (parcial: texto/tabelas OK; transparência e cores de tema limitadas).
- [x] Validar imagens, fontes e elementos (limitações documentadas em `docs/evidence/fase-9/9.2/`).
- [x] Avaliar conversão para PDF (aprovada para suporte limitado, pendente revisão do dono do produto).
- [x] Definir estratégia de suporte (ADR 0007 — conversão PPTX → PDF no dispositivo).

Não prometer compatibilidade completa com animações e transições do PowerPoint antes dessa validação.

### Recursos adicionais

Já entregues no MVP por aparecerem nas specs das fases iniciais: pré-visualização do próximo slide, navegação por grade, cronômetro e indicador de progresso de slides.

- [x] Anotações do apresentador.
- [x] Cronômetro avançado (tempo por slide e alertas).
- [x] Suporte a múltiplos displays.
- [x] Histórico de apresentações.
- [x] Melhorias de acessibilidade.

### 9.3 — Importação de PPTX no app

**Objetivo:** permitir importar `.pptx` pelo SAF, convertendo para PDF no dispositivo e reaproveitando todo o pipeline já validado.

#### Funcionalidades

- [x] `ImportMediaService` aceita `pptx`, converte com `PptxConverter` e grava o PDF resultante.
- [x] Metadados coerentes: tipo PDF, nome com extensão `.pdf`, páginas e SHA-256 do arquivo convertido.
- [x] Aviso explícito na biblioteca e SnackBar após importar PPTX sobre a fidelidade parcial.
- [x] `FileStorage.writeBytes` para arquivos já processados.

#### Testes

- Integração: importar PPTX de referência gera PDF com metadados coerentes; importar PDF não conta como conversão.
- Regressão: fluxo de PDF/imagens existente continua passando.

#### Validação

- `flutter analyze` limpo e 40 testes passando.
- No M8 4G, `teste-pptx.pptx` foi importado e apareceu como `teste-pptx.pdf · 1 páginas · 7 KB`; ao abrir, o slide renderizou corretamente conforme a fidelidade documentada.

#### Entregáveis

- Importação de PPTX com aviso de limitações.
- Evidências em `docs/evidence/fase-9/9.3/`.

### 9.4 — Anotações do apresentador

**Objetivo:** permitir notas privadas por slide, visíveis apenas no dispositivo de quem apresenta.

#### Funcionalidades

- [x] `PresenterNotesRepository` com implementação em SharedPreferences, separando por apresentação e índice.
- [x] Botão **Anotações** na barra da tela de apresentação, com indicador quando há nota no slide.
- [x] Diálogo de edição por slide, com salvar/limpar e persistência imediata.
- [x] Overlay com a nota do slide sobre a apresentação.
- [x] Diálogo protegido contra dispensa acidental pelo botão voltar.

#### Testes

- Unitários: guardar/recuperar, remover com texto vazio, listar por apresentação e limpar apenas a apresentação informada.

#### Validação

- `flutter analyze` limpo e 44 testes passando.
- No M8 4G, a nota digitada persistiu entre sessões (`Explicar`), foi editada (`Destacar`) e apareceu como overlay sobre o slide, sem erro no logcat.

#### Entregáveis

- Repositório de anotações, provider, diálogo e overlay na tela de apresentação.
- Evidências em `docs/evidence/fase-9/9.4/`.

### 9.4a — Padronização da visualização DISPLAY

**Objetivo:** garantir que a apresentação vista no DISPLAY tenha o mesmo padrão em Wi-Fi/Hotspot, Bluetooth e Relay.

#### Funcionalidades

- [x] Widget `PresentationStage` compartilhado: slide em tela cheia, cabeçalho translúcido com nome/contador/status, overlays de pausa e erro e botão opcional de voltar aos controles.
- [x] `DisplaySessionPage` (Wi-Fi/Hotspot) migrada para o widget compartilhado.
- [x] `BluetoothDisplayPage` e `RelayDisplayPage` com modo apresentação: ao receber `PRESENTATION_CHANGED`, entram automaticamente no `PresentationStage`; o botão de voltar leva aos controles de conexão.
- [x] Botão **Exibir apresentação** nos controles para retomar a tela cheia.

#### Testes

- Widget: cabeçalho com nome/contador/status e callback do botão de voltar.

#### Validação

- `flutter analyze` limpo e 46 testes passando.
- No Relay, o DISPLAY entrou automaticamente no modo apresentação com slide em tela cheia, cabeçalho `Conexoes_que_movemv · Relay · SYNC_STATE · 3/3`; o botão de voltar retornou aos controles.

#### Entregáveis

- `PresentationStage` compartilhado e integrado às três telas de DISPLAY.
- Evidências em `docs/evidence/fase-9/9.4a/`.

### 9.4b — Uma única tela de DISPLAY

**Objetivo:** eliminar telas de exibição por transporte. Cada transporte mantém apenas sua configuração; a apresentação acontece em uma única tela.

#### Funcionalidades

- [x] `DisplayTransportSource`: contrato mínimo (`messages`, `connectionState`, `disconnect`) implementado por `WifiDisplayClient`, `BluetoothTransport` e `RelayTransport`.
- [x] `activeDisplayTransportProvider` guarda o transporte escolhido na configuração.
- [x] `DisplaySessionPage` (`/display/session`) é a única tela de exibição: trata comandos, `SYNC_STATE`, blocos de arquivo com SHA-256 e renderiza via `PresentationStage` para qualquer origem.
- [x] `BluetoothDisplayPage` e `RelayDisplayPage` passaram a ser apenas configuração e navegam para `/display/session` após conectar.
- [x] Fluxo Wi-Fi/Hotspot também registra o transporte ativo antes de navegar.

#### Testes

- `flutter analyze` limpo e 46 testes passando (inclui widget do `PresentationStage`).

#### Validação

- Relay: após informar a sala, o DISPLAY foi direto para `/display/session` e exibiu `Conexoes_que_movemv · SYNC_STATE · 1/3`; após o HOST enviar, o slide apareceu em tela cheia com `3/3`.
- Bluetooth: após selecionar **Moto Z3 Play**, o DISPLAY abriu a **mesma** `/display/session` com o mesmo cabeçalho (`Conexoes_que_movemv · 1/3`).

#### Entregáveis

- Uma única tela de exibição para todos os transportes.
- Evidências em `docs/evidence/fase-9/9.4b/`.

### 9.4c — Configuração única do DISPLAY

**Objetivo:** eliminar as três telas de configuração (Wi-Fi/Bluetooth/Relay), restando apenas uma tela de exibição e uma de conexão.

#### Funcionalidades

- [x] `DisplayConnectPage` com seletor Wi-Fi / Hotspot / Bluetooth / Relay e formulário correspondente.
- [x] Rota única `/display/connect?transport=...`; rotas antigas mantidas como atalhos.
- [x] `DisplayScanPage` extraído para arquivo próprio (QR do HOST).
- [x] Removidos `display_entry_page.dart`, `bluetooth_display_page.dart` e `relay_display_page.dart`.
- [x] `features/display/` agora tem apenas 4 arquivos: conexão, exibição, palco e scanner.

#### Testes

- `flutter analyze` limpo e 46 testes passando.

#### Validação

- No M8 4G, a tela **Entrar como DISPLAY** abriu com Bluetooth selecionado ao vir da folha Bluetooth e exibiu os pareados; ao trocar para Relay, o formulário de URL/código apareceu.
- Com a sala `5XP4UC`, o DISPLAY conectou pela tela única e abriu `/display/session`, exibindo o slide recebido com `SYNC_STATE · 3/3`.

#### Entregáveis

- `DisplayConnectPage` + `DisplayScanPage`; três arquivos removidos.
- Evidências em `docs/evidence/fase-9/9.4c/`.

### 9.4d — Monitor do slide e rabisco ao vivo

**Objetivo:** permitir que o apresentador veja o slide atual no HOST e rabisque sobre ele, com o traço aparecendo ao vivo no DISPLAY e desaparecendo após alguns segundos.

#### Funcionalidades

- [x] Evento aditivo `INK_STROKE` no protocolo v1 (clientes antigos ignoram).
- [x] `HostInkPreview`: monitor do slide com canvas de tinta e botão **Limpar rabisco**, integrado ao HOST Wi-Fi, Bluetooth e Relay.
- [x] `InkController`/`InkCanvas`: traços normalizados (0..1), enviados a cada atualização e expirados em 5 s com fade.
- [x] DISPLAY renderiza os traços recebidos sobre o `PresentationStage`, sem interceptar toques.

#### Testes

- Unitários: serialização do traço, opacidade/expiração pelo TTL e snapshots do controller.

#### Validação

- `flutter analyze` limpo e 49 testes passando.
- Pelo Relay, um traço desenhado no preview do HOST apareceu no slide do DISPLAY com o cabeçalho `INK_STROKE · 3/3`; após 7 s, desapareceu nos dois aparelhos.

#### Entregáveis

- Monitor, canvas de tinta e suporte a `INK_STROKE` em todos os transportes.
- Evidências em `docs/evidence/fase-9/9.4d/`.

### 9.4e — Correções de usabilidade do rabisco

**Objetivo:** corrigir os três problemas encontrados na validação do 9.4d.

#### Funcionalidades

- [x] Desenho passou a acontecer em uma rota de tela cheia (`FullscreenInkPage`), sem `SingleChildScrollView`: o gesto não disputa mais com a rolagem.
- [x] `InkStroke` passa a carregar `expiresAt` absoluto; HOST e DISPLAY usam o mesmo instante de expiração.
- [x] Telas HOST Wi-Fi, Bluetooth e Relay passaram a rolar (`SingleChildScrollView`) e o `Spacer` foi removido, eliminando o overflow de 75 px que cobria os botões.
- [x] Campo de índice invisível substituído por um seletor `− / Slide N / +` nas telas HOST.

#### Testes

- Unitário: `expiresAt` sobrevive à serialização e é usado na opacidade/expiração. `flutter analyze` limpo e 49 testes passando.

#### Validação

- No Bluetooth HOST, a tela ficou sem faixa de overflow, com `Anterior`, `Próximo`, o seletor de índice e `Ir para slide` visíveis.
- O traço em tela cheia usa o mesmo `InkCanvas` validado no 9.4d.

#### Entregáveis

- Correções de layout, gesto e TTL.
- Evidências em `docs/evidence/fase-9/9.4e/`.

### 9.5 — Cronômetro avançado

**Objetivo:** dar ao apresentador controle de tempo em tempo real, com tempo por slide e alertas configuráveis.

#### Funcionalidades

- [x] `PresentationTimer`: cronômetro por injeção de tempo (`tick`), testável, com tempo total e tempo por slide.
- [x] Pausa sincronizada com o motor: pausar a apresentação congela ambos os tempos; retomar continua.
- [x] Troca de slide separa o tempo acumulado por slide (snapshot persistível).
- [x] Alertas: recorrente a cada N minutos e limite total planejado, com uma notificação cada.
- [x] `PresentationTimerBar`: barra translúcida com total, tempo do slide, estado pausado e botão de alertas.
- [x] Preferências de alerta persistidas (`TimerPreferencesRepository`) e tempo por slide persistido (`SlideTimingRepository`, SharedPreferences).
- [x] Integrado à tela de apresentação local e aos três HOSTs (Wi-Fi, Bluetooth e Relay).

#### Testes

- Unitários: acúmulo total/slide, pausa, troca de slide, alertas recorrente e de limite sem duplicação, formatação e repositórios.

#### Validação

- `flutter analyze` limpo e 60 testes passando.
- No M8 4G, o cronômetro subiu de `00:01` para `00:08`; ao pausar, permaneceu em `00:23` após 5 s e retomou ao continuar.
- Com o intervalo em 1 min, o alerta apareceu em `03:00` com **“Tempo decorrido: 03:00.”** e vibração.
- `slide_timing` e `presentation_timer_preferences` confirmados no `SharedPreferences` do aparelho.

#### Entregáveis

- Cronômetro avançado com alertas e persistência.
- Evidências em `docs/evidence/fase-9/9.5/`.

### 9.6 — Histórico de apresentações

**Objetivo:** registrar cada sessão de apresentação e permitir consultar, filtrar e retomar apresentações anteriores.

#### Funcionalidades

- [x] Entidade `PresentationSession` e tabela Drift `presentation_session_entries` (schema v2 com migração de bancos v1).
- [x] `DriftPresentationHistoryRepository`: início, atualização de slide, encerramento, exclusão e limpeza.
- [x] Sessões órfãs de uma queda são encerradas ao iniciar a próxima.
- [x] Tela **Histórico** com busca por nome, filtro por período (Todas/Hoje/7/30 dias), status (Concluída/Interrompida/Em andamento) e **Retomar**.
- [x] Exclusão individual e limpeza total com confirmação.
- [x] Home com o bloco **Histórico recente** e atalho **Ver tudo**.
- [x] `PresentationScreen` e os HOSTs Wi-Fi, Bluetooth e Relay registram as sessões automaticamente (via `PresentationSessionRecorder`).

#### Testes

- Unitários: início/atualização/fim de sessão, encerramento de sessão ativa anterior, sessão concluída, exclusão/limpeza e stream do histórico.

#### Validação

- `flutter analyze` limpo e 65 testes passando.
- No M8 4G, a migração v1 → v2 preservou a biblioteca existente.
- Duas sessões apareceram em ordem decrescente; busca sem resultado mostrou o estado vazio; **Retomar** reabriu a apresentação; exclusão e limpeza atualizaram a lista e o estado vazio.

#### Entregáveis

- Histórico persistido, listagem, filtros, retomada e limpeza.
- Evidências em `docs/evidence/fase-9/9.6/`.

### 9.7 — Acessibilidade e golden tests

**Objetivo:** tornar as telas utilizáveis com leitor de tela, texto ampliado e contraste adequado, além de proteger a interface contra regressões visuais.

#### Funcionalidades

- [x] Rótulos semânticos no palco (`Slide X de Y`), na pausa (região viva), nos erros e no cronômetro (tempo falado).
- [x] Botões só de ícone com rótulos acessíveis em Home, Biblioteca, Histórico, palco e cronômetro.
- [x] Contraste WCAG AA nos tokens de texto, no verde de sucesso, nos scrims do palco/cronômetro e no contorno de campos.
- [x] Layout resistente a texto ampliado em 200% (cabeçalhos com `Wrap`, listas e filtros roláveis).
- [x] Alvo de toque de 48 dp no botão de alertas do cronômetro.
- [x] Fonte Roboto embarcada registrada sob a família `Inter`.
- [x] Golden tests de Home, Histórico, palco pausado e cronômetro.

#### Testes

- Unitários: pares de contraste WCAG e `formatSpokenDuration`.
- Widget: semântica do palco e da pausa, rótulo falado do cronômetro, alvo de 48 dp, Home/Histórico a 200% e guia Android de alvos de toque.
- Golden: quatro referências em `mobile/test/golden/goldens/`.

#### Validação

- `flutter analyze` limpo e 89 testes passando.
- No M8 4G (API 29), texto a 1,3× (máximo do sistema) sem cortes; a árvore de acessibilidade foi conferida via `uiautomator`.
- Cronômetro anunciado como **“Tempo total 8 segundos. Tempo do slide 8 segundos.”** e barra como **“Slide 1 de 1, Nova apresentação”**.
- TalkBack não está instalado no aparelho de teste; a leitura falada fica pendente de validação manual.

#### Entregáveis

- Correções de semântica, contraste, escala de texto e alvos de toque.
- Suíte de golden tests e evidências em `docs/evidence/fase-9/9.7/`.

### 9.8 — Múltiplos displays

**Objetivo:** permitir que mais de um tablet exiba a mesma apresentação, sem quebrar o protocolo v1, avaliando a viabilidade antes de prometer o recurso.

#### Funcionalidades

- [x] `WifiHostSession` mantém um socket por `deviceId` e transmite cada `PresentationMessage` a todos os displays.
- [x] Boas-vindas (`SESSION_STARTED` + `PRESENTATION_CHANGED` + `SYNC_STATE`) enviadas apenas ao socket que acabou de conectar.
- [x] Reconexão do mesmo `deviceId` fecha o socket anterior e o novo assume o lugar.
- [x] `deviceId` do DISPLAY passa a ser único (`DISPLAY-<uuid>`) em vez do fixo `DISPLAY`.
- [x] Sequências de entrada rastreadas por dispositivo, sem que um display invalide a numeração do outro.
- [x] Limite de 8 displays simultâneos (`ProtocolLimits.maxConnectedDisplays`).
- [x] HOST mostra “Tablet conectado” / “N tablets conectados” e o aviso de que todos veem o mesmo slide.
- [x] Bluetooth permanece ponto a ponto e o Relay continua com um DISPLAY por sessão (limitações documentadas em ADR 0008).

#### Testes

- Integração: dois DISPLAYs recebem os mesmos comandos e o mesmo ink; a saída de um não afeta o outro.
- Unitários: sequências independentes por `deviceId`.

#### Validação

- `flutter analyze` limpo e 92 testes passando.
- POC no M8 4G como HOST com dois displays (Moto Z3 Play real + sonda Dart no macOS): o HOST exibiu **“2 tablets conectados / Todos os displays mostram o mesmo slide.”** e, ao avançar para o slide 2/4, o palco do Moto e a sonda receberam o mesmo comando (`SLIDE_GOTO {"index":1}`).
- Durante a validação foi corrigido um bug de layout (botão com largura infinita dentro de `Row`) que deixava a tela de controle em branco; há teste de regressão.

#### Entregáveis

- Suporte a múltiplos displays em Wi-Fi/Hotspot, com ADR 0008 e evidências em `docs/evidence/fase-9/9.8/`.

### Critério de conclusão

A estratégia de suporte a PPTX deverá estar decidida e documentada, com a POC aprovada ou explicitamente descontinuada. Os recursos adicionais entregues deverão ter testes e validação registrados.

### Testes

- POC: renderização PPTX com um conjunto de arquivos de referência (imagens, fontes, elementos e animações simples).
- Comparação visual entre PPTX de referência e o resultado renderizado ou convertido para PDF.
- Golden e testes de acessibilidade dos recursos adicionais (semântica, TalkBack e contraste).
- Regressão: apresentações PDF/imagens existentes não podem ser afetadas.

### Validação

- Revisão da fidelidade visual com o dono do produto antes de prometer compatibilidade.
- Decisão documentada entre renderização direta, conversão para PDF ou não suporte.
- Validação manual dos recursos adicionais em dispositivo real.

### Entregáveis

- ADR de suporte a PPTX com escopo e limitações claras.
- Renderizador/conversor aprovado, se a POC for bem-sucedida.
- Recursos adicionais entregues (anotações, cronômetro avançado, múltiplos displays, histórico, acessibilidade).
- Testes de regressão e golden da fase.

---

# 4. Estratégia de gerenciamento de estado

Utilizar Riverpod para estado e injeção de dependências.

Providers previstos:

| Provider | Responsabilidade |
|---|---|
| deviceModeProvider | Modo HOST/DISPLAY e transferência de posse da sessão |
| connectionProvider | Estado da conexão |
| transportProvider | Transporte selecionado |
| pairingProvider | Segredo, TTL e autenticação do pareamento |
| presentationProvider | Apresentação selecionada |
| presentationEngineProvider | Sequência unificada de `SlideRef` e slide atual |
| presentationSessionProvider | Estado da sessão |
| mediaLibraryProvider | Biblioteca |
| transferProvider | Transferências e progresso |
| settingsProvider | Preferências |

O domínio não deverá depender do Riverpod. Use cases e entidades devem continuar testáveis sem Flutter.

---

# 5. Abstração dos transportes

O motor de apresentação não deve conhecer os detalhes de Wi-Fi, Bluetooth ou Relay.

Contrato conceitual:

```dart
abstract interface class PresentationTransport {
  Future<void> connect(ConnectionRequest request);

  Future<void> disconnect();

  Future<void> send(PresentationMessage message);

  Stream<PresentationMessage> get messages;

  Stream<ConnectionState> get connectionState;

  TransportCapabilities get capabilities;

  Future<void> dispose();
}
```

`ConnectionRequest` contém papel (HOST ou DISPLAY), endereço/endpoint, `sessionId` e `sessionToken`. `TransportCapabilities` informa se o transporte suporta transferência de arquivos e o tamanho máximo por mensagem, permitindo que o motor degrade gracefully em Bluetooth.

Implementações:

- WifiTransport
- HotspotTransport
- BluetoothTransport
- RelayTransport

Os comandos serão enviados pelo canal de mensagens. A transferência de arquivos terá contrato próprio, com eventos de progresso:

```dart
abstract interface class FileTransfer {
  Stream<TransferEvent> get events; // started, progress, complete, error

  Future<void> send(MediaAsset asset);

  Future<MediaAsset> receive(String transferId, String destinationPath);

  Future<void> cancel(String transferId);
}
```

Assim, o motor de apresentação continua ignorando detalhes de Wi-Fi, Bluetooth ou Relay, e a interface pode exibir fielmente os estados “Transferindo arquivos” e “Enviando apresentação 68%”.

---

# 6. Testes e qualidade

Esta seção define a **estratégia cross-cutting** de testes. Os casos específicos de cada fase estão nas seções “Testes”, “Validação” e “Entregáveis” do Capítulo 3.

### Testes unitários

- Entidades.
- Casos de uso.
- Protocolo.
- Serialização.
- Navegação de slides e intervalos de página de PDF.
- Gerenciamento de sessões.
- Regras de sincronização.
- Autenticação, TTL e rejeição de mensagens repetidas.
- Taxonomia de erros e mapa para os estados da interface.

### Testes de widget e golden

- Telas 01 a 12 e estados/modais das specs, com tolerância documentada para diferenças de plataforma.
- Navegação inferior, filtros da biblioteca e seleção múltipla.
- Tela de controle HOST com cronômetro, prévia e progresso.
- Tela de espera DISPLAY e reconexão.
- Cada spec relevante deverá ter um teste correspondente na tabela de rastreabilidade.

### Testes de integração

- Importação de arquivos.
- Persistência SQLite.
- Renderização PDF.
- Comunicação WebSocket.
- Transferência HTTP com SHA-256 e progresso.
- Cache e política LRU.
- Reconexão com reautenticação e `SYNC_STATE`.
- Foreground service com app minimizado e tela bloqueada.

### Testes em dispositivos reais

- Celular HOST + tablet DISPLAY.
- Aplicativo em primeiro plano.
- Aplicativo minimizado.
- Tela bloqueada.
- Wi-Fi interrompido.
- Mudança de rede.
- Hotspot.
- Bluetooth.
- Arquivos grandes.

### Metas iniciais de desempenho

| Indicador | Meta |
|---|---:|
| Comando local | Até 200 ms |
| Comando via Relay | Até 500 ms em condições adequadas |
| Reconexão local | Até 5 s |
| Integridade de arquivos | SHA-256 |
| Plataforma mínima | Android API 26 |

As metas são objetivos de engenharia a validar em dispositivos e redes reais, não garantias iniciais.

**Como medir:**

- “Comando local até 200 ms”: intervalo entre o toque no HOST e o frame correspondente renderizado no DISPLAY, medido em dispositivos reais com `sequence` e `timestamp` da mensagem.
- “Comando via Relay até 500 ms”: mesma medição com HOST e DISPLAY em redes distintas.
- “Reconexão local até 5 s”: intervalo entre a perda do link e a aplicação do `SYNC_STATE` com o último slide correto no DISPLAY.
- “Integridade SHA-256”: checksum calculado no import e validado após download no DISPLAY.

---

# 7. Ordem de execução recomendada

| Ordem | Entrega | Prioridade |
|---|---|---|
| 1 | Fundação Flutter + POCs bloqueantes (servidor em background, PDF, pareamento) | Alta |
| 2 | Biblioteca e arquivos | Alta |
| 3 | Motor de apresentação | Alta |
| 4 | Protocolo | Alta |
| 5 | Comunicação Wi-Fi | Alta |
| 6 | Robustez e reconexão | Alta |
| 7 | Hotspot | Média |
| 8 | Bluetooth Classic | Média |
| 9 | Relay Internet | Média |
| 10 | PowerPoint e recursos avançados | Posterior |

---

# 8. Definição de pronto do MVP

O MVP será considerado funcional quando:

1. O usuário puder instalar o aplicativo em dois dispositivos Android.
2. Um dispositivo puder operar como HOST e outro como DISPLAY.
3. O HOST puder importar imagens e PDFs.
4. O HOST puder criar uma apresentação com vários arquivos.
5. O DISPLAY puder conectar por QR Code na mesma rede, com token de sessão válido.
6. O DISPLAY puder baixar, validar por SHA-256 e armazenar os conteúdos.
7. O HOST puder avançar, retroceder e selecionar slides, além de pausar e retomar.
8. O DISPLAY acompanhar os comandos em tempo real.
9. A apresentação funcionar sem internet e com o HOST minimizado/tela bloqueada.
10. O sistema conseguir recuperar a sessão após uma interrupção temporária de conexão, reaplicando `SYNC_STATE`.
11. A navegação por grade, a prévia do próximo slide, o cronômetro e o indicador de progresso estiverem disponíveis conforme as specs.

---

# 9. Fora do MVP

O MVP original excluía os itens abaixo para evitar aumento prematuro de complexidade. Todos já foram **entregues além do MVP** nas Fases 6–9.8:

- Relay pela internet (Fase 8, com fallback e expiração).
- Bluetooth Classic (Fase 7, transporte autônomo ponto a ponto).
- Renderização PowerPoint (POC na Fase 9.2 e integração limitada na 9.3, PPTX→PDF via ADR 0007; produção ampliada pendente de decisão).
- Múltiplos displays simultâneos (Fase 9.8, Wi‑Fi/Hotspot).
- Navegação por grade, prévia do próximo slide, indicador de progresso, cronômetro e anotações.

Continuam fora do escopo: animações/transições de PowerPoint, cadastro e autenticação de usuários, assinaturas e pagamentos, e sincronização em nuvem da biblioteca.

---

# 10. Próximo marco

Fases 0–9.8 entregues. O próximo marco é a **validação de qualidade e a decisão de produto**, não mais uma nova fase de implementação:

1. Fechar as pendências de validação em dispositivos reais (PDF grande, apresentação longa, reconexão ≤ 5 s, Wi‑Fi “sem internet”, app minimizado/tela bloqueada).
2. Completar os testes golden das telas e estados críticos das specs.
3. Decidir a produção do suporte PPTX (ADR 0007) e o comportamento das specs 09 (controle HOST) e 12 (conexão perdida).
4. Opcional: negociação de capacidades em runtime e e2e de Hotspot/Bluetooth/Relay.

A demonstração principal já está validada: **HOST → QR Code → DISPLAY → apresentação sincronizada com navegação, pausa, retomada e reconexão**, coberta pelo e2e Wi‑Fi em `mobile/tool/e2e_wifi.py`.

## Pendências consolidadas

**Validação em dispositivo real**
- PDF grande e apresentação longa (memória e tempo de abertura).
- Interrupção de Wi‑Fi, troca de rede, app minimizado, tela bloqueada e reconexão ≤ 5 s.
- Android priorizando dados móveis em vez do Wi‑Fi “sem internet”.
- Fluxo de erro do Hotspot quando o tablet não alcança o HOST.
- Reordenação por arraste conferida manualmente.
- Leitura falada com TalkBack validada manualmente.

**Testes**
- Goldens restantes: pareamento (05 — QR efêmero), conexão perdida (12) e modais de excluir/transferir/encerrar/pausar.
- E2E dos transportes Hotspot, Bluetooth e Relay.

**Produto/decisão**
- Produção do PPTX (ADR 0007) e fidelidade aceitável.
- Comportamento das specs 09 (“Usar este dispositivo como controle HOST”) e 12 (“Conexão perdida”).

**Técnico (opcional)**
- Negociação de capacidades em runtime.
- URLs assinadas e storage S3/TTL no Relay.

---

# 11. Rastreabilidade das specs

| Spec | Tela/estado | Fase | Cobertura |
|---|---|---|---|
| 01 | Início | 4 | Widget/golden + navegação |
| 02 | Biblioteca | 1 | Widget/golden + filtros |
| 03 | Criar apresentação | 1 | Widget/golden + intervalo de páginas |
| 04 | Conectar dispositivo | 4/6/7/8 | Widget/golden + estados “em breve” |
| 05 | Pareamento QR Code | 3/4 | POC + teste de autenticação |
| 06 | Controle da apresentação | 4 | Widget/golden + cronômetro/prévia/progresso |
| 07 | Navegação por slides | 4 | Widget/golden + `SLIDE_GOTO` |
| 08 | Configurações | 4 | Widget/golden + preferências |
| 09 | Entrada DISPLAY | 4 | Widget/golden + troca de papel |
| 10 | Aguardando apresentação | 4 | Widget/golden + handshake |
| 11 / 11b | Exibição em tela cheia | 2/4 | Golden paisagem e retrato |
| 12 | Conexão perdida | 5 | Teste de integração de reconexão |
| AID • Fundamentos | Design system | 0 | Tema, tipografia, espaçamento |
| AID • Estados e feedback | Estados e fluxos | 3/4/5 | Mapa de eventos e erros |
| Modais e ações | Renomear, excluir, transferir, encerrar, pausar | 1/2/4 | Widget/golden + casos de uso |