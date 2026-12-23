# Vida Gaúcha — estudos three.js para protótipo web leve

Data: 2026-12-22. Escopo: protótipo web leve em three.js, open-world, terceira pessoa,
para rodar no Chrome numa RX 550 4GB / Ryzen 3 3200G / 16GB. Cidade: Gravataí
(Barnabé/Rua Esperança → Av. Dorival Cândido → Centro/Parque dos Anjos), Charlie jogável.

> Regra de licença: nenhum código de tutorial/repo foi copiado aqui. Só conceito/técnica,
> com implementação própria. Repos citados como referência visual/conceitual (InfiniTown,
> CyberCity, Rogue Engine) NÃO devem ter código/assets importados sem verificar licença.
> three.js em si é MIT; addons oficiais (GLTFLoader, SkeletonUtils, PointerLockControls)
> podem ser usados via import, mantendo o aviso da lib.

## Decisão de arquitetura recomendada (resumo executivo)

1. **Sem motor de física pesado no v1 web.** Controller cinemático próprio: cápsula
   lógica (raio ~0,35m, altura ~1,75m), colisão contra AABBs/cilindros dos setores
   ativos, gravidade simples, autostep de calçada (0,15–0,35m), snap ao chão.
   Rapier (WASM) só se/quando veículos/ragdoll exigirem — ele resolve slope/step/slide
   pronto, mas custa download, init e depuração no Chrome fraco.
2. **Cidade por setores nomeados, não chunks infinitos.** Gravataí é finita e precisa
   ser reconhecível: setores = Barnabé, Dorival (trechos), Centro, Parque dos Anjos,
   Morada do Vale, Parque Olinda. Streaming = ativar/desativar setor por distância +
   pré-carregar o vizinho na direção do movimento. Dentro do setor, instancing/merge.
3. **Orçamento duro de performance** (ver §6): ≤150 draw calls visíveis, pixelRatio ≤1,5
   (ideal 1,25 na RX 550 em 1080p), 1 sombra direcional 1024, fog para esconder pop-in,
   materiais Lambert/Standard sem excesso, zero alocação por frame.
4. **Charlie = 1 GLB com clips in-place** (idle/walk/run/jump/fall) + AnimationMixer +
   máquina de estados com crossfade. NPCs = clones via SkeletonUtils.clone, poucos
   mixers ativos por distância (longe: sem update ou update a 10Hz).
5. **QA antes de entregar:** o histórico do projeto é build que passa em probe interno
   e congela no PC do usuário. Todo protótipo web precisa de: contador FPS/draw calls
   visível (toggle), log de erro na tela, e teste de "abriu → andou 2 min → atravessou
   setor" antes de chamar de estável. Estável só depois do playtest na RX 550.

---

## 1. Character controller terceira pessoa

**Fontes**
- Carve — "Build a third-person character controller in Three.js" (sem física, números de jogo real): https://www.getcarve.app/guides/three-js-third-person-controller
- MasterAllArts s2-04 — Character Controller (Rapier KinematicCharacterController): https://www.masterallarts.com/learn/threejs-from-zero/s2-04-character-controller/
- Rogue Engine (vídeo YouTube) — Third Person Controller com Rapier + Mixamo: https://www.youtube.com/watch?v=OIorPLKWCv4 e texto: https://rogueengine.io/blog/third-person-controller-tutorial
- SimonDev — Simple Character Controller (FSM + AnimationMixer), descrição do vídeo: https://cyberspaceandtime.com/SIMPLE-CHARACTER-CONTROLLER-USING-THREEJSJAVASCRIPT-EwEhtkpXPrgf5MhmwzlHI04bANppL28Ag.htm
- Shane Brumback — rigged character WASD + chase camera: https://www.shanebrumback.com/tutorials/rigged-super-soldier-threejs.html

**Técnicas (conceito)**
- Movimento **relativo à câmera**: input WASD vira vetor 2D, rotacionado pelo yaw da
  câmera, achatado no plano XZ; velocidade aproxima do alvo com suavização
  exponencial dependente de `dt` (não lerp fixo por frame — senão muda com FPS).
- Separar **raiz lógica** (posição/colisão) do **modelo visual** (rotação suave em
  direção ao movimento, via menor arco angular). Charlie não gira instantâneo.
