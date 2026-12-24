# Prompt Antigravity — Corre Maluco Osasco

Você é um desenvolvedor sênior de Roblox Luau e game designer. Quero que você construa, nesta pasta, o projeto completo de um jogo Roblox chamado **Corre Maluco Osasco**: um Crazy Taxi arcade ambientado em Osasco, fácil de entender em 5 segundos, divertido no PC e no celular, feito para divulgar com vídeos curtos e jogar com a família.

## Pilares do jogo
1. Pegar passageiro, seguir a seta, entregar antes do tempo acabar.
2. Dirigir rápido e divertido: aceleração forte, drift fácil, bater sem capotar toda hora.
3. Osasco reconhecível: Km 18, Avenida dos Autonomistas, Centro, Calçadão, Estação Osasco, rodoviária, trem, Rio Tietê e Ponte Metálica amarela sobre a Autonomistas.
4. Visual estilizado e limpo, não realista. Nada de mapa confuso ou prédio no meio da rua.
5. Partidas curtas, recompensa clara e vontade de fazer “só mais uma corrida”.

## Estado atual
Já existe um Baseplate novo no Roblox Studio com um script MapaLimpoServer funcionando. Use exatamente estas coordenadas como fonte única da verdade:
- Autonomistas horizontal em z = 60, largura 48.
- Ruas horizontais em z = -190, -70 e 190, largura 30.
- Ruas verticais em x = -560, -420, -280, -140, 0, 140, 280, 420 e 560, largura 30.
- Centros dos quarteirões em x = -490, -350, -210, -70, 70, 210, 350 e 490.
- Centros dos quarteirões em z = -130, -5, 125 e 255.
- Base de cada quarteirão: 104 x 82 studs.
- Spawn em (-420, 1.2, 125), no Km 18.
- Ponte Metálica em x = 490 sobre a Autonomistas.
- Estação perto de (350, -245), rodoviária perto de (500, -150), trem em z = -292, rio em z = -365.

## O que você deve gerar
Crie arquivos separados, um por sistema, prontos para colar no Roblox Studio:
1. `MapaLimpoServer.lua` — mapa, ruas, calçadas, faixas, rio, trem, estação, rodoviária, Calçadão, Ponte Metálica e placas.
2. `PrediosServer.lua` — prédios e lojas dentro dos quarteirões, sem invadir rua ou calçada, com letreiros em português, vitrines, janelas, toldos presos nas fachadas, sacadas e ar-condicionado.
3. `CarroServer.lua` — carro arcade dirigível no Km 18, com VehicleSeat, aceleração, ré, freio, drift com Shift, buzina com H, reset do carro com R e anti-capotamento suave.
4. `TransitoServer.lua` — carros e ônibus andando pela Autonomistas nos dois sentidos, sem atravessar quarteirão.
5. `PedestresServer.lua` — pedestres andando só pelas calçadas e pelo Calçadão, sem atravessar prédios.
6. `TaxiServer.lua` — loop completo: passageiro esperando com marcador, destino com marcador, seta na tela, distância, cronômetro, pagamento, gorjeta por rapidez, avaliação em estrelas, frases engraçadas do passageiro, dinheiro e corridas no leaderstats.
7. `README.md` — ordem de instalação no Studio, onde colar cada script, como testar cada etapa e lista de controles.

## Regras obrigatórias
- Somente Roblox Luau nativo. Sem assets externos, sem IDs de imagem, sem MeshParts, sem pacotes e sem depender de plugins.
- Não alterar Lighting.Technology por script.
- Cada script deve apagar sua própria Folder anterior antes de criar objetos, para poder apertar Play várias vezes sem duplicar a cidade.
- Parts decorativas com Anchored = true e CanCollide = false, salvo colisão necessária e justificada.
- Performance importa: o jogo precisa rodar num PC com Vega 7 e num celular simples. Reutilize funções, evite milhares de Parts e não use loop infinito sem task.wait.
- Nenhum prédio, árvore, poste ou placa pode ficar no meio da rua.
- Não usar a marca Uber no nome, textos ou visual. O conceito é motorista de aplicativo/táxi maluco, sem copiar marca.
- Textos do jogo em português brasileiro, curtos e engraçados.
- Cada arquivo Lua deve terminar com um print único de confirmação, por exemplo: print("Corre Maluco: predios prontos").

## Forma de trabalho
Não despeje tudo de uma vez sem testar. Trabalhe em etapas nesta ordem: mapa, prédios, carro, táxi, trânsito, pedestres e polimento. Ao terminar cada etapa, diga:
1. quais arquivos criou ou alterou;
2. onde colar no Roblox Studio;
3. como testar em menos de 1 minuto;
4. qual é o próximo passo.

Comece agora pela Etapa 1 e Etapa 2 juntas apenas se o mapa atual for preservado. Se encontrar conflito de coordenada, pare e explique o conflito em vez de inventar outra posição.
