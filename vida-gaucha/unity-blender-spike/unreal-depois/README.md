# Unreal Engine 4.27 — depois (frente futura, NÃO testado)

Estes assets foram modelados no Blender para o spike Godot/Unity, mas já saem
em **FBX** (formato que a Unreal 4.27 importa bem; GLB não é nativo nela),
escala em **metros**, esqueleto com nomes limpos. Quando a UE 4.27 estiver
instalada no PC, dá para reaproveitar tudo sem remodelar.

> ⚠️ Esqueleto **não testado** na Unreal — validar na primeira abertura.
> Nada aqui promete build Unreal; é só compatibilidade futura sem custo.

## Arquivos (pasta `../blender/exports/`)
- Personagens (rig + animações Idle/Walk/Run/Jump/Crouch): `charles.fbx`, `rafaela.fbx`
- Cenário: `casa_charles.fbx`, `casa_popular_a/b/c.fbx`,
  `comercio_padaria/mercadinho/farmacia.fbx`, `carro_hatch.fbx`,
  `arvore.fbx`, `poste.fbx`

## Importar na mão (UE 4.27)
1. Content Browser → **Import** → escolha o `.fbx`.
2. Personagem: marque **Skeletal Mesh** e **Import Animations**;
   *Skeleton* = None (cria um novo); *Import Uniform Scale* = 1.0
   (já está em metros; a Unreal trabalha em centímetros e converte).
   Confira se as animações entraram como AnimSequences separadas.
3. Cenário/carro: **Static Mesh**, *Combine Meshes* a gosto (combinar =
   menos draw calls, mas perde portas do carro separadas — para o carro,
   importe **sem** combinar se quiser animar as portas depois).
4. Materiais/texturas: FBX leva texturas embutidas; se algum material vier
   cinza, reaponte a textura PNG correspondente (pasta
   `../blender/environment/textures/` e `../blender/characters/textures/`).
5. Colisão: Static Mesh → *Collision Complexity* simples ou gere
   *Auto Convex Collision* no editor de mesh.

## Importar por script
`importar_assets_ue427.py` — rodar no **Output Log → Python** do editor
(ou *File → Execute Python Script*). Ajuste `FBX_DIR` para a pasta dos FBX.
Ele importa tudo para `/Game/VidaGaucha/Spike/` e posiciona uma rua de
amostra num level vazio. Comentado em português, feito para adaptar.

## O que reaproveita nas três engines
| Recurso | Godot | Unity | Unreal 4.27 |
|---|---|---|---|
| Modelos/texturas | GLB | FBX/GLB | FBX |
| Rig + animações | GLB (AnimationPlayer) | FBX (Animator) | FBX (AnimSequence/ABP) |
| Scripts de gameplay | GDScript (reescrever) | C# (reescrever) | Blueprint/C++ (reescrever) |
| Cena/mapa montado | não transfere | não transfere | remontar com os assets |
