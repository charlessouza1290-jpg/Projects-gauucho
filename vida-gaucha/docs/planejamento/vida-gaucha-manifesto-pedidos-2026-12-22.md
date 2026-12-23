# Vida Gaúcha — Manifesto de pedidos do usuário (auditoria de entrega)
Atualizado 2026-12-22 21:17 -03: "ajuste as fontes a hud e faça todos os meus pedidos"
Regra: nenhuma build entregue sem conferir item a item — entrou / quebrou / ficou pra próxima, com evidência. Nunca fingir que entrou.

## Fontes e HUD (pedido novo, a partir dos prints v3.9)
- [ ] Fonte legível e bonita (gratuita/licenciada, crédito), hierarquia de tamanhos,
      contorno/sombra leve, acento pt-BR correto, escala por resolução
- [ ] Painel de objetivo sem ocupar meia tela; sem sobreposição objetivo/GPS/stamina/vida
- [ ] Labels 3D (nome de personagem, rua, carro) menores, com fade por distância
- [ ] Minimapa legível (ruas desenhadas, rota GPS roxa, norte), mapa grande M legível
- [ ] Legenda embaixo no centro, prompt de interação claro, versão correta no HUD
- [ ] Formato do print dele: instruções topo-esquerda; $ + mapa + vida topo-direita;
      celular embaixo-esquerda (T: mensagens/mapa/missões/itens/trabalhos/carteira/vida);
      TAB itens; J guia de missões dois caminhos

## Visual mesh/texturas (veredito 21:16)
- [ ] Sem casa branca estourada; textura legível parede/telhado/asfalto/calçada/madeira
- [ ] Carro com pintura/textura/vidro/roda/farol/interior; casal visível dentro
- [ ] Personagem sem bloco preto; NPC variado, nunca clone, nunca robótico
- [ ] Cidade parecer Gravataí: casa brasileira, comércio local fiel, marca famosa paródia
- [ ] Alvo: arte da família Rua Esperança (madeira em cima, padaria, parada, luz dourada)

## Animações e mecânicas (19:52)
- [ ] Rafaela entra/sai do carro junto, porta abre/fecha com mão na maçaneta
- [ ] Todas as animações auditadas: andar/correr/pular/agachar/escalar/vault/skate/
      dirigir/passageira/diálogo/NPC/família/pets, sem deslize de pé, sem T-pose
- [ ] Mecânicas polidas: câmera ombro+1ª pessoa só mouse, mochila grade, roda Tab/Q,
      celular T, guia J, GPS, skate de verdade, climb respeitando colisão, 30 fps liso

## Jogo (prompt mestre + roteiro)
- [ ] Setor 2x2 km rua por rua, depois costurar setores até parada 59→Parque dos Anjos
- [ ] Charles⇄Rafaela jogáveis, família Maria/Danilo (nunca alvo), lore 2015 com respeito
- [ ] Missões/diálogos/barks/coletáveis do roteiro por setor; polícia só com testemunha
- [ ] Liberdade total com consequência legível; pila; clima; dia/noite 1h=20min; dormir +8h
- [ ] Dublagem no jogo sincronizada com legenda no tempo certo
- [ ] Assets internet só gratuito/licenciado com crédito (Free3D conta dele via cofre,
      nunca senha no chat); o que ele curtir no Feed entra ou explica substituto

## Entrega
- [ ] Loop madrugada constroi/testa/refina; build amanhã verificada com 150 testes reais
- [ ] Ajustar/refinar/corrigir/playtestar/retestar no mesmo ponto antes de entregar
- [ ] Zip portátil exe ícone Charles + guia leigo; estável só após playtest RX 550 dele

## Personagens sem 3D feio (usuário 2026-12-22 21:43 -03)
"tira esse 3d feio, melhora esses modelos de personagens depois que tiver tudo certo, animaçoes realistas ok, quadro a quadro"
Ordem dele: primeiro tudo certo (estabilidade/visual/HUD/mesh/textura), DEPOIS modelos
de personagem novos e animações realistas quadro a quadro.
- [ ] Charles/Rafaela sem muletas: proporção natural, rosto/cabelo/roupa legíveis,
      identidade própria (ele curto escuro/cavanhaque/tattoo; ela longo escuro/maquiagem/tattoo)
