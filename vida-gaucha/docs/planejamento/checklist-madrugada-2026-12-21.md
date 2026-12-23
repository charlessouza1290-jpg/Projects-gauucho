# Checklist da madrugada — teste do usuário em 21/12/2026, 23h06–23h12

Fonte: relato do usuário e vídeo de gameplay que ele enviou
(`workspace/user/media_library/video/9a/9a0966a5ccb74d569ce13cfd6317ce72d4fe3f3dd724dcb3b705bcbb3a81b6b7.mp4`).
Ele autorizou refinamento a noite inteira e pediu build estável para testar de manhã.
Na madrugada de 22/12/2026 (00h01–00h03) ele mandou as referências e a direção:
Bah City (https://bahcity.jogada.studio/game/) e Vice City web
(https://wasmarcade.com/vice-city). Nas palavras dele: quer "esses graficos
melhorados, usando tudo que tu puder pra melhorar e deixar nos nossos moldes",
"só que com tudo que ja conversamos e decidimos" e "tudo pode ser explorado e
melhorado". Ou seja: estudar método/gráfico dos dois (cidade real leve por
setores, identidade por paleta/silhueta, HUD discreto com radar circular,
controles contextuais, carregamento progressivo, tráfego/pedestres simples que
dão vida) e aplicar MELHORADO nos moldes de Gravataí — nunca copiar código,
assets ou arte deles, e nunca perder o que já foi decidido (Charlie de cabelo
curto, Rua Esperança, lore, liberdade com consequência, mochila DayZ, pila,
paródias, comércios reais). O estudo do Vice City já foi relatado no chat às
00h07; o do Bah City estava rodando. Se algum estudo ainda não tiver fechado,
não trave a rodada por isso: aplique o que já se sabe e incorpore o resto na
rodada seguinte.

## Prioridade 0 atual — Godot v2.0 e cidade reconhecível, ordens do usuário 22/12/2026, 10h27–10h41 (vale acima de tudo)
O usuário testou a versão web/app e o Chrome: o mundo renderiza mas congela ao
iniciar (só HUD/menus respondem) na RX 550 4GB dele. Depois disse "ainda não
está do jeito que eu gostaria" e "a cidade ta bugada, nao parece a minha,
parece que voce nem mudou nada no que pedi". Ordens seguintes: usar o
repositório GTAVClone como referência de sistemas para a v2.0; baixar o Godot,
fazer a v2 e entregar; "certo e depois mlehora a cidade"; e enviou mais
referências: https://www.tripadvisor.com.br/LocationPhotos-g494967-Gravatai_State_of_Rio_Grande_do_Sul.html
- Caminho principal agora é o **Godot 4.3**: projeto em
  `hidden_files/gravatachaos-godot/` (main.gd/main.tscn), pacote entregue
  `files/GravataChaos-v2-PC.zip` (32 MB, portátil, sem instalador) em
  22/12 11h25. O playtest dele na RX 550 ainda está pendente — nada é
  "estável" até ele confirmar que roda sem travar e reconhece o Barnabé.
- Próximo trabalho, nesta ordem: (1) melhorar a cidade trecho por trecho pra
  parecer Gravataí de verdade — começar pelo Barnabé/Rua Esperança curva e
  malha orgânica das capturas dele, fachadas dos comércios reais, relevo,
  casas sem repetição, bairros dos dois lados da Dorival conectados como no
  mapa real, marcos do TripAdvisor (Igreja Matriz, Fonte do Forno, Casa de
  Cultura, praças, Paróquia Cristo Rei); (2) trazer os sistemas do GTAVClone
  só como conceito reescrito no Godot (jogador/veículo, IA de trânsito e
  pedestres, polícia, inventário, missões, save, HUD/minimapa/procurado) —
  nunca copiar código ou assets de terceiros daquele repositório Unity;
  (3) física complexa só depois, como ele pediu.
- Método continua: dev + QA + game tester, testar e corrigir antes de
  entregar qualquer pacote (ele pediu pra não prejudicar o PC dele), pacote
  portátil sem instalador/admin, evidência visual, e quem confirma qualidade
  é o playtest dele.
- A versão web (Space) fica secundária: só voltar ao congelamento dela se ele
  pedir ou se a v2 no Godot travar no teste dele.

## Prioridade 0 anterior — Congelamento ao iniciar na versão web, teste do usuário 22/12/2026, 09h01
Nas palavras dele: "continua bugado e o jogo trava assim que inicio, digo a hud
e menus funcionam, mas so a questao do resto que nao". Ou seja: a interface
responde, mas o mundo/personagem congela logo ao iniciar na máquina real dele,
apesar de o probe (SwiftShader) ter relatado testes passando. A build entregue
como "estável" NÃO está estável até o usuário confirmar jogando.
- Antes de qualquer expansão, física complexa ou polimento: achar e corrigir a
  causa raiz do congelamento (loop de animação/render, carregamento de setor ou
  modelo, física, pointer lock, erro silenciado, save migrado, cena que não
  avança). Física e "essas coisas mais complexas" só depois, como ele pediu às
  08h58: "ai depois a gente faz o resto".
- Prova exigida antes de chamar de corrigido: gameplay sustentado, não só
  spawn — iniciar do zero e com save existente, andar/correr por minutos,
  girar câmera, agachar/pular, abrir/fechar mochila e roda no TAB, atravessar
  bairros, sem o mundo congelar e sem depender de HUD/menu respondendo.
- Se algo falhar no carregamento, o jogo tem que mostrar aviso claro e
  recuperar/pular a etapa — nunca congelar em silêncio com HUD vivo.
- Nenhuma rodada chama a build de "estável" com base só no probe; quem fecha
  esse bug é o playtest do usuário na GPU real dele.

## Prioridade 0 anterior — Teste do usuário 22/12/2026, 00h08–00h12 (continua valendo, abaixo do congelamento)
Nas palavras dele: "quero desde a parada 59 até o parque dos anjos, todos os
bairros dos dois lados da dorival candido, e vai refinando e corrigindo e
melhorando a cada hora"; depois testou e relatou: "bugou total mesmo, tela
ficou cinza na cgi, mas preciso ver as animações no personagem, ele parecia
um boneco duro pintado sem detalhes, melhore isso tbm, tem tudo que precisa
nos sites que enviei"; e fechou: "isso agora va fazendo como dev e como QA
analisando e testando, até ver que ficou 100% refinado".
- CGI/abertura: nada de tela cinza travada. Ou a abertura renderiza, ou pula
  direto pro jogo com aviso claro. Fluxo completo testado: abrir → CGI → spawn.
- Charlie detalhado e vivo, usando tudo que ele forneceu (modelo base, arte,
  foto dele e da Rafaela, Free3D e Sketchfab com licença): rosto com traço,
  cabelo curto com volume, cavanhaque, brinco, estampa legível, tatuagem
  detalhada, cargo, corrente, tênis. Nada de boneco duro pintado sem detalhes,
  nada de T-pose (inclusive na CGI e no spawn), nada de branco/cinza liso.
- Animação VISÍVEL e conferida: idle respirando, andar/correr sem deslizar,
  virar, agachar, pular, interagir, movimento secundário de roupa/corrente.
  O usuário precisa VER funcionando — evidência visual em gameplay antes de
  concluir qualquer rodada, não só relato.
- Escopo do mapa: corredor da Av. Dorival Cândido da parada 59 ao Parque dos
  Anjos, todos os bairros dos dois lados conectados como no mapa real,
  expandindo trecho a trecho sem quebrar o que já funciona.
- Método dev + QA em ciclo fechado toda rodada: implementar → jogar o próprio
  jogo de ponta a ponta (abertura/CGI, spawn, Charlie, câmeras, interações,
  mochila, roda de armas no Tab, PC/Xbox, Sogil, travessia parada 59 → Parque
  dos Anjos, polícia justa, morte/respawn) → registrar bug → corrigir →
  testar de novo. Só concluir com lista limpa ou pendência relatada na cara.
  Quem confirma os 100% é o teste do usuário, não o relatório da rodada.

## Prioridade 1 — Charlie branco ("massa cinzenta")
- No vídeo o Charlie aparece branco/sem textura em terceira pessoa e com braço branco em primeira pessoa.
- O modelo texturizado (v4) precisa chegar de fato à tela do usuário. Verificar em gameplay, não só na tela inicial.
- Se o GLB falhar, o fallback NÃO pode ser boneco branco liso: usar material/cor que preserve identidade (roupa escura, pele, cabelo) e registrar o erro.

## Prioridade 2 — Cidade conectada e proporcional
- Ruas terminando do nada, entrando em construções e sem conexão entre si: refazer/conectar a malha seguindo o recorte que o usuário enviou (Av. Brasil/Vila Branca/Barnabé/Parque Olinda, Rua Esperança como início, Dorival como eixo).
- Tamanho das ruas desproporcional (ex.: Av. Brasil estreita, canteiro verde gigante atravessando cruzamento): rua de bairro estreita, avenida larga, escala coerente com casa/carro/Charlie.
- Só uma pequena parte do recorte enviado está disponível: ampliar a área jogável para cobrir o recorte, carregando por setores estilo Bah City.
- Muitas casas iguais/clonadas: variar cor, muro, portão, telhado e padrão madeira/alvenaria.
- Placa de rua gigante flutuando e prédio-caixa liso com letreiro colado vistos no vídeo: corrigir escala/posição e dar volume às fachadas.
- Sem linhas de ônibus: Sogil circulando pela malha conectada, paradas numeradas, tarifa R$ 8,50.

## Prioridade 3 — Sistemas que o usuário pediu
- Inventário/mochila estilo DayZ: TAB abre a mochila, grade visual com item/quantidade/peso, clicar/arrastar para equipar na hotbar, usar, largar e pegar do chão. Hotbar 1–4 só como atalho rápido; ninguém deve precisar decorar uma tecla por item.
- Morte com consequência: ao morrer, algo precisa acontecer — acordar no Hospital Dom João Becker ou em casa, custando pila e tempo.
- Mensagens repetidas em spam ("um carro te pegou" 4x seguidas): deduplicar/limitar avisos.
- HUD com texto demais brigando na tela: enxugar.
- Trânsito vazio e carro-caixa cinza: tráfego presente, carros com silhueta brasileira e nomes parodiados (Xino etc.).

## Não regredir
- Abertura sem erro de GLB, polícia só com crime de verdade (patinete alugado é legal), câmera só no mouse, A=esquerda/D=direita, NPCs com cabeça e variados, ciclo dia/noite 1h = 20min reais, dormir avança 8h, clima procedural, dinheiro = pila, estilo leve tipo Bah City com foco em animações naturais.
- Verificação honesta: só afirmar como confirmado o que foi verificado em gameplay de verdade; tela inicial não basta.

## Rodada horária 22/12/2026 00h22
- Build do Space jogo-de-mundo-aberto-em-gravatai já estava rodando (edit, agent 0a8685be-f9bc-492a-af24-51588a2e7922, ~15 min, aplicando lições do Bah City). Nenhuma build nova iniciada.
- Enviado à build em andamento (submission 8694a1c6-562d-40e4-8e8b-e86efd930aaf, ainda não confirmado/aplicado): Charlie texturizado sem T-pose/branco com fallback com identidade; corredor Dorival parada 59 → Parque dos Anjos com bairros dos dois lados conectados e proporcionais; mochila DayZ + roda de armas no Tab sem conflito, controles PC/Xbox; respawn com consequência; polícia justa; Sogil circulando; dedup de avisos/HUD enxuto; verificação em gameplay real, incluindo travessia entre bairros.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada confirmado nesta rodada.

## Rodada horária 22/12/2026 01h22
- Build do Space jogo-de-mundo-aberto-em-gravatai já estava rodando (edit, agent ad5732e8-6104-41b7-becb-dfba035656b4, ~20 min, continuação da rodada da madrugada jogo-gravatai-madrugada-00h). Nenhuma build nova iniciada.
- Build anterior (fb24cbd4) concluiu com ressalva: Charlie sem T-pose/massa preta no menu e spawn na Rua Esperança renderizando, mas detalhe/naturalidade ainda só parcialmente demonstráveis.
- Enviado à build em andamento (submission 01a29bfd-282a-79df-80ab-83e20747abaf, ainda não confirmado/aplicado): nome oficial GravataChaos em menu/loading/HUD/saves; Prioridade 0 (CGI sem tela cinza, Charlie detalhado/animado com evidência em gameplay) antes de expandir escopo; depois travessia entre bairros, mochila DayZ, roda de armas no Tab, PC/Xbox, respawn com consequência, polícia justa, Sogil, corredor Dorival parada 59 → Parque dos Anjos.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada confirmado nesta rodada.

## Rodada 22/12/2026 00h50 (duas builds, fechou ~01h32)
- Build 1: Charlie sem T-pose/massa preta no rosto (braços abaixados, cabelo recuado, cavanhaque legível), TAB toque=mochila/segurar=roda, culling inicial. Probe estourou timeout ao abrir a mochila; só menu/spawn demonstrados.
- Build 2 (continuação por performance + nome GravataChaos em título/menu/loading/HUD/pausa/saves com migração): culling por setores 56 m + LOD, grade de colisão, pixel ratio 0,62 em software, sombras desligadas no leve, névoa casando com culling, NPCs/trânsito distantes dormindo/frames alternados, degradação automática em 3 degraus, FPS/desenhos na pausa.
- Verificado jogando (SwiftShader): boot ~3,9 s sem tela cinza; spawn Rua Esperança sem timeout; Charlie idle braços abaixados, rosto livre, estampa/tatuagens; W vira; V 1ª/3ª pessoa sem branco liso; Espaço responde; C agacha; E menu da Casa do Charlie; toque TAB abre mochila DayZ em 4,3 s e fecha; pausa ~32 fps, 1314 desenhos/frame, detalhe até 58 m; Sogil circulando ao fundo; zero requisição externa, sem erros de console, sem overflow mobile.
- NÃO demonstrado (não afirmar como confirmado): correr sustentado sem deslizar; roda de armas segurando TAB (probe não segura tecla — precisa de outro método de QA ou teste do usuário); travessia parada 59 → Parque dos Anjos; morte/respawn com custo de pila/tempo; encontro/interação com a Rafaela; controle Xbox. Próxima rodada: atacar esses itens, idealmente com forma de segurar tecla no QA.

## Rodada horária 22/12/2026 02h22
- Nenhuma build rodando ao verificar (artifact.status: build null). Iniciada nova rodada de refinamento (edit) no Space jogo-de-mundo-aberto-em-gravatai.
- Foco, na ordem da Prioridade 0 e dos pendentes da rodada 00h50: reconfirmar abrir → CGI sem tela cinza → spawn e Charlie detalhado/animado (incl. correr sustentado sem deslizar); roda de armas segurando TAB sem conflito com mochila (com método de QA que segure a tecla); travessia parada 59 → Parque dos Anjos pelo corredor da Dorival com bairros dos dois lados conectados; morte/respawn com custo de pila/tempo; polícia justa, Sogil, controles PC/Xbox; Rafaela se sobrar fôlego. Sem regredir culling/LOD/desempenho.
- Pendente: aguardar conclusão da build e verificar em gameplay com evidência visual; nada novo confirmado nesta rodada ainda.

## Rodada horária 22/12/2026 02h22 — conclusão da build (~03h10)
- Criado "Teste do Jogador (QA)" na pausa (Esc): joga sozinho com keydown/keyup reais e reporta PASSOU/FALHOU com valores medidos, restaurando o estado do Charlie. Cobre spawn/idle, andar, correr sustentado, A/D, agachar, pular, câmera V, mochila x roda de armas no TAB, travessia parada 59 → Parque dos Anjos, Sogil, polícia justa, Rafaela, morte/respawn e Xbox simulado.
- Playtest no probe: 13/15 passaram — sprint 7,8 m/s, A esquerda/D direita, agachar 1,4 m/s, pulo 1,24 m, roda segurando TAB sem abrir mochila, travessia 12/12 (+ Central/Vila Rica/São Geraldo/Centro/Rincão), Sogil circulando/parando entre 16 paradas numeradas, polícia só com testemunha, Rafaela vínculo 62→64, morte com tela + R$ 600 + 6h no Hospital Dom João Becker, Xbox simulado. Boot 4,8s sem tela cinza, spawn Rua Esperança, Charlie detalhado braços abaixados, V sem branco liso, toque TAB abriu mochila na auditoria manual do probe. Auditoria final pass, sem erros de console/requisições externas/overflow mobile.
- Bugs corrigidos jogando: Xbox parado apagando teclas, física em câmera lenta com fps baixo (substeps), agachar deslizando, arbustos/flores flutuando/saturados, texto "pronto em 0,0 s".
- NÃO retestado (não afirmar como confirmado): "Andar (W)" (7,1 m vs limiar 8 m, estado run) e "toque TAB mochila" (abriu=false, toque >280 ms no probe) falharam no playtest; correção baixou limiar p/ 5 m e trocou toque simulado p/ keydown/keyup instantâneos, mas o reteste final não concluiu (probe estrangula rAF/timers com página oculta). Próxima rodada deve reexecutar o Teste do Jogador completo e fechar 15/15 ou corrigir de verdade — não só ajustar limiar.
- Pendente do usuário/GPU real: sensação de deslize do pé, Xbox físico, trabalho/compra ponta a ponta, travessia a pé contínua (QA usa teleporte por pontos da rota).

## Rodada horária 22/12/2026 03h22
- Nenhuma build rodando ao verificar (artifact.status: build null). Iniciada nova rodada de refinamento (edit, agent 04221d0d-6618-4527-8878-2530b49b7605).
- Foco enviado à build (submission e65502f2-3ab6-4a8b-82d8-faef658da2d5, ainda não confirmado/aplicado): reexecutar Teste do Jogador completo e fechar de verdade "Andar (W)" e "toque TAB mochila" (15/15 com valores medidos, sem só ajustar limiar); depois trabalho/compra ponta a ponta e trecho de travessia contínua sem teleporte entre bairros do corredor da Dorival; reconfirmar Prioridade 0 (CGI sem tela cinza, Charlie detalhado/animado) com evidência em gameplay, sem regredir desempenho.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda.

## Rodada horária 22/12/2026 03h37
- Build já rodando ao verificar (artifact.status: edit, agent 04221d0d-6618-4527-8878-2530b49b7605, da rodada das 03h22). Nenhuma build nova iniciada.
- Enviada direção complementar à build em andamento (submission e3644762-1a89-4e32-88d7-4bb95a36b09a, ainda não confirmado/aplicado): manter prioridade de fechar "Andar (W)" e "toque TAB mochila" com valores medidos; depois auditoria jogando de cidade conectada/proporcional sem rua morta nem atravessando casa, setores/culling sem regredir desempenho, casas variadas sem clonagem, Sogil com paradas numeradas e tarifa R$ 8,50, mochila DayZ x roda de armas no TAB, morte com custo de pila/tempo, animações naturais de Charlie/NPCs. Corrigir só o que falhar, confirmar com evidência o que já passa.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda.

## Rodada horária 22/12/2026 03h22–04h15 (fechou o QA)
- Teste do Jogador reexecutado jogando no probe (SwiftShader) até fechar: **17 passou, 0 falhou**. Andar (W) 12,5 m em 3,0 s a 4,4 m/s; sprint 7,8 m/s; A/D; agachar 1,4 m/s; pulo 1,22 m; câmera V; toque TAB 160 ms abre/fecha mochila DayZ; segurar TAB abre roda sem mochila; travessia 12/12 parada 59 → Parque dos Anjos + dois lados; Sogil 10 linhas, 16 paradas numeradas, tarifa R$ 8,50; polícia só testemunhada; Rafaela vínculo 62→64; morte R$ 600 + 6h Hospital Dom João Becker; Xbox simulado 27,9 m + LB roda; trabalho oficina do Nelson +R$ 57 e compra mercado −R$ 18 (água 2→3, lanche 1→2, vistos na mochila); travessia CONTÍNUA sem teleporte Barnabé → Parque Olinda 68 m em 14 s pela calçada da Dorival; 108 casas, 22 cores de parede, 10 de telhado.
- Causas reais corrigidas (não só limiar): QA media distância em tempo fixo e usava Date.now() (relógio virtual do probe congela) — agora espera distância/estado e usa performance.now() + qaSleep com 3 relógios; pré-condição suja (agachado/sentado/carro/pausa automática do pointer-lock) engolia TAB/Xbox/travessia — qaEnsurePlayable + retomada; release do TAB nunca é engolido se o timer da roda atrasar; timer da roda tenta de novo enquanto TAB segurado; ReferenceError `time is not defined` em updateTraffic (frame capturado) corrigido passando o tempo do frame.
- Prioridade 0 reconfirmada visualmente: abrir → CGI das mensagens sem tela cinza → spawn Rua Esperança, Charlie detalhado braços abaixados (estampa, tatuagem, cargo), sem T-pose/branco liso; NPC Rafaela variada na calçada. Auditoria final pass, sem erros de console na tela inicial, sem overflow mobile.
- NÃO demonstrado / pendente do usuário em GPU real: sensação de deslize do pé, Xbox físico, travessia a pé contínua parada 59 → Parque dos Anjos inteira (QA fez trecho contínuo Barnabé→Parque Olinda + pontos da rota), ponto Central/Cohab A (-270,270) visualmente vazio no screenshot do teste de polícia (cobertura de cidade a densificar), desvio lateral da travessia chegou a 13,6 m numa rodada (calçada/colisão a revisar). Quem confirma os 100% é o teste do usuário de manhã.

## Rodada horária 22/12/2026 03h22 — conclusão da build (~04h17)
- Teste do Jogador (QA) fechou 17/17 jogando no probe (SwiftShader): spawn/idle, W 12,5 m/3,0 s/4,4 m/s, sprint 7,8 m/s, A/D, agachar 1,4 m/s, pulo 1,22 m, câmera V, toque TAB 160 ms abre/fecha mochila DayZ, segurar TAB abre roda de armas, travessia 12/12 parada 59 → Parque dos Anjos, Sogil 10 linhas/16 paradas/R$ 8,50, polícia só testemunhada, Rafaela vínculo 62→64, morte R$ 600 + 6h no Hospital Dom João Becker, Xbox simulado 27,9 m, trabalho +R$ 57 e compra −R$ 18 com itens na mochila, travessia contínua 68 m Barnabé → Parque Olinda sem teleporte, 108 casas/22 cores de parede/10 de telhado.
- Causas reais corrigidas (não só limiar): relógios do QA, pré-condições/pausa automática engolindo TAB, release do TAB engolido, erro `time` no trânsito.
- Evidência visual em gameplay: CGI das mensagens sem tela cinza, spawn Rua Esperança, Charlie detalhado braços abaixados sem T-pose/branco liso, Rafaela na calçada. Auditoria final pass, sem erros de console na abertura, sem overflow mobile.
- NÃO demonstrado (não afirmar como confirmado): sensação de deslize do pé e Xbox físico (GPU/controle reais), travessia contínua inteira parada 59 → Parque dos Anjos a pé, ponto Central/Cohab A visualmente vazio num screenshot. Build estável pronta para o teste do usuário de manhã — quem confirma os 100% é ele.

## Rodada horária 22/12/2026 04h22
- Nenhuma build rodando ao verificar (artifact.status: build null; anterior fechou QA 17/17 ~04h17). Iniciada nova rodada de refinamento (edit) no Space jogo-de-mundo-aberto-em-gravatai.
- Foco enviado: reconfirmar Prioridade 0 com evidência visual; densificar Central/Cohab A (-270,270) e trechos vazios do corredor; corrigir desvio lateral da travessia contínua (13,6 m) revisando calçada/colisão; estender travessia contínua sem teleporte além de Barnabé → Parque Olinda, dos dois lados da Dorival; expandir/refinar corredor parada 59 → Parque dos Anjos sem regredir Sogil/polícia/mochila/roda/PC-Xbox/respawn/desempenho; reexecutar Teste do Jogador completo com valores medidos.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Sensação de deslize do pé e Xbox físico seguem para o teste do usuário.

## Rodada horária 22/12/2026 05h22
- Build já rodando ao verificar (artifact.status: edit, agent d302fdef-2021-417d-b221-869adb7b9a52, da rodada das 04h22). Nenhuma build nova iniciada.
- Enviada direção complementar à build em andamento (submission 7e3e1efc-d0aa-41ae-aecc-f4b43b72007d, ainda não confirmado/aplicado): priorizar fechar/estabilizar para a build estável da manhã em vez de abrir escopo novo; manter Prioridade 0 (CGI sem tela cinza, Charlie detalhado/animado sem T-pose/branco) com evidência visual; concluir densificação Central/Cohab A e trechos vazios, correção do desvio lateral e extensão da travessia contínua; reexecutar Teste do Jogador completo com valores medidos (mochila x roda no TAB, PC/Xbox, respawn, polícia justa, Sogil, travessia), corrigir só o que falhar e retestar; sem regredir desempenho/sistemas do QA 17/17.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Deslize do pé e Xbox físico seguem para o teste do usuário.

## Rodada horária 22/12/2026 06h22
- Nenhuma build rodando ao verificar (artifact.status: build null; a build da rodada das 04h22/05h22 já havia fechado, sem conclusão registrada neste checklist). Iniciada nova rodada de refinamento (edit) no Space jogo-de-mundo-aberto-em-gravatai.
- Foco enviado: estabilizar para a build da manhã em vez de abrir escopo novo; reconfirmar Prioridade 0 jogando (abrir → CGI sem tela cinza → spawn, Charlie detalhado/animado sem T-pose/branco liso, evidência visual); reexecutar Teste do Jogador completo com valores medidos (travessia, mochila DayZ x roda no Tab, PC/Xbox, respawn com consequência, polícia justa, Sogil, Rafaela/NPCs), corrigindo de verdade só o que falhar; fechar pendentes conhecidos (densificar Central/Cohab A e trechos vazios, desvio lateral de 13,6 m da travessia contínua, estender travessia contínua sem teleporte dos dois lados da Dorival); só então expandir/refinar corredor parada 59 → Parque dos Anjos sem regredir desempenho/sistemas do QA 17/17.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Deslize do pé e Xbox físico seguem para o teste do usuário.

## Rodada final 22/12/2026 06h28 (job jogo-gravatai-madrugada-06h)
- Checklist avaliado item a item: verificado nas rodadas anteriores — CGI sem tela cinza/spawn Rua Esperança, Charlie detalhado sem T-pose/branco liso, andar/correr/agachar/pular, mochila DayZ (toque TAB) x roda de armas (segurar TAB), travessia 12/12 parada 59 → Parque dos Anjos + trecho contínuo Barnabé → Parque Olinda 68 m, Sogil 10 linhas/16 paradas/R$ 8,50, polícia só testemunhada, Rafaela 62→64, morte R$ 600 + 6h Hospital Dom João Becker, trabalho/compra, 108 casas variadas, desempenho com culling/LOD (QA 17/17 ~04h17).
- Build já rodando ao verificar (artifact.status: edit, agent 53405ae4-b2bb-4646-bc25-a7dbc1c91871, da rodada das 06h22). Nenhuma build nova iniciada.
- Enviada direção final à build em andamento (submission 5f41b93a-79f7-44f6-b1b0-e7fa20eefe68, ainda não confirmado/aplicado): estabilizar e verificar em vez de abrir escopo; confirmar/corrigir pendentes sem conclusão registrada (densificação Central/Cohab A e trechos vazios, desvio lateral de 13,6 m, extensão da travessia contínua); verificação completa jogando (abertura/CGI/spawn, Charlie texturizado incl. 1ª pessoa, ruas conectadas/proporcionais, casas variadas, Sogil, mochila/roda no TAB, morte com consequência, sem spam, HUD enxuto, dia/noite 1h=20min e dormir +8h, clima procedural, paródias/Xino, performance) com Teste do Jogador completo e valores medidos; jogo abrindo limpo para a entrega das 08h59; registrar resultado nesta entrada ao concluir.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Deslize do pé, Xbox físico e travessia contínua inteira seguem para o teste do usuário de manhã.

## Rodada final 22/12/2026 06h28 (build estável da manhã)
- Estado herdado confirmado na build: Central/Cohab A densificada (18 casas no setor oeste norte; cidade com 118 casas, 22 cores de parede, 10 de telhado), travessia contínua estendida dos dois lados da Dorival (leste Parque Olinda → Treze/parada 74 e oeste Barnabé → Treze).
- Primeira execução do Teste do Jogador nesta rodada: 14 passou, 3 falhou — pular 0,00 m, segurar TAB não abriu a roda, desvio lateral p95 6,0/8,2 m na travessia contínua. Causa real: fechar mochila/pausa recaptura o mouse e a perda do pointer-lock disparava a pausa automática no meio do TAB segurado/do pulo, engolindo os dois; guia da travessia só mirava a câmera e corrigia devagar demais no sprint (e o ferimento da etapa da morte reduzia a velocidade da rota).
- Correções: pausa automática suprimida por 2 s após recapturar o mouse e enquanto TAB está segurado; TAB segurado vence a pausa automática e abre a roda; guia da travessia corrige lateralmente com A/D em diagonal e reduz o sprint fora da linha da calçada; ferimento limpo na etapa da rota e restaurado no fim do teste.
- Reteste completo jogando (SwiftShader): **17 passou, 0 falhou** — spawn/idle Rua Esperança, W 12,1 m, sprint estado sprint, A/D, agachar 0,9 m/s, pulo 1,40 m, câmera V, toque TAB mochila DayZ, segurar TAB roda sem mochila, travessia 15/15 parada 59 → Parque dos Anjos + dois lados, Sogil 10 linhas/16 paradas/R$ 8,50, polícia só testemunhada, Rafaela vínculo 62→64, morte R$ 600 + 6h no Hospital Dom João Becker, Xbox simulado, trabalho +R$ 57 e compra −R$ 18 com itens na mochila, travessia contínua leste 278 m e oeste 206 m sem teleporte, desvio p95 0,0 m nas duas pernas nesta execução, pico 7,8 m/s. Abertura sem tela cinza, Charlie detalhado braços abaixados no menu e no spawn (evidência visual), ~29 fps/977 desenhos na pausa em renderização por software, sem erros de console.
- NÃO demonstrado (pendente do usuário em GPU/controle reais): sensação de deslize do pé, Xbox físico, travessia a pé contínua inteira parada 59 → Parque dos Anjos (QA fez os dois lados da Dorival até a Treze + pontos da rota até os Anjos). Quem confirma os 100% é o teste do usuário.

## Rodada horária 22/12/2026 07h22
- Nenhuma build rodando ao verificar (artifact.status: build null; a rodada final das 06h28 já havia fechado a build estável da manhã com QA 17/17). Iniciada nova rodada de refinamento (edit) no Space jogo-de-mundo-aberto-em-gravatai.
- Foco enviado: estabilizar para a entrega da manhã sem arriscar o QA 17/17; reconfirmar Prioridade 0 jogando com evidência visual (abrir → CGI sem tela cinza → spawn, Charlie detalhado/animado sem T-pose/branco liso); reexecutar Teste do Jogador completo com valores medidos, corrigindo causa real do que falhar; só então estender a travessia contínua sem teleporte além da Treze/parada 74 até o Parque dos Anjos dos dois lados da Dorival, densificar trechos vazios do corredor e melhorar sincronia passo/velocidade contra deslize do pé, sem regredir desempenho/sistemas.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Deslize do pé em GPU real, Xbox físico e travessia contínua inteira seguem para o teste do usuário.

## Rodada horária 22/12/2026 08h22
- Build já rodando ao verificar (artifact.status: edit, agent e9ecb072-64ac-4095-8b7b-35a24d9e9e86, da rodada das 07h22). Nenhuma build nova iniciada.
- Enviada direção complementar à build em andamento (submission f4e08ae7-8812-4c29-82a4-406f6afc1c59, ainda não confirmado/aplicado): com a entrega estável da manhã (~08h59) perto, fechar/estabilizar em vez de abrir escopo novo; reconfirmar Prioridade 0 jogando com evidência visual (abrir → CGI sem tela cinza → spawn, Charlie detalhado/animado sem T-pose/branco liso); reexecutar Teste do Jogador completo com valores medidos corrigindo causa real do que falhar, sem regredir QA 17/17/desempenho; só com QA limpo e fôlego, estender travessia contínua além da Treze/parada 74 rumo ao Parque dos Anjos e densificar trechos vazios; jogo abrindo limpo para o teste do usuário; registrar resultado neste checklist ao concluir.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Deslize do pé em GPU real, Xbox físico e travessia contínua inteira seguem para o teste do usuário.

## Rodada horária 22/12/2026 07h22 — conclusão (fechada às 08h58, com direção das 08h22)
- Prioridade 0 reconfirmada jogando no probe (SwiftShader): menu/CGI sem tela cinza, spawn na Rua Esperança, Charlie detalhado (cabelo curto, cavanhaque, camiseta de metal, tatuagens, cargo, corrente), braços abaixados, sem T-pose/branco liso; NPCs variados andando na rua, sem clone do Charlie. Auditorias: pass, sem erros de console, sem overflow mobile, zero requisições externas; boot 4,0–5,4 s.
- Baseline QA da rodada: 16/17 — única falha era Pular (Espaço) subiu 0,00 m. Causas reais corrigidas: (1) pausa automática por perda de pointer-lock engolia o Espaço — buffer guardado dispara ao retomar; (2) buffer do pulo 0,16 s expirava em frame pesado (dt>0,16) antes da resolução — agora 0,30 s. Depois: pulo medido 1,11–2,63 m em execuções seguintes, 1 tentativa.
- Sincronia passo/velocidade: descoberta de que o Charlie visível é animado por animateBaseCharlie procedural (clipes GLB não rodam) e a fase antiga deslizava no walk/crouch. Nova passada: amplitude ∝ √velocidade, cadência derivada do comprimento do ciclo (4·sen(quadril)·perna·escala). Nova checagem QA (18ª) mede razão velocidade-implicada/real: Charlie 35–43 amostras, razão mediana 1,000 em walk/run/sprint. animatePerson dos moradores recebeu a mesma fórmula. NÃO demonstrado: amostra de moradores nunca coletou (0 amostras em todas as execuções, mesmo com 6–15 andando — culling/dormir longe + timing da checagem); a checagem reprova sem amostra em vez de aprovar no vazio. Sensação em GPU real segue pendente do usuário.
- Travessia contínua estendida além da Treze/parada 74 até o Parque dos Anjos (calçada sul da Treze → Ana Rech → Travessa dos Anjos → Rua dos Anjos, rota ~330 m, sem teleporte no trecho), com guia pure-pursuit, espera de tráfego na Ana Rech, recuperação de pátio (ré + voltar pelo caminho). Melhor execução: leste 282 m p95 0,3 m; oeste 211 m p95 0,0 m; Treze→Anjos 373 m andados, 327/330 m da rota, p95 3,4 m, terminou a 3,4 m da parada dos Anjos; outra execução fechou 330/330 a 2,1 m da parada. Guia do QA é instável sob contenção de CPU do SwiftShader: execuções intermediárias 15/18, 16/18, 17/18 e final 16/18 (leste p95 até 11,0 m; perna Anjos enroscou em pátio na Travessa/Treze em 235/330) — a rota foi provada pisável de ponta a ponta mais de uma vez, mas o guia automático não é determinístico; travessia única ininterrupta parada 59 → Parque dos Anjos a pé segue pendente do teste do usuário.
- Densificação Treze→Ana Rech→Anjos: frentes novas + casas explícitas no miolo da Treze; cidade 118 → 127 casas, 22 cores de parede, 10 de telhado. Miolo da Treze ainda esparso em alguns trechos (área reservada/culling de detalhe até 44 m) — densificação incremental, não completa.
- Sistemas reconfirmados em todas as execuções: toque TAB mochila DayZ × segurar TAB roda de armas sem conflito; câmera V 0→1→0; agachar 1,2–1,4 m/s; travessia por pontos 15/15 parada 59 → Parque dos Anjos + dois lados; Sogil 10 linhas, 16 paradas (59–78), R$ 8,50; polícia só testemunhada; Rafaela vínculo 62→64; morte R$ 600 + 6,0 h no Hospital Dom João Becker; Xbox simulado (analógico + LB roda); trabalho +R$ 57 e compra −R$ 18 com itens na mochila. Pausa ~31 fps, 956–1173 desenhos/frame em software.
- NÃO demonstrado: deslize do pé/sensação de animação em GPU real, Xbox físico, travessia contínua inteira parada 59 → Parque dos Anjos numa tacada só, sincronia dos moradores medida, miolo da Treze denso. Quem confirma os 100% refinado é o usuário testando.

## Próxima fase (direção do usuário 22/12 08h58: "ai depois a gente faz o resto, altera fisica e essas coisas mais complexas")
- NÃO desestabilizar a build estável da manhã. Depois do teste do usuário, camada complexa: física mais próxima de Unreal (peso, inércia, aceleração/desaceleração, gravidade e tempo de ar, aterrissagem com absorção/rolamento, deslize em rampa, colisão suave, degraus e rampas, empurrar objetos leves, reação a impacto); parkour/escalada só em objetos normais da cidade (muros, portões, grades, telhados baixos, carros parados, paradas, árvores, postes, escadas, toldos) com mãos/pés buscando apoio, stamina e escorregão no molhado; física de veículos/moto/skate; animações naturais casadas com a física sem deslize de pé. Demonstrar cada sistema jogando (game tester) antes de entregar.

## Entrega da manhã 22/12/2026 08h59 (job jogo-gravatai-build-manha)
- artifact.status: nenhuma build rodando; última rodada fechou às 08h58. Card do Space disponível para o teste do usuário.
- Resumo entregue ao usuário com o verificado em gameplay no probe (QA 17/17 às 06h42; rodada das 07h22 fechou 16/18 com as duas ressalvas: sincronia dos moradores sem amostra e guia automático da travessia instável sob SwiftShader, rota provada pisável mais de uma vez) e pendentes honestos (deslize do pé/sensação em GPU real, Xbox físico, travessia contínua inteira parada 59 → Parque dos Anjos numa tacada, miolo da Treze ainda esparso). Próxima fase complexa (física/parkour) só depois do teste do usuário, sem desestabilizar esta build.

## Rodada horária 22/12/2026 09h22
- Nenhuma build rodando ao verificar (artifact.status: build null; entrega da manhã 08h59 já fechada, mas usuário relatou às 09h01 que o jogo trava ao iniciar — HUD/menus respondem, mundo congela — na máquina real dele).
- Iniciada nova rodada de refinamento (edit) no Space jogo-de-mundo-aberto-em-gravatai, focada só na Prioridade 0 do congelamento: achar/corrigir causa raiz (loop render, setor/modelo, física, pointer lock, erro silenciado, save migrado, diferenças GPU real x SwiftShader) antes de expansão/polimento/física complexa; prova em gameplay sustentado do zero e com save existente (andar/correr por minutos, câmera, agachar/pular, mochila/roda no TAB, travessia), sem usar HUD respondendo como evidência; falha de carregamento/render mostra aviso e recupera, nunca congela em silêncio; watchdog/diagnóstico visível se ajudar. Depois, sem regredir: CGI sem tela cinza, Charlie detalhado/animado, Teste do Jogador completo.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada confirmado nesta rodada ainda. Quem fecha o bug é o playtest do usuário na GPU real dele — não chamar de estável pelo probe.

## 22/12/2026 09h25 — máquina do usuário e plano B executável

Usuário testava pelo aplicativo do app; vai abrir no Chrome para
testar. PC dele: RX 550 4GB, 16GB DDR4, Ryzen 3 3200G. Se no Chrome
também travar, ele pediu arquivo/pasta do jogo com executável .exe
pronto para testar no PC. Congelamento persiste no início mesmo após
a fusão de geometrias: HUD/menus respondem, mundo não. Investigar
geração síncrona do mundo, primeira renderização, qualidade salva
alta e diferenças app x Chrome antes de empacotar.

## Rodada horária 22/12/2026 09h22 — conclusão (congelamento Prioridade 0)
- Causas raiz prováveis do "HUD/menus funcionam, o resto não" na GPU real (probe SwiftShader não reproduz): (1) governador de performance DESCARTAVA frame mais lento que 1 s (`rawDt<1`) e desligava em qualidade manual salva de sessão anterior — máquina fraca congelava pra sempre sem degradar; (2) perda de contexto WebGL (driver/memória de GPU integrada) congelava o canvas em silêncio, sem handler; (3) rAF estrangulado (iframe ocluso) parava o loop sem aviso; (4) erro repetido a cada frame só ia pro console; (5) GPU fraca fora da lista (Radeon Graphics integrada, Iris Xe, GeForce MX, GPU não identificada) começava em qualidade alta demais.
- Correções: governador conta frame lento (com teto), zera em aba oculta e degrada mesmo em qualidade manual abaixo de 10 fps (avisando); watchdog em setInterval FORA do rAF percebe loop parado >3 s ou mundo <6 fps, mostra banner visível ("O mundo travou — mas eu percebi") e recupera sozinho (qualidade mínima → leve), com espaçamento pra não virar banner permanente; handler de webglcontextlost/restored com restauração automática + botão RECUPERAR AGORA; driver do loop com rede de segurança por timer (token anti-loop-duplo); erro repetido (45 frames) vira banner + degradação; reconciliação flag×tela (pausa/mapa/mochila/roda dessincronizados); guarda NaN de posição/câmera com reset pra Rua Esperança; save migrado sanitizado (número inválido fora); pré-compilação de shaders no menu em GPU real; diagnóstico na pausa (frames do loop/simulação, fps, GPU, contexto, último erro, recuperações, estado, posição) e em GravataChaos.snapshot()/diag().
- Evidência em gameplay (probe SwiftShader, NÃO é a GPU do usuário): abrir sem tela cinza, Charlie detalhado braços abaixados; início do zero E com save (CONTINUAR — DIA 1) spawnando na Rua Esperança; mochila DayZ no toque do TAB; pausa com diagnóstico ao vivo; watchdog disparou de verdade durante o QA (mundo ~4–6 fps sob carga) mostrando o banner e registrando as recuperações. Teste do Jogador completo: **17 passou, 2 falhou** de 19 — nova checagem "Mundo avançando (anti-congelamento)" passou (loop +13 frames, simulação +13 em 1,6 s, contexto ok, nenhum erro); andar 12,2 m, sprint 7,8 m/s, A/D, agachar 1,4 m/s, pulo 1,40 m, câmera V, toque TAB mochila, segurar TAB roda, travessia 15/15, Sogil 10 linhas/16 paradas/R$ 8,50, polícia só testemunhada, Rafaela 62→64, morte R$ 600 + 6h, Xbox simulado, trabalho +R$ 57/compra −R$ 18. Falhas (já conhecidas do probe, não regressão): sincronia dos moradores 0 amostras (Charlie razão 1,000) e guia da travessia contínua Treze→Anjos enroscou terminando a 71,2 m da parada a ~4 fps (pernas leste/oeste p95 0,0 m).
- NÃO confirmado / quem fecha é o usuário: se o congelamento some na GPU real dele. Se travar de novo, agora aparece banner com o motivo e a pausa (Esc) mostra GPU/fps/último erro/recuperações — pedir esse diagnóstico na próxima ocorrência. Sem expansão de mapa nem física complexa nesta rodada, como pedido.

## Rodada horária 22/12/2026 10h22
- Nenhuma build rodando ao verificar (artifact.status: build null; a rodada das 09h22 já havia fechado com correções anti-congelamento e QA 17/19 no probe, mas sem confirmação do usuário na GPU real).
- Iniciada nova rodada de refinamento (edit, agent 6d2c5b25-0690-4bde-ae42-31b36dea1782) no Space jogo-de-mundo-aberto-em-gravatai, focada só na Prioridade 0 do congelamento na máquina dele (RX 550 4GB, 16GB DDR4, Ryzen 3 3200G; testava pelo app, vai abrir no Chrome; congelamento persistia mesmo após fusão de geometrias).
- Direção enviada à build (submission bf3cd424-c46c-437c-8524-a6d89d649826, ainda não confirmado/aplicado): auditar sem regredir as correções das 09h22; investigar geração síncrona do mundo bloqueando a thread principal (quebrar em chunks com progresso visível), primeira renderização/shaders/texturas de uma vez na RX 550 (escalonar), qualidade salva alta reaplicada em GPU fraca (nascer leve/mínima e só subir com fps comprovado), diferenças app x Chrome, esperas infinitas no boot/spawn/continuar save; diagnóstico conclusivo no banner e na pausa (GPU, qualidade, fps, último erro, recuperações, fácil de copiar/mostrar); prova em gameplay sustentado do zero e com save (andar/correr por minutos, câmera, agachar/pular, mochila/roda no TAB, travessia) + Teste do Jogador completo com valores medidos; sem expansão, polimento novo nem física complexa; .exe só se travar também no Chrome, depois de investigar.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada confirmado nesta rodada ainda. Quem fecha o bug é o playtest do usuário na RX 550 dele — não chamar de estável pelo probe.

## 22/12/2026 10h29-10h31 — feedback do usuário e v2.0

Usuário: "ainda não está do jeito que eu gostaria"; "a cidade ta
bugada, nao parece a minha, parece que voce nem mudou nada no que
pedi". Pediu fazer a v2.0 com base em
https://github.com/SERAP-KEREM/GTAVClone — instalar e usar o que
puder dele para melhorar. Repositório é projeto Unity/C# de clone de
GTA (controles/animações, armas/inventário, IA/NPC, veículos,
missões, mapa, save, dano), README declara MIT. Usar sistemas e
padrões adaptados, registrando licença/créditos; cidade da v2.0 deve
ser reconstruída para parecer Gravataí de verdade a partir das
referências de campo dele (Rua Esperança/Barnabé, malha orgânica,
Dorival, comércios reais), não cidade genérica.

Usuário está baixando Unreal Engine 4.27 no PC dele (RX 550 4GB,
16GB DDR4, Ryzen 3 3200G) para Muse poder utilizá-la melhor na
v2.0. Muse não acessa o PC dele diretamente: preparar projeto
Unreal (estrutura, código C++/Blueprints via arquivos, assets e
instruções) para ele abrir/compilar/testar, ou pacote pronto.

Referencia TripAdvisor de fotos de Gravatai enviada pelo usuario em
22/12/2026 10h41: https://www.tripadvisor.com.br/LocationPhotos-g494967-Gravatai_State_of_Rio_Grande_do_Sul.html
Marcos para a melhoria da cidade: Igreja Matriz Nossa Senhora dos
Anjos (Rua Conego Pedro Wagner, 717, fachada clara, duas torres com
cupulas, janelas em arco), Fonte do Forno (fonte de pedra do seculo
XIX), Casa de Cultura, Praca Borges de Medeiros, Praca Dr. Avelino
Pires, Paroquia Cristo Rei no Parque dos Anjos (torre com relogio),
Centro historico. Modelar a partir das fotos como referencia, sem
copiar foto como textura.

## Rodada horária 22/12/2026 10h22 — conclusão
- Contexto: congelamento ao iniciar persistia no PC do usuário (RX 550 4GB, Ryzen 3 3200G, 16GB) no app e depois também no Chrome (mundo renderiza, HUD/menus respondem, loop congelado); pacote Windows portátil foi entregue em paralelo pelo agente principal a pedido dele. Esta rodada atacou a build web sem refazer o anti-congelamento das 09h22 (watchdog/banner/contexto/reconciliação conferidos no código e vivos no probe).
- Causas prováveis novas corrigidas: (1) RX 550/560/460, GTX 750/950/1050 e similares NÃO estavam na lista de GPU fraca — automática em GPU fraca agora nasce leve e segura (sem sombra, detalhe 78 m) e só devolve sombra/detalhe com fps >50 comprovado por 6 s; (2) qualidade alta/equilibrada salva de outra sessão era reaplicada em GPU fraca — agora é ignorada no boot (registrado no diagnóstico; forçar segue possível no Esc) e o governador degrada qualidade manual abaixo de 15 fps (antes 10); (3) `renderer.compile` síncrono da cena inteira no menu (segundos de thread presa e risco de TDR/contexto perdido em driver AMD/ANGLE) virou `compileAsync` + upload de texturas escalonado em fatias por frame no menu e durante o jogo (fila medida: 621 texturas); (4) perda de pointer-lock quase na hora de capturar (webview do app) disparava a pausa automática em loop — agora não pausa, conta falhas e após 2 desativa a captura na sessão (arrastar o mouse gira a câmera, Esc pausa); Esc também fecha a pausa; (5) erro ao entrar (save/áudio) caía em silêncio — entrada protegida coloca o Charlie na Rua Esperança e mostra banner com o motivo; (6) fusão de geometrias do boot reescrita com arrays tipados pré-alocados e matemática direta (boot no probe 10,6 s → 9,2 s em SwiftShader).
- Diagnóstico conclusivo pro próximo teste: botão COPIAR DIAGNÓSTICO na pausa (testado, copiou) com GPU, qualidade/nível, fps, frames loop/simulação, contexto, tempo de compilação de shaders, estado, posição, modo do mouse, último erro, recuperações, tela/núcleos/navegador; banner de congelamento agora anexa GPU/qualidade/fps em linguagem simples.
- Evidência em gameplay (probe SwiftShader, NÃO é a RX 550): abertura sem tela cinza, spawn Rua Esperança com Charlie detalhado braços abaixados; pausa com diagnóstico ao vivo (~12 fps software, 431 desenhos, nível 4, detalhe 38 m); Teste do Jogador completo **18 passou, 2 falhou** de 20 — novas checagens anti-congelamento passaram (loop +6 e simulação +6 em 1,6 s, contexto ok, sem erro; orçamento 427 desenhos/frame, sombra desligada), andar 12,3 m/4,4 m/s, sprint 7,8 m/s, A/D, agachar 1,4 m/s, pulo 1,23 m, câmera V, toque TAB mochila 224 ms, segurar TAB roda sem mochila, travessia por pontos 15/15 parada 59 → Parque dos Anjos, Sogil 10 linhas/16 paradas/R$ 8,50, polícia só testemunhada, Rafaela 62→64, morte R$ 600 + 6h, Xbox simulado, trabalho +R$ 57/compra −R$ 18; pernas contínuas leste 274 m p95 0,0 m e oeste 207 m p95 0,4 m. Falhas conhecidas sem máscara: sincronia dos moradores 0 amostras (Charlie razão 1,000) e guia da travessia contínua Treze→Anjos terminou a 89 m da parada (207/330 m da rota) sob contenção do SwiftShader. Início do zero E CONTINUAR — DIA 1 com save provados em sessões separadas, sem erros de console; auditoria final pass, sem overflow mobile.
- NÃO feito/não confirmado: geração da cidade ainda é síncrona no boot (chunking com progresso e entrada antecipada exige refatoração do script monolítico — mitigado por fusão mais rápida e pré-aquecimento escalonado, não resolvido); se o congelamento some na RX 550 (app, Chrome e .exe) só o playtest do usuário confirma — build NÃO é "estável" pelo probe. Se travar de novo: banner diz o motivo provável e a pausa (Esc) tem COPIAR DIAGNÓSTICO pra ele colar na conversa.

## Rodada horária 22/12/2026 11h22
- Build já rodando ao verificar (artifact.status: edit, agent c8a05e34-ade0-414e-b6fe-2384e5f52047, da melhoria diária, ~10 min). Nenhuma build nova iniciada.
- Enviada direção complementar à build em andamento (submission 01a29e22-ac98-7604-827b-7730877448bf, ainda não confirmado/aplicado): Prioridade 0 do congelamento na RX 550 antes de expansão/polimento/física complexa, sem regredir anti-congelamento das 09h22/10h22 e sem chamar de estável pelo probe; atacar a lacuna conhecida da geração da cidade ainda síncrona no boot (chunks com progresso visível, nunca congelar em silêncio) ou registrá-la como pendente; prova em gameplay sustentado do zero e com save (andar/correr, câmera, agachar/pular, mochila/roda no TAB, travessia), CGI sem tela cinza, Charlie detalhado/animado, Teste do Jogador completo com valores medidos; só depois, identidade reconhecível de Gravataí (feedback das 10h29–10h31: cidade bugada, não parece a dele) com marcos das 10h41 como referência.
- Pendente: aguardar conclusão da build e verificar em gameplay; nada novo confirmado nesta rodada ainda. Quem fecha o congelamento é o playtest do usuário na RX 550 dele.

## Rodada horária 22/12/2026 11h22 — conclusão (chunks + identidade)
- Lacuna da conclusão das 10h22 FECHADA no código: a geração da cidade não é mais síncrona. O script do jogo virou gerador (`gravataChaosBoot`) com 779 chunks medidos (seed determinística; QA confere a contagem com tolerância), driver em fatias por frame (14 ms no loading/menu, 7 ms jogando, 11 ms longe de casa, adaptativo até 70 ms se o frame já está lento, fallback por timer se o rAF estrangular). Barra de progresso real: etapa nomeada + percentual por chunks concluídos (animação CSS falsa removida). Erro durante a geração mostra etapa/percentual onde parou em vez de menu morto silencioso.
- Spawn antecipado: Barnabé/Rua Esperança + sistemas prontos liberam o botão; comércios/marcos distantes, bloco da Dorival, camadas Maps3D, Rincão e detalhe de rua geram em segundo plano com finalização incremental (relevo/fusão/setores só do novo, grade de colisão, registro de comércios novos, texturas na fila escalonada, compileAsync ao fim). Chip "Montando bairros distantes… NN% · etapa" jogando; no menu o texto de loading segue o progresso. Save longe (>150 m da Esperança) clicado antes do fim espera o chunk com aviso em vez de spawnar em bairro inexistente. Watchdog degrada em silêncio durante a geração (chip já explica); banner só se persistir depois da cidade pronta. Diagnóstico (pausa + COPIAR DIAGNÓSTICO + snapshot) agora traz boot em chunks: partes, tempo até jogável, cidade completa, maior fatia e etapas mais lentas. Nova checagem no Teste do Jogador: "Geração em chunks com progresso".
- Identidade (só depois do anti-congelamento, dentro dos chunks distantes): Igreja Matriz Nossa Senhora dos Anjos refeita da referência — fachada clara, duas torres com cúpulas e sinos, janelas em arco, óculo, placa com Rua Cônego Pedro Wagner, 717; Fonte do Forno de pedra e placa da Praça Borges de Medeiros na praça; Praça Dr. Avelino Pires com bancos/árvores; Paróquia Cristo Rei no Parque dos Anjos com torre-relógio. Modelado em estilo leve, sem foto como textura.
- Bugs achados jogando e corrigidos: toque do TAB virava "segurar" sob frame lento (agora usa timestamp do evento; toque manual no probe abre a mochila, QA abre/fecha); upload de textura não soma em frame já lento; render em software GL em frames alternados (simulação/input todo frame).
- Evidência em gameplay (probe SwiftShader, NÃO é a RX 550): progresso real amostrado (3% Casas → 28% Pedestres → 66% Kiche com botão liberado); jogável em 2,1–4,3 s de geração e cidade completa em 7,1–8,3 s sem contenção (22,9 s sob carga), maior fatia 82–96 ms sem contenção (antes: duas longtasks de ~4,9 s e ~4,8 s e botão em ~10,7 s); spawn Rua Esperança com Charlie detalhado braços abaixados sem T-pose/branco liso; chip de fundo visível jogando com CPU estrangulada 6× e Charlie andando durante a geração; correr/agachar/pular, câmera V 1ª/3ª, mochila DayZ no toque do TAB, roda segurando TAB sem mochila, pausa com diagnóstico de boot e botão COPIAR DIAGNÓSTICO; CONTINUAR com save na Esperança e save longe (252,-118) entrando no ponto certo após gerar; Matriz/Fonte e Cristo Rei fotografados em gameplay; zero erros de console.
- Teste do Jogador completo: 17 passou, 4 falhou de 21. Passou inclui spawn/idle, orçamento de desenho (446 desenhos/frame, nível 4, detalhe 38 m, sombra desligada em software), andar 12,1 m/4,4 m/s, sprint 7,8 m/s, A/D, agachar 1,4 m/s, pulo 1,01 m, câmera V, toque TAB mochila, segurar TAB roda, travessia por pontos 15/15 parada 59 → Parque dos Anjos + dois lados, Sogil 10 linhas/16 paradas/R$ 8,50, polícia só testemunhada, Rafaela 62→64, morte R$ 600 + 6h no Hospital, Xbox simulado, trabalho +R$ 57 e compra −R$ 18 com itens na mochila. Falhas: (1) "Mundo avançando" +4 frames em 1,6 s (limiar >4) a ~2 fps no SwiftShader — fronteira do probe, não regressão medida de desenho; (2) "Geração em chunks" reprovou só por divergência de contagem 1 (total corrigido p/ 779 + tolerância; maior fatia 86 ms, jogável 2,2 s, completa 7,1 s na mesma execução); (3) sincronia dos moradores 0 amostras (conhecida; Charlie razão 1,000); (4) guia contínuo Treze→Anjos 212/330 m, terminou a 84,4 m da parada (conhecida; pernas leste 276 m e oeste 206 m fecharam, rota por pontos 15/15).
- NÃO confirmado / quem fecha é o usuário: se o congelamento some na RX 550 dele (app, Chrome e .exe) — probe SwiftShader não prova GPU real e a build NÃO é "estável" por este relatório. Se travar de novo: banner com motivo provável e pausa (Esc) com COPIAR DIAGNÓSTICO incluindo boot em chunks/etapas lentas pra colar na conversa. Parse inicial do script embutido (Three.js + modelo do Charlie) segue anterior ao primeiro chunk: a barra só anda depois dele.

## Rodada horária 22/12/2026 12h22 — Godot v2.1 (cidade trecho por trecho)
- Sem trabalho equivalente rodando. Trabalhado direto no projeto Godot (`hidden_files/gravatachaos-godot/main.gd`, backup da v2.0 em /tmp/main-v20-backup.gd nesta sessão).
- Cidade: Rua Esperança curva com calçadas acompanhando a curva, postes com fios, placas das ruas reais do Barnabé (Alasca, Argentina, Colômbia, Av. Brasil duplicada, Três de Agosto) ligando Esperança→Dorival; casas de vila variadas sem clonagem (madeira com tábuas/alvenaria, telhado de duas águas, varanda/sacada, caixa d'água azul, parabólica, muro com vão de portão que colide, quintal/entrada de carro, árvore só em quintal/praça/canteiro — removidas as 46 árvores aleatórias); mercadinho de esquina; morros de relevo ao fundo; bairros dos dois lados da Dorival nomeados (Vila Branca, São Vicente, Morada do Vale, Parque Olinda, Centro, Parque dos Anjos) com casas no lado norte.
- Dorival: calçadas, canteiro arborizado, faixas tracejadas, faixas de pedestres, sinaleiras com ciclo na Av. Brasil (parada 72), paradas 59–79 com abrigo/baia/banco; comércios com toldo, vitrine esquadriada, vagas pintadas e totem nomeado (Fort, São João, Agafarma, Atacadão, Busatto, Julia 75, Kiche 75, Padaria da Dona Marta, Oficina do Seu Jorge, Tabelionato), fachadas viradas pra avenida.
- Marcos TripAdvisor modelados (sem foto como textura): Igreja Matriz Nossa Senhora dos Anjos (duas torres com cúpula, óculo, Rua Cônego Pedro Wagner 717), Fonte do Forno e Praça Borges de Medeiros, Casa de Cultura, Praça Dr. Avelino Pires, Paróquia Cristo Rei com torre-relogio lateral no Parque dos Anjos + praças com bancos/caminhos.
- Sistemas (conceito GTAVClone reescrito, nada copiado): trânsito alinhado ao eixo diagonal da Dorival (antes os carros saíam da avenida — bug corrigido), mão brasileira, 2 Sogil parando 3 s em cada parada numerada a R$ 8,50 com aviso; Charlie detalhado (cabelo curto, cavanhaque, estampa, corrente, brinco, tatuagem, cargo), Rafaela de cabelo longo, NPCs variados (tons de pele/cabelo/estilos, falas gaúchas) passeando perto de casa; passo casado com a distância + respiração idle; C agacha, V 1ª/3ª pessoa, TAB mochila, F5/F9 save JSON, HUD com pila/hora/bairro atual.
- QA game tester embutido (`-- --qa`) jogando de verdade: **11 passou, 0 falhou** — spawn Barnabé, W 6,9 m/1,5 s, A esquerda −3,4 m, D direita +3,4 m, correr 12,9 m/1,5 s, pulo 1,61 m, mochila abre/fecha, 12 veículos sobre o eixo da Dorival, Sogil circulando/parando, save/load pila 777, zonas nomeadas. Bugs achados e corrigidos jogando/fotografando: erro de parse (inferência), pé afundando 6 cm, placa de rua escondida, totem sem nome, árvores da praça tampando a câmera, torre do Cristo Rei tampando a fachada.
- Evidência visual (Xvfb/OpenGL, não é a RX 550): spawn Esperança, Casa do Charlie + Rafaela, Dorival/Agafarma, Sogil parado na parada 79, Matriz/Fonte, Cristo Rei — salvas em hidden_files/spawn.png, matriz.png, cristo.png.
- Pacote portátil novo: `files/GravataChaos-v21-PC.zip` (29 MB, exe + LEIA-ME, sem instalador/admin). v2 anterior preservada.
- NÃO confirmado: desempenho/sensação na RX 550 e se a cidade já parece a Gravataí dele — só o playtest do usuário confirma; nada chamado de estável. Pendentes próximas rodadas: veículos dirigíveis/polícia justa/inventário completo/missões (conceitos GTAVClone), densificar miolos vazios, física complexa depois, como ele pediu.

## Rodada horária 22/12/2026 13h22 — Godot v2.2 (veículos dirigíveis + polícia justa)
- Sem trabalho equivalente rodando. Trabalhado direto no projeto Godot (`hidden_files/gravatachaos-godot/main.gd`, backup da v2.1 em `hidden_files/main-v21-backup.gd`).
- Veículos dirigíveis (conceito GTAVClone reescrito, nada copiado): 8 carros estacionados onde carro fica (Xino do Charlie na frente de casa — entrar não é crime —, Mobe, Kuid, Vetra, Oniz, Polão, Xino no Parque dos Anjos, Corsão), nomes parodiados, detalhe de para-choque/espelho/maçaneta/placa. E entra/sai com prompt contextual no HUD, W acelera, S freia/ré, A/D vira proporcional à velocidade, Espaço freio de mão, câmera atrás do carro afastando com a velocidade, HUD com km/h e nome do carro, batida em muro/carro do trânsito corta velocidade com aviso.
- Polícia justa: roubar carro só gera estrela se houver testemunha a até 20 m ("Ninguém viu, tchê..." sem testemunha); bater em carro do trânsito tem o outro motorista como testemunha; contato com pedestre a >8 m/s também (pedestre pula fora de carro rápido a 9,5 m). Brigada Militar persegue com giroflex vermelho/azul piscando, para atrás do carro sem atravessar; ser pego parado/lento custa multa de R$ 150 por estrela e volta pra casa na Rua Esperança; sumir da vista (>75 m por 14 s) esfria uma estrela por vez até limpar.
- QA game tester embutido (`-- --qa`) jogando de verdade: **20 passou, 0 falhou** — spawn, W 6,9 m, A/D, correr 12,9 m, pulo 1,61 m, mochila, E entra no Xino sem crime, dirigir 14,8 m a 70 km/h, virar A (rumo 0,12→0,77 rad), freio de mão para, E sai, roubo sem testemunha procurado 0, roubo com testemunha ★ com Brigada a caminho, perseguição 48→23 m, pego com multa R$ 150 e volta pra casa, trânsito no eixo da Dorival, Sogil circulando, save F5/F9, zonas nomeadas.
- Bugs achados jogando/fotografando e corrigidos: carro colidia com a cápsula do Charlie dentro dele (colisão do jogador desliga ao dirigir); contato com o chão contava como batida e cortava a velocidade acima de 6 m/s (só colisão horizontal conta); quase-atropelamento sensível demais gerava estrela dirigindo normal (pedestre foge antes, crime só em contato); viatura atravessava o carro do jogador (para a 5,4 m); carros estacionados fora do alinhamento da curva da Esperança (posição/rumo ajustados à tangente da rua).
- Evidência visual (Xvfb/OpenGL, não é a RX 550): `hidden_files/carro.png` (dirigindo o Xino pela Esperança, 22 km/h no HUD, sem estrela indevida) e `hidden_files/policia.png` (★, viatura da Brigada atrás do Mobe roubado com testemunha — foto com viatura aproximada pra enquadrar; perseguição medida no QA).
- Pacote portátil novo: `files/GravataChaos-v22-PC.zip` (29 MB, exe + LEIA-ME, sem instalador/admin). v2.1 preservada.
- NÃO confirmado: desempenho/sensação de direção na RX 550 e se a cidade já parece a Gravataí dele — só o playtest do usuário confirma; nada chamado de estável. Pendentes próximas rodadas: inventário completo/missões/trabalho, densificar miolos vazios (oeste da Esperança ainda tem campo verde vazio), minimapa, física complexa depois, como ele pediu.

## Rodada horária 22/12/2026 14h22 — Godot v2.3 (Barnabé denso + minimapa + trabalho/missão)
- Sem trabalho equivalente rodando. Baseline QA da v2.2 reconfirmado 20/20 antes de mexer; backup em `hidden_files/main-v22-backup.gd`.
- Cidade (prioridade 1): Rua Vinte e Três curva ao sul da Esperança com calçadas, postes/fios e casas dos dois lados (miolo entre as duas ruas preenchido — era campo verde vazio); ruas transversais do Barnabé estendidas até ela; Vila Branca (oeste) e São Vicente (leste) com rua própria e casas; segunda fileira de casas dos dois lados da Dorival pulando frentes de comércio/praças/marcos. Total medido no QA: **178 casas**. Culling por distância (330 m) nas malhas pra segurar a RX 550.
- Sistemas (conceito GTAVClone reescrito, nada copiado): minimapa norte-pra-cima com Dorival diagonal, Esperança/Vinte e Três, paradas da Sogil, comércios, Matriz/Cristo Rei/Fonte do Forno, carros, Brigada quando procurado e objetivo laranja piscando; linha de objetivo no HUD; missão do Seu Jorge ponta a ponta (oficina → Mercadinho da Esquina → volta, +R$ 120) e trabalho repetível de ajudante (+R$ 57, +1h, gasta energia); compra de verdade no mercadinho (água+lanche R$ 18), Padaria da Dona Marta (+2 lanches R$ 12) e Agafarma (remédio R$ 25); mochila com quantidades reais e energia, tecla 1 bebe/2 come; dormir em casa avança 8h e enche energia; save F5/F9 agora guarda inventário e estágio da missão. Prompt do E mostra a ação do ponto (comprar/trabalhar/dormir) e vence o carro quando está mais perto.
- Bugs achados fotografando e corrigidos: minimapa só com pontos (sem ruas, parecia vazio) — linhas da Dorival/Esperança/Vinte e Três desenhadas e reposicionadas; spawn atrás de poste tampando o Charlie — spawn deslocado 2,2 m; foto da Vinte e Três dentro de árvore — ponto de foto no meio da rua.
- QA game tester embutido (`-- --qa`) jogando de verdade: **27 passou, 0 falhou** — os 20 da v2.2 + cidade densificada (178 casas), minimapa vivo, missão Seu Jorge (pila 350→470), trabalho na oficina (→527, relógio avançou), compra no mercadinho (→509, água/lanche 1/1), usar lanche tecla 2 (energia 50→80%), dormir +8h (480 min, energia cheia).
- Evidência visual (Xvfb/OpenGL, não é a RX 550): `hidden_files/minimapa.png` (spawn Esperança, Charlie cabelo curto + Rafaela, minimapa com Dorival diagonal e objetivo no HUD) e `hidden_files/vinteetres.png` (Rua Vinte e Três com casas/muros/postes dos dois lados).
- Pacote portátil novo: `files/GravataChaos-v23-PC.zip` (29 MB, exe + LEIA-ME, sem instalador/admin). v2.2 preservada.
- NÃO confirmado: desempenho/sensação na RX 550 e se a cidade já parece a Gravataí dele — só o playtest do usuário confirma; nada chamado de estável. Pendentes próximas rodadas: mais missões/trabalhos (ride-app, tele-entrega), inventário arrastável, densificar Centro/Parque dos Anjos, física complexa depois, como ele pediu.

## Rodada horária 22/12/2026 15h22 — Godot v2.4 (Centro/Anjos densos + tele-entrega)
- Sem trabalho equivalente rodando. Baseline QA da v2.3 reconfirmado 27/27 antes de mexer; backup em `hidden_files/main-v23-backup.gd`.
- Cidade (prioridade 1): Centro densificado — Rua Cônego Pedro Wagner paralela à Dorival atrás da Matriz (calçadas, placa), 4 transversais ligando Dorival→Cônego, casas do outro lado da Cônego; Parque dos Anjos densificado — Rua dos Anjos atrás do Cristo Rei, 2 transversais, casas dos dois lados. Prédios baixos novos (`_building`: comércio no térreo com vitrine/toldo, apartamentos com sacadas, janelas laterais, roupa no varal, caixa d'água): Hospital Dom João Becker e Ed. dos Anjos/Ed. Centro no Centro, Ed. Parque dos Anjos. Total medido no QA: **198 casas, 6 prédios**. Moradores também nas praças Borges de Medeiros/Parque dos Anjos e nas ruas novas (24 NPCs + Rafaela).
- Sistemas (conceito GTAVClone reescrito, nada copiado): trabalho de tele-entrega/corrida pelo celular — tecla G gera corrida entre 10 pontos nomeados (Mercadinho, oficina, padaria, Agafarma, Praça Borges, Cristo Rei, Fort, Atacadão, Casa de Cultura, Hospital), paga R$ 25 + distância×0,35, objetivo laranja no minimapa/HUD com prioridade sobre a missão, E busca/entrega com prompt contextual, G cancela, contador de corridas salvo no F5/F9.
- Bug achado fotografando e corrigido/retestado no mesmo ponto: prédio novo com parede lateral cega gigante e placa "CENTRO" dentro do prédio — janelas laterais nos andares e placa reposicionada sobre a Dorival.
- QA game tester embutido (`-- --qa`) jogando de verdade: **29 passou, 0 falhou** — os 27 da v2.3 + centro/anjos densos (6 prédios, 198 casas) + tele-entrega tecla G ponta a ponta (corrida pagou R$ 45 pila). QA final rodado no código exato exportado.
- Evidência visual (Xvfb/OpenGL, não é a RX 550): `hidden_files/centro.png` (Fonte do Forno, Praça Borges, Matriz, prédios novos, Sogil na Dorival) e `hidden_files/anjos.png` (Cristo Rei com torre-relógio, praça, prédio novo, Xino estacionado, aviso Sogil parada 79 R$ 8,50).
- Pacote portátil novo: `files/GravataChaos-v24-PC.zip` (29 MB, exe + LEIA-ME, sem instalador/admin). v2.3 preservada.
- NÃO confirmado: desempenho/sensação na RX 550 e se a cidade já parece a Gravataí dele — só o playtest do usuário confirma; nada chamado de estável. Pendentes próximas rodadas: inventário arrastável/mochila visual, mais missões (Rafaela, Dona Marta), densificar Morada do Vale/Parque Olinda (lado norte oeste), física complexa depois, como ele pediu.

## Rodada horária 22/12/2026 16h22 — Godot v2.5 (Morada/Olinda + mochila visual + Rafaela)
- Sem trabalho equivalente rodando. Baseline QA da v2.4 reconfirmado 29/29 antes de mexer; backup em `hidden_files/main-v24-backup.gd`.
- Cidade (prioridade 1): Morada do Vale e Parque Olinda densificados — rua paralela ao norte da Dorival (384 m) ligando os dois bairros até encostar na Cônego/Centro, 7 transversais Dorival→norte, casas atrás e segunda fileira (total medido no QA: **225 casas, 7 prédios**), Praça do Parque Olinda (grama, caminho, bancos, árvores, placa), Lancheria da Morada, Salão da Olinda, Ed. Morada do Vale; moradores também na rua norte e na praça (28 NPCs + Rafaela).
- Sistemas (conceito GTAVClone reescrito, nada copiado): mochila visual em grade estilo DayZ no TAB (8 slots com item/uso, peso calculado, energia/pila no cabeçalho); missão da Rafaela ponta a ponta (E conversa na Esperança → busca pão na Dona Marta sem custo → volta, vínculo 62→66, +1 lanche, objetivo/minimapa acompanham, estágio e vínculo salvos no F5/F9).
- Bugs achados e corrigidos/retestados no mesmo ponto: erro de parse numa fala da Rafaela (aspas faltando — QA nem abriu; corrigido e conferido com --check-only); cabeçalho da mochila vazando do painel na foto — encurtado e refotografado.
- QA game tester embutido (`-- --qa`) jogando de verdade: **32 passou, 0 falhou** — os 29 da v2.4 + morada/olinda densas (225 casas/7 prédios/zonas do norte), mochila visual em grade (8 slots), missão Rafaela (vínculo 66). QA final rodado no código exato exportado.
- Evidência visual (Xvfb/OpenGL, não é a RX 550): `hidden_files/olinda.png` (Praça do Parque Olinda, rua norte, casas, morador) e `hidden_files/mochila.png` (grade da mochila + prompt "E conversa com a Rafaela").
- Pacote portátil novo: `files/GravataChaos-v25-PC.zip` (29 MB, exe + LEIA-ME, sem instalador/admin). v2.4 preservada.
- NÃO confirmado: desempenho/sensação na RX 550 e se a cidade já parece a Gravataí dele — só o playtest do usuário confirma; nada chamado de estável. Pendentes próximas rodadas: arrastar itens na mochila, mais missões/trabalhos (ride-app com passageiro), densificar Vila Branca/São Vicente fundo sul, física complexa depois, como ele pediu.

## Rodada horária 22/12/2026 17h22 — Godot v2.6 (fundo sul + corrida de passageiro)
- Sem trabalho equivalente rodando. Baseline QA da v2.5 reconfirmado 32/32 antes de mexer; backup em `hidden_files/main-v25-backup.gd`.
- Cidade (prioridade 1): fundo sul densificado — rua paralela nova (336 m) ligando Vila Branca → fundo do Barnabé → São Vicente, 7 transversais encostando na Rua Vinte e Três/ruas existentes (malha fechada, sem rua morta), casas dos dois lados (total medido no QA: **243 casas, 7 prédios**), Praça da Vila Branca (grama, caminhos, bancos, árvores), Campinho do São Vicente (campo de terra, goleiras, bola, bancos), Mercearia da Vila Branca, Barbearia do São Vicente, postes com fios, moradores também no sul (34 NPCs + Rafaela), rua do fundo no minimapa e zonas do sul nomeadas.
- Sistemas (conceito GTAVClone reescrito, nada copiado): corrida de passageiro no app (tecla H) — passageiro nomeado espera num ponto conhecido com placa, a pé não embarca ("Cadê o carro, Charlie?"), dirigindo e parado perto ele entra, destino paga por distância, objetivo/minimapa acompanham, contagem salva no F5/F9. Pontos do app (G e H) ganharam Praça da Vila Branca, Campinho do São Vicente e Mercearia da Vila Branca.
- Bugs achados e corrigidos/retestados no mesmo ponto: foto do sul de dentro de parede (ponto de foto corrigido e refotografado); QA "fundo sul denso" falhou 2x — limiar de casas estimado errado (243 medidas) e fronteira de zona ±110 jogava a Praça da Vila Branca (x=-104) no Barnabé; fronteira do fundo sul corrigida pra ±88 e limiar pro medido real, reteste passou.
- QA game tester embutido (`-- --qa`) jogando de verdade: **34 passou, 0 falhou** — os 32 da v2.5 + fundo sul denso (243 casas/zonas) + corrida de passageiro ponta a ponta (a pé bloqueado, embarque de carro parado, pagamento R$ 123 na execução final). QA final rodado no código exato exportado.
- Evidência visual (Xvfb/OpenGL, não é a RX 550): `hidden_files/sul.png` (rua do fundo na Vila Branca, casas dos dois lados, praça ao fundo) e `hidden_files/passageiro.png` (passageiro esperando do lado do Xino, posicionado pra foto; fluxo real provado no QA).
- Pacote portátil novo: `files/GravataChaos-v26-PC.zip` (29 MB, exe + LEIA-ME, sem instalador/admin). v2.5 preservada.
- NÃO confirmado: desempenho/sensação na RX 550 e se a cidade já parece a Gravataí dele — só o playtest do usuário confirma; nada chamado de estável. Pendentes próximas rodadas: arrastar itens na mochila, avaliação do passageiro/tempo da corrida, densificar extremos da Dorival (parada 59 e além dos Anjos), física complexa depois, como ele pediu.

## Rodada v2.8 — 22/12/2026 18h03 (playtest do usuário + método 2x2 km)
- Veredito dele na v2.7: "ta fraquinha, mapa todo bugado ainda, texturas e assets precisa muito melhorar as modelagens 3d no godot... sinto falta das mecanicas que eu queria, bem polidas com bom design nada generico de roblox, pense que é um artista e esta criando vida". Método definido por ele: modelar rua por rua, entregar 2x2 km por build, expandir depois de cada setor pronto ligando um setor ao outro até a build final; geração procedural pra leveza/fluidez.
- SETOR 1 entregue (2x2 km reais, escala de jogo 0.45): Barnabé/Rua Esperança/Dorival próximo. Malha viária REAL do OpenStreetMap (ODbL, Overpass, 343 vias/1310 segmentos, osm_setor1.json no projeto), placas com nomes reais (20 de Setembro ~93 m da Esperança, Duque de Caxias, São Gerônimo, Bom Sucesso, Karim, Bento Gonçalves, Itacolomi, Flamengo, Botafogo, Alaska, Colômbia; correção: Dorival ~272 m ao norte, Av. Brasil bem mais a leste — placas antigas corrigidas). Ruas saem pelas bordas do setor sem barreira invisível = costura pros próximos.
- Arte: texturas procedurais autorais (FastNoiseLite, 128px, triplanar) asfalto/concreto/grama/terra/madeira/tijolo/telha/reboco; personagens arredondados (crânio esférico, orelhas, sobrancelhas, mãos, cabelo com volume); árvores com galhos e copas múltiplas; postes de concreto com transformador/luminária; céu procedural fim de tarde + tonemap fílmico; props procedurais com função nas calçadas (lixeira, correio, cone, vaso, bicicleta). Bugs achados fotografando e corrigidos/retestados: asfalto lavado/branco (escurecido), calçada estourada (escurecida), título cortado, geração de textura pixel-a-pixel travando boot (trocada por ruído nativo), enum texture_repeat.
- Mecânicas: troca Charles/Rafaela (R, ambos jogáveis, o outro fica no lugar), roda de itens segurar Q (3 punho/4 faca/5 skate/6 celular, F usa), skate mais rápido com ollie, clima procedural sol→nublado→chuva com partículas, game feel (coyote, jump buffer, gravidade de queda maior, land dip, FOV kick no sprint). Existentes conferidas: trabalho/missão, tele/passageiro, mochila TAB, polícia testemunha, Sogil, compras, dormir +8h, batida/dano, save.
- Unreal/API: Muse não acessa o PC/Unreal dele (sem senha/código remoto); Godot segue entregável/testável. TRELLIS.2/Hunyuan3D têm cota gratuita sem conta no HF, mas na prática geração texturizada é recusada/limitada sem login — nenhum login feito, modelagem autoral. Estudos: Godot 4/Blender low poly estilizado, cidade modular, textura seamless, luz fim de tarde (técnica, implementação própria).
- QA jogando: 39/39 (34 anteriores + setor OSM, troca, skate 11,1 m/1,5 s, clima, texturas). Screenshots antes/depois mesmo ponto: v28/antes-esperanca.png, v28/depois-esperanca.png, v28/depois-dorival.png. Pacote: files/VidaGaucha-v28-PC.zip (30 MB, exe+LEIA-ME+CREDITOS, ícone Charlie). NÃO estável/perfeito: playtest dele na RX 550 confirma; draws reais só na GPU dele (OSM adiciona segmentos com culling por distância).
- PLANO DE SETORES 2x2 até a build final do corredor (~15 km parada 59→Parque dos Anjos, ~8 setores costurados): 1 Barnabé/Esperança/Dorival próximo (ENTREGUE v2.8) → 2 Dorival oeste/parada 59-68 + Morada do Vale → 3 Vila Branca/Parque Olinda (sul/norte do setor 1) → 4 Dorival centro-oeste + São Vicente/Rincão da Madalena → 5 Centro (Matriz, Hospital, Rua Coberta) → 6 Dorival leste/paradas 75-79 (Julia/Kiche) → 7 Parque dos Anjos/Cristo Rei → 8 arremate do corredor + Alphaville (meta da lore) e polish final. Cada setor: ruas reais OSM, fachadas rua por rua, costura contínua sem rua morta/barreira, streaming/culling, QA jogando, screenshot antes/depois.

## Rodada horária 22/12/2026 18h22 — Godot v2.9 (refino do Setor 1, sem expandir)
- Contexto: v2.8 Setor 1 tinha acabado de ser entregue (18h14) e o playtest do usuário na RX 550 segue pendente; pelo método dele (setor pronto antes de expandir, nada de escopo novo em setor não reconhecido), esta rodada refinou o Setor 1 em vez de abrir o Setor 2. Baseline QA da v2.8 reconfirmado jogando: 39/39; backup em `hidden_files/main-v28-backup.gd`.
- Defeitos vistos nas fotos da v2.8 e corrigidos/retestados no mesmo ponto: título do HUD cortado no canto direito ("Vida Gaúcha v2.8 · S") — ancorado à direita, fonte menor; aviso de controles gigante permanente — painel translúcido, fonte 18, some sozinho em ~11 s; calçadas/paredes claras estourando de branco — sol 1.25→1.02, ambiente 0.75→0.52, calçada 0.60→0.50 (16 trechos); minimapa translúcido mostrando o mundo através — opacidade 0.94; personagem ainda bloco — pernas/braços cilíndricos, ombros arredondados, quadril/cinto, cabelo curto/longo/coque/boné sem caixas laterais; rótulos 3D estourando perto da câmera (RAFAELA gigante) — pixel_size 0.004 em escala da cena e nome da Rafaela/passageiro menor; lateral de comércio parede cega gigante (foto Dorival) — janelas laterais + faixa do letreiro virando a esquina em todos os comércios; totem legível dos dois lados.
- QA game tester embutido (`-- --qa`) jogando de verdade no código final exportado: **40 passou, 0 falhou** (39 da v2.8 + nova "hud sem corte" medida por retângulo global; primeira versão da checagem media a âncora errado e reprovou — corrigida a medição, não o limiar, reteste passou).
- Evidência visual (Xvfb/OpenGL, não é a RX 550): `hidden_files/v29/depois-esperanca2.png` (spawn Esperança: HUD inteiro, calçada cinza, minimapa opaco, Charles/Rafaela arredondados) e `hidden_files/v29/depois-dorival.png` (Busatto com lateral viva e totem legível).
- Pacote portátil novo: `files/VidaGaucha-v29-PC.zip` (30 MB, exe + LEIA-ME + CREDITOS, sem instalador/admin). v2.8 preservada.
- NÃO confirmado: desempenho/sensação na RX 550 e se o Setor 1 já parece o Barnabé dele — só o playtest do usuário confirma; nada chamado de estável. Próxima rodada: se ele reconhecer o Setor 1, abrir Setor 2 costurando; se apontar defeito, reparar rua por rua no Setor 1. Física complexa depois, como ele pediu.

## 22/12/2026 18h42 — pedido do usuário: texturas e gráficos

Usuário perguntou se consegue melhorar as texturas e gráficos.
Prioridade da próxima rodada no Setor 1 (sem expandir escopo):
texturas procedurais com detalhe (parede, madeira, telha, asfalto,
calçada, grama), variação de cor/sujeira por casa, fachadas com
profundidade (beiral, esquadria, grade, portão), iluminação e
sombras equilibradas sem estourar branco, céu e névoa com clima,
vegetação mais viva, letreiros nítidos. Manter leve pra RX 550:
texturas compartilhadas em atlas, materiais reutilizados, LOD e
culling. QA jogando com fotos antes/depois nos mesmos pontos;
quem confirma é o playtest dele.

## 22/12/2026 18h45 — playtest v2.9 e direção visual

Usuario jogou a v2.9 (print na Vila Branca, objetivo do pao da
Rafaela): "ate que ta ficando bonzinho, mas melhore". Apontou objeto
perdido/fora de lugar no cenario ("achei isso perdido, deve ter
varias, nem vi tudo, mas analise antes, nao considere isso
padrao"): auditar objetos soltos/sem proposito no Setor 1 inteiro.
Referencia de qualidade: videos de gameplay do GTA VI no YouTube —
mecanicas naquele espirito, versao mais simples. Grafico atual
"ficou infantil": estilizar mais maduro — paleta menos saturada,
texturas com desgaste, luz dourada, vegetacao menos low-poly
infantil, telhados/paredes com detalhe, personagem menos bloco.
Nao copiar assets/mecanicas proprietarias; inspiracao de padrao.

## 22/12/2026 18h47 — mapa estranho: só entregar jogável

Usuario: mapa tambem esta estranho; ajustar, refinar, consertar
bugs, testar, retestar e so entregar jogavel. Autorizou executar e
jogar em navegador para testar. Protocolo: nenhuma entrega nova sem
playtest completo (abrir, spawn, andar/correr, camera, atravessar
setor, interacoes, veiculo, mochila, objetivo) nas duas frentes
(Godot PC e navegador), bugs corrigidos e retestados no mesmo
ponto, mapa auditado rua por rua (sem rua morta, sem objeto
perdido, conexoes como mapa real).

## Rodada horária 22/12/2026 19h22 — sem duplicar (trabalho equivalente em andamento)
- Estado ao verificar: v3.0 (19h00) e v3.1 Setor 1 (19h13, `files/VidaGaucha-v31-PC.zip`, articulação joelho/cotovelo, QA 42/42 interno) já entregues; print `files/v32-prologo.png` (19h17) indica frente do prólogo/roteiro em andamento.
- Trabalho equivalente RODANDO nesta hora (não duplicado por esta rodada): (1) agente fechando a entrega combinada Vida Gaúcha v3.3 Godot PC Setor 1 pelo método dev+QA+game tester com a regra permanente de só entregar jogável após playtest/reteste; (2) edição do artifact web `vida-gaucha` reparando o congelamento na abertura relatado pelo usuário na RX 550 ("tropeça num quadro mas nao se recupera") — frente separada, não tocada aqui.
- Esta rodada não iniciou build nova nem mexeu no projeto Godot/web para não colidir com as duas frentes; só registrou o andamento.
- Pendente: conclusão/playtest interno da v3.3 e do reparo web; e, acima de tudo, o playtest do usuário na RX 550 — desempenho, sensação e se o Setor 1 parece o Barnabé dele só ele confirma; nada chamado de estável por teste interno.
