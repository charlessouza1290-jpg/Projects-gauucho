# Vida Gaúcha — Resumo de construção do mapa do zero (versão web leve)

> Documento de construção para a versão web leve **Vida Gaúcha**, refeita do zero.
> Não mexer no projeto Godot a partir deste resumo — o Godot PC segue como trilha
> paralela. Fontes: `files/lore-charlie-filho-da-rua-esperanca.md`,
> `files/comercios-gravatai.md`, `files/referencias-cidade-gravatai.md`,
> `hidden_files/referencias-barnabe-2026-12-21.md` e o topo/prioridades de
> `hidden_files/checklist-madrugada-2026-12-21.md`, mais as decisões já registradas
> do usuário (nome Vida Gaúcha, mapa refeito do zero com assets 3D reais gratuitos
> de licença compatível e créditos registrados, sem login/senha em chat).

## 1. Princípio da reconstrução

- **Mapa novo, não remendo do antigo.** O veredito do usuário sobre a cidade
  anterior foi: “a cidade ta bugada, nao parece a minha, parece que voce nem
  mudou nada no que pedi”. A web leve nasce de um traçado novo, reconhecível,
  trecho por trecho, a partir das referências dele — não de grade genérica
  com letreiros colados.
- **Reconhecimento acima de escopo.** Primeiro o jogador precisa olhar e dizer
  “isso é o meu Barnabé / a minha Dorival”. Sistema novo em cima de cidade não
  reconhecida é proibido pela lição das rodadas anteriores.
- **Leve de verdade para a máquina dele:** RX 550 4GB, 16GB DDR4, Ryzen 3 3200G,
  Chrome. Se não roda liso aí, não está pronto — probe interno (SwiftShader)
  já aprovou build que congelou na máquina real.
- **Assets externos só gratuitos, com download liberado e licença compatível**
  (ex.: Creative Commons), com autor e licença registrados em arquivo de
  créditos. Nada pago, nada que exija login/senha do usuário, nada copiado do
  repositório GTAVClone (sem licença, cheio de asset de terceiro — só conceito
  de sistema reescrito do zero). Foto de referência nunca vira textura colada:
  recria-se a fachada em estilo estilizado.

## 2. Traçado-mestre

### 2.1 Eixo: Av. Dorival Cândido Luz de Oliveira, diagonal, paradas 59–79

- A Dorival é o **eixo diagonal** do mapa e a espinha de navegação: escopo
  pedido pelo usuário é **da parada 59 até o Parque dos Anjos, todos os bairros
  dos dois lados da Dorival, conectados como no mapa real**.
- Paradas numeradas são marcos de gameplay e de orientação (59, 62, 72, 75, 79…):
  abrigo/baia de ônibus, placa com o número em escala humana, semáforos
  sincronizados da parada 60 à 79, comércio de avenida, congestionamento em
  horário de pico.
- Avenida larga de verdade em relação a rua de bairro e ao Charlie/carro
  (bug histórico: Av. Brasil estreita e canteiro verde gigante atravessando
  cruzamento). Escala coerente casa × carro × personagem em tudo.
- Centro de referência do recorte inicial (Google Maps enviado pelo usuário):
  **-29.9285264, -51.0522136** (zoom 14), região Barnabé/Santa Cruz. Usar para
  conferir desenho real das ruas e de que lado da Dorival cada bairro fica —
  **não espelhar nem inventar o lado**; na dúvida, conferir no mapa/referência
  dele antes de construir.

### 2.2 Origem: Rua Esperança curva, casa de madeira, Barnabé

- **Spawn é a casa do Charlie na Rua Esperança, Barnabé** — casa com andar
  superior de madeira. Abertura: quarto apertado, sol da manhã na janela,
  contas atrasadas na cômoda, celular com duas notificações (Seu Jorge × Biel,
  ver §6), Charlie calça o tênis gasto, sai pela porta e o controle passa ao
  jogador pisando na Rua Esperança.
- **A Rua Esperança é curva** e a malha do Barnabé é **orgânica**, como nas
  capturas do usuário — nada de quarteirão em grade perfeita. É a primeira
  coisa a acertar: se a rua do spawn não parecer a dele, o resto não importa.
