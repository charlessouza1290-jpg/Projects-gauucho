# COLHEITA MALDITA
## Documento de Game Design (GDD) — versão 0.1

> **Nota v0.2:** a vertical slice "Fazenda do Cedro" implementa o ciclo
> principal deste GDD em escala de teste (fazenda + vila + bosque +
> estrada + lago). Interiores, NPCs e o mapa por chunks seguem como
> próximas etapas, na ordem da seção "Escopo e riscos".

### Visão geral
**Gênero:** RPG de sobrevivência, simulação de fazenda e exploração top-down em pixel art.  
**Plataformas-alvo:** navegador (HTML5) e desktop (empacotamento futuro via Electron ou Tauri).  
**Tecnologia do protótipo:** HTML5 Canvas + JavaScript puro, sem dependências externas.  
**Modo:** single-player.  
**Dificuldade-base:** equilibrada, com espaço para opções de acessibilidade e sobrevivência.

**Premissa:** depois do colapso, uma pequena propriedade rural torna-se o ponto de partida de uma jornada para sobreviver, cultivar, explorar e reconstruir vínculos humanos num vale tomado por infectados.

**Pilar emocional:** a rotina tranquila da agricultura contrasta com o perigo imprevisível do mundo exterior. O jogador deve sentir que está construindo algo que vale a pena proteger.

### Pilares de design
1. **Rotina com propósito:** plantar, colher, cozinhar, reparar e organizar o abrigo.
2. **Exploração recompensadora:** cada edifício e região conta uma história e pode conter recursos, riscos ou sobreviventes.
3. **Perigo legível:** inimigos avisam sua presença; som, visão e distância importam.
4. **Comunidade emergente:** NPCs possuem necessidades, confiança e agendas.
5. **Mundo persistente:** recursos saqueados não reaparecem magicamente; construções e decisões permanecem.

### Ciclo principal
Preparar abrigo → cuidar da horta → verificar necessidades → planejar expedição → explorar e coletar → evitar/combater infectados → voltar antes da noite → fabricar/reparar → dormir e avançar o dia.

### Tom e identidade visual
Pixel art top-down, câmera ortográfica, leitura clara de silhuetas, contornos discretos e paleta coerente:
- Verdes musgo e oliva para natureza.
- Marrons quentes para madeira, terra e ferrugem.
- Cinzas azulados para concreto e ambientes frios.
- Vermelho queimado reservado a perigo, sangue e alertas.
- Luz âmbar para abrigo, fogueiras e janelas seguras.

Referência de escala: tiles de 16x16 px; personagens com caixa visual aproximada de 16x24 ou 16x28 px; mundo renderizado com zoom inteiro (2x/3x/4x) para evitar blur. A arte conceitual incluída é guia de direção de arte, não um atlas com grade de produção validada. Antes de cortar sprites individuais, redesenhar/organizar assets em células exatas.

### Mundo e mapa
O Vale de Santa Bruma é um mapa contínuo dividido em regiões carregadas por setores:
- Fazenda do Cedro (início, abrigo, horta, poço e celeiro).
- Vila Santa Bruma (casas, mercearia, oficina, praça).
- Bosque do Norte (madeira, caça, cabanas, trilhas).
- Estrada Velha (veículos, bloqueios e encontros).
- Posto Rota 8 (combustível, loja de conveniência).
- Clínica Municipal (medicamentos e pistas).
- Serraria (madeira processada, ferramentas, risco elevado).
- Represa (pesca, água e rota alternativa).
- Zona Industrial (recursos raros, alta ameaça; fase posterior).

O mapa final deve ser grande, mas não vazio: usar POIs, rotas, atalhos, interiores e eventos. Construir em chunks de 64x64 tiles; protótipo atual usa um mapa compacto demonstrativo.

### Sistemas de jogo
**Movimento:** 8 direções, velocidade ajustada por estado; colisão por tiles e objetos sólidos.  
**Tempo:** relógio em minutos de jogo; noite aumenta risco e reduz visibilidade.  
**Necessidades:** fome, sede e energia; valores caem gradualmente e afetam desempenho.  
**Combate:** inicialmente corpo a corpo com alcance, cooldown e custo de energia; armas de fogo ficam para uma etapa posterior.  
**Infectados:** caminham sem rumo, detectam por distância/ruído e perseguem; podem ser afastados ou derrotados.  
**Agricultura:** preparar solo, plantar, regar e colher; crescimento por dias, não por segundos.  
**Inventário:** slots limitados, pilhas de itens e atalhos rápidos.  
**Construção:** barricadas, baús, fogueira, canteiros e reparos.  
**NPCs:** confiança, troca, pedido de ajuda e recrutamento; não implementar antes do loop de sobrevivência estar sólido.  
**Salvamento:** JSON versionado, com migração de schema; autosave e save manual.  
**Morte:** perda parcial de itens ou retorno ao abrigo, configurável; evitar punição irreversível no modo equilibrado.

### Conteúdo inicial (vertical slice)
- Fazenda inicial com casa, horta, poço, cerca e celeiro.
- Vila pequena com mercearia e oficina.
- Floresta curta com coleta.
- 1 personagem jogável.
- 2 tipos de infectados (lento e corredor, o segundo fica para depois).
- 6 recursos: madeira, pedra, fibra, água, alimento e sementes.
- 3 plantações: cenoura, batata e repolho.
- 1 estação de fabricação.
- 1 missão: encontrar suprimentos na mercearia e voltar vivo.

### Progressão
Progressão horizontal por ferramentas, receitas, confiança e acesso a regiões. Evitar árvore de habilidades enorme no início. Melhorias iniciais: mochila, enxada, regador, machado, barricadas e fogueira.

### Interface
HUD: hora, dia, saúde, energia, fome, sede e item selecionado. Inventário em grade; mapa com POIs descobertos; menus escaláveis e navegação por teclado/controle. Incluir remapeamento de teclas mais tarde.

### Áudio
Ambiência rural, vento, grilos, passos, madeira, ferramentas e gemidos distantes. O áudio deve sinalizar perigo sem depender apenas da visão. Música discreta no abrigo; silêncio tenso em exploração.

### Acessibilidade e opções
Escala de UI, vibração desligável, intensidade de tremor, contraste de alertas, velocidade do tempo, frequência de hordas e penalidade de morte configuráveis.

### Escopo e riscos
Não tentar criar o mapa inteiro, dezenas de NPCs e todos os sistemas simultaneamente. O risco principal é escopo excessivo. Priorizar um vertical slice completo e divertido. O mapa grande vem depois com chunks e conteúdo artesanal.

### Critérios de aceitação do protótipo
- Abre sem internet em navegador moderno.
- WASD/setas movem o personagem; câmera acompanha.
- Colisão com água/obstáculos.
- Zumbi detecta e persegue.
- Ataque corpo a corpo funciona.
- Horta permite plantar/colher no protótipo.
- HUD mostra estado e recursos.
- Reiniciar não gera erro fatal.
