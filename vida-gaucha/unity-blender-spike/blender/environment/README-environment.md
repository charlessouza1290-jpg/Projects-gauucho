# Cenário — spike Vida Gaúcha, rodada 2 (Blender)

Modelagem **100% autoral e procedural por script** (nenhum asset copiado de jogo;
Bah City é só inspiração de leitura: estilizado limpo e maduro). Texturas também
autorais, desenhadas por código com PIL — nenhuma textura de terceiros.

## Como reproduzir

```bash
python3 gen_textures.py                                   # texturas em textures/
blender -b --python build_environment.py                  # assets + exports + environment.blend
blender -b environment.blend --python render_environment.py   # renders Cycles em renders/
```

Blender 5.2.6 LTS headless; render de prova só em Cycles CPU (Workbench/Eevee
falham sem EGL neste ambiente). `build_environment.py` gera as texturas sozinho
se faltarem (chama o `python3` do sistema, porque o Python do Blender não tem PIL).

## Convenções

- Metros, **origem no chão (Z=0)** de cada asset, **frente = −Y** no Blender.
- GLB exportado Y-up (padrão glTF): a frente vira **+Z** no glTF. No **Godot**
  (frente = −Z), girar o nó importado **180° em Y** se quiser a convenção da
  engine; no Unity o FBX já sai com `axis_forward=-Z, axis_up=Y`.
- Cada asset é uma coleção com um Empty raiz com o nome do asset; peças são
  filhas dele (`casa_charles_telhado`, `carro_hatch_porta_esq` etc.).
- Portas dianteiras do carro são objetos separados com **pivô na dobradiça**
  (prontas p/ animação de abrir e p/ a Rafaela entrar no passageiro).
- Fios do poste abrangem **±7 m** (vão de 14 m): postes espaçados de 14 m
  encaixam fio com fio. Árvore/poste duplicados na rua de amostra são cópias
  vinculadas só de composição — não entram nos exports.

## Método (princípios do ESTUDO-MODELAGEM.md aplicados)

- Bevel 1 segmento (2 na carroceria/cabine do carro) nas quinas que pegam luz,
  0,8–4,5 cm conforme a peça; peça miúda (<10 px a 10 m) sem bevel, vira textura.
- Shade smooth com arestas **sharp acima de ~35°** (equivalente prático ao
  Smooth by Angle 30–35° do estudo, mas exporta limpo p/ GLB/FBX sem depender
  do modificador Geometry Nodes) + **Weighted Normal** (Face Area, weight 50,
  keep sharp) depois do bevel.
- UV por projeção em caixa com **texel density constante**: tile de 2 m nas
  superfícies grandes (telha, reboco, calçada, asfalto, grama ≈ 256 px/m com
  textura 512²), 1,2 m na madeira (tabuas de 15 cm).
- Janela rasa: marco em 4 peças + vidro recuado 3–5 cm + fundo escuro/cortina,
  sem buraco fundo; vidro é material próprio translúcido (alpha 0,30 casa/
  comércio, 0,55 carro com interior sugerido atrás).
- Carro por **extrusão de perfil lateral** com arcos de roda recortados no
  perfil e taper de largura (teto e nariz mais estreitos) — nada de caixa com
  rodas. Rodas de 14 lados com calota e furos, pivô no cubo.
- Materiais compartilhados entre assets (mesmo `vidro`, `ferro`, `calcada`…)
  p/ segurar draw calls; cada asset ainda tem muitos objetos-peça (ver
  limitações).

## Assets e triângulos

<!-- STATS -->

Exports individuais em `../exports/` (`casa_charles.glb` etc.), mais FBX de
`casa_charles` e `carro_hatch` p/ Unity (texturas embutidas). GLB embute as
texturas PNG; por isso casa/comércio pesam ~0,5–1,4 MB — em produção vale
compartilhar um atlas único entre os assets em vez de embutir por arquivo.

## Texturas procedurais (PIL, `gen_textures.py`)

| Arquivo | Tile | Uso |
|---|---|---|
| `telha_terracota/marrom/cinza.png` 512² | 2,0 m | telhados (8 colunas × 6 fileiras) |
| `madeira_clara/escura/porta.png` 512² | 1,2 m | andar superior, portas, cruzeta |
| `reboco_*.png` 512² (7 cores) | 2,0 m | paredes/muros/comércios |
| `calcada.png` 512² | 2,0 m | calçada, caminho, entrada de carro |
| `asfalto.png`, `grama.png` 512² | 2,0 m | rua de amostra, lotes |
| `toldo_*.png` 256² | ~0,9 m | toldos listrados |
| `placa_padaria/mercadinho/farmacia.png` 2048×256 | — | testeiras, nomes genéricos fictícios |
| `placa_carro.png`, `emblema_carro.png` | — | placa fictícia + nome paródia autoral "BRASILEIRINHO 1.0" |
| `numero_59/63/67/71.png` | — | número da casa no pilar do portão |

## Renders de prova (`renders/`, Cycles CPU 24 samples, olhados um a um)

`casa_charles_frente`, `casa_charles_34`, `casas_variantes`, `comercios`,
`carro_frente34`, `carro_traseira34`, `arvore_poste`, `rua_amostra`.

Defeitos achados olhando os renders e corrigidos com re-render no mesmo
ângulo: marco de janela/porta era caixa maciça tampando vidro e folha
(virou marco em 4 peças); texto da placa estourava a testeira e a proporção
espremia a fonte (canvas 8:1 + auto-fit); vitrine opaca escondia o interior
(vidro mais transparente, prateleiras/produtos reposicionados); faixa de
sujeira do reboco repetia como listra a cada tile (suavizada); UV da empena
esticava a madeira (projeção y/z).

## Limitações honestas

- **Muitos objetos-peça por asset** (dezenas a ~200): bom p/ editar/animar
  porta, ruim p/ draw call se importar cru. Antes de usar em cena de verdade:
  juntar por material (join) o que é estático, mantendo portas/rodas separadas.
- Sem LODs nesta rodada (o estudo pede LOD1 ~45% / LOD2 ~20%); tris atuais são
  o LOD0. Sem colliders — gerar caixas primitivas na engine.
- Vidro translúcido empilhado custa em GPU fraca; em rua cheia, trocar janela
  de fundo por textura opaca escura (como manda o estudo).
- Interior do carro/comércio é só sugerido (bancos, painel, prateleiras);
  não é interior jogável. Casa não tem interior.
- Texturas 512² embutidas por GLB duplicam peso entre assets; atlas
  compartilhado é o próximo passo de produção.
- FPS na RX 550 **não medido** aqui (VM sem GPU): orçamento de tris segue o
  estudo, mas o veredito é o playtest na máquina do usuário.