- Barnabé com identidade própria nas placas de esquina: nomes de datas e de
  países/estados — Rua Alasca, Rua Argentina, Rua Colômbia, Rua Campinas,
  Rua Diamantina, Rua Avaí, Rua Araci, Rua dos Americanos, Rua Tapuias,
  Rua Taquaras, Rua Três de Agosto, Rua Villa Lobos, Rua Vinte e Cinco de
  Fevereiro/Julho/Junho, Travessa Valsan, Travessa Volta Redonda, Rua Mauricio
  de Nassau, Rua José Bonifácio, Rua Guimarães Rosa, Rua Pedro Maia,
  Rua Otávio Schemes, Av. Bento Gonçalves. (Placa em escala real, nunca placa
  gigante flutuando — bug histórico.)
- Vila com verdade e respeito, sem caricatura: casas populares de madeira e
  alvenaria, asfalto gasto/rua de terra onde couber, valeta, poste com fios,
  mercadinho de esquina, bar, igreja evangélica, campinho, gurizada na rua,
  chimarrão na frente de casa, muro alto, portão de grade, telha cerâmica,
  caixa d'água azul, parabólica, sacada com churrasqueira.
- **Rua Esperança tem história real e dolorida para o usuário** (tráfico no
  passado, vizinhos perdidos; hoje calma). Crime no jogo é ficção com
  consequência, nunca espetáculo dessa história, e o tema não vira “cor local”
  gratuita.

### 2.3 Ligações estruturantes (a malha tem que fechar)

- **Av. Brasil** duplicada entre a ERS-118 e a Rua Otávio Schemes (2 km no
  Barnabé) — corredor largo, não ruela.
- **Parada 72 é um cruzamento de verdade**, não um ponto solto: retornos/acessos
  envolvem Rua Olavia Loff, Rua Timbaúva, Rua Jerônimo Timóteo da Fonseca,
  Rua Dr. Jorge da Costa, Av. Brasil e a própria Dorival (Av. Dorival nº 3520 =
  parada 72). Vizinho: Comércio de Gêneros Alimentícios Busatto, Av. Dorival 3620.
- **Rua Otávio Schemes** como costura do Barnabé (padarias Unipan/Santa Maria
  na região; Santa Maria no nº 459).
- Saídas do bairro: acesso pela Av. Brasil; Rua dos Tupis como saída para a
  ERS-118. Detalhe real e datado opcional: obras de drenagem na ERS-118 no
  Barnabé (dez/2026–jan/2027) com cones, máquinas e placa — sem bloquear o
  mapa a ponto de frustrar.
- **Regra de ouro da malha:** nenhuma rua termina do nada, entra em construção
  ou fica sem conexão (bug histórico nº 1 da cidade). Toda rua nova nasce
  ligada nas duas pontas ou em beco intencional e legível (vila tem beco, mas
  beco desenhado, com fim visível e motivo). Travessia parada 59 → Parque dos
  Anjos a pé e de carro é teste obrigatório de cada entrega.

### 2.4 Bairros dos dois lados e ordem de construção

Construir e densificar **trecho por trecho**, fechando cada trecho jogável
antes de abrir o próximo (carregamento por setores, estilo Bah City):

1. **Barnabé / Rua Esperança** (spawn, malha orgânica, casa de madeira) e
   **Santa Cruz** no mesmo recorte inicial.
2. **Corredor da Dorival** com paradas, Sogil, comércios de avenida e os
   cruzamentos (72 em especial).
3. **Vila Branca** (Rua São Cristóvão como referência; farmácias e bazar a
   poucos quarteirões) e **Parque Olinda**.
4. **Morada do Vale** (I e III) — mercado de bairro, farmácias, entregas da lore.
5. **Centro** — Igreja Matriz, Casa de Cultura, hospital, praças (ver §3).
6. **Parque dos Anjos** — ponta do corredor e destino de entrega do caminho
   do crime; **Parque Florido** (parada 62), **Jansen** (parada 75),
   **COHAB C / Cohab da 72**, **Vera Cruz**, **Bom Sucesso**, **São Vicente**
   entram conforme o corredor avança, sempre no lado real da Dorival.
7. **Rincão da Madalena** (loteamentos Nova Conquista e Auxiliadora, Estrada
   Rincão da Madalena / Rua Lino Estácio dos Santos, Arroio Pascoal) como
   território do caminho do crime/facção — contato, entregas, respeito de
   facção, risco policial — com moradores tratados com respeito: a maioria é
   gente trabalhadora; o crime é uma camada do lugar, não o lugar inteiro.
   Pode entrar como expansão depois do corredor principal fechado.