- Cápsula como forma de colisão: desliza em parede/esquina sem enganchar como caixa.
  Parâmetros típicos dos tutoriais: raio 0,3–0,4m, altura total 1,6–1,8m.
- Com Rapier: `enableAutostep`, `enableSnapToGround`, ângulo máx. de subida (~45°),
  slide em ladeira. Sem Rapier: reproduzir só autostep (calçada/meio-fio) + snap
  (descer ladeira sem flutuar) + slide projetando velocidade na parede.
- Pulo com **coyote time** (~0,12s) e **input buffer** (~0,15s): sensação boa mesmo
  com FPS baixo. Gravidade maior na queda que na subida (game feel).
- FSM de animação desacoplada do input: estados idle/walk/run/jump/fall (+futuro
  swim/drive), transição por velocidade vertical/horizontal, não por tecla direta.

**Aplicar no Vida Gaúcha**
- Controller próprio leve primeiro (AABB por prédio/casa do setor ativo + cilindros
  para postes/árvores). A cidade é majoritariamente caixa (casas, muros, comércios):
  AABB resolve 95% e é barato. Escadas/rampas da Dorival = autostep + snap.
- Velocidades calibradas para escala real (1 unidade = 1m): andar ~2,2 m/s,
  correr ~5,5 m/s, sprint ~7,5 m/s — e sincronizar `timeScale` do clip walk/run
  com a velocidade real para o pé não patinar.
- Manter a mesma FSM do Godot (idle/walk/run/jump/fall) para os dois builds
  convergirem em comportamento.

## 2. Câmera + Pointer Lock

**Fontes**
- Abratabia — First-Person Controls / Pointer Lock API: https://abratabia.com/threejs/first-person-controls.php
- CosmicLearn — PointerLockControls/FlyControls/FirstPersonControls: https://www.cosmiclearn.com/threejs/fly-firstperson-pointerlock.php
- Fórum three.js — terceira pessoa a partir de PointerLockControls (trigonometria yaw/pitch): https://discourse.threejs.org/t/thirdpersoncontrols/14829/4
- Carve (câmera orbital que recua diante de obstáculos): https://www.getcarve.app/guides/three-js-third-person-controller

**Técnicas**
- Pointer Lock só entra com gesto do usuário (clique no canvas); `mousemove` entrega
  `movementX/Y` (deltas crus); Esc sai automaticamente — tratar `pointerlockchange`
  para mostrar overlay de pausa/menu (mochila Tab, mapa) sem travar o jogo.
- Sensibilidade ~0,001–0,003 rad/px; pitch clampado (ex.: -60°..+35° em terceira
  pessoa) para não virar de cabeça para baixo nem entrar no chão.
- Terceira pessoa = órbita esférica ao redor de um ponto-foco acima da cabeça
  (~1,5m), distância ~4–6m, offset de ombro (over-the-shoulder ~0,6m) para mira.
  Suavizar posição da câmera (damping exponencial), nunca colar 1:1 no mouse.
- **Colisão de câmera**: raycast do foco até a posição desejada contra os mesmos
  AABBs do setor; se bater, puxar a câmera para perto do Charlie (evita atravessar
  parede de casa na Rua Esperança). Sem raycast na cena inteira — só colliders próximos.
- Alternativa sem lock: arrastar com botão direito (útil em menu/teste) + lock ao
  clicar para jogar. Gamepad Xbox: eixo direito = yaw/pitch com deadzone.

**Aplicar no Vida Gaúcha**
- Padrão GTA/DayZ: over-the-shoulder, mouse-only (como já definido no design),
  primeira pessoa opcional = distância 0 + esconder modelo.
- Overlay claro "clique para jogar" (o usuário é leigo: sem isso parece travado).
  Ao perder lock (Esc/Tab), pausar input de movimento, não o render.

## 3. GLTF loading, AnimationMixer e retarget

**Fontes**
- Skillopedia — glTF loading r187 (GLTFLoader, Draco/Meshopt/KTX2, crossfade, SkeletonUtils): https://www.skillopedia.ai/skills/threejs-gltf-loading-shinyobjectz
- MasterAllArts s3-08 — pipeline Mixamo → three.js: https://www.masterallarts.com/learn/threejs-from-zero/s3-08-mixamo-pipeline/
- Paprika3D — retarget Mixamo em outro rig (rest pose/axes): https://paprika3d.com/docs/guides/threejs-retarget-mixamo-animation
- SkeletonUtils (docs espelho): https://docs.w3cub.com/threejs/examples/en/utils/skeletonutils
- Fórum — controller com animações Mixamo/FBX, subclip: https://discourse.threejs.org/t/simple-character-controller-with-animations/53542

