# ESTUDO DE MODELAGEM — Vida Gaúcha (spike Unity, rodada 2)

> Guia prático para aplicar no spike: Charles, Rafaela, casa brasileira (Rua Esperança / Barnabé) e carro hatch.
> Alvo de hardware: RX 550 4 GB, 30 fps, visual estilizado limpo e maduro (não infantil, não Roblox/blocky).

## Nota honesta sobre o método

**Eu não assisti a aulas em vídeo.** Não tenho como assistir vídeo como um aluno humano nesta rodada.
O que foi feito: estudo de **fontes textuais** — documentação oficial do Blender encontrada na busca,
tutoriais/guias escritos, páginas de orçamento de triângulos medidos em assets reais e referências
textuais de animação/rigging — via `browser.search`, com os trechos retornados lidos e sintetizados.
Todos os links abaixo foram **copiados verbatim dos resultados de busca**; nenhuma URL foi inventada.
Onde as fontes divergem (ex.: orçamento de tris), o documento mostra a faixa e fixa uma **meta do spike**
conservadora para a RX 550, marcada como decisão nossa, não como citação.
A busca por "Polycount wiki" não retornou a wiki diretamente nos resultados; por isso ela **não** é citada
como fonte lida — entram no lugar guias textuais equivalentes que a busca de fato retornou.

---

## Fontes por tema (título + link)

### 1. Proporções anatômicas / personagem estilizado
- Building Humanoids for 3D Games — Design, Texturing, Rigging & Optimization — https://game-design-development.vercel.app/Lecture%2014%20Building_Humanoids_3D_Games
- Proportions by size · Pixel-art rules: Pixeli — https://pixeli.pebbly.space/knowledge/rules/30-proportions-by-size
- character design – Island Class — https://islandclass.org/tag/character-design/
- How to Sculpt a Stylized Character in 3D — https://reformsculpt.com/blog/how-to-sculpt-a-stylized-character
- Male vs Female Body Proportions for Artists (Drawing Guide) — https://skyryedesign.com/art/drawing/body/male-vs-female-body-proportions/
- Proportions of the human body | Drawing I Class Notes | Fiveable — https://fiveable.me/drawing-foundations/unit-10/proportions-human-body/study-guide/bVYcw96jRRpCUZJk

### 2. Topologia limpa, edge loops e orçamento de tris
- Character Modeling: Facial Edge Loops, Shoulder Joints, and Deformation Topology — https://docs.mint.gg/guides/character-modeling-facial-edge-loops-shoulder-joints-and-deform-topology-guide
- Make a 3D Character for Blender: A-Pose & Rigify — https://mint.gg/guides/how-to-make-a-3d-character-for-blender
- Polycount and topology for game characters: triangles, edge loops · Rigmatik — https://rigmatik.com/blog/polycount-and-topology
- 3D-Workflow-Pipeline/TOPOLOGY_REFERENCE.md — https://github.com/73k-y/3d-workflow-pipeline/blob/HEAD/TOPOLOGY_REFERENCE.md
- Low-Poly 3D Modeling Guide: Triangle Budgets, Flat vs. Smooth Shading & Game Export — https://docs.mint.gg/guides/low-poly-3d-modeling-style-budgets-shading-and-game-export-guide
- Low Poly 3D Models for Games: A Production Guide — https://retrostyle-games1.artstation.com/blog/MaMN7/low-poly-3d-models-for-games-a-production-guide
- Polygon budgets for mobile, desktop and Quest — https://www.assetbench.co.uk/guides/polygon-budgets
- The Game-Ready Asset Checklist: From Blender to Engine in 2026 — https://www.strayspark.studio/blog/game-ready-asset-checklist-blender-2026

### 3. Bevel/chamfer, weighted normals, smooth shading, subdivision + creases
- Edge Tools — Blender Manual (docs.blender.org) — https://docs.blender.org/manual/en/2.80/modeling/meshes/editing/edges.html
- Bevel Modifier — Blender Manual (docs.blender.org, versão retornada na busca) — https://docs.blender.org/manual/ru/2.83/modeling/modifiers/generate/bevel.html
- Fix Blender Shading Artifacts & Custom Split Normals — https://docs.mint.gg/guides/blender-smoothing-shading-artifacts-custom-split-normals-and-weighted-normals-guide
- Fix Shading Artifacts in Blender: Normals Guide — QuickPoly — https://quickpoly.com/blog/shading-artifacts-in-blender-fix-them-with-sharp-edges-and-custom-split-normals
- Hard surface modeling in Blender: a beginner guide — https://blenderlaunchpad.site/blog/blender-hard-surface-modeling/
- Blender Custom Normals: Fix Hard-Surface Shading — https://www.blendertutoring.com/blog/blender-custom-normals-weighted-normal
- Subdivision Surface in Blender: Stop It Melting Your Edges — https://www.blendertutoring.com/blog/blender-subdivision-support-loops
- Subdivision Surfaces (SubD) — https://blendervisualinvestigation.com/knowledge-base/docs/techniques/modeling-techniques/subdivision-surfaces/