- **Relevo do terreno** presente (a cidade não é uma tábua), mas suave e barato:
  altura por setor, sem física complexa nesta fase — o usuário adiou física
  complexa explicitamente (“ai depois a gente faz o resto”).

## 3. Comércios e marcos prioritários

Regra geral: comércio local de Gravataí fica **fiel** (nome, cor, letreiro
legível de longe, toldo/marquee quando houver, estacionamento quando grande);
marca famosa de fora vira **paródia estilo GTA**. Fachada com volume — nunca
prédio-caixa liso com letreiro colado. Cada comércio importante tem função na
economia (comprar, trabalhar, curar), não é só cenário.

### Âncoras grandes (corredor da Dorival primeiro)

- **Atacadão — Av. Dorival Cândido Luz de Oliveira, 2660 (COHAB C):** galpão
  longo de telha metálica laranja, letreiro verde “ATACADÃO”, marquee sobre a
  entrada envidraçada, cartazes amarelos de preço, estacionamento com vagas
  azuis. Priorizar esta unidade da própria Dorival. (seg–sáb 7h–22h, dom 8h–18h)
- **Fort Atacadista — Av. Dorival Cândido Luz de Oliveira, 6845, Parque
  Florido, parada 62:** marquee longa e baixa amarelo vivo sobre pilares
  brancos, letreiro vermelho “Fort ATACADISTA”, slogan “Bom negócio todo
  dia!”, frente envidraçada recuada, estacionamento enorme com vagas amarelas.
  **Cautela de fidelidade:** o nº 6845 fica bem longe do nº 3520 da parada 72 —
  conferir a posição real antes de posicionar; nunca tratar como vizinho da 72
  sem confirmar. Vale a mesma cautela para o Tabelionato do Barnabé
  (Av. Dorival, 4820).
- **MaxFort Atacado e Varejo:** galpão de telhado metálico claro, faixa
  vermelha/amarela, letreiro central, totem vertical alto, estacionamento de
  concreto enorme e cercado, gramado e calçada.
- **Rissul / Supper Rissul — Av. Centenário, 555, loja 327:** prédio bege de
  dois andares, totem vermelho alto com folha branca, palmeiras, faixa de
  pedestres. Supermercado com padaria/hortifruti/carnes.

### Bairro (comprar comida, trabalhar, remédio pra mãe)

- **Morada do Vale:** Fruteirão da Economia / Mercado da Economia (Rua Jorge
  Nunes, 360, Morada do Vale III — identidade laranja forte/preto/branco,
  carrinho laranja, “O mercado completo pra você!”); Farmácias São João
  (Rua Álvares Cabral, 557 — prédio azul/cinza de dois andares, faixa branca
  com letreiro vermelho/azul, “FARMÁCIA” vertical nos pilares, totem);
  Rede Atacadão Farma (letreiro laranja iluminado); Phormula do Vale
  (Av. Alexandrino de Alencar, 925, loja 02); **Farma Povo fechada** após 26
  anos — fachada fechada com placa de despedida, memória do bairro e fala de NPC.
- **Vila Branca e arredores:** Farmácias São João, Agafarma e Farmácias Preço
  Popular a poucos quarteirões da Rua São Cristóvão; Bazar da Alemoa;
  Tia Kuka e Cantinho Lanches; Pedrini.
- **Agafarma — Av. dos Estados, 407, Vera Cruz:** loja embaixo, moradia em
  cima, faixa amarela com “Agafarma” azul e coração, toldos azuis, prédio
  verde-água/bege com sacada de gradil branco, wind banner amarelo.
- **Farmácia Preço Popular:** faixa verde/branca com cruz vermelha, “PREÇO”
  vermelho e “POPULAR” verde, prédio de azulejo verde de dois andares.
