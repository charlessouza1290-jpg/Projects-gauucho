# Vida Gaúcha — Estudos de Refinamento Profissional

Data: 2026-12-22. Conversa dedicada de estudos pedida pelo usuário: YouTube, cursos gratuitos,
testes práticos, tudo para nível profissional. Inclui visual, mecânicas, mapa/performance/QA,
física, mecânica corporal, colisões, física/mecânica de mundo, tempo, clima procedural e
dia/noite cíclico. Regra permanente: ajustar, refinar, corrigir, testar como jogador, retestar
no mesmo ponto, só entregar jogável. GTA VI é só régua de qualidade/mecânica simplificada,
nunca cópia de assets/código/mapa.

Detalhe por frente em `hidden_files/estudos-refinamento/01..05`. Este documento é o plano
consolidado que as rodadas devem seguir.

## Auditoria da v2.9 (código real, não opinião)

- Arquivo único `main.gd` com 3.011 linhas monta cidade, personagem, NPC, veículo, HUD e QA.
  Tudo com caixa/cilindro/esfera unitários escalados; textura procedural 128×128 sem normal/
  roughness; saturação do ambiente em 1.12 (aumentada); sem MultiMesh, sem NavigationAgent,
  sem AnimationTree, sem partículas GPU, occlusion culling desligado, MSAA desligado.
- Movimento é velocidade instantânea (`dir * speed`, andar 4.6 e sprint 8.6 m/s), giro por
  lerp rápido, agachar achata o corpo (`scale.y = 0.76`). Não há aceleração/inércia de verdade.
- Câmera é posição calculada sem colisão: atravessa parede/muro. Não há SpringArm.
- Relógio avança (1h = 20min reais) mas o sol nunca se move: não há ciclo dia/noite visual.
  Clima é enum sol→nublado→chuva com troca instantânea de energia do sol/fog e chuva CPU de
  420 partículas; chão não molha, não há poça, vento, raio ou cerração.
- Polícia e NPC se movem em linha reta por posição, sem navmesh, sem linha de visão real.
- Carro é CharacterBody com velocidade escalar; batida inclina o corpo e solta fumaça, sem
  amassado, sem grip, sem transferência de peso.

Conclusão: não é falta de esforço, é o método que chegou no teto. Refinar = trocar método
em camadas, com teste prático provando cada camada, sem expandir mapa antes do Setor 1
ser reconhecido pelo usuário.

## Limites duros verificados (Godot 4.3 Compatibility / RX 550)

- Sem SSAO, SSIL, SDFGI, VoxelGI, SSR, fog volumétrico e nó Decal. Com fog comum, tonemap
  Filmic/ACES, glow simplificado, adjustments e MultiMesh.
- Instancing automático só existe no Forward+; no Compatibility, repetido exige MultiMesh
  manual (por chunk, senão mata culling) ou merge por quadra/material.
- Máx. ~8 Omni + 8 Spot por mesh; poste = emissivo + pool de 12–24 luzes reais próximas.
- Sem interpolação física 3D no 4.3 (chegou no 4.4): manter 60 physics ticks.
- Jolt não vem no 4.3 e é experimental no 4.4: ficar em GodotPhysics e só avaliar em branch
  comparativa medida.
- Orçamento de trabalho RX 550 (validar no PC do usuário): 300–600 draw calls visíveis
  (teto 800), 0,5–0,9M triângulos (teto 1,2M), VRAM ≤1,5GB, 1 sombra direcional curta,
  atlas 1024/2048, física só perto do jogador, carga de chunk ≤2–4ms/frame.

## As cinco frentes em uma frase cada

1. **Visual maduro:** infantil = saturação alta em área grande + valor achatado + silhueta
   caixa/bolinha + material sem desgaste + luz sem contato + rua sem camada brasileira.
   Correção barata primeiro: paleta dessaturada, escada de valores, tonemap/fog, contato
   falso, kit modular com beiral/esquadria/rodapé, textura procedural de 3 frequências com
   desgaste físico, poste+fios+meio-fio, árvore irregular.
2. **Mecânicas/animação/câmera/IA:** peso não é input lag — reação em ≤2 frames, aceleração
   e parada com passo de ajuste, giro dependente da velocidade, pé sem deslizar
   (<0,15 m/s no apoio), câmera com estados e colisão, NPC por anéis de simulação,
   testemunha como sistema, polícia vai ao último local conhecido.
3. **Mapa/performance/QA:** setor 2×2km é unidade de autoria, runtime carrega chunks de
   128–256m; auditoria automática detecta rua sem saída indevida, rua entrando em prédio,
   objeto órfão, flutuando/enterrado, collider faltando e spawn em geometria; rota de
   auditoria rua por rua com print antes/depois no mesmo ponto.
