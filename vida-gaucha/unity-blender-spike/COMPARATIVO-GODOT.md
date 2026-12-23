# Comparativo — Spike Unity x Godot (Setor 1)

Critérios combinados: abertura, fps/frame time, draw calls, tamanho
do pacote, qualidade de animação dos dois personagens, reconhecimento
da rua. **Só o playtest na RX 550 fecha esses números** — abaixo está
o que já dá pra afirmar e o que ainda é estimativa.

| Critério | Godot (principal, v3.9/v4.0) | Spike Unity (projeto) | Fallback jogável (Godot, este spike) |
|---|---|---|---|
| Abertura | zip ~31 MB, exe portátil | sem build ainda (licença) | exe único 84 MB (pck embutido), portátil |
| fps / frame time | alvo 30 fps, veredito pendente na RX 550 | estimativa: cena pequena, Built-in RP, static batching; **não medido** | 7–10 fps no render por software da VM (llvmpipe) — **não representa** a RX 550 |
| Draw calls | medidos em probe nas frentes web/PC (dezenas–centenas) | ~900 renderers antes do batch; fundidos por material → esperado dezenas (**confirmar no Profiler**) | 647 medidos no QA (sombra ortogonal, preset Equilibrado); Eco sem sombra cai bastante |
| Tamanho | projeto 7,13 MB; zip 31 MB | projeto < 1 MB (tudo procedural); build Mono típico 60–100 MB (estimativa) | projeto < 1 MB; exe 84 MB |
| Animação Charles/Rafaela | articulada procedural, correções em andamento | mesma matemática do fallback: fase amarrada à passada + seno achatado; deslize estimado 0,13 m/s andando, 0,60 correndo (modelo simplificado) | idem, **visto em prints**: andar/correr/pular/agachar/troca funcionam; braços relaxados, joelho/cotovelo dobrando |
| Reconhecimento da rua | Setor 1 OSM 2×2 km, Barnabé reconhecível em evolução | recorte pequeno: Esperança curva + 1 quadra da Dorival, casa do Charles c/ madeira+sacada, comércio, parada | mesmo recorte, **visto em prints** |

## Leitura honesta

- A Unity **não resolve sozinha** draw calls nem cidade pesada: o que
  segura o spike é cena pequena + materiais compartilhados + batch.
  Animator/IK e NavMesh dela ajudariam quando houver modelo rigado e
  setor maior — neste spike a animação é procedural nos dois motores,
  então a comparação de animação é da matemática, não do motor.
- O custo real da Unity aqui é operacional: editor de ~5 GB de
  download, pesado no HD/RX 550, licença amarrada à conta. O Godot
  já entrega exe portátil hoje.
- Decisão sugerida: manter Godot como caminho principal; usar este
  spike Unity como laboratório comparável quando a licença ativar,
  medindo os mesmos critérios no mesmo trecho de rua.