- [ ] NPCs mesma qualidade, variados, nunca clone; Maria/Danilo crianças de verdade
- [ ] Animação realista quadro a quadro: contato do pé, peso, antecipação, follow-through,
      mão na maçaneta/volante, sentar/levantar, diálogo com gesto — revisada frame a frame
      em prints/sequência, sem deslize, sem robótico, sem braço rígido
- [ ] Nada muito Roblox; Bah City como direção de arte, nunca asset copiado

## Esqueleto humano real, sem bolinhas (usuário 2026-12-22 22:09 -03)
"nao me deixa essas bolinhas, tenta achar algo que possa usar esqueleto de humanos reais, anatomia e movimentos parecidos, ou o mais parecidos possivel e nivel maior de detalhamento nos personagens e npcs"
- [ ] Nada de esfera/bolinha em ombro/cotovelo/joelho/articulação; malha única com pele
      sobre esqueleto humanoide de verdade (Skeleton3D/bones, skinning, pesos)
- [ ] Anatomia e movimento o mais parecidos possível com humano real: proporção,
      músculo/volume, roupa sobre corpo, cabelo, rosto detalhado
- [ ] Maior nível de detalhamento viável em Charles/Rafaela e NPCs sem quebrar
      30 fps na RX 550 (LOD por distância, textura leve)
- [ ] Fonte só gratuita/licenciada com crédito; conta Free3D dele só via cofre

## Anatomia sexuada, rosto 1:1, NPC randomizado, carros brasileiros (22:11)
- [ ] Esqueleto humano com articulações pra movimento realista + massa corporal 3D
      modelada parecida com musculatura masculina e feminina (ombro/peito/braço/
      quadril/coxa diferentes, sem caricatura)
- [ ] Rosto dos protagonistas modelado 1:1 das artes oficiais/lore (Charles e Rafaela
      reconhecíveis de perto); NPCs randomizados (rosto/cabelo/corpo/roupa/idade)
- [ ] Carros modelos brasileiros reconhecíveis com nome paródia (ex. hatch popular,
      sedan, picape, SUV, van, ônibus Sogil), interior/porta/roda/farol/placa,
      sem copiar marca/logo/modelo protegido — inspirado, nome trocado, arte original

## Defeitos v4.2 staging vistos nos prints (23:09, corrigir antes de entregar)
- Corpo base superhero musculoso demais (Charles é magro na arte); rosto não 1:1
- Mãos brancas demais; roupa segunda pele; Maria/Danilo adulto em escala menor
- Frota ainda caixa simples; label de rua gigante no print da frota; legenda
  sobrepondo versão no HUD; QA final incompleto (89/90, reexecução lenta)
- FPS RX 550 não provado; validar custo dos rigs com LOD

## Veredito v4.2 prints (usuário 2026-12-22 23:14 -03)
"ta melhor, a cara deles ta meio feia ainda, mas faz parte, a estrutura ta boa,
veremos as animaçoes depois, os carros tbm tao muito quadrados estranhos, acho que
deve ter packs de carros brasileiros em 3d pessoal criava e usava no gta san andreas"
- Estrutura/esqueleto aprovada como base; rosto ainda feio — refinar rosto/olho/boca
- Carro quadrado estranho — curva, chanfro, proporção brasileira de verdade
- Pack de carro brasileiro estilo GTA SA: só usar se licença limpa do autor original;
  mod de GTA geralmente é modelo convertido/protegido — referência de forma, nunca rip
- Usuário 23:15: "pode usar as modelagens e mudar as marcas ora, facil" — explicado:
  trocar marca/logo não torna nosso um modelo ripado de mod/montadora; caminho é
  modelagem original inspirada nos brasileiros + nome paródia, ou pack com licença
  limpa do autor. Resultado visual o mesmo, sem risco pro jogo dele.
