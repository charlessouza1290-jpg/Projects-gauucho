# Colheita Maldita

RPG top-down pixel art de sobrevivência, fazenda e infectados no Vale de Santa Bruma. Elias, único sobrevivente de um acidente de avião, tenta viver, plantar, fabricar e proteger quem restou — com cutscenes, progressão de nível, 26 regiões, clima dinâmico com tempestades, chuva ácida e nuvem tóxica.

Repositório privado de backup e desenvolvimento, separado do Vida Gaúcha. A decisão do que será publicado vem depois, quando tudo funcionar.

## Estrutura

- **`jogo-v06/`**: versão mais recente do jogo (HTML/Canvas) + casca desktop Electron (`desktop/`)
- **`original/`**: protótipo original enviado pelo dono (GDD, pitch, código 0.1)
- **`ferramentas/`**: scripts Python/JS que geram sprites, animações, NPCs, armas e assets a partir do atlas conceitual do dono

## O que NÃO está neste snapshot (e onde está)

Este snapshot guarda só arquivos de texto/código (limite da ferramenta: 2.000 arquivos, 16 MiB UTF-8, sem binários). Ficaram de fora, guardados localmente:

- Sprites e imagens (.png/.jpg/.webp, ~780 arquivos na v06) — `workspace/colheita-maldita/v06/`
- Executáveis Windows e zips de entrega (v0.2–v0.5, ~100 MB cada) — `goals/colheita-maldita-refinamento-do-prot-tipo/files/*.zip`
- Atlas conceitual original, prints e GIFs de QA

Os sprites podem ser regenerados pelas ferramentas em `ferramentas/` a partir do atlas, ou restaurados dos arquivos locais. Binários grandes devem ir para GitHub Releases ou Git LFS numa etapa futura, se o dono decidir.