### 4. UV unwrap, seams, texel density, texturas
- Blender UV unwrapping for game assets | MEKAI Games — https://mekaigames.com/devlog/blender-uv-unwrapping-game-assets
- UV Unwrapping in Blender: Clean Game-Ready UV Maps — QuickPoly — https://quickpoly.com/blog/uv-unwrapping-in-blender-clean-islands-even-texel-density
- cc-blender-skill/knowledge/06-uv-texturing/00-overview.md — https://github.com/roble3/cc-blender-skill/blob/HEAD/knowledge/06-uv-texturing/00-overview.md
- blender-retopology-uv — Skillopedia — https://www.skillopedia.ai/skills/blender-retopology-uv
- UV Unwrapping a Game Asset in Blender — https://gameassetlab.me/tutorials/blender-uv-unwrapping-game-asset/
- 3D Model Standards | Poly Haven Wiki — https://docs.polyhaven.com/en/technical-standards/models

### 5. Rigging / skinning humanoide
- blender-character-rigging/SKILL.md — https://github.com/EL4CTEO/blender-skills/blob/main/skills/blender-character-rigging/SKILL.md
- Rigging: a practical CGI guide — Semen Klenov — https://semenklenov.com/journal/rigging-in-cgi/
- blender-character-rigging — Skillopedia — https://www.skillopedia.ai/skills/blender-character-rigging
- Character Animation Workflow — https://github.com/brianhearn/expert-pack/blob/HEAD/packs/blender-3d/workflows/character-animation.md

### 6. Animação: andar / correr / idle / pulo / agachar
- Walk and run · Pixel-art rules: Pixeli — https://pixeli.pebbly.space/knowledge/rules/42-walk-and-run
- gamedev-animation | Game Dev AI Agent Skill — https://skills.cat/skills/abyssalvoid-bit/world-sim/gamedev-animation
- three.js foot sliding and floating characters — measure contact, stride and slope — https://guildjin.com/notes/measure-foot-contact-and-stride-not-formula
- Walk Cycle (skillmd) — https://skillmd.com/skills/d4seven/walk-cycle.md
- animation-principles | Skills Market (12 princípios p/ 3D interativo) — https://lobehub.com/skills/wrm3-galdr-animation-principles
- Beginner Sprite Animation Tips for Game Devs — https://jazudu.com/blog/beginner-sprite-animation-tips/

### 7. Casa low-poly, carro hatch, LOD / draw calls / GPU fraca
- Low Poly Car Models: Triangle Counts From 65 Game Vehicles — https://premade3d.com/blogs/game-dev/low-poly-car
- Low Poly Hatchback (LOD Included) — https://mrjanelab.itch.io/low-poly-hatchback-lod-included
- Low Poly Buildings: Triangle Counts, Sizes and Modular Kits — https://premade3d.com/blogs/game-dev/low-poly-buildings
- Low Poly House 3D Models — https://www.lowpoly3d.com/en/models/low-poly-house
- Modular House & Hotel Kit — Vol-1 (fórum Unreal, contagens por peça) — https://forums.unrealengine.com/t/jermesa-studio-modular-house-hotel-kit-interior-exterior-furniture-game-asset-vol-1/2744554
- Unity Mobile & VR 3D Optimization Guide: LOD Groups, Static Batching, SRP Batcher — https://docs.mint.gg/guides/unity-lod-groups-mesh-combining-and-mobile-3d-glb-optimization-guide
- Unity 3D Art Optimization Rules for Mobile Gaming — https://github.com/ryanjbrant/xrai/blob/HEAD/KnowledgeBase/_UNITY_3D_ART_OPTIMIZATION_MOBILE.md
- Unity Performance Optimization Insights (Unity 6) — https://github.com/ryanjbrant/xrai/blob/HEAD/KnowledgeBase/_UNITY_PERF_OPTIMIZATION_INSIGHTS.md

---

## Princípios acionáveis (numerados, com valores concretos)

### A. Proporções — Charles e Rafaela adultos, estilizados, sem caricatura

1. **Altura em cabeças:** adulto real ≈ **7,5 cabeças**; herói de jogo **7,5–8**; cartoon 5–6 lê jovem/infantil.
   **Meta do spike: Charles 7,5 cabeças, Rafaela 7,3–7,5 cabeças** (adulta, não chibi). Abaixo de 7 lê jovem
   qualquer que seja o rosto — evitar, porque o usuário já rejeitou visual "infantil".
2. **Landmarks (em cabeças, do topo):** queixo = **1,0**; linha dos ombros ≈ **1,3** (⅓ de cabeça abaixo do queixo);
   peito ≈ **2,0**; umbigo/cotovelos ≈ **3,0**; quadril/crotch ≈ **4,0 = metade da altura**; joelhos ≈ **6,0**
   (¾ da altura); tornozelo logo acima da sola; punhos na altura do crotch; pontas dos dedos no meio da coxa.
   Conferir esses marcos no blockout **antes** de detalhar — proporção se trava no início, não se corrige no fim.
