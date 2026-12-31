# Colheita Maldita — Vídeo QA de tudo (31/12, ordem Charles via Mumu)

Build testada: `lancamento-31-12/ColheitaMaldita-1.0-LANCAMENTO-Navegador-UNICO.html`
(mesma fonte do pacote PC; EXE não executado aqui, sem Windows).
Vídeo: `ColheitaMaldita-QA-tudo-31-12.mp4` — 40s, 1280×720, 30fps, cenas
rotuladas, caixa de FPS/frame no canto, áudio real do jogo capturado do
WebAudio (mean −38,1 dB, max −13 dB; trilha dos últimos 40s da captura —
não sincronizada cena a cena, porque a captura de frames é determinística
e lenta). Script: `qa-tools/video-qa-tudo-3112.js`. Medições:
`medicoes.json` + log da gravação. Zero erros de página.

## Resultado por sistema (medido, sem esconder)

- **Movimento** — D/A/S/W: deslocamento 242px em 45 frames (1,5s) em cada
  direção, sprite coerente (side/front/back walk); diagonal 171×171
  (normalizada, mesma velocidade); correr 354px (run1); reversão D→A
  gravada. Sem andar de costas sustentado nas cenas; deslize de 1–2 frames
  na reversão brusca segue o conhecido do relatório de lançamento.
- **Colisão** (andando pra leste direto no alvo, 60 frames):
  árvore parou em x848 (alvo 877) ✓; casa parou em x285 (parede ~438,
  bloqueado bem antes) ✓; cerca parou x−5523 (alvo −5444) ✓; vaca: parou
  em x97, longe do animal (240) — bloqueado por cerca/curral antes de
  encostar, colisão com o corpo do animal em si **não isolada** neste
  teste; Marta (NPC): terminou em x612, **passou do centro dela (596)** —
  separação empurrou mas não segurou totalmente neste empurrão contínuo,
  ponto a rever; carro parou x−1394 (alvo −1304) ✓.
- **Plantio/colheita** — E no canteiro: state 0→1, sementes 5→4 ✓;
  canteiro maduro + E: state→0, comida 0→2 ✓.
- **Dia/noite** — 10h e 22h gravados, noite com véu/lanterna visível ✓.
- **Chefe** — O Coveiro: 3 ataques de arco, HP 46→38, chefe se moveu em
  direção ao Elias, player HP 100 ✓.
- **Save/load** — ⚠️ **não passou neste harness**: saveGame gravou
  (634.315 bytes no localStorage), mas loadGame retornou `true` sem
  restaurar posição (ficou 1597,1600 em vez de 700,1300) nem inventário
  (wood 77→0 permaneceu 0) no modo `?qa=crops`. Pode ser o modo QA
  bloqueando o load ou bug real — **precisa confirmar no fluxo normal do
  jogador (Continuar no menu) antes de declarar bug do jogo**. No vídeo a
  cena mostra exatamente isso, sem maquiagem.
- **Áudio** — captura real com som (não é silêncio): mean −38,1 dB,
  max −13 dB. Passos/balanço/latido/plantio disparados na cena final.
- **FPS** — caixa na tela em todas as cenas. Frame update+render neste
  headless: mediana 9,5ms, p95 84,1ms, max 543,2ms (picos de troca de
  cena/carregamento de região no software-render). **Não prova fluidez na
  RX 550** — veredito é do playtest do Charles.

## Bugs/ressalvas declarados
1. Save/load não restaurou no harness QA (confirmar no fluxo normal).
2. Empurrão contínuo na Marta passou do centro dela (612 vs 596).
3. Colisão corpo-a-corpo com animal não isolada (curral bloqueou antes).
4. Picos de frame no headless (p95 84ms) — medir no PC real.
5. Gaps de arte já conhecidos do lançamento seguem (NPC sem perfil/pernas
   articuladas etc.) — nada novo escondido.

Nada publicado. Lançamento PC segue 01/01/2027 conforme fila da Mumu.
