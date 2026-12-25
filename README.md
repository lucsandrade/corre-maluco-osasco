# Corre Maluco Osasco 🚕🔥

![Corre Maluco Osasco](capa-corre-maluco-osasco-thumbnail.jpg)

> **Jogue agora na Roblox (PC e Celular):** 👉 [https://www.roblox.com/games/117029930119873](https://www.roblox.com/games/117029930119873)

Um jogo arcade multiplayer estilo *Crazy Taxi* ambientado em **Osasco (SP)**, construído em **Roblox Luau nativo** + **assets gratuitos verificados da Creator Store** (10 áudios, Sunset Skybox, árvores 3D Low-Poly e textura seamless de asfalto), otimizado para PC e celular.

---

## Novidades da V4.1 (Branch `feat/novas-features`)

### Correções do Teste Real (`Correcoes.md`)
- **Chamar Táxi (`T`) corrigido:** busca 8 direções livres ignorando peças não-colidíveis e traz o carro direto até você (com feedback visual `"🚕 Carro chegou!"`), nunca mais jogando de volta pro Km 18.
- **Fim da queda do mapa e da grama piscando:** muretas visíveis + barreiras físicas invisíveis nas 4 bordas, guarda anti-queda automática no servidor e camadas separadas entre `Chao`, `RioTiete`, `MargemRio` e `LinhaTrem` (zero *Z-fighting*).
- **Física e colisões padronizadas:** todas as placas, pórticos, postes, semáforos, árvores e barracas são 100% atravessáveis (`CanCollide = false, CanQuery = false, CanTouch = false`); apenas chão, prédios, Ponte Metálica, rampas, muretas e barreiras são sólidos, com `Elasticity = 0`.
- **Polícia justa (SEM radares!) + Colisão Real + Cadeia (1º DP):**
  - **5 radares removidos.** Agora a polícia só age em infrações reais: **3 batidas fortes no trânsito** em 18s (com avisos 1/3 e 2/3), **invadir o Calçadão de carro** (> 2.5s) ou **buzinar 2x provocando o 1º DP**.
  - **Viaturas com `CanCollide = true`** e distância mínima (não atravessam mais o seu carro).
  - **1º DP • Delegacia de Osasco** com cela gradeada sólida, multas maiores (`-R$ 40 / -R$ 80 / -R$ 130`), pena na cela (`12s / 15s / 18s`) e botão **`💸 PAGAR FIANÇA (R$ 60)`**.
- **GPS com aviso antecipado de curva:** avisa antes do cruzamento (ex: `➡ DIREITA EM 45m`, `⬅ ESQUERDA EM 30m`, `🎯 CHEGANDO!`) usando a grade real de ruas de Osasco.
- **Novo UID de Dinheiro:** cartão **`💵 R$`** em destaque acima do botão `GARAGEM` + **pop-up flutuante animado (`+R$ 65` / `-R$ 40`)**.
- **Áudio completo + Rádio Arcade:** motor dinâmico por veículo, drift skid, buzina 3D (todos ouvem!), turbo, impacto, sirene, caixa registradora, moeda e música com botão **`🔊 SOM+RÁDIO / 🔈 SÓ EFEITOS / 🔇 MUDO`**.
- **Mais desafios e atividades no mapa:** **12 desafios persistentes** (incluindo *Rei do Drift*, *Motorista VIP*, *Caçador de Anéis* e *Pé na Tábua*), **6 Rampas de Salto** (alinhadas!), **8 Anéis/Portais de Turbo** e **2 Zonas de Drift Bonus** (Prefeitura e Shopping).

### Assets Gratuitos Integrados (Creator Store)
- **Áudios (`ReplicatedStorage/OsascoAudio`):** `MotorLoop` (`80317022777602`), `DriftSkid` (`9120399077`), `Buzina` (`127513531122725`), `TurboBoost` (`94512269839771`), `Impacto` (`129190394997533`), `SirenePatrulha` (`9117810961`), `FlashRadar` (`17208312548`), `DinheiroCash` (`1319346243`), `MoedaPickup` (`93529351909119`), `RadioOsasco` (`9047766540`).
- **Visuais (`Lighting` e `ServerStorage/OsascoAssets`):** Sunset Skybox (`5186800496`), árvores Low-Poly Oak (`8556375773`) e Palm (`8556183988`) sanitizadas, e textura seamless de asfalto (`15297542981`).

---

## Scripts do Projeto (16 arquivos Luau)

| Pasta no Roblox Studio | Arquivo | Tipo | Descrição |
| :--- | :--- | :--- | :--- |
| `ReplicatedStorage` | `OsascoConfig.lua` | `ModuleScript` | Catálogo único (5 veículos, 8 skins, 3 upgrades, 14 pontos, 12 desafios, limites, Delegacia, áudio, textura e HUD). |
| `ServerScriptService` | `MapaLimpoServer.lua` | `Script` | Mapa 2x de Osasco, barreiras físicas, zero *Z-fighting*, **1º DP (Delegacia & Cela)**, árvores 3D, textura de asfalto, Ponte Metálica e Calçadão em Y. |
| `ServerScriptService` | `PrediosServer.lua` | `Script` | 101 prédios e lojas nos quarteirões + Prefeitura + Shopping de Osasco. |
| `ServerScriptService` | `CarroServer.lua` | `Script` | 5 veículos, `Summon (T)` em 8 direções, buzina 3D, física `Elasticity = 0`, guarda anti-queda e `CorreMalucoParkAtJail`. |
| `ServerScriptService` | `GaragemServer.lua` | `Script` | 5 veículos, 8 skins, upgrades (0–3), DataStore blindado (`UpdateAsync`) e recordes persistentes. |
| `ServerScriptService` | `TaxiServer.lua` | `Script` | Corridas Normal, VIP (1.6x) e Entrega Expressa de Dogão (+R$ 15), com anti-teleporte. |
| `ServerScriptService` | `TransitoServer.lua` | `Script` | 20 carros e ônibus a 20 Hz sem *ghosting* entre veículos. |
| `ServerScriptService` | `PedestresServer.lua` | `Script` | Sinalizador de modo cliente (zero tráfego de rede). |
| `ServerScriptService` | `EventosOsascoServer.lua` | `Script` | 16 Dogões Dourados, 6 Rampas, 8 Anéis de Turbo, 2 Zonas de Drift, 12 desafios, Hora do Rush e Corrida Relâmpago. |
| `ServerScriptService` | `PerseguicaoServer.lua` | `Script` | Polícia justa (sem radares!), colisão real, prisão na Cadeia do 1º DP, multas maiores e Fiança. |
| `StarterPlayerScripts` | `CarroClient.lua` | `LocalScript` | Direção arcade, áudio de motor/drift/turbo/impacto, barra de turbo, FOV dinâmico, shake e controles mobile. |
| `StarterPlayerScripts` | `TaxiClient.lua` | `LocalScript` | Seta 3D, **GPS antecipado de curvas**, **novo UID de Dinheiro animado** e Minimapa. |
| `StarterPlayerScripts` | `GaragemClient.lua` | `LocalScript` | Garagem com 3 abas: **VEÍCULOS (5)**, **SKINS (8)** e **UPGRADES**. |
| `StarterPlayerScripts` | `EventosOsascoClient.lua` | `LocalScript` | Painel rolável de **12 desafios**, **Meus Recordes**, banners e eventos globais. |
| `StarterPlayerScripts` | `PerseguicaoClient.lua` | `LocalScript` | Estrelas, sirene, toasts e **Painel da Cadeia com botão de Fiança**. |
| `StarterPlayerScripts` | `AmbienteClient.lua` | `LocalScript` | 27 pedestres locais + **Qualidade (Baixo/Médio/Alto)** + **Rádio/Som (Som+Rádio/Só Efeitos/Mudo)**. |