3. **Três massas:** crânio, caixa torácica e pelve ligadas pela coluna. Modelar as três massas primeiro
   (formas simples), membros depois. Silhueta tem de ler em preto puro, sem textura.
4. **Masculino sem caricatura (Charles):** ombros **2,0–2,3 larguras de cabeça**, mais largos que o quadril;
   torso em trapézio invertido suave; mais massa em peito/ombros/braços; linhas mais retas/angulosas;
   mandíbula mais marcada. Não exagerar para fisiculturista: ele é um pai de família comum.
5. **Feminino sem caricatura (Rafaela):** ombros **1,5–1,8 larguras de cabeça**; quadril ≈ ombros ou levemente
   mais largo; cintura definida por contraste (não espremida); mais massa em quadril/coxas/glúteos;
   transições mais curvas; caixa torácica menor/mais curta. Mesma altura de marcos verticais que o Charles —
   a diferença é quase toda **horizontal** (larguras), não mover joelho/cotovelo de lugar.
6. **Shape language com contraste:** uma forma grande, uma média, uma pequena por região (ex.: cabeça grande,
   nariz médio, olhos pequenos). Círculo = amigável, quadrado = sólido, triângulo = dinâmico — usar com
   moderação num jogo maduro: Charles mais quadrado/trapézio, Rafaela mais curva contínua, nenhum dos dois
   virando mascote.
7. **Mãos/pés levemente maiores que o real** (legibilidade em terceira pessoa): mão ≈ **0,75–0,9 cabeça** de
   comprimento; pé ≈ **1,0 cabeça**. Exagero pequeno e igual nos dois, para não virar desenho animado.

### B. Topologia e densidade — o que dobra precisa de loops

8. **Quads dominantes** em tudo que deforma (≥ ~95% nas áreas que dobram); triângulos só em superfície plana/
   rígida; **zero n-gons** perto de articulação (triangulação imprevisível na engine). Contar sempre em
   **triângulos** (quad = 2 tris na exportação).
9. **Loops por articulação (mínimo):** cotovelo **3 loops** perpendiculares ao eixo de dobra; joelho **3**;
   ombro **3+ loops concêntricos** abraçando o deltoide até o peito/costas; quadril **4 loops** (o mais
   complexo, virilha é onde mais pinça); punho/tornozelo **2–3 loops** circulares; pescoço **2–3**.
   Um loop só = "candy wrapper": o canto pincha e o membro perde volume.
10. **Razão fora/dentro da dobra:** ~**3 loops de expansão** no lado convexo (cotovelo/joelho) colapsando para
    **1–2 loops de vinco** no lado côncavo. Diagonais internas orientadas para dobrar **ao longo** do eixo da
    articulação, não contra ele.
11. **Poles (vértice com 3 ou 5 arestas) longe do estresse:** nunca no centro de ombro/cotovelo/joelho/quadril,
    canto de olho/boca ou linha de vinco. Esconder pole em área plana.
12. **Densidade segue curvatura e deformação:** denso onde dobra/curva, esparso onde é plano (costas, canela,
    parede). Todo loop precisa de função: definir forma **ou** permitir deformação.
13. **Orçamento de tris — meta do spike (RX 550):**
    - Charles / Rafaela (heróis, câmera perto): **6.000–9.000 tris cada** (faixa das fontes p/ indie PC:
      4.000–10.000; estilizado desktop 8.000–18.000 é teto, não meta).
    - NPC comum: **3.000–5.000 tris**; multidão/distante: **500–1.500 tris**.
    - Distribuição-guia num herói de ~8.000: cabeça ~2.000–2.500, torso/roupa ~2.500–3.000, cada braço ~600,
      cada perna ~800, cabelo/props com o resto. Silhueta primeiro; detalhe interno vira textura/normal.
14. **Pose de modelagem/bind:** **A-pose 35–45°** (braços descendo ~40°, cotovelo com 5–10° de flexão natural),
    não T-pose: divide a excursão do ombro (45° p/ idle, 45° p/ cima) e corta o colapso da axila ~pela metade.

### C. Bevel, weighted normals, smooth shading, subdivision

15. **Nenhuma aresta viva de verdade em asset de jogo:** toda quina que pega luz ganha **bevel/chamfer pequeno**
    (meta: **0,5–2 cm** em prop/carro/casa; **1 segmento** = chanfro barato, **2 segmentos** = quina arredondada
    que segura highlight). Aresta 100% afiada some no render e lê "primitiva".
16. **Blender 4.1+ não tem mais checkbox Auto Smooth.** O substituto é **Object > Shade Auto Smooth**, que adiciona
    o modificador **Smooth by Angle** (Geometry Nodes, fixado no fim da pilha). **Ângulo meta: 30°** p/ hard-surface
    (casa/carro); **40–60°** p/ personagem/roupa, com **Mark Sharp** manual onde o ângulo errar.
