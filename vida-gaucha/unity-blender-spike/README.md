# Vida Gaúcha — Spike Unity (Setor 1)

Protótipo comparável, pequeno e honesto, do Vida Gaúcha em Unity:
Rua Esperança (Barnabé, Gravataí/RS) com leve curva + uma quadra da
Av. Dorival, Charles (1,78 m) e Rafaela (1,66 m) jogáveis/trocáveis
com animação 100% procedural (sem clipes externos, sem "muletas").

**Estado:** projeto pronto para abrir/buildar — **não é build**.
A ativação da licença Unity Personal exige login do dono no Unity Hub
(evidência em `RELATORIO-SPIKE.md`). Enquanto isso, há um
**FALLBACK jogável (não-Unity)** em `fallback-godot/` com o mesmo
escopo, exportado para Windows.

## Como abrir (quando houver editor + licença)

1. Unity Hub → Installs → Install Editor → **6000.0.46f1** (LTS) com o
   módulo **Windows Build Support (Mono)**. Se o Hub oferecer versão
   mais nova da linha 6000.0, pode usar; os scripts usam APIs estáveis.
2. Projects → Add → esta pasta. Abrir `Assets/Scenes/Setor1.unity`.
3. Play. O mundo inteiro nasce do `Bootstrap` em runtime (a cena é
   mínima de propósito: câmera + Bootstrap).
4. Build: menu **Vida Gaúcha → Build Windows 64 (portátil)** →
   `Builds/VidaGaucha-Unity/VidaGaucha-Unity.exe` (zipar a pasta).
   Batch: `-batchmode -quit -buildTarget StandaloneWindows64
   -executeMethod BuildSpike.BuildWindows64Batch`.

Passo a passo sem jargão: `LEIA-ME-LEIGO.md`.

## Controles

WASD andar (relativo à câmera) · mouse orbita · Shift correr ·
Space pular (coyote+buffer) · C/Ctrl agachar · **T** trocar
Charles/Rafaela (o outro segue como companheiro) · **V** 1ª/3ª pessoa
(sobre-o-ombro, scroll = zoom) · **F1/F2/F3** presets
Eco 720p/sem sombra/70 m, Equilibrado 900p/sombra 512/100 m,
Visual 1080p/sombra 1024/120 m · Esc solta o mouse. Alvo: 30 fps.

## Arquitetura

- `Assets/Scripts/Prim.cs` — primitivas compostas + cache de materiais
  Standard (Built-in RP, zero pacotes externos) p/ static batching.
- `WorldBuilder.cs` — Setor 1 procedural (semente fixa): rua curva,
  avenida, casas populares (muro/portão/telha/caixa d'água/grade),
  casa do Charles (andar de madeira + sacada), comércio com placas,
  parada, postes/fios, árvores, carros, relevo leve.
  `StaticBatchingUtility.Combine` funde a cidade por material.
- `CharacterRig.cs` — corpo articulado em proporção adulta (~7,4
  cabeças), juntas reais ombro/cotovelo e quadril/joelho/tornozelo.
- `ProceduralAnimator.cs` — idle vivo, andar/correr com fase amarrada
  à velocidade/passada e seno achatado (pé de apoio sem deslize),
  braços relaxados opostos, quadril/tronco/cabeça, pulo, agachar.
  Parâmetros de ajuste fino no topo da classe.
- `PlayerController.cs` — ativo lê teclado; companheiro com steering
  + separação (hook NavMesh comentado p/ quando o setor crescer).
- `CameraRig.cs`, `Bootstrap.cs` (presets/HUD/fps), `Editor/BuildSpike.cs`.
- `fallback-godot/` — mesmo escopo em Godot 4.3 (projeto separado,
  **não** é o Godot principal), com QA automatizado (`-- --qa`).
- `tools/qa_static.py` — QA sem editor (51 checagens, ver
  `QA-RESULTADO.txt`). `tools/render_preview.py` — diagramas de
  layout/proporção/marcha em `previews/` (**não** são screenshots).

## Regras respeitadas

Nenhum asset externo; direção de arte limpa/estilizada apenas como
inspiração (nada copiado de outro jogo). Nada de estável/perfeito:
o veredito é o playtest na RX 550. Ver `COMPARATIVO-GODOT.md` e
`CREDITOS.md`.