**Técnicas**
- `GLTFLoader.loadAsync` → `gltf.scene` + `gltf.animations[]` (clips). Unidades glTF
  = metros; Mixamo exporta em centímetros → normalizar escala para ~1,75m e pés no chão.
- 1 `AnimationMixer` por personagem animado; ações via `clipAction(clip)`;
  `mixer.update(dt)` todo frame (dt em segundos, clampado a ~0,1s).
- Crossfade entre clips (0,2–0,35s): resetar ação nova, `crossFadeTo`, parar a antiga
  ao fim — evita pose travada/T-pose na troca idle→walk→run.
- Clips **in-place** (root motion removido no eixo horizontal, manter Y para pulo):
  quem move é o controller; clip com root motion + controller = personagem deslizando.
  Ao converter, tocar só na track de posição do osso raiz/hips.
- Retarget: renomear tracks não basta — rigs diferentes têm eixos de repouso
  diferentes (braço torcido, pé invertido). `SkeletonUtils.retargetClip` com mapa
  de nomes de ossos (alvo→origem) + offset de rest pose por osso gera clip novo.
  Preferir, sempre que possível, clips já no mesmo esqueleto do Charlie (zero retarget).
- Clonar personagem animado: `SkeletonUtils.clone` (clone comum quebra o vínculo
  SkinnedMesh↔ossos). Geometria/material compartilhados por referência.
- Compressão: Draco/Meshopt para geometria, KTX2/Basis para textura — exige decoder
  configurado no loader; inspecionar o GLB antes (extensões, clips, tamanho de textura)
  em vez de chutar. Logar `animations.map(nome + nº de tracks)` no load para depurar.

**Aplicar no Vida Gaúcha**
- Charlie: 1 GLB único com clips nomeados (Idle/Walk/Run/Sprint/Jump/Fall/…) —
  os GLBs de animação já existentes no projeto devem ser fundidos num master ou
  carregados como clips separados no mesmo esqueleto, nunca 1 modelo por animação.
- Rafaela/NPCs: mesmo esqueleto-base quando possível; roupa/cabelo variam por mesh
  filho, não por rig novo. Mixer só para quem está a <40m; longe, congela pose/idle barato.
- Orçamento de download web: Charlie ≤3–5MB comprimido; cidade por setor sob demanda.
  Nada de asset sem licença compatível — registrar crédito no manifest do setor.

## 4. Instancing, culling, LOD, merge, BatchedMesh

**Fontes**
- MasterAllArts 09 — Instancing, LOD, Draw Calls: https://www.masterallarts.com/learn/threejs-from-zero/09-performance-instancing-lod/
- MySimulator — Performance Optimization: https://www.mysimulator.uk/content/tutorials/threejs-performance.html
- Three.js Resources — Draw Calls, Instancing, Memory: https://threejsresources.com/guides/performance-optimization
- Mike Smahin — Faster Frames (medição CPU×GPU, r186): https://iodiot.github.io/3d-tutorial/part-7-performance/
- DeepRaster — Draw Calls, Instancing, Pixel Ratio, Dispose: https://deepraster.com/articles/threejs-performance-explained/

**Técnicas**
- Gargalo nº1 é **draw call** (CPU falando com GPU), não triângulo: cada Mesh visível
  = ≥1 call (+sombra). Referências citam <100 calls mobile / <500 desktop; para
  RX 550+Chrome mirar **≤150**.
- `InstancedMesh`: 1 geometria + 1 material + N matrizes = 1 call. Ideal para poste,
  árvore, cerca, telha, janela, carro estacionado repetido. Cor por instância via
  `setColorAt`. Pegadinhas: culling é do conjunto inteiro (bounding sphere de todas
  as instâncias; recalcular com `computeBoundingSphere()` após mover) → **dividir
  instâncias por setor/quadra**, senão a Dorival inteira desenha sempre.
- `BatchedMesh` (r164+): geometrias diferentes, 1 material, 1 call, com culling por
  instância — bom para kit de casas/comércios variados do mesmo atlas de textura.