17. **Weighted Normal depois do Bevel, nunca antes:** modo **Face Area**, **Weight 50** (subir p/ 80–100 se o painel
    plano continuar "inchando" com gradiente), **Keep Sharp ligado**. Alternativa equivalente: **Harden Normals**
    no próprio Bevel modifier. Ordem da pilha: Mirror → Bevel → Smooth by Angle → Weighted Normal → Triangulate.
18. **Shade Smooth puro numa caixa = mancha:** o smooth sem ângulo borra até a quina de 90°. Regra: smooth
    **até um ângulo**, quina marcada sharp, bevel p/ pegar luz, weighted normal p/ o plano ficar plano.
19. **Subdivision (Catmull-Clark) é ferramenta de high-poly, não de entrega:** modela-se a cage quad, subdivide
    nível **1–2** p/ forma suave, retopologiza-se p/ o low e **bake** do detalhe em normal map. Não embarcar a
    malha subdividida na engine (multiplica tris por ~4× por nível). Se nível 2 está errado, o problema é
    topologia — não subir p/ nível 3 p/ esconder.
20. **Crease vs support loop:** **Edge Crease (Shift+E, 0–1)** segura aresta sem geometria nova — rápido, mas
    menos previsível e viaja mal entre softwares; **support loops** (loop colado na aresta; quanto mais perto,
    mais sharp) custam geometria mas são previsíveis p/ bake/export. Meta: support loop/bevel no que vai p/
    engine; crease só em ponta convergente ou ajuste rápido de cage.
21. **Quando usar cada um neste spike:** personagem = smooth por ângulo + loops de deformação (sem subdiv na
    entrega); carro/casa = bevel 1–2 seg + weighted normals (sem subdiv); subdiv só se um dia houver bake
    high→low de um prop herói. Flat shading só como **estilo deliberado** em prop distante, nunca por acidente
    no herói (lê "low-poly cru", que o usuário rejeitou).

### D. UV, texel density e textura pintada/procedural

22. **Texel density única por cena** (px de textura por metro de superfície): misturar densidades faz um objeto
    parecer colado de outro jogo. **Meta do spike: personagens ~512 px/m com atlas 1024²; casa/carro/props
    ~256–512 px/m com atlas 1024² compartilhado.** (Fontes citam 512 px/m p/ terceira pessoa PC e 256 mobile;
    hero close-up 1024–2048 px/m é p/ FPS/AAA — fora do orçamento RX 550.)
23. **Seams onde ninguém olha e onde a forma já quebra:** atrás da cabeça, embaixo do braço, parte interna da
    perna, sola do pé, linha do cabelo, troca de material/roupa; no carro, embaixo e nas quinas de painel;
    na casa, cantos e embaixo do beiral. Mais seams = menos stretch, mas textura mais difícil de atravessar:
    usar o mínimo que mantém stretch aceitável.
24. **Toda aresta sharp (> ~60°) precisa ser também seam de UV**, senão o normal map/gradient mancha na quina.
25. **Fluxo UV:** marcar seams → Unwrap **Angle Based** (orgânico/personagem) ou Smart UV ~66° (hard-surface
    simples) → **Average Island Scale** (iguala texel density) → **Pack Islands** com margem **~8 px em 1024²**
    (≈0,008; fontes: 4 px em 1024 mobile, 8 px em 2048, 15 px em 1024 no exemplo medido — usar 8 px como meio-termo
    seguro contra bleeding de mipmap). Conferir com **checker/UV grid**: quadrados do mesmo tamanho em tudo.
26. **Espelhar UV** (metade esquerda/direita sobrepostas) em corpo/roupa simétrica e no carro: dobra a resolução
    efetiva de graça. Não espelhar onde há texto/placa/logo ou assimetria proposital (ex.: número da casa).
27. **Textura pintada à mão / paleta > foto crua** p/ este estilo: cor chapada com variação sutil pintada
    (sujeira embaixo da parede, desgaste na quina) + roughness variado lê "estilizado maduro"; foto sem
    tratamento lê "asset colado" e briga com o personagem. Procedural (ruído, tijolo, telha) só com escala
    conferida no checker e sem repetição óbvia a 5–10 m.
28. **Um atlas, um material por asset** sempre que der: personagem 1 material (+ cabelo/olhos se preciso),
    casa inteira 1 atlas 1024², carro 1–2 materiais (carroceria + vidro). Material a mais = draw call a mais.

### E. Rigging e skinning humanoide

29. **Hierarquia mínima do spike (~25–35 bones deformando):** root (sem peso, root motion) → hips/pelve →
    spine ×3 → chest → neck → head; clavicle L/R → upper arm → forearm → hand (+ dedos só se a câmera chegar
    perto; senão mão em bloco com 1–2 bones); thigh L/R → shin → foot → toe. Spine 3–5 bones, neck 1–2.
    Só bones **DEF** exportam; controle/mecanismo ficam no Blender.
