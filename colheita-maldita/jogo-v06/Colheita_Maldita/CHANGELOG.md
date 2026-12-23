# Changelog

## v0.6 — Armas do Vale
- Arco de caça + flechas fabricáveis (Nv 3), pistola/espingarda/rifle em
  caixas de armamento por bioma, caixas de munição, balas fabricáveis (Nv 6).
- Mira com mouse, F troca de arma, T recarrega, coice/clarão/dispersão,
  barulho atraindo infectados, HUD da arma equipada.
- Saque das regiões rendendo itens; save antigo migrado; executável novo.


## v0.5 — O Sobrevivente
- Nova lore: Elias é o único sobrevivente da queda do voo 412 e encontra
  o acampamento de exilados. Cutscenes de início, meio (sinal de rádio)
  e fim (Torre do Resgate).
- RPG: XP/níveis, desbloqueios por nível, 9 receitas (5 ferramentas
  aprimoradas), ficha do personagem com mapa (K).
- 26 regiões procedurais com biomas, placas de fronteira, tela de viagem
  animada, perigo crescente, estado salvo por região e 6 novos NPCs.
- Clima dinâmico: tempestade com raios, chuva ácida, nuvem tóxica do
  vírus; infecção, temperatura, molhado/lama e defesas (abrigo/máscara).
- Física: separação de corpos, knockback com atrito, pedra arremessada
  (R), água/lama/vento afetando o movimento.
- Correções do print do playtest: fome/sede drenando rápido demais e
  chão da vila em xadrez.
- Executável Windows portátil atualizado; save antigo migrado.


## v0.4 — Animações quadro a quadro
- 166 quadros de animação gerados em camadas (pernas, braços, tronco e
  cabeça) a partir dos sprites do atlas: andar em 4 quadros nas 3
  direções para Elias, NPCs e infectados; golpe em 3 quadros; dano;
  investida dos infectados; cachorro com rabo abanando; animais do
  curral; galinhas bicando.
- Árvores balançando no vento, fumaça de chaminé/fogueira, chama
  tremulando e respiração em repouso.
- Correções de QA da rodada: passada do infectado de lado ajustada para
  não desmontar o sprite; margem dos quadros compensada na renderização
  para ninguém encolher andando.
- Executável Windows portátil atualizado; save v0.3/v0.2 migrado.


## v0.3 — Interiores e NPCs (+ executável)
- **Executável Windows portátil** (`Colheita Maldita.exe`, ícone próprio,
  F11 tela cheia, sem instalar e sem internet). O `index.html` continua
  funcionando no navegador como alternativa.
- **Interiores jogáveis** dos 6 prédios, com piso/parede/janelas próprios,
  móveis interativos (cama, fogão, baús, prateleiras, macas, armário de
  remédios, colheita da estufa) e bilhetes com lore da clínica e da
  casa abandonada. Dormir agora é na cama, dentro de casa.
- **4 NPCs** (Dona Marta, Seu Jorge, Dra. Lúcia, Tomé) com sprites
  próprios derivados do atlas, rotinas por horário atravessando portas,
  diálogo com escolhas, trocas repetíveis, uma missão cada e confiança.
- Refeição cozinhada no fogão; salvamento v0.2 migrado automaticamente.
- Correções de QA da rodada: porta ganha do NPC no prompt quando o
  jogador está colado nela; NPC atravessa a porta em vez de teleportar
  na frente do jogador; alcance dos móveis ajustado.


## v0.2 — Fazenda do Cedro (refinamento)
O protótipo 0.1 era uma prova de conceito com formas geométricas. A v0.2
transforma o mesmo conceito numa vertical slice jogável de verdade:

**Visual**
- Sprites reais recortados do atlas conceitual do projeto (101 arquivos):
  casa, celeiro, estufa, mercearia, clínica, casa abandonada, torre,
  árvores, animais, infectados, cultivos, itens e tiles de chão.
- Chão pré-renderizado com variação (grama, flores, terra, cascalho,
  asfalto, lago), sombras, ordenação por profundidade, partículas,
  vaga-lumes, chuva, luz de lanterna/fogueira/postes e noite de verdade.
- Menu inicial com a identidade do pitch, HUD completa (barras, relógio,
  minimapa, objetivo com marcador e distância, barra de ferramentas).

**Jogabilidade**
- Missão guiada em 5 passos até a fogueira, depois sobrevivência livre.
- Agricultura: 12 canteiros, 3 cultivos, plantar/regar/crescer/colher,
  regador enchido no poço, chuva rega, dormir avança o estágio.
- Coleta com golpe (árvores e pedras), arbustos de frutinhas/fibra,
  4 pontos de saque (mercearia, clínica, casa abandonada, carro).
- Fabricação: fogueira, barricada e bandagem.
- Infectados com IA de vagar/farejar/perseguir/atacar, brutamontes,
  separação entre eles, barricada como alvo, noite mais perigosa.
- Cachorro companheiro que segue e late para avisar; animais no curral.
- Sobrevivência completa: fome, sede, fôlego, comer, curar, dormir,
  morte com retorno à fazenda (sem punição irreversível).
- Sons sintetizados (passos, golpes, coleta, latido, gemidos, vento,
  chuva) sem nenhum arquivo de áudio.
- Salvamento automático + Continuar, pausa com opções de som e tremor.

**Correções de QA da própria rodada**
- Botão do menu focado não é mais reativado pelo Espaço durante o jogo.
- Mesa de trabalho saiu do caminho entre a casa e a horta.
- Caixa de correio saiu do meio dos canteiros; pedras fora da praça.
- Placas dos prédios não cortam nem flutuam fora da tela.
- "Abóbora" com acento em todos os prompts.

## v0.1 — Protótipo
Mapa top-down com formas provisórias, câmera, colisão simples, casa e
celeiro, árvores coletáveis, 3 canteiros, relógio, noite, necessidades,
1 infectado e combate corpo a corpo. Sem salvamento, HUD mínima.
