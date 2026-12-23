# Setores OSM — corredor parada 59 → Parque dos Anjos (Vida Gaúcha)

## Atribuição e licença (obrigatório)

**© OpenStreetMap contributors** — dados sob **Open Data Commons Open Database License (ODbL) 1.0**: https://opendatacommons.org/licenses/odbl/ · Fonte: https://www.openstreetmap.org/copyright

Manter "© OpenStreetMap contributors" nos créditos do jogo e no rodapé do mapa; respeitar o share-alike da ODbL para bases derivadas. Só dados OSM foram baixados (nenhum código de plugin). Ver também `../FONTE-LICENCA.md`.

## Cobertura

- Corredor oeste→leste: lon **-51.108 → -50.945** (≈ **15,7 km**), bairros dos dois lados da Av. Dorival Cândido Luz de Oliveira (no OSM a Dorival vai de lon -51.076, parada 59/divisa Cachoeirinha, até -50.995, Centro; a leste o eixo vira Av. Ely Corrêa / Antônio Gomes Corrêa rumo ao Parque dos Anjos).
- Latitude coberta por setor entre -29.972 e -29.892 (faixas variam; ver tabela).
- Total: **6143 ways** somando setores (**5.206 osm_id únicos**, 2.013 nomes de rua únicos; 812 ways aparecem em 2 setores nas faixas de sobreposição — **deduplicar por `osm_id` ao carregar**), **1262 KB** de GeoJSON, **~159 KB gzip** — leve pra web com carregamento progressivo.
- Lacunas conscientes: faixa sul lon -51.068→-51.031 abaixo de lat -29.946 (fundo de Parque Olinda/São Luiz) só parcial; leste de lon -50.945 e norte de -29.892 fora do escopo. Ways que cruzam a bbox vêm inteiras do Overpass (geometria pode passar um pouco da caixa — bom pra continuidade das avenidas).

## Setores

| Arquivo | bbox (sul, oeste, norte, leste) | Ways | Nomeadas / nomes únicos | Tamanho | gzip |
|---|---|---|---|---|---|
| `00-barnabe.geojson` | -29.9464926, -51.0729443, -29.9105602, -51.0314829 | 1182 | 964 / 603 | 238 KB | 30 KB |
| `01-parada-59.geojson` | -29.96, -51.108, -29.9, -51.068 | 1575 | 1302 / 769 | 327 KB | 41 KB |
| `02-morada-do-vale.geojson` | -29.92, -51.072, -29.892, -51.03 | 778 | 563 / 339 | 158 KB | 20 KB |
| `03-centro.geojson` | -29.96, -51.035, -29.905, -50.985 | 1697 | 1141 / 619 | 351 KB | 44 KB |
| `04-parque-dos-anjos.geojson` | -29.972, -50.99, -29.932, -50.945 | 612 | 382 / 227 | 126 KB | 16 KB |
| `05-rincao-da-madalena.geojson` | -29.935, -50.99, -29.895, -50.945 | 299 | 125 / 101 | 61 KB | 8 KB |

### 00-barnabe.geojson
- Spawn / Rua Esperança; São Vicente, Vila Branca, Santa Fé, Vera Cruz, Parque Olinda (parcial). Derivado simplificado de `../gravatai-barnabe-ruas.geojson` (original intacto, 379 KB, com `service`).
- Ruas-chave: Av. Dorival Cândido (28 ways), Av. Senador Nei Brito, Av. Anchieta, Av. José Bonalume, Av. Marechal Rondon, Rua Esperança, Av. Brasil, Av. Barnabe.
- Pontos: 6387 → 2925 após simplificação. `osm_timestamp`: 2026-12-22T20:49:55Z.

### 01-parada-59.geojson
- Extremo oeste do corredor, divisa com Cachoeirinha: Bom Princípio, Vila Rica, Parque da Matriz, Vale Ville, São Judas Tadeu (+ lado Cachoeirinha: Fátima, Vista Alegre, Navegantes).
- Ruas-chave: Av. General Flores da Cunha (37, lado Cachoeirinha), Av. Dorival Cândido (9, início na parada 59), Av. Fernando Ferrari, Av. Frederico Augusto Ritter, Av. Caí, Freeway.
- Pontos: 8919 → 3954 após simplificação. `osm_timestamp`: 2026-12-22T20:56:01Z.

### 02-morada-do-vale.geojson
- Faixa norte sobre o setor Barnabé: Morada do Vale I/II/III, Parque Ipiranga, Tom Jobim, Rondon, Águas Claras, Planaltina, Bonsucesso.
- Ruas-chave: Rodovia Mário Quintana / ERS-118 e laterais (46), Av. José Bonalume, Av. Marechal Rondon, Rua Otávio Schemes, Estrada Pauluzzi, Av. Anchieta.
- Pontos: 4598 → 1967 após simplificação. `osm_timestamp`: 2026-12-22T20:56:01Z.

