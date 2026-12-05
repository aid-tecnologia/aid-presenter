# Arquitetura

## Visão geral

O aplicativo Flutter roda em dois papéis:

- **HOST (celular):** biblioteca, criação de apresentações, pareamento e controle.
- **DISPLAY (tablet):** recepção do conteúdo e exibição em tela cheia.

```text
lib/
├── app/            # bootstrap, app, router, shell responsivo
├── core/           # tema, constantes, erros, utilitários, widgets
├── domain/         # entidades, repositórios e casos de uso (sem Flutter)
├── data/           # implementação de repositórios e persistência
├── features/       # home, library, presentation, host, display, pairing, settings
├── infrastructure/ # transportes, mídia, storage e plataforma
└── shared/         # modelos e protocolo compartilhados
```

## Regras de dependência

- `domain` não depende de Flutter, Riverpod nem de pacotes de infraestrutura.
- `features` depende de `domain` e de providers; os comandos da sessão de exibição seguem o contrato `DisplayTransportSource`, enquanto download HTTP no Wi-Fi e transferência em blocos são integrações explícitas de infraestrutura.
- As telas de configuração podem selecionar as implementações de transporte pelos providers; após a conexão, os comandos seguem o mesmo contrato.
- `infrastructure` implementa interfaces definidas em `domain`/`shared`.
- Comandos e transferência de arquivos usam canais separados quando o transporte oferece essa capacidade.
- Preferências de Configurações são persistidas por `AppPreferencesRepository`; o DISPLAY pré-carrega o próximo arquivo sem alterar o protocolo.

## Decisões

As decisões técnicas estão em `docs/decisions/`.
