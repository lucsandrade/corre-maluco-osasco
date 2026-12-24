# Corre Maluco Osasco 🚕🔥

![Corre Maluco Osasco](capa-corre-maluco-osasco-thumbnail.jpg)

> **Jogue agora na Roblox (PC e Celular):** 👉 [https://www.roblox.com/games/117029930119873](https://www.roblox.com/games/117029930119873)

Um jogo arcade multiplayer estilo *Crazy Taxi* ambientado em **Osasco (SP)**, construído **100% em Roblox Luau nativo** (sem assets externos, sem IDs de imagem, sem MeshParts e sem depender de plugins), otimizado para rodar liso em PC com Vega 7 e celular simples.

---

## O que tem no jogo (V2.1)

- **Mapa 2x de Osasco (~2800 × 1500 studs):** Km 18, Estação Comandante Sampaio, Av. dos Autonomistas arborizada com faixa exclusiva de ônibus e semáforos, Calçadão (Rua Antônio Agu) com carrinhos de Dogão e pombos, Estação Osasco (Linhas 8 & 9) com trem da CPTM em movimento, Rodoviária, Prefeitura, Parque/Borboletário, Shopping de Osasco, Rio Tietê e a icônica **Ponte Metálica amarela**.
- **103 construções estilizadas** com letreiros em português, vitrines, toldos, sacadas, caixas d'água e ar-condicionado.
- **Direção Arcade (PC + Celular):** aceleração equilibrada, ré, freio, **drift no `Shift` com fumaça e turbo ao soltar**, **FOV dinâmico de velocidade**, faróis com `SpotLight` real, buzina cômica (`H`), reset (`R`), botão **Chamar Táxi (`T`)** e anti-capotamento suave.
- **Loop Completo Multiplayer de Corridas:** 14 pontos reais de Osasco, **Seta 3D gigante estilo Crazy Taxi** flutuando acima do carro, **Minimapa de Osasco ao vivo**, marcadores privados por jogador, **Combo até x5 (+60% bônus)**, gorjeta por rapidez, avaliação em estrelas e `leaderstats`.
- **Garagem com 6 Skins de Osasco + DataStore:** Táxi Clássico, Dogão Turbo, Ponte Metálica Gold ✨, Expresso Autonomistas ✨, Açaí do Km 18 ✨ e Lenda de Osasco VIP ✨ — com salvamento automático de dinheiro, corridas e skins.
- **Atividades Extras:** 16 **Dogões Dourados** coletáveis, 4 **Rampas de Salto Maluco**, 4 **Desafios de Osasco** e evento global **Hora do Rush (2x R$)**.
- **Cidade Viva:** 20 veículos de trânsito (carros + ônibus municipais de Osasco na faixa exclusiva) e 27 pedestres caminhando pelas calçadas e pelo Calçadão.

---

## Scripts do Projeto (12 arquivos Luau)

| Pasta no Roblox Studio | Arquivo | Tipo | Descrição |
| :--- | :--- | :--- | :--- |
| `ServerScriptService` | `MapaLimpoServer.lua` | `Script` | Mapa 2x de Osasco, iluminação pôr do sol (`Bloom`, `SunRays`, `ColorCorrection`, `Clouds`), trem animado e Ponte Metálica. |
| `ServerScriptService` | `PrediosServer.lua` | `Script` | 103 prédios e lojas nos quarteirões + Prefeitura + Shopping de Osasco. |
| `ServerScriptService` | `CarroServer.lua` | `Script` | Carro pessoal por jogador (até 16 baias no Km 18), proteção de dono, `SpotLight`, fumaça de drift, buzina e reset. |
| `ServerScriptService` | `GaragemServer.lua` | `Script` | 6 skins aplicáveis ao vivo no carro + salvamento persistente em `DataStoreService`. |
| `ServerScriptService` | `TaxiServer.lua` | `Script` | Missões em 14 pontos de Osasco, cronômetro, pagamento, gorjeta, estrelas e combos. |
| `ServerScriptService` | `TransitoServer.lua` | `Script` | 20 carros e ônibus circulando nos dois sentidos da Autonomistas e avenidas paralelas. |
| `ServerScriptService` | `PedestresServer.lua` | `Script` | 27 pedestres nas calçadas, Calçadão, Largo da Estação/Rodoviária e Parque. |
| `ServerScriptService` | `EventosOsascoServer.lua` | `Script` | 16 Dogões Dourados, 4 Rampas de Salto, 4 Desafios e evento Hora do Rush 2x. |
| `StarterPlayerScripts` | `CarroClient.lua` | `LocalScript` | Física arcade responsiva (PC/celular), FOV dinâmico, drift/turbo e controles touch. |
| `StarterPlayerScripts` | `TaxiClient.lua` | `LocalScript` | Seta 3D Crazy Taxi, marcadores privados multiplayer, HUD minimalista e Minimapa de Osasco. |
| `StarterPlayerScripts` | `GaragemClient.lua` | `LocalScript` | Interface da Garagem de Skins (`🎨 SKINS`). |
| `StarterPlayerScripts` | `EventosOsascoClient.lua` | `LocalScript` | Painel de Desafios (`🏆 DESAFIOS`) e banners de conquista / Hora do Rush. |

---

## Controles (PC e Celular)

| Ação | PC | Celular / Touch |
| :--- | :--- | :--- |
| **Entrar / Chamar Táxi** | **E** (perto) ou **T** (chamar de qualquer lugar) | Botão **Dirigir** ou **CHAMAR TÁXI** |
| **Dirigir** | **W A S D** ou setas | Joystick virtual |
| **Frear** | **Espaço** | Soltar / ré no joystick |
| **Drift (+ Turbo)** | Segurar **Shift** na curva | Botão **DRIFT** |
| **Buzina** | **H** | Botão **BUZINA** |
| **Resetar carro** | **R** | Botão **RESET** |
| **Skins / Desafios** | Botões **🎨 SKINS** e **🏆 DESAFIOS** | Toque nos botões |