- Merge estático (`mergeGeometries`): partes fixas do mesmo material viram 1 geometria.
  Perde culling por parte → merge **por quadra/material**, nunca a cidade inteira.
- Frustum culling é automático por objeto (bounding sphere). Não desligar globalmente;
  só skybox/partícula grande. SkinnedMesh que some na borda = bounding sphere pequena,
  corrigir a esfera, não desligar culling de tudo.
- `THREE.LOD`: troca mesh por versão barata por distância. Economiza triângulo, não
  draw call; para muito objeto distante combinar com instancing (1 InstancedMesh por
  nível) ou simplesmente não desenhar detalhe (poste/placa some a >120m, prédio vira caixa).
- Materiais compartilhados + atlas de textura valem tanto quanto instancing:
  20 meshes/1 material < 20 materiais. Não clonar material por casa; variar por cor/atlas.

**Aplicar no Vida Gaúcha**
- Por setor: casas = BatchedMesh ou merge por quadra com atlas; postes/árvores/cercas/
  lixeiras = InstancedMesh do setor; comércios fiéis da Dorival = mesh único detalhado
  só no setor ativo, caixa com textura de fachada nos vizinhos (LOD manual por setor).
- Longe (outro lado da Dorival): silhueta/caixas + fog. Reconhecimento vem de
  fachada/placa/cor, não de triângulo.

## 5. Cidade procedural por setores / streaming

**Fontes**
- MasterAllArts s2-10 — Procedural Worlds: noise, chunks, streaming: https://www.masterallarts.com/learn/threejs-from-zero/s2-10-procedural-worlds/
- InfiniTownTS (cidade infinita por chunks 9×9 — conceito, não copiar): https://deepwiki.com/osoker/InfiniTownTS
- CyberCityThreeJS (streaming + 1 InstancedMesh por peça do kit — conceito, não copiar): https://github.com/achrefelouafi/CyberCityThreeJS
- Somewhere, For You (chunks em Web Worker, LOD com morph, floating origin — conceito): https://discourse.threejs.org/t/somewhere-for-you-open-source-three-js-world-with-9-state-sky-shader-analytic-two-bone-ik-and-floating-origin-space-flight/99357

**Técnicas**
- Mundo dividido em células; só células ao redor do jogador existem (ex. 7×7 ou 9×9
  chunks de 32m nos tutoriais). Ao cruzar fronteira: carrega fileira da frente,
  descarta a de trás, `dispose()` de geometria/material/textura (GPU não tem GC).
- Gerar com **coordenada de mundo** (seed determinística por célula), não local —
  senão repete o mesmo padrão e cria penhasco na borda. Costura entre chunks:
  gerar com margem extra ou normal analítica.
- Fog na cor do céu esconde pop-in no horizonte ("manners, not cheating").
- Checagem de streaming a cada N frames ou ao cruzar célula, não todo frame.
  Geração pesada fora da main thread (Web Worker) se houver hitch.
- Floating origin só importa em mundo de quilômetros com float32; Gravataí jogável
  (poucos km, escala talvez reduzida) dispensa no v1.

**Aplicar no Vida Gaúcha (adaptação, não cópia do modelo infinito)**
- Setores **nomeados e autorais**, não procedurais aleatórios: o valor é parecer
  Gravataí. Procedural só para preencher miolo (casas genéricas de quadra com seed
  fixa por quadra, variação de cor/telhado/altura dentro de regras do bairro).
- Grafo de setores: Barnabé ↔ Dorival-trecho-59 ↔ Centro ↔ Parque dos Anjos etc.
  Ativo = setor atual (detalhe total) + vizinhos (LOD caixa/fachada); resto fora da cena.
  Pré-carregar vizinho quando Charlie se aproxima da fronteira (ex. <60m), descarregar
  com histerese (só solta a >150m) para não piscar indo e voltando na Dorival.
- Cada setor = pacote próprio (geometria merged/instanced + colliders AABB + spawns
  NPC/carro + manifest de créditos). Carregar setor é async com tela/indicador discreto;
  nunca travar o loop esperando rede — e nunca deixar Charlie cair no vazio se o
  setor atrasar (chão de segurança + fronteira suave).
- Relevo: heightmap simples por setor ou ruas em rampa autoral; colisão de chão =
  função altura(x,z) do setor, barata, sem raycast na cena.