30. **Joint no centro de rotação real**, dentro do volume, não na superfície. Cotovelo/joelho com leve pré-dobra
    na direção natural (cotovelo p/ trás, joelho p/ frente) p/ IK resolver p/ o lado certo. Escala aplicada (1,1,1),
    pés em Z=0, origem no chão entre os pés.
31. **Pesos:** máximo **4 influências por vértice**, normalizados (soma = 1), remover peso < **0,01**.
    Transição **50/50 na linha da articulação**, desvanecendo ao longo de **1–2 loops**. Corte duro 1/0 = vinco;
    fade largo demais = membro de borracha.
32. **Por articulação:** cotovelo/joelho — lado externo preso ao bone de cima por mais tempo p/ manter volume;
    ombro — blend clavícula + braço + spine (testar braço a 90° e 150°/acima da cabeça); quadril — frente
    apertada (vinco da virilha), trás suave (glúteo); cabeça rígida (100% head acima da mandíbula), pescoço suave;
    roupa/armadura rígida = 100% num bone só, sem gradiente.
33. **Automatic Weights é ponto de partida, não acabamento.** Depois: weight paint manual + **stress test**
    (agachar fundo, braço acima da cabeça, torção de antebraço 90°, sentar) olhando print de cada pose.
34. **Corrective shape keys só quando o peso não resolve:** ombro que afunda ao levantar, cotovelo que perde
    volume a 120°+, virilha que pinça ao agachar. Disparar por ângulo do joint (driver). Se o stress test
    passa sem corretivo, não criar corretivo — cada um é manutenção e custo. Twist bones no antebraço/coxa
    são a alternativa barata ao candy-wrapper de torção.

### F. Animação — andar, correr, idle, pulo, agachar

35. **Quatro poses por passo:** **contact** (calcanhar da frente toca, perna quase reta; ponta do pé de trás
    empurrando; braços no swing máximo, opostos às pernas) → **down/recoil** (joelho da frente flexiona, quadril
    no ponto **mais baixo**, absorve peso) → **passing** (perna de apoio reta e vertical, outra passa com joelho
    dobrado e pé na altura do joelho de apoio, quadril **alto**) → **up** (empurrão, quadril no ponto mais alto,
    perna de swing alcança p/ frente). Ciclo completo = 2 passos espelhados exatamente (segunda metade é
    X-flip da primeira, não posada à mão — senão manca).
36. **Tempos:** andar ciclo **0,9–1,2 s** (2 passos); correr **0,55–0,8 s**. Andar = sempre um pé no chão
    (double support); correr = fase de voo. Bob do quadril pequeno: **meta 3–5 cm** no andar (forma triangular:
    sharp no passing, flat no down — não senoide), maior e mais elástico na corrida.
37. **Anti-deslize (a conta que manda):** `velocidade = 2 × passo / tempo_do_ciclo`, onde passo = distância de
    um apoio ao outro. Exemplos meta do spike: andar **1,4 m/s** = passo 0,70 m em ciclo de 1,0 s;
    andar rápido **2,2 m/s** = passo 0,88 m em 0,8 s; correr **4,5 m/s** = passo 1,35 m em 0,6 s.
    Se a velocidade do controller não bate com a do clip, ou escala o playback rate, ou muda a velocidade —
    mismatch = pé patinando, sempre. Medir o stride no clip (quanto o pé plantado anda p/ trás), não confiar
    só na fórmula; tolerância **1–3%**.
38. **Pé plantado anda p/ trás na velocidade do mundo**, em velocidade constante (curva linear no apoio, ease só
    nos extremos). Sine no ângulo da perna = velocidade do pé variando = deslize garantido; em procedural,
    posicionar o pé em velocidade constante e resolver IK, joelho só dobra no swing.
39. **Braços opõem pernas:** perna direita à frente ⇒ braço direito atrás. Swing andar **±25–30°** com cotovelo
    **10–15°**; correr **±50°** com cotovelo ~**90°** e mão fechada. Torso com leve yaw (meta 5–10°) e roll
    (3–6°) a favor do braço da frente; cabeça contra-rotaciona p/ ficar estável no mundo.
40. **Pé nunca chapado no ar:** heel strike com ponta ~1–2 cm acima do calcanhar; down = pé plano; toe-off com
    calcanhar levantado; swing com ponta p/ baixo logo após toe-off, horizontal no passing, ponta p/ cima ao alcançar.
41. **Idle vivo (2–4 s de loop):** respiração assimétrica (inspira mais rápido que expira), peito sobe **1–2 cm**,
    ombros acompanham atrasados, leve troca de peso entre pés, cabeça com micro-movimento defasado
    (overlap de ~0,1–0,2 s). Idle parado = boneco; idle exagerado = caricatura. Piscar a cada 3–5 s se houver
    pálpebra/shape.
