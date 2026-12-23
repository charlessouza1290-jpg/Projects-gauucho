# Fonte e licença — ruas de Gravataí (Barnabé / Rua Esperança / Dorival)

## Atribuição obrigatória

**© OpenStreetMap contributors**

Dados de ruas obtidos do OpenStreetMap, disponíveis sob a
**Open Data Commons Open Database License (ODbL) 1.0**:
https://opendatacommons.org/licenses/odbl/

- Fonte: https://www.openstreetmap.org/copyright
- Qualquer uso/distribuição do jogo (ou de mapa derivado destes dados) deve
  manter a atribuição "© OpenStreetMap contributors" e respeitar a ODbL
  (share-alike para bases de dados derivadas). Colocar nos créditos do jogo
  e, se possível, numa tela de créditos/rodapé do mapa.
- Somente **dados** OSM foram baixados. Nenhum código de plugin
  (ex.: Real World Level Builder ou similar) foi copiado, baixado ou usado.

## Arquivo gerado

- `gravatai-barnabe-ruas.geojson` — 387.507 bytes (~379 KB, < 2 MB)
  - GeoJSON `FeatureCollection`, 1.370 features `LineString` (1 por way OSM)
  - Propriedades mantidas: `osm_id`, `highway`, `name`, `ref`, `oneway`,
    `surface`, `lanes`, `maxspeed`, `access`, `bridge`, `tunnel` (quando existem)
  - Coordenadas `[lon, lat]` arredondadas para 6 casas decimais (~0,1 m),
    duplicatas consecutivas removidas, JSON compacto (sem espaços)
  - Campos no topo do arquivo: `attribution`, `license`, `source`,
    `osm_timestamp`, `bbox`
- `ruas-nomeadas.txt` — contagem por nome (971 ways nomeadas, 608 nomes únicos)

## Área e query usada

Centro aproximado informado: `-29.9285264, -51.0522136`
(Barnabé/Santa Cruz, Gravataí/RS), raio ~2 km.

Bounding box calculada (sul, oeste, norte, leste):
`-29.9464926,-51.0729443,-29.9105602,-51.0314829`

Query Overpass QL executada via `curl` (sem login):

```overpassql
[out:json][timeout:90];
(
  way["highway"](-29.9464926,-51.0729443,-29.9105602,-51.0314829);
);
out geom;
```

Comando (forma geral):

```bash
curl -A "VidaGaucha-OSM-fetch/1.0 (educational game, ODbL attribution)" \
  --data-urlencode "data@overpass_query.txt" \
  https://maps.mail.ru/osm/tools/overpass/api/interpreter
```

### Endpoints tentados em 2026-12-22

1. `https://overpass-api.de/api/interpreter` — **HTTP 502** (servidor lotado,
   fila cheia; resposta pedia retry com backoff).
2. `https://overpass.kumi.systems/api/interpreter` e
   `https://overpass.private.coffee/api/interpreter` — erro de runtime do
   servidor (`osm3s_osm_base` não encontrado).
3. `https://maps.mail.ru/osm/tools/overpass/api/interpreter` — **sucesso**
   (mirror público do Overpass, mesmos dados OSM):
   HTTP 200, 876.492 bytes brutos, `Overpass API 0.7.62.4`,
   `timestamp_osm_base: 2026-12-22T20:49:55Z`,
   copyright retornado: "The data included in this document is from
   www.openstreetmap.org. The data is made available under ODbL."

Observação: o Overpass retorna a geometria completa das ways que cruzam a
bbox, então alguns trechos (ex.: Av. Dorival, ERS-118) se estendem um pouco
além da caixa — útil para continuidade das avenidas no mapa do jogo.
Bbox real da geometria retornada: lon -51.078759 a -51.026743,
lat -29.952239 a -29.899237. Total: 7.242 pontos.

## Resultado (contagens)

- Ways `highway` retornadas: **1.370** (todas viraram features)
- Ways com nome: **971** | Nomes únicos: **608**
- Por tipo `highway`: residential 726, service 187, tertiary 180,
  secondary 138, primary 64, footway 26, primary_link 17,
  secondary_link 14, path 9, unclassified 3, trunk 3, trunk_link 2, dummy 1

### Ruas-chave conferidas

- **Rua Esperança** — 1 way (osm_id 174506881, residential, asphalt, 13 pontos,
  de [-51.039918, -29.933508] a [-51.036212, -29.932303])
- **Avenida Dorival Cândido Luz de Oliveira** — 28 ways (primary, oneway,
  ref ERS-020 em trechos, maxspeed 60 em trechos)
- **Avenida Brasil** — 1 way (secondary, oneway); também Rua Assis Brasil,
  Rua Vidal Brasil e Rua Brasiliano (1 way cada)
- **Avenida Barnabe** (grafia sem acento no OSM) — 8 ways
- **"Rua Vinte e Três" não consta com esse nome** nesta área/dados OSM —
  o mais próximo é **Rua 23 de Julho** (1 way). Se a "Vinte e Três" do bairro
  tiver outro nome oficial/no OSM, vale conferir com referência local do usuário
  antes de nomear no jogo.
- Outros nomes frequentes: Avenida Senador Nei Brito (17), Avenida Anchieta (16),
  Avenida José Bonalume (13), Avenida Marechal Rondon (12),
  Rua Senador Teotônio Vilella (11), Avenida dos Estados (9),
  Avenida Andaraí (8), Avenida Gravataí (8), Rua Otávio Schemes (8),
  Estrada Itacolomi (7). Lista completa em `ruas-nomeadas.txt`.

## Como atualizar depois

Repetir a query acima (preferir `overpass-api.de` com backoff se voltar;
mirror público como alternativa), regenerar o GeoJSON com o mesmo
arredondamento/propriedades e atualizar `osm_timestamp` e este arquivo.
Não fazer polling frequente nos endpoints públicos.
