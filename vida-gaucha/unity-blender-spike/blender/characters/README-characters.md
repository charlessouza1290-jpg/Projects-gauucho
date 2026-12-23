# Personagens — Charles e Rafaela (rodada 2, spike Vida Gaúcha)

Dois personagens jogáveis derivados da **base fornecida pelo usuário**
(`../base-usuario/BASEmodel.blend`, Blender 2.82 — procedência registrada:
arquivo do usuário, metade de corpo + Mirror X, A-pose, armature de 53 bones).
Tudo é reproduzível por código, sem edição manual:

```bash
# texturas das camisetas (PIL, arte original fictícia)
python3 textures/make_textures.py
# constrói os dois, salva .blend e exporta GLB/FBX
blender -b --python build_characters.py -- all        # ou charles|rafaela
# renders de conferência (Cycles CPU, não salva nos .blend)
blender -b --python render_characters.py -- all       # ou charles|rafaela|duo [filtro]
```

## Saídas

| Arquivo | Conteúdo |
|---|---|
| `charles.blend` / `rafaela.blend` | rig + malhas + 5 actions (24 fps) |
| `../exports/charles.glb` / `rafaela.glb` | rig + actions, Y-up, metros, pés no chão, textura embutida |
| `../exports/charles.fbx` / `rafaela.fbx` | idem p/ Unity/Unreal (textura embutida) |
| `renders/*.png` | frente, 3/4, rosto, andando (lado), correndo, agachado, pulo, stress, dupla |

## Números (medidos no build final)

| | Charles | Rafaela |
|---|---|---|
| Altura (corpo / com cabelo) | 1,78 m / 1,82 m | 1,66 m / 1,71 m |
| Triângulos | **14.204** | **14.828** |
| Bones | 51 | 52 (extra: `Hair`) |
| Objetos de malha | 45 | 41 |
| GLB | ~0,98 MB | ~1,00 MB |
| FBX | ~4,14 MB | ~4,01 MB |

Actions (24 fps, no lugar — o jogo move a raiz):
`Idle` 1–49 (2,0 s, loop), `Walk` 1–21 (ciclo 20 f = 0,833 s),
`Run` 1–15 (ciclo 14 f = 0,583 s), `Jump` 1–37 (1,5 s, sem loop),
`Crouch` 1–25 (1,0 s, idle agachado, loop).

- **Walk ≈ 2,4 m/s:** balanço de coxa ±34°, perna ~0,85 m →
  passada ≈ 2·0,85·sen34° ≈ 0,95 m; ciclo = 2 passadas ≈ 1,90 m em 0,833 s ≈ **2,3–2,4 m/s**.
- **Run ≈ 5,6 m/s:** balanço ±52° → passada geométrica ≈ 1,34 m; com a fase de voo
  a passada efetiva alvo é ≈1,63 m; ciclo ≈ 3,26 m em 0,583 s ≈ **5,6 m/s**
  (se o jogo mover a raiz a 5,6 m/s, esperar leve deslize de pé — ajustar
  `swing`/cadência em `gait_keys` se incomodar no playtest).

## Método

1. **Limpeza da base:** aplica o Mirror, remove os 3 modificadores Armature mortos
   (`object=None`), remove constraints (IK das pernas + copy-rotation dos dedos) e os
   bones IK `hellikk.*`, remove 8 vertex groups órfãos (`Bone*`), limita a ≤4
   influências normalizadas, reescala p/ metros com pés no chão e origem no chão,
   assando a transformação nos dados (malha e bones).
2. **Rig renomeado** p/ padrão limpo, sem prefixo: `Hips, Spine, Chest, Neck, Head,
   Shoulder.L/R, UpperArm, Forearm, Hand, Thigh, Shin, Foot, Toe` + dedos
   `Thumb/Index/Middle/Ring/Pinky 1–3` (Rafaela: + `Hair`, filho de `Head`).
   Pesos da base mantidos (limpos). A-pose continua sendo a pose de descanso;
   as animações descem os braços naturalmente.
3. **Corpo:** deformação por função de altura/peso de bone — Charles magro de rosto
   fino; Rafaela com quadril/cintura/busto/coxa femininos sem caricatura; cabeça
   levemente menor (~7,5 cabeças); pinch do pescoço expandido no anel estrangulado.
   Malha contínua única (nada de esferas nas articulações), smooth by angle.
4. **Roupa como volume sobre o corpo:** offset por normal com falloff (camiseta,
   manga, calça, tênis) + materiais por zona (pele/camiseta/calça/tênis/sola/
   biqueira). UV da camiseta por projeção frontal; arte original gerada em PIL
   (`textures/`): Charles "MORTE LENTA — Tour do Sul 2026" (caveira+guitarra),
   Rafaela "NOITE ETERNA — Gravataí RS" (lua/estrelas/morcego). Sem marcas reais.