42. **Pulo em 5 tempos:** anticipation (agacha **0,12–0,20 s**, braços p/ trás) → launch (estica, braços p/ cima)
    → apex (pernas recolhem levemente, corpo abre) → fall (pernas preparam, braços equilibram) → land
    (squash de absorção **0,15–0,25 s**, joelho/quadril flexionam, depois settle p/ idle/andar).
    Sem anticipation o pulo não lê; sem squash no pouso, parece levitar.
43. **Agachar:** quadril desce **35–45% da altura** (meta: cabeça a ~1,05–1,20 m num personagem de 1,75 m),
    joelhos flexionam fundo sem colapsar volume, tronco inclina **20–35°** à frente, calcanhar pode levantar
    levemente no agachamento fundo, braços compensam p/ frente. Transição entrar/sair **0,25–0,4 s** com ease;
    agachar andando = ciclo de andar com amplitude menor e tronco inclinado, mesma conta anti-deslize.
44. **Follow-through/overlap em tudo que é solto:** cabelo, roupa, mochila atrasam **2–4 frames** (a 30 fps,
    ~0,07–0,13 s) atrás do corpo e ultrapassam levemente ao parar. Arcos em tudo: mão e pé viajam em curva,
    nunca em linha reta. Slow-in/slow-out nos extremos, velocidade contínua no meio.

### G. Casa brasileira low-poly (a casa da Rua Esperança e vizinhas)

45. **Silhueta e leitura local primeiro:** volume térreo + andar superior de madeira (a casa do Charles),
    telhado de telha cerâmica com beiral generoso, varanda/área na frente, muro baixo + portão, calçada,
    poste e fiação como leitura de rua brasileira. Quem reconhece a casa é a silhueta + telhado + muro,
    não o detalhe miúdo.
46. **Orçamento:** casa herói (a do Charles, câmera perto) **3.500–5.000 tris**; casa vizinha/fundo
    **500–3.000 tris**; peça modular de parede/telhado **≤ ~350 tris**. Kit modular montado custa quase o
    mesmo que casa pré-montada — modularidade é p/ variedade, não p/ economizar tris.
47. **Bevel em quina de parede, batente, beiral e degrau** (1 segmento, 1–2 cm) + weighted normals: é o que
    separa "caixa com textura" de casa modelada. Parede plana = poucos tris; gastar em telhado, esquadria,
    grade, portão — onde a silhueta quebra.
48. **Janela/porta como geometria rasa, não buraco fundo:** batente + vidro levemente recuado (2–5 cm) +
    cortina/veneziana em textura; porta com folha separada e pivô na dobradiça se for abrir. Vidro = material
    próprio semi-transparente só onde precisa; janela de fundo = textura opaca escura com brilho pintado
    (transparência empilhada é cara em GPU fraca).
49. **Um atlas 1024² p/ o kit inteiro** (parede, telha, madeira, esquadria, muro), UVs empilhadas/reutilizadas
    entre peças, origem na base central do lote p/ snap na grade da rua. Collider = caixas primitivas nas
    paredes, nunca mesh collider da casa inteira.
50. **Variação barata entre casas:** trocar cor de parede/telhado via atlas ou vertex color, espelhar a planta,
    variar muro/portão/árvore — mesma malha, leitura diferente, zero draw call novo se compartilhar material.

### H. Carro hatch low-poly

51. **Silhueta manda:** linha do teto, linha das janelas e arcos de roda são o que faz um hatch ler hatch
    (e não sedã) à distância. Gastar tris no contorno; painel lateral plano é barato.
52. **Orçamento medido em assets reais:** hatch low-poly de jogo **1.750–2.000 tris** com rodas (coleção de
    65 veículos medidos); outro hatch estilizado com LODs: **LOD0 3.378 / LOD1 2.173 / LOD2 1.303 tris**.
    **Meta do spike: LOD0 2.000–3.400 tris** (carro do jogador no topo da faixa, tráfego no piso),
    **LOD1 ~40–50% do LOD0, LOD2 ~15–25%**.
53. **Rodas:** cilindro de **12 lados** lê redondo em câmera de jogo (24 lados dobra o custo sem mudar a
    silhueta); ~**92 tris por roda** no exemplo medido, ~1/5 do carro inteiro é roda — decidir o nº de lados
    antes de modelar o resto. Cada roda objeto separado, pivô no cubo; dianteiras com hinge de direção
    **±35°**. Calota/raio em textura ou geometria rasa, pneu com bevel na borda.
54. **Vidros, faróis, lanternas:** vidro como superfície própria levemente recuada com material escuro
    brilhante (1 material p/ todos os vidros); farol/lanterna como forma rasa com emissivo pintado +
    lente com bevel — geometria p/ forma, textura/emissivo p/ detalhe interno. Retrovisor, maçaneta,
    grade e placa: geometria mínima que quebra silhueta, resto textura.
55. **Portas separadas com pivô na dobradiça** (o usuário pediu animação de abrir porta e Rafaela entrando
    junto): porta é peça própria desde o blockout, vão da porta com batente e interior simples (banco,
    painel em bloco) só no LOD0 do carro do jogador; tráfego sem interior, vidro opaco escuro.