## 6. Performance em GPU fraca (RX 550 / Chrome)

**Fontes**
- Vokint — Performance on Low-End & Mobile: https://invokfung.github.io/blog/2025/08/26/threejs_08_low_end_performance/
- TutorialsCenter — Performance Fundamentals: https://tutorialscenter.com/threejs/performance-fundamentals
- MasterAllArts 09 / MySimulator / Three.js Resources (acima)

**Técnicas e orçamentos propostos para o Vida Gaúcha web**
| Item | Alvo RX 550 |
|---|---|
| Draw calls visíveis | ≤150 (medir `renderer.info.render.calls`) |
| Triângulos visíveis | ≤400–600k |
| Pixel ratio | 1,0–1,5 (começar 1,25; slider de qualidade) |
| Sombras | 1 direcional, mapa 1024, frustum apertado seguindo Charlie; PCF (não PCFSoft) ou blob shadow no modo leve |
| Luzes dinâmicas | sol + hemisfério; poste à noite = emissivo + poucos point lights reaproveitados perto do jogador |
| Materiais | Lambert/Standard fosco; evitar transparente empilhado (overdraw) |
| Texturas | atlas 1024–2048 por setor, KTX2 se possível; nada de 4K por casa |
| Pós-processamento | nenhum no v1 (sem bloom/SSAO); fog + tone mapping bastam |
| Antialias | ligado em DPR 1; desligável no preset leve (não muda após criar renderer) |

- Diagnosticar antes de otimizar: baixar pixel ratio/canvas → FPS sobe = GPU-bound
  (pixel/shader); não sobe = CPU-bound (draw call/JS). `renderer.info` + DevTools
  Performance; contador FPS/calls/triângulos com tecla de debug.
- Zero alocação por frame: reutilizar Vector3/Matrix4/Quaternion temporários;
  `matrixAutoUpdate=false` em estático (update uma vez); não recriar geometria por frame.
- `dispose()` explícito ao descarregar setor; vigiar `renderer.info.memory`
  (geometries/textures subindo sem parar = vazamento → aba morre, como já aconteceu
  com freeze no PC do usuário).
- Qualidade adaptativa simples: se FPS médio <30 por 5s, baixa pixelRatio/sombra/
  distância de detalhe um degrau; se >55, sobe. Presets Leve/Médio no menu, padrão Leve.
- Loop com `setAnimationLoop`, dt clampado, física/controller com passo fixo
  acumulado (ex. 60Hz lógico) para não atravessar parede em hitch de carregamento.

## 7. Roteiro de protótipo (ordem sugerida)

1. **M1 — Rua jogável:** 1 setor (Rua Esperança/Barnabé, ~200m), Charlie GLB +
   FSM + câmera pointer lock + AABB + contador de performance. Critério: anda,
   corre, pula, câmera não atravessa muro, 60/30fps medido, overlay clique-pra-jogar.
2. **M2 — Dorival:** segundo setor + streaming Barnabé↔Dorival com LOD de vizinho,
   instancing de postes/árvores, fog. Critério: atravessar sem hitch >100ms nem queda.
3. **M3 — Vida:** NPCs (SkeletonUtils.clone, mixer por distância), carros simples
   em rota, Rafaela em ponto fixo, ciclo dia/noite barato (cor de luz/fog).
4. **M4 — Sistemas:** mochila Tab (pausa lock), trabalho/entrega, polícia por
   testemunha — só depois de M1–M3 rodarem bem na RX 550 do usuário.

## 8. Armadilhas conhecidas (evitar repetir)

- Chamar build de estável por probe interno: já falhou 3× (não abriu, tela cinza,
  freeze no Chrome). Evidência = vídeo/print jogando + FPS + playtest do usuário.
- Merge/instancing da cidade inteira num objeto só: mata culling, desenha tudo sempre.
- Clip com root motion + controller movendo junto: Charlie patina/desliza.
- Retarget só renomeando osso: braço torcido/pé invertido (rest pose diferente).
- Pointer lock sem overlay/instrução: usuário leigo acha que travou.
- Carregar todos os setores/GLBs no início: aba congela/morre em GPU fraca.
- Copiar código/asset de repo/tutorial sem licença (incl. GTAVClone, já vetado):
  só conceito, implementação própria, crédito registrado.