4. **Física/corpo/colisões:** híbrido CharacterBody cinemático + RigidBody seletivo +
   shapes primitivos + ray/shape cast; autostep até 0,38m, vault até 1,15m, mantle até
   2,05m, layers nomeadas, muro de colisão ≥0,20m contra tunneling, ragdoll só em impacto
   grave, amassado visual separado do collider.
5. **Mundo/tempo/clima/dia-noite:** uma simulação única — relógio único, clima como vetor
   contínuo gaúcho (mormaço, garoa, temporal, minuano, cerração, geada leve; sem neve),
   sol do hemisfério sul, keyframes por hora, chuva falsa perto da câmera, chão molhado e
   poça com atraso, vento global único, raio com trovão atrasado pela distância.

## Ordem de refinamento (cada rodada termina em teste, não em promessa)

- **R1 Controle e câmera:** aceleração/frenagem/giro com peso, coyote/buffer, landing,
  lean, SpringArm com shape e layer própria, shoulder swap, FOV por estado.
  Aceite: reação ≤2 frames; parada de sprint 0,35–0,60s; giro 180° em arco; câmera nunca
  atravessa parede em giro 360° encostado no muro.
- **R2 Paleta e luz:** dessaturar, escada de valores, Filmic vs ACES no mesmo ponto, fog,
  contato falso sob beiral/base. Aceite: teste grayscale lê planos; nenhuma área grande
  saturada; print antes/depois na Rua Esperança.
- **R3 Kit de casa e rua brasileira:** beiral/testeira, esquadria/grade/peitoril, rodapé de
  umidade, textura 3 frequências, meio-fio/calçada em placas, poste+transformador+fios,
  árvore irregular. Aceite: silhueta em preto não lê caixa+bolinha; FPS do trajeto não cai
  mais de 5% sem justificativa visual.
- **R4 Auditoria de mapa:** validador automático + rota rua por rua do Setor 1, corrigir e
  retestar cada ponto sinalizado. Aceite: zero rua em prédio, zero beco indevido, zero
  objeto órfão/flutuando, zero spawn quebrado.
- **R5 Corpo físico:** layers nomeadas, cápsula/snap/autostep, agachar com checagem de teto,
  empurrar por massa, vault/mantle cotidiano, queda por velocidade de impacto, tropeço.
  Aceite: meio-fio sobe sem pular; porta 0,80m passa limpo; nada voa ao empurrar.
- **R6 Relógio, céu e clima contínuo:** WorldClock único, sol/lua por keyframe, postes em
  pool, clima gaúcho com transição suave, molhado/poça com atraso, áudio em camadas.
  Aceite: matriz de prints por hora/clima legível; chuva não liga no máximo de uma vez;
  noite nunca preta; perda de FPS na chuva <15–20% no p95.
- **R7 Vida:** rotinas com microações, anéis de simulação, testemunha→ligação→polícia ao
  último local, comércio/ônibus por agenda. Aceite: crime sem testemunha não gera estrela;
  10 NPCs por 3min nenhum preso; espera de ônibus jogável.
- **R8 Carro e skate:** comparativo VehicleBody vs arcade raycast, grip/peso, entrar/sair
  sem teleporte, amassado limitado, skate com momentum. Aceite: curva 90° a 30/50/70,
  freada reta, batida proporcional sem tunneling, entrar no carro 10/10.
- **R9 Performance e regressão:** merge por quadra, MultiMesh por chunk, HLOD, streaming
  com histerese, screenshot regression em pontos nomeados, soak de 10–20min.
  Aceite: orçamento dentro do teto na rota fixa; pacote exportado jogado como jogador.

Só depois de R1–R9 no Setor 1, e do usuário reconhecer o Barnabé dele, expandir para o
Setor 2. Não costurar 15km sobre setor não reconhecido.

## Fontes de estudo (verificadas na pesquisa, técnica/conceito apenas)

YouTube/GDC: Brackeys 3D Godot, Stylized Station vegetação, VertexHorizons kit modular,
GMTK Celeste game feel, Motion Matching GDC (conceito), David Rosen animação procedural,
How Games Fake Rain, Brackeys VFX, Zenva dia/noite.
Cursos grátis: GDQuest (primeiro jogo 3D, trilha iniciante, GDScript), GameDev Academy
dia/noite, KidsCanCode character controller.
Docs oficiais Godot 4.3: Environment/pós, luzes/sombras, MultiMesh, visibility ranges,
optimizing 3D performance, CharacterBody3D, RigidBody3D, collision shapes, ray-casting,
SpringArm, ragdoll, SkeletonIK3D, partículas, árvores/vento.
Assets CC0 sem login: Poly Haven e ambientCG (textura 1K dessaturada, normal OpenGL),
Kenney/Quaternius só como referência de proporção. OSM é ODbL: atribuição obrigatória.
URLs completas nos arquivos 01–05 de `hidden_files/estudos-refinamento/`.
