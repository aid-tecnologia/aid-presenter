# ADR 0005 — Servidor local em segundo plano

- **Status:** Aceita em Android 9/10 (API 28/29) após POC com dispositivo real; revisar restrições de API 34+.
- **Contexto:** o HOST precisa continuar servindo comandos com o app minimizado ou com a tela bloqueada; otimizações do Android podem encerrar o processo.
- **Decisão:** foreground service com notificação desde a Fase 4, além de orientação sobre otimização de bateria. A POC da Fase 0 valida o tipo de serviço e o comportamento na versão atual do Android.
- **Consequências:** há custo de notificação persistente e permissões adicionais; sem isso, o MVP não atende aos critérios 9 e 10.
