# Colheita Maldita — protótipo 0.1

## Executar
1. Extraia a pasta.
2. Abra `index.html` em Chrome, Edge ou Firefox.
3. Não precisa instalar nada nem estar conectado à internet.

## Controles
- WASD ou setas: mover
- Shift: correr
- E: interagir, coletar madeira, colher e usar o poço
- Espaço: atacar
- F: plantar no primeiro canteiro vazio
- R: reiniciar

## Conteúdo atual
Protótipo funcional com mapa top-down, câmera seguindo o jogador, colisões simples, casa/celeiro, árvores coletáveis, horta, relógio, noite, fome/sede/energia, um infectado que persegue e combate corpo a corpo.

## Limitações honestas
- É uma prova de conceito, não um jogo completo.
- O mapa de teste é gerado por código e ainda não é o mapa grande final.
- O atlas PNG é uma referência visual conceitual; não possui grade uniforme validada para recorte automático.
- Ainda não há sistema completo de salvamento, NPCs, interiores, crafting, áudio, controle ou empacotamento desktop.
- O ciclo de cultivo é simplificado para demonstrar a mecânica.

## Próximas entregas recomendadas
1. Transformar o protótipo em projeto Phaser 3 modular.
2. Criar atlas de produção com células de 16x16 e spritesheets de personagem com 4 direções e animações.
3. Construir mapa Tiled por chunks 64x64.
4. Implementar inventário/crafting/save JSON.
5. Criar interiores e NPCs, depois eventos e hordas.
6. Testar navegador e empacotamento desktop.

Leia `docs/GDD.md` e `docs/ARQUITETURA.md`.
