# ADR 0005 — Servidor local em segundo plano

- **Status:** Proposta — depende da POC com dispositivo real.
- **Contexto:** o HOST precisa continuar servindo comandos com o app minimizado ou com a tela bloqueada; otimizações do Android podem encerrar o processo.
- **Decisão:** foreground service com notificação desde a Fase 4, além de orientação sobre otimização de bateria. A POC da Fase 0 valida o tipo de serviço e o comportamento na versão atual do Android.
- **Consequências:** há custo de notificação persistente e permissões adicionais; sem isso, o MVP não atende aos critérios 9 e 10.
