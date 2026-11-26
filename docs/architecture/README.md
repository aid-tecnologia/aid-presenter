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
- `features` depende de `domain` e de providers; não conhece transportes.
- `infrastructure` implementa interfaces definidas em `domain`/`shared`.
- Comandos e transferência de arquivos usam canais separados.

## Decisões

As decisões técnicas estão em `docs/decisions/`.