### 03-centro.geojson
- Barnabé (nó OSM), São Geraldo, Jansen, Salgado Filho, Santa Cruz, Centro, Dom Feliciano, Oriçó; sul até Passo das Pedras.
- Ruas-chave: Av. Dorival Cândido (24, trecho final até o Centro), Av. Centenário, Av. Plínio Gilberto Kroeff, Estrada Itacolomi, Rua Dr. Luiz Bastos do Prado, Av. Brasil, Freeway/ERS-118.
- Pontos: 9081 → 4569 após simplificação. `osm_timestamp`: 2026-12-22T20:57:00Z.

### 04-parque-dos-anjos.geojson
- Sudeste, além das pontes: Parque dos Anjos, Passo dos Ferreiros, Girassol, Dona Mercedes, Moradas do Sobrado, Bela Vista, Mato Alto.
- Ruas-chave: Av. Ely Corrêa (14), Av. Antônio Gomes Corrêa (14), Av. Marechal Hermes da Fonseca, Rua Aristides d'Ávila, Av. São João Batista, Freeway.
- Pontos: 3360 → 1663 após simplificação. `osm_timestamp`: 2026-12-22T20:57:00Z.

### 05-rincao-da-madalena.geojson
- Nordeste: Rincão da Madalena, Nova Conquista, Auxiliadora, Timbaúva, Moradas Parque do Lago. Setor mais esparso no OSM (só 125/299 ways nomeadas) — conferir com referência local antes de nomear ruas no jogo.
- Ruas-chave: Estrada Fazenda Timbaúva, Estrada Vânius Abílio dos Santos, Estrada Etamar Osmério Soares, Rua Lino Estácio dos Santos (ligação Parque dos Anjos↔Rincão).
- Pontos: 1784 → 918 após simplificação. `osm_timestamp`: 2026-12-22T20:58:01Z.

## Ordem de carregamento progressivo (recomendada)

A partir do spawn (Rua Esperança, setor Barnabé), por proximidade:
1. `00-barnabe.geojson` (238 KB, gzip 30 KB)
2. `03-centro.geojson` (351 KB, gzip 44 KB)
3. `02-morada-do-vale.geojson` (158 KB, gzip 20 KB)
4. `01-parada-59.geojson` (327 KB, gzip 41 KB)
5. `04-parque-dos-anjos.geojson` (126 KB, gzip 16 KB)
6. `05-rincao-da-madalena.geojson` (61 KB, gzip 8 KB)

Carregar o próximo setor quando o jogador se aproximar da borda do atual; deduplicar por `osm_id` (sobreposições são intencionais, pra não abrir buraco na costura).

## Como foi gerado (2026-12-22, sem login)

Overpass QL por setor (bbox da tabela):

```overpassql
[out:json][timeout:180];
way["highway"~"^(motorway|trunk|primary|secondary|tertiary|unclassified|residential|living_street|pedestrian|footway|path|cycleway|busway|motorway_link|trunk_link|primary_link|secondary_link|tertiary_link)$"](sul,oeste,norte,leste);
out geom;
```

- Endpoints públicos: `overpass-api.de` funcionou para parada-59, parque-dos-anjos e rincao (e deu HTTP 502 em morada-do-vale e centro, que vieram do mirror `maps.mail.ru/osm/tools/overpass`); o mirror deu 504 numa sonda inicial. Sem polling: 1 query por setor, com pausa entre elas.
- Só `highway` (sem prédios/POIs). Fora de propósito, pra leveza: `service` (acessos/estacionamentos), `track`, `steps`, `proposed`, `construction`. Se vielas/becos das vilas fizerem falta, baixar `footway/path` já está incluído; `service` pode vir numa rodada futura.
- Simplificação: coordenadas arredondadas a 5 casas (~1 m), Douglas–Peucker tolerância ~5 m, duplicatas consecutivas removidas, JSON compacto. Propriedades mantidas: `osm_id`, `highway`, `name`, `ref`, `oneway`, `maxspeed` (quando existem). Cada arquivo traz `attribution`, `license`, `source`, `osm_timestamp` e `bbox` no topo.
- `00-barnabe.geojson` é o setor Barnabé já existente passado pelo mesmo simplificador (1.370 → 1.182 ways ao sair `service` etc.; 379 → 244 KB); o arquivo original `../gravatai-barnabe-ruas.geojson` continua intacto como fonte completa.
