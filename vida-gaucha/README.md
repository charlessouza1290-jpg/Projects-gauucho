# Vida Gaúcha

Jogo de mundo aberto de sobrevivência ambientado em Gravataí, RS — da Rua Esperança, no Barnabé, pela Av. Dorival Cândido até o Parque dos Anjos. Charles e Rafaela, casal protagonista, tentando mudar de vida pelos filhos Maria e Danilo, entre o caminho honesto (CLT/empreendedor) e o crime. Liberdade total, consequências reais.

Repositório privado de backup e desenvolvimento. A decisão do que será publicado vem depois, quando tudo funcionar.

## Frentes (projetos separados, mesma alma)

- **`pc-godot/` — Vida Gaúcha PC** (caminho principal): projeto Godot 4.3, executável Windows portátil otimizado para RX 550 4GB / 16GB DDR4 / Ryzen 3 3200G / HD, alvo 30 fps. Código, cenas em texto, dados OSM do Setor 1, créditos.
- **`navegador/` — Vida Gaúcha Navegador**: protótipo web leve (Three.js), implementação separada do PC. O código jogável vive no Space `vida-gaucha`; aqui ficam os dados OSM dos setores, créditos e licenças dos assets.
- **`unity-blender-spike/`**: spike Unity + modelagem Blender (personagens com esqueleto humano). Unity estacionada por decisão do dono; modelos do Blender servem para Godot e, no futuro, Unreal.
- **`docs/`**: lore (bible v2.0, roteiro de missões/diálogos/coletáveis), referências de Gravataí (comércios, cidade, YouTube), planejamento por setores 2x2 km, cronograma até 2027, auditorias e estudos de refinamento.

## O que NÃO está neste snapshot (e onde está)

Este snapshot guarda só arquivos de texto/código (limite da ferramenta: 2.000 arquivos, 16 MiB UTF-8, sem binários). Ficaram de fora, guardados localmente no workspace do projeto:

- Builds executáveis e zips de PC (v2.0–v4.2, ~30 MB cada) — `goals/jogo-de-mundo-aberto-em-gravata/files/*.zip`
- Modelos 3D binários (.glb/.fbx/.blend), texturas e imagens (.png/.jpg/.webp), áudio (.ogg), fontes (.ttf), ícone (.ico)
- Trailer e vídeos (.mp4), PDF ilustrado da lore, prints de QA
- Caches do Godot (`.godot/`), arquivos temporários e qualquer segredo/chave (nunca commitados)

Para restaurar uma build completa, juntar este código com os assets binários locais correspondentes. Binários grandes devem ir para GitHub Releases ou Git LFS numa etapa futura, se o dono decidir.

## Créditos e licenças

- Dados de mapa: © OpenStreetMap contributors (ODbL)
- Assets CC0/CC-BY conforme `pc-godot/CREDITOS.txt` e `navegador/assets-e-creditos/CREDITOS.md`
- Marcas famosas aparecem só como paródias estilo GTA; comércio local de Gravataí modelado a partir de referências, sem copiar assets protegidos
