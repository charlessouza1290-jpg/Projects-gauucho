# Vida Gaúcha — Plano de setores 2x2 km

Método do usuário (22/12/2026): modelar rua por rua, entregar 2x2 km por build;
setor pronto, depois expandir ligando um ao outro até a build final (~15 km,
parada 59 → Parque dos Anjos). Costura contínua entre setores, sem barreira
invisível: ruas que cruzam a borda continuam, trânsito/NPC/Sogil atravessam,
carregamento progressivo com LOD/silhueta no setor vizinho.

## Setores (dados OSM em vida-gaucha-assets/osm/setores/)
1. **Setor 1 — Barnabé/Rua Esperança/Dorival próximo (2x2 km)** — protótipo.
   Spawn casa de madeira, malha orgânica, paradas próximas, comércios do trecho.
2. Centro (Dorival final, Matriz, Hospital Dom João Becker, praças).
3. Morada do Vale (mercado, farmácias, entregas).
4. Parada 59 / divisa Cachoeirinha (início do corredor).
5. Parque dos Anjos (Ely Corrêa, Cristo Rei, destino crime).
6. Rincão da Madalena (território facção, respeito aos moradores).

## Regras de costura
- Cada setor nasce jogável e fechado; borda com saída legível, nunca rua morta.
- Ao abrir setor novo, ruas de fronteira são ligadas nas duas pontas e testadas
  atravessando a pé e de carro (QA jogando, screenshot na costura).
- Instancing/culling por setor; setor vizinho em LOD, distante descarregado.
- Fonte do traçado: © OpenStreetMap contributors, ODbL (atribuição nos créditos).
