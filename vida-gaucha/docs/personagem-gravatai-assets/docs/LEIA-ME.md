# Charlie — personagem de mundo aberto de Gravataí (v4)

Pacote de personagem 3D rigado em **pose neutra (A-pose)** com biblioteca de
animações, criado a partir da imagem de referência enviada: jovem magro de
cabelo preto longo e ondulado, cavanhaque, brinco, colar com pingente,
camiseta preta desgastada de metal, braços fechados de tatuagem com caveira,
munhequeiras com tachas, calça cargo preta e corrente de carteira.

> A estampa da camiseta é arte original inspirada na referência
> (lettering “GRAVATAI” + sigilo), não o logotipo de uma banda.

## Arquivos principais

- `models/GravataiBoy_Master_AllAnimations.glb` — personagem + **28 animações** em um arquivo só.
- `models/GravataiBoy_NeutralPose.glb` — só o personagem em A-pose, sem animações.
- `animations/*.glb` — cada animação separada, só com o esqueleto (mesmos nomes de ossos), para retargeting/importação individual.
- `textures/` — texturas JPG (tatuagem, camiseta, calça, cabelo, pele).
- `previews/` — pose neutra frente/lado/costas, hero em luz dourada, close do rosto, contact sheet das animações e turntable em GIF.
- `manifest.json` e `animations.csv` — lista de clipes, durações, loops e velocidades recomendadas.
- `source/build_character_assets.py` — código-fonte procedural que gera todo o pacote.

## Novidades da v4 (refino)

- Cabelo com mechas mais grossas, achatadas e em menor quantidade,
  menos efeito "dread de palito" e rosto mais aberto.
- Mangas e ombros mais enxutos, sem o efeito sino.
- Estampa da camiseta redesenhada com nitidez (lettering vermelho
  desgastado + sigilo), em vez do recorte fotográfico borrado.
- Tatuagem mais escura e tom de pele menos pálido nas mãos.

## Novidades da v3 (visual)

- Texturas derivadas da referência A-pose do Charlie: rosto, estampa da
  camiseta, tatuagem dos braços e cabelo vêm da imagem de referência,
  projetados nas UVs do modelo.
- Rosto sem geometria caricata de olhos/lábios: quem carrega a expressão
  é a textura, com o nariz e o cavanhaque mantendo volume.
- Cabeça um pouco menor e proporções mais adultas.

## Novidades da v2 (visual)

- Rosto remodelado: sobrancelha, íris marrom, pálpebras, nariz e lábios menores, cavanhaque só no queixo (sem barba cheia).
- Cabelo com muito mais mechas finas e onduladas, repartido no meio, caindo ao lado do rosto e passando dos ombros.
- Torso com cintura/peito anatômicos, dobras de tecido na camiseta e barra irregular; manga mais curta.
- Braços com taper muscular, tatuagem com sombreado em cinza, rosas, stippling e caveira maior.
- **Normal maps** em camiseta, calça, tatuagem, cabelo e pele para detalhe de superfície no motor do jogo.
- Previews com sombreamento suave, próximo do que o motor renderiza.

## Especificações

- Formato: **glTF 2.0 binário (.glb)**, texturas embutidas, materiais PBR.
- Escala: metros; altura aproximada de **1,84 m**; eixo Y para cima; personagem olha para **+Z**.
- Malha: 27,419 vértices, 48,104 triângulos, 12 primitivas/materiais.
- Esqueleto: 32 ossos (`Hips`, `Spine`, `Chest`, `Neck`, `Head`, braços com dedos, pernas com `Toe`), skinning com até 4 influências por vértice.
- Animações amostradas a **30 fps**, rotação por quaternion + translação do `Hips`.

## Animações

