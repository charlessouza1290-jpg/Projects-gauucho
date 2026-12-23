# Arquitetura e estrutura técnica

## Decisão

> **Nota v0.2:** o refinamento manteve Canvas 2D + JavaScript sem
> dependências (abre offline com dois cliques, leve para HD/RX 550),
> com chão pré-renderizado em canvas fora de tela, entidades ordenadas
> por profundidade e salvamento JSON versionado em `localStorage`.
> Os sprites foram recortados do atlas conceitual para
> `assets/sprites/` (um PNG por sprite, com transparência), o que já
> prepara a migração para atlas de produção/Phaser sem retrabalho de arte.
O protótipo usa Canvas 2D e JavaScript sem bibliotecas para reduzir atrito e garantir execução local. Para produção, recomenda-se Phaser 3 (renderização, câmera, input, tilemaps, física arcade) com TypeScript opcional. Desktop pode empacotar a mesma build web com Tauri ou Electron após validar os requisitos de distribuição.

## Módulos propostos para produção
- `boot/`: inicialização, carregamento de assets e configuração.
- `scenes/`: menu, mundo, interiores, inventário e pausa.
- `world/`: chunks, tiles, colisão, clima e ciclo dia/noite.
- `entities/`: player, infectados, NPCs e animais.
- `systems/`: combate, agricultura, crafting, necessidades, loot, som e salvamento.
- `ui/`: HUD, inventário, diálogos, mapa e configurações.
- `data/`: JSON de itens, receitas, NPCs, diálogos, crops e regiões.
- `assets/`: sprites, tilesets, áudio, fontes e animações.
- `tests/`: testes unitários e testes de gameplay.

## Estrutura entregue
```text
Colheita_Maldita/
├── index.html                 # jogo jogável standalone (v0.2)
├── README.md
├── GUIA-LEIGO.md
├── CHANGELOG.md
├── docs/
│   ├── GDD.md
│   └── ARQUITETURA.md
├── data/
│   └── mapa_inicial.json      # especificação de regiões e POIs
├── assets/
│   ├── sprites/               # sprites recortados do atlas (v0.2)
│   └── concept/               # pitch e atlas em versão leve (.jpg)
└── src/
    └── (reservado para modularização da versão Phaser)
```

## Padrões
- Coordenadas do mundo em tiles; conversão para pixels apenas na renderização.
- Tile base de 16 px; zoom inteiro.
- Chunks de 64x64 tiles com carregamento por proximidade.
- IDs estáveis para itens, entidades e POIs.
- Dados de conteúdo em JSON, lógica em módulos.
- Salvamento com `schemaVersion`.
- RNG com seed para eventos reproduzíveis.
- Não misturar lógica de UI com simulação.
- Atualização fixa de simulação (ex. 30 ticks/s) e renderização independente.

## Plano de migração
1. Validar o loop do protótipo.
2. Separar entidades, mapa, combate e HUD em módulos.
3. Migrar render/input para Phaser 3 mantendo dados JSON.
4. Adicionar Tiled para edição de mapas.
5. Empacotar desktop e testar builds nos dois alvos.
