# Corre Maluco Osasco 🚕🔥

![Corre Maluco Osasco](capa-corre-maluco-osasco-thumbnail.jpg)

> **Jogue agora na Roblox (PC e Celular):** 👉 [https://www.roblox.com/games/117029930119873](https://www.roblox.com/games/117029930119873)

Um jogo arcade multiplayer estilo *Crazy Taxi* ambientado em **Osasco (SP)**, construído **100% em Roblox Luau nativo** (sem assets externos não licenciados, sem IDs aleatórios e sem depender de plugins), otimizado para rodar liso tanto em PC quanto em celular.

---

## Novidades da V4 (Branch `feat/novas-features`)

- **Arquitetura compartilhada (`OsascoConfig`):** catálogo único em `ReplicatedStorage` para veículos, skins, upgrades, pontos de Osasco, desafios, grade de vias e HUD responsiva (sem código duplicado).
- **Segurança, Anti-Exploit e DataStore Blindado:**
  - `DataStore` com `UpdateAsync`, flag `profileLoaded` (nunca sobrescreve save real em caso de falha de leitura), autosave periódico de 90s e proteção contra `queue spam` no fechamento.
  - **Rate limits no servidor** em todos os RemoteEvents (`Garagem`, `Carro`), proteção anti-teleporte e exigência de motorista sentado no próprio veículo em corridas, Dogões e Corrida Relâmpago.
  - **Desafios e recordes persistentes** (corrigido exploit que pagava o desafio inicial em todo rejoin).
- **5 Veículos + 8 Skins + Upgrades por Veículo (Oficina):**
  - Veículos: **Táxi Clássico**, **Moto Dogão Express**, **Esportivo Autonomistas**, **4x4 Ponte Metálica** e **Ônibus de Osasco**.
  - Skins: as **6 clássicas preservadas** + **Rei do Dogão** e **Fugitivo de Osasco** (desbloqueáveis por desafio ou compráveis).
  - Upgrades salvos por veículo (Níveis 0 a 3): **Motor**, **Turbo Drift** e **Pneus & Freio**.
- **Direção Next-Level + Controles Mobile de Verdade:**
  - Raycast alinhado ao eixo do veículo (melhor aderência nas rampas da Ponte Metálica), curva sensível à velocidade, **barra visual de carga do Turbo de Drift**, **FOV proporcional à velocidade real de cada veículo**, **micro-shake suave de câmera** em impactos/turbo/saltos e **impulso real de salto nas rampas** (rampa do Parque corrigida!).
  - Cluster ergonômico de botões touch grandes no celular (`DRIFT`, `FREIO`, `BUZINA`, `RESET`).
- **Loop de Táxi Variado & Perseguição Justa:**
  - 3 tipos de corrida: **Normal**, **💎 VIP (1.6x + gorjeta em dobro)** e **🌭 Entrega Expressa de Dogão (+R$ 15 quentinho)**.
  - 5 radares (**Radar da Ponte Metálica** agora respeita altura `Y`!) e **Viatura da Patrulha com IA de vias** (evita atravessar prédios/rio), escalonamento justo por veículo e anti-farm.
  - Eventos globais alternados: **Hora do Rush** (2x Dogão/Salto e +50% em corridas de táxi) e **Corrida Relâmpago** (ponto dourado disputado entre os 3 primeiros).
- **Performance & Seletor de Qualidade Gráfica:**
  - **27 pedestres renderizados localmente no cliente** (zero tráfego de rede) e corredor do Calçadão corrigido (livre das barracas e colunas em Y).
  - **Trânsito otimizado** a 20 Hz sem *ghosting* entre veículos da mesma faixa.
  - Botão **⚙️ GRÁFICO: ALTO / MÉDIO / BAIXO** para rodar bonito em PC bom e suave em celular/PC fraco.

---

## Scripts do Projeto (16 arquivos Luau)

| Pasta no Roblox Studio | Arquivo | Tipo | Descrição |
| :--- | :--- | :--- | :--- |
| `ReplicatedStorage` | `OsascoConfig.lua` | `ModuleScript` | Catálogo único (5 veículos, 8 skins, 3 upgrades, 14 pontos, 8 desafios, grade de vias e HUD responsiva). |
| `ServerScriptService` | `MapaLimpoServer.lua` | `Script` | Mapa 2x de Osasco, iluminação pôr do sol, Ponte Metálica, Calçadão em Y, trem CPTM e luzes marcadas. |
| `ServerScriptService` | `PrediosServer.lua` | `Script` | 103 prédios e lojas nos quarteirões + Prefeitura + Shopping de Osasco. |
| `ServerScriptService` | `CarroServer.lua` | `Script` | 5 veículos multiplayer, baias dinâmicas livres/ocupadas, `Summon` seguro com raycast, rate limits e specs ao vivo. |
| `ServerScriptService` | `GaragemServer.lua` | `Script` | Loja de veículos/skins/upgrades, `leaderstats` único, DataStore blindado (`UpdateAsync`) e APIs internas de progresso. |
| `ServerScriptService` | `TaxiServer.lua` | `Script` | Loop de corridas (Normal, VIP, Dogão), bônus Hora do Rush, exigência de carro e anti-teleporte. |
| `ServerScriptService` | `TransitoServer.lua` | `Script` | 20 carros e ônibus circulando nas avenidas sem *ghosting* entre veículos e a 20 Hz. |
| `ServerScriptService` | `PedestresServer.lua` | `Script` | Sinalizador de modo cliente (pedestres migrados para `AmbienteClient` para economizar rede). |
| `ServerScriptService` | `EventosOsascoServer.lua` | `Script` | 16 Dogões Dourados, 4 Rampas com impulso real, 8 desafios persistentes, Hora do Rush e Corrida Relâmpago. |
| `ServerScriptService` | `PerseguicaoServer.lua` | `Script` | 5 radares (com altura `Y` na Ponte), 1–3 estrelas e patrulha com IA de vias. |
| `StarterPlayerScripts` | `CarroClient.lua` | `LocalScript` | Física arcade, barra de turbo, FOV dinâmico, shake de câmera, salto em rampa e botões mobile. |
| `StarterPlayerScripts` | `TaxiClient.lua` | `LocalScript` | Seta 3D Crazy Taxi, marcadores privados, badges VIP/Dogão, HUD limpa e Minimapa. |
| `StarterPlayerScripts` | `GaragemClient.lua` | `LocalScript` | Garagem com 3 abas: **VEÍCULOS (5)**, **SKINS (8)** e **UPGRADES**. |
| `StarterPlayerScripts` | `EventosOsascoClient.lua` | `LocalScript` | Painel rolável de 8 desafios persistentes, **Meus Recordes**, banners e pill de evento global. |
| `StarterPlayerScripts` | `PerseguicaoClient.lua` | `LocalScript` | Flash em tela cheia (`IgnoreGuiInset`), barra de estrelas e toasts sem colisão. |
| `StarterPlayerScripts` | `AmbienteClient.lua` | `LocalScript` | 27 pedestres locais (zero rede) + seletor **⚙️ GRÁFICO: ALTO / MÉDIO / BAIXO**. |

---

## Controles (PC e Celular)

| Ação | PC | Celular / Touch |
| :--- | :--- | :--- |
| **Entrar / Chamar Carro** | **E** (perto) ou **T** (chamar de qualquer lugar) | Botão **Dirigir** ou **CHAMAR MEU CARRO** |
| **Dirigir** | **W A S D** ou setas | Joystick virtual |
| **Frear** | **Espaço** | Botão **FREIO** |
| **Drift (+ Turbo)** | Segurar **Shift** na curva | Botão **DRIFT** |
| **Buzina / Reset** | **H** / **R** | Botões **BUZINA** / **RESET** |
| **Garagem / Desafios / Gráfico** | Botões na lateral direita | Toque nos botões |

---

## Nota Honesta sobre Gráficos (Luau Nativo vs Assets Externos)

Tudo neste repositório usa **100% Parts e materiais nativos do Roblox** para rodar leve, sem dependências e sem direitos autorais externos. Para ir ainda além rumo a um visual realista (estilo *Need for Speed*), o próximo salto fora de código é importar `MeshParts` customizados para os veículos, texturas **PBR** próprias (`SurfaceAppearance`) e áudios licenciados de motor, drift e buzina.
