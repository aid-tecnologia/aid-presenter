# Evidências da Fase 6

## Resultados

- A tela de conexão (spec 04) exibe: estado “Wi-Fi local disponível”, opções Wi-Fi local e Hotspot disponíveis, e Bluetooth/Internet como “Em breve”. Evidência: `01-tela-conexao.png`.
- Ao tocar em Hotspot, uma folha apresenta as instruções manuais: ativar ponto de acesso no celular, conectar o tablet à rede do celular, voltar ao app e criar a sessão, ler o QR Code/informar os dados no tablet. Evidência: `02-instrucoes-hotspot.png`.
- `HotspotTransport` implementa `PresentationTransport` delegando ao `WifiHostSession`, que já descobre o IP local e o inclui no QR Code.
- `ConnectivityInfo` usa `connectivity_plus` e faixas típicas de hotspot para classificar a rede.
- Teste unitário do transporte passou; os 24 testes do projeto continuam passando.

## Validação em hotspot real

O hotspot foi ativado manualmente no Moto Z3 Play (192.168.43.35) e o tablet M8 4G conectou-se à rede (192.168.43.243). O HOST descobriu o IP e gerou o QR Code/dados de pareamento; o DISPLAY conectou, baixou o PDF via HTTP com SHA-256 e exibiu o slide 1/3. O botão **Próximo** no celular avançou o tablet para o slide 2/3. Evidências: `03-hotspot-host.png`, `04-hotspot-slide1.png` e `05-hotspot-slide2.png`.

Durante a validação, descobriu-se que o TTL do token da sessão estava igual ao do código (5 min) e o pareamento manual demorado fazia o HOST rejeitar o handshake como `SESSION_EXPIRED`. O token agora vale 8 horas, mantendo o código com validade curta. Também ajustamos a descoberta de IP para preferir `wlan0`, evitando devolver o IP da rede móvel.