- **Padarias/mercados para espalhar:** Dias Mercado / Mercadão do Dia
  (Rua Ibirapuitã, 725 — sobrado amarelo de dois andares, varanda com gradil
  branco, parabólica, marquee listrada azul, faixa branca com letreiro
  vermelho; modelo do comércio gaúcho: loja embaixo, moradia em cima);
  Padaria Santa Maria (Rua Otávio Schemes, 459); Unipan; Padaria Adulla
  (Av. José Loureiro da Silva, 1299); Venturini (Rua Pref. José Linck, 797);
  Mercado Padaria Sampaio (Rua Astória, 5); Padaria e Mercado Gaúcho
  (Rua Pampa, 516); Tai Comércio (Rua Saldanha).
- Farmácias vendem remédio para a mãe do Charlie e itens de saúde; mercados e
  padarias são compra de comida e trabalho honesto (repositor, entregador,
  ajudante). Horário real de funcionamento pode reger abrir/fechar no ciclo
  do dia.

### Vida noturna (parada 75, longe de casa — gastar custa o sonho)

- **Julia 75 Drink Bar — Av. Dorival Cândido Luz de Oliveira, 2020, Jansen
  (parada 75):** painel superior preto brilhante com borda vermelha, letreiro
  rosa choque em caligrafia cursiva “Julia 75” com silhueta reclinada,
  “DRINK BAR” em rosa, faixa de ripado de madeira, vitrines roxo/rosa, porta
  escura, calçada estreita, carros em frente; vizinhos: loja de motos com
  placa MOTUL à esquerda, portão laranja à direita. Aberta até 4h; Charlie tem
  18, entra — com consequência de reputação e de pila (sugestivo, sem nudez
  explícita).
- **Kiche 75 Pub Bar / Arena**, do outro lado da rua: galpão preto de dois
  andares, torre de pedra com letreiro circular “ARENA”, “KICHE 75 PUB BAR”
  em branco enorme, frente envidraçada, palmeiras, pergolado, placa de
  churrasquinho. O “rolê com a galera” em contraponto.

### Marcos cívicos e de gameplay

- **Hospital Dom João Becker — Av. José Loureiro da Silva, 1561, Centro:**
  prédio curvo de três andares branco/bege, marquee curva branca, letreiro
  azul, placa da Santa Casa, faixa azul de acessibilidade. Tratamento com
  custo e tempo, destino ao se machucar feio/morrer, ambulâncias, ligação com
  o tratamento da mãe.
- **Igreja Matriz São Miguel Arcanjo (1846)** na Praça da Matriz / Praça
  Dr. Avelino Pires de Sampaio — símbolo da cidade; caprichar no Centro.
- **Casa de Cultura de Gravataí** (Av. José Loureiro da Silva, 1350), Museu da
  Cidade / Museu Edmundo Wiener, Casa do Acampamento, Monumento ao Imigrante,
  Praça La Salle (feira de artesanato), Rua 20 de Setembro (arquitetura
  antiga), Quiosque da Cultura (Praça Eng. Leonel de Moura Brizola); marcos
  citados das fotos do TripAdvisor incluem ainda Fonte do Forno e Paróquia
  Cristo Rei.
- **Skate Park João Mask — Praça Tuiuti, Rua Borges de Medeiros, Bom Sucesso:**
  street plaza de concreto, bordas laranja/salmão com grafite, quarter pipes
  com grafite azul/verde, escadas com corrimão azul, ledges, árvores grandes;
  quadra de futevôlei, pracinha, chimarródromo. Skate jogável, NPCs skatistas,
  campeonato com prêmio em pila e risco real de tombo/lesão.

## 4. Charlie, Rafaela e NPCs

- **Charlie, 18 anos**, filho da Rua Esperança: magro, rosto fino, **cabelo
  curto** (decisão que substitui o cabelo longo da arte antiga), cavanhaque e
  bigode, brinco, tatuagens nos braços, sorriso largo, roupa com estampa
  legível, cargo, corrente, tênis gasto. Único visualmente — nenhum NPC é
  clone dele. Celular com tela trincada, poucos pila no bolso.
- **Rafaela**, namorada: cabelo longo escuro (já roxo), maquiagem marcada,
  tatuagens nos braços, sorriso largo. Personagem importante da lore, mesma
  qualidade do Charlie, modelada inspirada na referência — nunca foto como
  textura.
- **NPCs com a mesma qualidade do Charlie, variando** (inclusive mulheres):
  corpo, roupa, cabelo e cor de pele variados; nada de boneco genérico nem de
  exército de clones.
