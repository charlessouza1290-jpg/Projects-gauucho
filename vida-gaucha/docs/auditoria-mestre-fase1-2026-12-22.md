# Vida Gaúcha — Auditoria Mestre, Fase 1 (Diagnóstico)
Data: 2026-12-22 21:35 -03 · Hardware-alvo: Ryzen 3 3200G, 16 GB, RX 550 4 GB, HD, Windows

## Reconciliação obrigatória (o prompt x o que existe de verdade)
O prompt mestre descreve um estado anterior. Decisões posteriores do próprio usuário mudaram o mapa, e seguir o prompt "à risca" sem reconciliar destruiria trabalho — exatamente o que ele proíbe.

| Prompt diz | Realidade verificada no workspace | Decisão (melhor caminho) |
|---|---|---|
| Projeto A: jogo com proposta Roblox | **Não existe codebase Roblox**: nenhum `.rbxl/.rbxlx`, Rojo ou `.luau`. Existem só as 8 skills `roblox-*` entre as 83 instaladas. | Preservar como projeto futuro separado. Nada a auditar/alterar até existir arquivo do usuário. Não inventar projeto, não misturar com Vida Gaúcha. |
| Projeto B: GravataChaos JS/Three r186/NW.js, HTML ~1,92 MB | Existe e confere: `hidden_files/pacote-pc/app/index.html` = 1,93 MB, com `qaSleep/qaKey/qaHold/qaWaitFor/qaTeleport/qaEnsurePlayable/GravataChaos.qa`, InstancedMesh, mergeGeometries, frustum, LOD. Pacote NW total ~412 MB (nw.dll 231 MB). | **Legado preservado e congelado** como referência de sistemas/QA. Não é mais o caminho principal: o usuário ordenou Godot PC ("baixa o godot, faz a v2") e depois separar PC x Navegador oficialmente (21:21). |
| Dois projetos | Hoje são **três frentes nomeadas**: Vida Gaúcha PC (Godot 4.3, principal), Vida Gaúcha Navegador (Three.js, separado), GravataChaos legado (web antigo + NW). | Sempre nomear qual build. Uma frente por vez; nunca alterar duas simultaneamente. |

## Inventário medido (não estimado)
- **PC Godot**: projeto 7,13 MB, 340 arquivos; `main.gd` monolito de 6.122 linhas / 272 KB; 31 GLB, 30 OGG. `project.godot`: Compatibility, viewport 1280x720, `max_fps=30`, MSAA 0 — **mas sombra direcional 2048**, acima do teto do prompt (512 equilibrado / 1024 visual). Última entregue: v3.9 (zip 31 MB); v4.0 em andamento em outra frente — não tocar no `main.gd` em paralelo.
- **Navegador Three**: `index.html` 5,64 MB (assets embutidos em base64: 28 GLB, sons, OSM — decisão correta pra origem opaca do webview, que quebrava `new Request` relativo). InstancedMesh/merge/frustum/LOD presentes. Draw calls medidos em probe: 72–179 (não 1.300 — esse número era da cidade antiga). Causa raiz do "nenhum anda" já corrigida: `navigator.getGamepads()` sem proteção lançava exceção antes do deslocamento e o isolamento congelava Charles/Rafaela; QA interno 23/23 com teclas reais. **Pendente: confirmação do usuário na RX 550.**
- **Legado GravataChaos web**: `index.html` 1,98 MB; draw calls medidos 417–453 jogando (após chunks/fusão), QA 17–18/20 com falhas conhecidas registradas. Congelado.
- **83 skills**: instaladas em `~/workspace/.agents/skills` (contagem conferida: 83), com `router` como porta de entrada obrigatória.

## Diagnóstico por sistema (causa, não sintoma)
1. **Travamento ≠ HUD viva**: já provado duas vezes (loop congelado com HUD respondendo; exceção de gamepad congelando só o andar). Regra permanente: QA tem que medir deslocamento real com tecla real, nunca só função chamada em probe.
2. **Performance**: o gargalo histórico (1.300 draws, boot síncrono, sombra+MSAA+pixelRatio altos, watchdog com dt clampado que nunca enxergava o travamento) já foi atacado nas duas frentes. Restam: sombra 2048 no Godot, presets de qualidade formais (Econômico/Equilibrado/Visual) com medição de frame time e adaptação sem oscilação (histerese), e orçamento de draws por setor com alarme no QA.
3. **Arquitetura**: monolitos dos dois lados (`main.gd` 6.122 linhas; HTML único). Não reescrever: extrair módulos só quando uma fase tocar aquele sistema, com backup e reteste no mesmo ponto. HTML único é requisito do webview, não defeito.
4. **Save**: verificar versionamento/migração e escrita atômica (skill `save-systems`) antes de expandir sistemas que gravam estado.
5. **Erros escondidos**: isolamento por sistema existe, mas sistema central (andar/câmera/controle) nunca pode entrar em backoff silencioso — já corrigido no navegador; aplicar o mesmo princípio e log com origem no Godot.

## Skills aplicadas (das 83, só as que resolvem problema real)
`router` (sempre primeiro) · `performance-optimization` (orçamento 33,3 ms, medir→corrigir o maior custo→medir) · `threejs-scene-setup/materials-lighting/gltf-loading` (navegador, respeitando a versão instalada) · `godot-3d-essentials/godot-export/godot-gdscript-headless-testing` (PC; atenção: skills miram Godot 4.8, projeto é 4.3 — adaptar API) · `web-game-playtest` (tecla real, antes→input→depois) · `save-systems` · `game-ai` (FSM pedestre/polícia) · `procedural-gen` (seed determinística por setor) · `camera-systems/game-feel/input-systems` · `roblox-*` só quando o Projeto A existir. Unity/Unreal/Bevy/etc.: não usar — sem projeto, seria desperdício.

## Plano por fases (ordem do prompt, estado real)
- **Fase 1 Diagnóstico**: esta auditoria. ✅
- **Fase 2 Estabilidade**: navegador — reparo entregue, aguarda playtest RX 550; PC — v4.0 em curso na frente AAA com gate visual+sistemas. Critério de saída: usuário anda com os dois personagens nas duas builds.
- **Fase 3 Performance**: presets Eco 720p/sem sombra/60–80 m, Equilibrado 900p/sombra 512/90–110 m, Visual 1080p/sombra 1024/~120 m; corrigir sombra 2048; frame time + draws no chip/QA; adaptação com histerese.
- **Fase 4 Compatibilidade**: já resolvida por desenho (Godot desktop + Three navegador separados, sem NW.js novo). Manter base de design/lore comum, código separado.
- **Fase 5 Visual**: um sistema por vez, print antes/depois no mesmo ponto, gate "perfeito no escopo".
- **Fase 6 Gameplay**: só sobre núcleo estável confirmado pelo usuário.
- **Fase 7 QA**: build da manhã com ≥150 testes reais granulares (já agendada 2026-12-23 ~10:30).
- **Fase 8 Distribuição**: zip portátil + LEIA-ME leigo + créditos, sempre.

## Proteção
Hashes SHA-256 dos fontes-chave e da v3.9 registrados em `hidden_files/auditoria-mestre-2026-12-22/manifesto-sha256.txt`. Backups `main-v*-backup.gd` e zips de cada versão já existem; nenhum original foi alterado nesta fase.