56. **Bevel + weighted normals em toda quina de carroceria** (para-lama, capô, tampa do hatch): é o highlight
    correndo na quina que vende "carro" em low-poly. Smooth by angle ~30° p/ não borrar vinco de painel.

### I. LOD, draw calls e orçamento de cena (RX 550, 30 fps)

57. **LOD corta ~50% dos tris por nível** (LOD1 ≈ 50%, LOD2 ≈ 25% ou menos), com transição na distância real
    da câmera de jogo, testada no print — LOD que troca perto demais "pula" na cara do jogador.
58. **Draw call é custo de CPU por material/objeto:** meta do spike p/ uma rua jogável **< 150–200 draw calls**
    e **< 200–300 mil tris visíveis** por frame (fontes mobile/low-end: 50–100 draw calls e <100–250 mil tris;
    RX 550 desktop aguenta mais que celular fraco, mas a meta conservadora protege os 30 fps com sombra ligada).
    SetPass (troca de material/shader) custa mais que batch: poucos materiais, compartilhados.
59. **Como economizar sem empobrecer:** atlas compartilhado (casa/props), mesmo material em tudo que é estático,
    static batching/SRP Batcher ligado, GPU instancing p/ repetidos (poste, árvore, muro, telha modular),
    objetos estáticos marcados Static, transparência só onde paga o custo (vidro do carro do jogador),
    sombra com resolução contida (presets já definidos: Eco sem sombra, Equilibrado 512, Visual 1024).
60. **Triângulo menor que ~10 px na tela é desperdício:** se no print a 1080p o detalhe não se vê a 10 m,
    ele vira textura ou some no LOD1. Perfil real na máquina do usuário é o veredito — orçamento de tabela
    é ponto de partida, não prova de performance.

---

## CHECKLIST — princípio → aplicação neste spike → verificação no print/QA