- **Elenco da lore:** mãe exausta e adoecida (dívidas, fiado cortado — motor da
  história); **Dona Marta** da padaria (guardava o pão dormido); **Seu Jorge**
  da oficina mecânica (primeiro trampo honesto, “aparece às 8h”); **Biel**,
  contato da esquina (entrega rápida pra Morada do Vale, “quinhentão na mão”);
  amigos de infância divididos entre o corre honesto e o dinheiro rápido.
- **Falas de NPC em gaúcho natural** — tchê, bah, capaz, tri, guri/guria,
  chinelo, mate/chimarrão, cacetinho, bergamota, sinaleira, parada; dinheiro é
  **pila** (“tô sem um pila”, “um milhão de pila”); bairro pobre é **vila**.
  Conversa de rua adaptada de acontecimentos reais da cidade (acidente na
  parada 72, esgoto da Corsan na Dona Isabel, poste/bueiro na Rua Araçá na
  Cohab da 72, atacadista novo trancando a Dorival, Farma Povo fechando,
  Best Trick no João Mask, feira na Praça La Salle, ônibus pra Porto Alegre
  atrasado, tapa-buraco na 72) — sem nomes de vítimas reais.

## 5. Regras visuais

- **Limpo, estilizado e leve, tipo Bah City**, para o esforço ir para animação
  natural e polida. Nada de visual Roblox/blocado, nada de genérico sem
  detalhe, **nenhum objeto aleatório espalhado** — cada objeto tem lugar e
  motivo (parkour só em objeto cotidiano da cidade).
- **Casas sem clonagem:** variar cor, muro, portão, telhado, madeira ×
  alvenaria, caixa d'água, parabólica, sacada. Reuso de geometria/material por
  baixo custo é bem-vindo; repetição visual percebida, não.
- Identidade por paleta e silhueta de setor (vila × avenida × Centro), HUD
  discreto com radar/minimapa circular, controles contextuais, carregamento
  progressivo por setores, tráfego e pedestres simples que dão vida.
- Letreiro legível de longe e em escala; fachada com volume, marquee/toldo,
  estacionamento demarcado nos grandes, NPC com sacola saindo de mercado.
- **Animação visível é requisito, não enfeite:** idle respirando, andar/correr
  sem deslizar, virar, agachar, pular, interagir, movimento secundário de
  roupa/corrente. O usuário precisa **ver** funcionando em gameplay.
- Clima procedural e progressivo; ciclo dia/noite (1 hora de jogo = 20 minutos
  reais; dormir avança 8 horas).

## 6. Regras de gameplay

- **Liberdade total a qualquer momento, consequência real de mundo** para cada
  escolha errada. Sem punição artificial, sem bloqueio invisível, sem “anjo da
  guarda”: Charlie é um guri comum da Rua Esperança tentando juntar
  **R$ 1 milhão** numa economia baseada na real e morar em Alphaville.
- **Dois caminhos que se excluem aos poucos (reputação dinâmica):**
  - *Corre honesto (CLT/empreendedor):* entregador de bike/app pela Dorival,
    ajudante na oficina do Seu Jorge, carga no Distrito Industrial, tele-entrega
    e ride-app; desbloqueia crédito, veículo legalizado, curso técnico, negócio
    próprio (barbearia/oficina), apoio dos moradores antigos. Bloqueia mercado
    negro e respeito de facção; progressão lenta, gestão de tempo/estresse/pila.
  - *Crime/facção:* entrega rápida (Parque dos Anjos, Morada do Vale), vigiar a
    entrada da rua, território (Rincão da Madalena); dinheiro vivo rápido,
    armas, carro de luxo roubado, capangas. Bloqueia emprego formal e banco,
    polícia caça mais, vizinhos bons fecham a porta. Respeitoso e fictício,
    nunca espetáculo.
- **Polícia só por crime testemunhado.** Morte tem consequência: acordar no
  Hospital Dom João Becker ou em casa custando pila e tempo.
- **Sogil de verdade:** ônibus branco/azul circulando e parando nas paradas
  numeradas (linhas tipo MV2 Morada do Vale / Pda. 72, MIDI Morada do Vale /
  Padre Réus via Parada 72, N1 Natal/ULBRA, R642 Glorinha/Gravataí),
  **passagem municipal R$ 8,50** pesando no orçamento, atraso e lotação em
  pico, cartaz Tarifa Zero, escolha real entre passagem, bike/skate e app.
  Metropolitano pra Porto Alegre ~R$ 13,65 (seletivo R$ 23,30) como referência
  de economia/fala.