| Clipe | Duração | Loop | Root motion | Velocidade sugerida (m/s) | Uso |
|---|---:|---|---|---:|---|
| `Idle` | 4.00s | sim | in_place | — | Respiração e micro-movimentos. |
| `IdleLookAround` | 6.00s | sim | in_place | — | Idle olhando ao redor. |
| `Walk` | 1.00s | sim | in_place | 1.45 | Ciclo de caminhada no lugar. |
| `Run` | 0.72s | sim | in_place | 3.6 | Corrida no lugar. |
| `Sprint` | 0.58s | sim | in_place | 6.2 | Sprint no lugar. |
| `WalkBackward` | 1.05s | sim | in_place | 1.0 | Andar para trás. |
| `StrafeLeft` | 0.82s | sim | in_place | 1.25 | Deslocamento lateral para a esquerda do personagem. |
| `StrafeRight` | 0.82s | sim | in_place | 1.25 | Deslocamento lateral para a direita do personagem. |
| `TurnLeft` | 0.72s | sim | in_place | — | Passos de giro no lugar. |
| `TurnRight` | 0.72s | sim | in_place | — | Passos de giro no lugar. |
| `CrouchIdle` | 3.20s | sim | in_place | — | Agachado parado. |
| `CrouchWalk` | 1.15s | sim | in_place | 0.85 | Andar agachado. |
| `Jump` | 1.00s | não | forward_0.46m | — | Antecipação, salto, tuck e preparação de pouso. |
| `Fall` | 0.90s | sim | in_place | — | Queda livre em loop. |
| `Land` | 0.72s | não | forward_0.10m | — | Pouso com absorção. |
| `Vault` | 1.05s | não | forward_1.38m_up_0.48m | — | Parkour: apoiar a mão e passar por cima de muro/carro baixo. |
| `Mantle` | 1.20s | não | forward_0.68m_up_1.00m | — | Escalar borda e subir em telhado/muro. |
| `LadderClimb` | 1.10s | sim | in_place | — | Escada/grade em loop; mover o root pelo código. |
| `Swim` | 1.25s | sim | in_place | 1.5 | Nado crawl em loop. |
| `Pickup` | 1.35s | não | in_place | — | Agachar e pegar item do chão. |
| `Greet` | 1.60s | sim | in_place | — | Acenar/cumprimentar. |
| `Punch` | 0.58s | não | forward_0.06m | — | Soco direto com rotação de quadril. |
| `Kick` | 0.92s | não | forward_0.08m | — | Chute frontal. |
| `Sit` | 1.10s | não | in_place | — | Sentar e permanecer sentado no último frame. |
| `Drive` | 2.10s | sim | in_place | — | Dirigir: mãos no volante e olhar para os lados. |
| `UsePhone` | 2.40s | não | in_place | — | Olhar o celular. |
| `HitReact` | 0.72s | não | backward_0.03m | — | Reação a impacto. |
| `Death` | 1.80s | não | backward_0.48m_down | — | Queda para trás; último frame é o corpo no chão. |

## Como usar

### Three.js (jogo web atual)
```js
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
const gltf = await new GLTFLoader().loadAsync('GravataiBoy_Master_AllAnimations.glb');
scene.add(gltf.scene);
const mixer = new THREE.AnimationMixer(gltf.scene);
const actions = {};
for (const clip of gltf.animations) actions[clip.name] = mixer.clipAction(clip);
actions.Walk.play();
// no loop do jogo: mixer.update(delta);
```
Locomoção é **no lugar**: mova o objeto pai do personagem pela física do jogo
e troque `Idle/Walk/Run/Sprint` conforme a velocidade (veja
`recommended_speed_mps` no manifest). `Vault`, `Mantle`, `Jump` e `Land`
trazem translação de root autoral — desative o deslocamento por código
durante esses clipes ou some os dois com cuidado.

### Unity
Arraste o `.glb` para o projeto (com um importador glTF como o glTFast) ou
converta para FBX no Blender. Configure o rig como **Humanoid** mapeando os
nomes de ossos do manifest; os clipes separados em `animations/` servem para
montar o Animator Controller.

### Unreal
Importe o `.glb` (Interchange) como Skeletal Mesh; os clipes viram
Animation Sequences com os mesmos nomes. Crie um Blend Space 1D com
`Idle → Walk → Run → Sprint` usando as velocidades sugeridas.

### Blender
`Arquivo > Importar > glTF 2.0`. A A-pose é o bind pose; as ações aparecem
no Action Editor/NLA com os nomes dos clipes.

## Rota gratuita para um modelo mais realista (imagem → 3D)

O pacote inclui `previews/referencia_apose_para_ia3d.png`: o personagem de
corpo inteiro em A-pose, fundo limpo, pronto para enviar a uma IA de
imagem-para-3D. Também inclui `previews/referencia_video_3d.png`, com frames
do turntable em vídeo usado como referência de frente/perfil/costas.

Opções sem assinatura cara (verifique os limites atuais antes de usar):

- **TRELLIS.2 no Hugging Face** — demo gratuita com cota diária de GPU;
  exporta GLB texturizado.
- **Hunyuan3D 2.1 no Hugging Face** — demo gratuita com cota diária;
  exporta GLB/OBJ.
- **Tripo (conta gratuita)** — créditos mensais e exportações limitadas;
  confira a licença do plano gratuito.
- **Meshy (conta gratuita)** — downloads gratuitos limitados e sem textura
  no plano free atual.

Depois de baixar o GLB/OBJ gerado, envie o arquivo para o Muse: ele pode
limpar a malha, ajustar escala/origem, ligar o modelo neste mesmo esqueleto
de 32 ossos e reaproveitar as 28 animações deste pacote.

## Regenerar / ajustar

```bash
pip install numpy pillow
python3 source/build_character_assets.py
```
Proporções, cores, texturas e poses ficam no topo do script, em seções
comentadas. Editar e rodar de novo recria modelos, animações, previews e docs.
