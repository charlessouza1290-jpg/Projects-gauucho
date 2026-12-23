# Colheita Maldita — v0.5 · O Sobrevivente

RPG de sobrevivência top-down em pixel art: plante, sobreviva, recomece.
Vertical slice refinada a partir do protótipo 0.1, usando os sprites do
atlas conceitual do próprio projeto.

## Executar no PC (executável)
1. Extraia o zip inteiro para uma pasta.
2. Dê dois cliques em **`Colheita Maldita.exe`**.
3. Não instala nada, não pede internet nem administrador.
   **F11** alterna tela cheia. O salvamento fica guardado no PC.

> Importante: mantenha o `.exe` junto dos outros arquivos da pasta —
> ele precisa deles para abrir. Não rode de dentro do zip sem extrair.

## Executar no navegador (alternativa)
Abra o `index.html` da pasta do jogo no Chrome, Edge ou Firefox.

## Controles
- **WASD / setas** — mover · **Shift** — correr
- **E** — interagir (plantar, regar, colher, poço, baús, dormir)
- **Espaço / J** — golpear (infectado, árvore, pedra)
- **1–5** — machado, sementes, regador, comida, lanterna
- **Q** comer · **H** curativo · **C** fabricar · **L** lanterna · **M** som
- **Esc / P** — pausar, salvar e opções

## A história (nova lore)
O avião de Elias caiu no Vale de Santa Bruma e ele foi o **único
sobrevivente**. Perto dali, um acampamento de exilados luta para
sobreviver aos infectados. Um sinal de rádio aponta para a Torre do
Resgate, na última região a leste. Cutscenes de início, meio e fim.

## O que a v0.5 tem (novidades)
- **RPG de sobrevivência**: XP e níveis, habilidades e receitas que
  abrem conforme o nível, ferramentas aprimoradas fabricáveis (machado
  reforçado, máscara, regador grande, botas, mochila, lanterna forte).
  Tecla **K** abre a ficha com habilidades e o mapa.
- **26 regiões** ligadas por placas de fronteira, com tela de viagem
  animada (Elias caminhando e olhando ao redor), biomas próprios
  (pântano, serraria, zona industrial, cemitério, mina, floresta
  queimada...), perigo crescente e 6 novos sobreviventes pelo vale.
- **Clima dinâmico perigoso**: sol, nublado, chuva, **tempestade** com
  raios e vento, **chuva ácida** que queima quem está exposto e
  **nuvem tóxica** do vírus que atravessa a região subindo sua infecção.
  Abrigo, máscara, fogueira e descanso são as defesas.
- **Sobrevivência elaborada**: infecção, temperatura corporal, corpo
  molhado/lama, fome e sede com ritmo mais justo.
- **Física e colisões melhores**: corpos se empurram sem atravessar,
  knockback com atrito, **pedra arremessada** com arco (tecla **R**),
  água e lama segurando as pernas, vento da tempestade.
- Assets novos derivados da arte: destroços do avião, placa de
  fronteira, torre de rádio, tendas dos exilados.
- Salvamento da v0.4/v0.3/v0.2 migrado automaticamente.

## O que já tinha (v0.4)
- **Animação quadro a quadro de verdade**: 166 quadros novos gerados a
  partir dos sprites do atlas — ciclo de andar de 4 quadros (frente,
  costas e lado) do Elias, dos 4 NPCs e de todos os infectados, com
  pernas, braços, balanço do corpo e cabeça pendendo nos infectados.
- Golpe de machado em 3 quadros (prepara, golpeia, volta), quadro de
  dano, investida do infectado ao atacar, cachorro andando e abanando
  o rabo, animais do curral andando e galinhas bicando o chão.
- Mundo vivo: árvores balançando, fumaça da chaminé e das fogueiras,
  chama tremulando e respiração quando parado.
- Salvamento da v0.3/v0.2 migrado automaticamente.

## O que já tinha (v0.3)
- **Interiores jogáveis** dos 6 prédios (casa, celeiro, estufa,
  mercearia, clínica e casa abandonada): entre pela porta com **E**,
  ande lá dentro, use móveis e saia pelo tapete ao sul.
- Dentro de casa: cama para dormir, fogão para cozinhar abóbora,
  baú de sementes e mesa de fabricação. Na clínica, maca que cura e
  armário de remédios. Na estufa, colheita diária. E bilhetes com lore.
- **4 NPCs com vida própria**: Dona Marta, Seu Jorge, Dra. Lúcia e Tomé
  têm rotinas por horário (trabalham, voltam para casa, dormem),
  conversas, trocas e uma missão cada um, com confiança em corações.
- Executável Windows portátil com ícone próprio.
- Salvamento da v0.2 é migrado automaticamente.

## O que já tinha (v0.2)
- Mapa jogável do Vale de Santa Bruma (fazenda, bosque, trilha, vila com
  mercearia e clínica, estrada, lago) com colisão e câmera suave.
- Arte de verdade: sprites recortados do atlas conceitual (casa, celeiro,
  estufa, lojas, árvores, animais, infectados, itens).
- Missão guiada em 5 passos: madeira → horta → suprimentos na mercearia →
  voltar para casa → fogueira. Depois, sobrevivência livre.
- Agricultura completa: 12 canteiros (cenoura, tomate, abóbora), plantar,
  regar com o regador do poço, crescer com o tempo e dormindo, colher.
- Sobrevivência: vida, fôlego, fome, sede, comer, curativos, dormir.
- Infectados com IA (vagam, farejam, perseguem, atacam), um brutamontes
  na clínica, noite mais perigosa, lanterna e fogueira com luz.
- Coleta (madeira, pedra, fibra, frutinhas), saques, fabricação de
  fogueira, barricada e bandagem.
- Cachorro companheiro que segue e late quando há infectado perto;
  animais no curral; clima com chuva que rega a horta.
- HUD completa com barras, relógio, minimapa, objetivo com marcador e
  seta de distância, barra de ferramentas e sons sintetizados.
- Salvamento automático a cada 15 s + botão Continuar no menu.

## Limitações honestas
- Ainda é uma vertical slice: sem interiores, NPCs com diálogo, armas de
  fogo, veículos dirigíveis ou o mapa grande final por chunks.
- O crescimento da horta é acelerado para teste (minutos, não dias).
- A arte vem do atlas conceitual; um atlas de produção com grade exata e
  animações quadro a quadro é o próximo passo visual.

## Estrutura
```text
Colheita_Maldita/
├── index.html            # o jogo (offline, sem dependências)
├── GUIA-LEIGO.md         # passo a passo para jogar e reportar
├── CHANGELOG.md          # o que mudou da 0.1 para a 0.2
├── assets/sprites/       # sprites recortados do atlas conceitual
├── assets/concept/       # pitch e atlas (referência, versão leve)
├── docs/GDD.md           # documento de design
├── docs/ARQUITETURA.md   # arquitetura e plano de migração
└── data/mapa_inicial.json
```