- **Mochila estilo DayZ no Tab** (grade visual, item/quantidade/peso,
  clicar/arrastar para equipar, usar, largar, pegar do chão; hotbar 1–4 só
  atalho) e roda de armas no Tab; câmera só no mouse, terceira pessoa sobre o
  ombro com opção de primeira pessoa, controles padrão e suporte a controle
  Xbox One; roubo de veículo, skate, lojas/casas por progressão.
- Avisos sem spam (deduplicar “um carro te pegou” ×4) e HUD enxuto — texto
  demais brigando na tela já foi bug relatado. Tráfego presente, carro com
  silhueta brasileira e nome parodiado — nada de carro-caixa cinza em rua vazia.

## 7. Bugs históricos que a reconstrução não pode repetir

1. **Congelamento no Chrome do usuário (RX 550):** o mundo renderizava, HUD e
   menus respondiam, mas o mundo/personagem congelava logo ao iniciar — nas
   duas frentes (app e Chrome), apesar de probe interno passar. Lições:
   orçamento de performance pensado para a RX 550 desde o primeiro setor
   (poucos materiais/draw calls, instancing de repetidos, textura pequena,
   sombra barata ou nenhuma, pixel ratio limitado, streaming por setor com
   descarte), loop de animação com watchdog, e **se algo falhar no
   carregamento, mostrar aviso claro e pular/recuperar a etapa — nunca
   congelar em silêncio com HUD vivo**. Nenhuma build é “estável” por teste
   interno: quem fecha é o playtest dele, com gameplay sustentado (iniciar do
   zero e com save, andar/correr por minutos, girar câmera, agachar/pular,
   mochila/roda no Tab, atravessar bairros).
2. **Tela cinza na CGI/abertura:** abertura ou renderiza, ou pula direto pro
   jogo com aviso claro. Fluxo abrir → CGI → spawn testado inteiro.
3. **Charlie branco / “massa cinzenta” / T-pose / boneco duro:** já apareceu
   branco sem textura em terceira pessoa, braço branco em primeira, e “boneco
   duro pintado sem detalhes”. Se o modelo texturizado falhar, o fallback
   **nunca** é boneco branco liso — material/cor que preserve identidade (pele,
   cabelo curto, roupa escura) e erro registrado. Nada de T-pose em CGI, spawn
   ou gameplay; animação conferida visualmente, não só relatada.
4. **Ruas mortas:** rua terminando do nada, entrando em construção, sem conexão
   entre bairros; só um pedaço do recorte jogável. Malha fechada e travessia
   59 → Parque dos Anjos como prova (§2.3).
5. **Casas clonadas** e cidade genérica que “não parece a minha”: variação de
   fachada e fidelidade de trecho (§5, §2) antes de qualquer sistema novo.
6. **Escala quebrada:** avenida estreita, canteiro gigante em cruzamento, placa
   de rua gigante flutuando, prédio-caixa com letreiro colado.
7. **A/D invertido não confirmado ao vivo:** segurar A/D em cada câmera (1ª/3ª
   pessoa), toque e direção de veículo e registrar o deslocamento real antes
   de fachada nova; a resposta do usuário vale mais que teste automatizado.
8. **Sistemas ocos:** morte sem consequência, inventário só por tecla decorada,
   trânsito vazio, spam de mensagens, HUD poluído (§6).

## 8. Método de entrega (vale para cada rodada da web leve)

- Muse como **dev + QA + game tester**: implementar → jogar de ponta a ponta
  como jogador (abrir, spawn na Rua Esperança, mover/câmeras, mochila/roda,
  cruzar bairros, Sogil, trabalho/polícia, morte/respawn, Rafaela/NPCs) →
  registrar bug → corrigir → retestar **no mesmo ponto** → relatar como tester,
  com evidência visual de gameplay. Nada é “pronto” sem evidência visível, e
  qualidade quem confirma é o playtest do usuário na RX 550 dele.
- Entrega sempre jogável e segura para o PC dele; na web, abrir e jogar sem
  instalação. Relatório honesto: o que foi verificado, o que ainda está errado
  e o que só o teste dele confirma — sem liderar com contagem de checks.