| # | Princípio | Como aplicar neste spike (Charles/Rafaela/casa/carro) | Critério de verificação no print/QA |
|---|---|---|---|
| 1 | 7,5 cabeças, adulto | Charles 7,5 / Rafaela 7,3–7,5 cabeças no blockout com régua de cabeças | Print frontal com grade de 7,5 divisões: queixo em 1, quadril na metade, joelho em 6 |
| 2 | Landmarks | Cotovelo no umbigo, punho no crotch, dedo no meio da coxa | Print lateral: cotovelo alinhado ao umbigo ±2 cm; mão não passa do meio da coxa |
| 3 | Masculino × feminino sem caricatura | Charles ombros 2,0–2,3 cab. > quadril; Rafaela ombros 1,5–1,8, quadril ≈ ombros | Print dos dois lado a lado em silhueta preta: lê homem/mulher sem exagero cômico |
| 4 | Silhueta legível | Blockout em preto puro antes de textura | Silhueta reconhecível (cabelo, roupa, postura) sem cor nenhuma |
| 5 | Loops de articulação | 3 loops cotovelo/joelho, 3+ ombro, 4 quadril, 2–3 punho/tornozelo | Wireframe print: loops contáveis em cada junta; nenhum pole no centro da junta |
| 6 | Zero n-gon / quad dominante | Quads no corpo, tri só em plano rígido | QA de malha: 0 n-gons; tris contados e dentro do orçamento |
| 7 | Orçamento personagem | Charles/Rafaela 6.000–9.000 tris; NPC 3.000–5.000 | Relatório de tris por asset anexado ao print; nenhum herói acima de 9k sem justificativa |
| 8 | A-pose 35–45° | Bind pose com braços ~40° | Print da bind pose; braço descendo p/ idle sem colapso de axila |
| 9 | Bevel em quina | Casa/carro/props: bevel 1–2 seg, 0,5–2 cm | Print close com luz rasante: highlight corre na quina, sem aresta "faca" |
| 10 | Smooth by Angle 30° (hard) / 40–60° (personagem) | Shade Auto Smooth no Blender 4.1+, Mark Sharp manual onde errar | Print: painel plano sem mancha, curva sem faceta, vinco nítido |
| 11 | Weighted Normal pós-Bevel | Face Area, Weight 50–100, Keep Sharp | Print antes/depois: some o gradiente "inchado" ao lado do bevel |
| 12 | Subdiv só p/ bake | Nenhuma malha subdividida embarcada na engine | Contagem de tris na engine = contagem do low, sem multiplicação escondida |
| 13 | Texel density única | Personagem ~512 px/m atlas 1024²; casa/carro 256–512 px/m | Print com checker: quadrados do mesmo tamanho em personagem, casa e carro |
| 14 | Seams escondidas + sharp = seam | Seams atrás/interno; aresta sharp também é seam | Print 360°: nenhuma seam visível de frente/lado; sem mancha de normal na quina |
| 15 | Margem de UV ~8 px em 1024² | Pack Islands com margem; Average Island Scale antes | Print do atlas: ilhas sem encostar; no jogo, sem cor vazando entre peças |
| 16 | 1 material/atlas por asset | Personagem 1, casa 1, carro 1–2 materiais | QA: lista de materiais por asset; draw calls da rua < 150–200 |
| 17 | Rig 25–35 bones DEF | Root sem peso, spine ×3, clavículas, toe; só DEF exporta | Print do rig sobre a malha; joints dentro do volume, pés em Z=0 |
| 18 | Pesos ≤4, 50/50 na junta, fade 1–2 loops | Weight paint manual pós-automatic; remover <0,01 | Stress prints: cotovelo 120°, joelho agachado, braço 150°, torção 90° sem candy-wrapper |
| 19 | Corretivo só se precisar | Shape key por ângulo só onde o stress test falhar | Cada corretivo tem print do defeito que ele corrige; sem corretivo órfão |
| 20 | Walk 4 poses/passo, espelhado | Contact/down/passing/up ×2, 2ª metade X-flip | Filmstrip de 8 poses: down é o ponto baixo, passing o alto, sem mancar |
| 21 | Anti-deslize `v = 2·passo/T` | Andar 1,4 m/s (0,70 m/1,0 s); correr 4,5 m/s (1,35 m/0,6 s) | Vídeo/print sequencial no chão xadrez: pé plantado não patina (±3%) |
| 22 | Braço opõe perna | Swing ±25–30° andar, ±50° correr, cotovelo 10–15°/90° | Print contact: braço oposto à perna da frente, nunca "urso andando" |
| 23 | Idle vivo 2–4 s | Respiração 1–2 cm, overlap cabeça/ombros, troca de peso | Dois prints 1 s apart: peito/ombros mudaram sutilmente, sem exagero |
| 24 | Pulo 5 tempos | Anticipation 0,12–0,20 s, land squash 0,15–0,25 s | Filmstrip: agacha antes de sair, absorve ao pousar, sem levitar |
| 25 | Agachar 35–45% | Cabeça a ~1,05–1,20 m, tronco 20–35°, transição 0,25–0,4 s | Print lateral agachado: joelho com volume, sem pinçar virilha, altura medida |
| 26 | Follow-through 2–4 frames | Cabelo/roupa/mochila atrasam e ultrapassam ao parar | Print ao parar de correr: cabelo/roupa ainda em movimento, corpo já parou |
| 27 | Casa herói 3,5–5k / fundo 0,5–3k tris | Casa do Charles detalhada, vizinhas leves, atlas 1024² único | Relatório de tris por casa; print da rua com telhado/muro/varanda lendo "Barnabé" |
| 28 | Janela rasa, vidro barato | Recuo 2–5 cm, fundo opaco, transparente só no herói | Print close: janela com profundidade sem buraco; sem overdraw de vidro empilhado |
| 29 | Hatch LOD0 2,0–3,4k tris | Jogador no topo, tráfego no piso; LOD1 ~40–50%, LOD2 ~15–25% | Relatório LOD0/1/2; print a 5 m/20 m/50 m sem "pulo" visível de LOD |
| 30 | Roda 12 lados, pivô no cubo | ~92 tris/roda, direção ±35°, portas com pivô na dobradiça | Print roda virada + porta aberta com Rafaela entrando; roda gira sem wobble |
| 31 | Cena RX 550 | <150–200 draw calls, <200–300 mil tris visíveis, static/instancing | Stats da engine no print da rua; fps alvo 30 confirmado só no playtest do usuário |
| 32 | Detalhe <10 px vira textura | Remover geometria invisível a 10 m / LOD1 | Print 1080p a 10 m: nada some que fazia falta; tris caíram sem perda visual |

---

## Resumo executivo (para a próxima rodada de modelagem)

1. **Proporção adulta travada:** 7,5 cabeças, landmarks conferidos, Charles ombros largos / Rafaela quadril
   presente — sem caricatura e sem infantilizar.
2. **Topologia que dobra:** 3 loops nas dobras, 4 no quadril, A-pose 40°, herói 6–9k tris.
3. **Quina com bevel + weighted normals + smooth by angle 30°** é o que separa modelado de primitiva;
   subdiv é ferramenta de bake, não de entrega.
4. **UV com texel density única** (512 px/m personagem, 256–512 casa/carro, atlas 1024², margem 8 px,
   checker conferido) e 1 material por asset.
5. **Rig enxuto** (25–35 bones, ≤4 pesos, stress test em print) e corretivo só onde o teste provar.
6. **Animação com conta:** `v = 2·passo/T`, 4 poses por passo, braço opõe perna, idle respirando,
   pulo com anticipation/squash, agachar a 35–45% da altura.
7. **Casa 3,5–5k tris (herói) e hatch 2,0–3,4k tris LOD0** com LOD1 ~45%, rodas de 12 lados, portas com
   pivô — cena da rua mirando <200 draw calls e <300 mil tris p/ os 30 fps na RX 550, com o veredito final
   sempre do playtest do usuário na máquina dele.