5. **Modelado novo por código** (skinned, bevel onde coube): olhos (branco/íris/
   pupila/brilho/pálpebra), sobrancelhas, nariz (dorso+ponta+narinas), lábios+boca,
   orelhas; Charles: cabelo curto (calota recortada pela linha do cabelo),
   cavanhaque+bigode+costeletas, brinco argola, cordão com pingente, bolsos cargo
   com aba/botão, corrente de carteira (curva com bevel, pesos Hips/Thigh), cinto;
   Rafaela: cabelo longo (calota + loft nas costas + mechas frontais, pesos
   Head→`Hair` com follow-through animado), delineado, blush, lábios, colar,
   pulseira, brincos; cadarços nos dois.
6. **Animação por código:** pose parametrizada (swing de membros, flexão de
   joelho/cotovelo, lean, bob/rotação de quadril, cabeça estabilizada, dedos com
   curl leve), com compensação da rotação dos ancestrais; keyframes com
   interpolação Bezier. Braços opostos às pernas, joelho dobra na passagem,
   toe-off, antecipação/squash no pulo, respiração/troca de peso no idle.
7. **Stress test** de deformação renderizado (`renders/*-stress.png`): ombro alto,
   cotovelo ~120°, joelho ~112° — sem colapso visível.

## O que veio da base × o que é novo

- **Da base do usuário:** topologia do corpo inteiro (2.399 verts / 4.776 tris
  avaliados), proporções gerais, mãos com dedos, pesos de skinning, estrutura do rig.
- **Novo:** limpeza/escala/renomeação, deformações de sexo/idade, rosto completo,
  cabelos, roupa (volume+materiais+texturas), acessórios, bone `Hair`,
  as 5 animações, exports e renders.

## Importação recomendada

### Unreal Engine 4.27 (futuro)
- Importar o **FBX** como **Skeletal Mesh** (marcar *Import Animations*),
  esqueleto novo criado a partir do FBX (raiz `Hips`, nomes limpos, sem prefixo).
- Escala já em **metros** (FBX exportado com `apply_unit_scale`; altura conferida
  na reimportação: 1,82 m/1,71 m com cabelo, escala do objeto = 1,0).
  Não aplicar escala extra no import (Import Uniform Scale = 1,0).
- As 5 animações vêm como sequências separadas (`Idle/Walk/Run/Jump/Crouch`);
  marcar *Loop* em Idle/Walk/Run/Crouch no Animation Blueprint/sequência.
- Sem root motion (animações no lugar): mover o personagem pelo CharacterMovement.
- Materiais: FBX traz os materiais por zona; a textura da camiseta vai embutida —
  conferir no import se o material da camiseta pegou a textura (senão, reaplicar
  `textures/camiseta_*.png` manualmente).

### Unity
- **Generic** é o caminho seguro (rig com nomes próprios, bone extra `Hair` na
  Rafaela, dedos completos). Importar o FBX, *Animation Type: Generic*,
  clipes já separados pelas actions; marcar *Loop Time* em Idle/Walk/Run/Crouch.
- **Humanoid** também é viável, mas exige conferir o mapeamento do Avatar
  (nomes são `UpperArm.L` etc., não `LeftUpperArm` — mapear manualmente
  Hips/Spine/Chest/Neck/Head/braços/pernas/dedos; o bone `Hair` fica fora do
  Humanoid e perde o follow-through nesse modo).
- Escala em metros, pés no chão: *Scale Factor* 1,0.

### GLB (Godot/web)
- Y-up, metros, skins + 5 animações nomeadas, textura embutida. No Godot,
  importar como cena com AnimationPlayer; loops conforme acima.

## Limitações honestas

- Rosto/cabelo são estilizados e legíveis, não realistas: cabelo é calota+mechas
  (sem cards/fios), franja com borda geométrica; Rafaela tem mechas frontais
  retas ("cortina") e massa das costas em loft único.
- Roupa é volume sobre o corpo contínuo (sem malha separada nem simulação de
  tecido); gola/manga são zonas de material — a borda pode serrilhar de perto.
- Mãos vêm da base (dedos existem e dobram, sem unha/detalhe fino).
- Sem shape keys faciais (sem piscar/fala); maquiagem da Rafaela é geometria leve.
- Animação é procedural por keyframes de código (sem mocap, sem IK de pé no chão):
  em terreno irregular pode haver flutuação/deslize de pé; Run a 5,6 m/s idem.
- FBX grande (~4 MB) por embutir textura e bake de todas as actions em todos os
  bones; GLB (~1 MB) é o formato leve.
- Qualidade final (fps/look na RX 550) só o playtest do usuário confirma.
