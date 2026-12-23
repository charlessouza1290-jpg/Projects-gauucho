# Vida Gaúcha (Godot PC + Navegador) — Fases 2/3: animação sem muletas + performance
Decisão do usuário 2026-12-22 21:42 -03: fazer os dois caminhos — protótipo Unity em janela paralela separada; aqui continuam Godot PC + Navegador. "Nada muito Roblox, pode usar o 3D do Bah City e melhorar as animações de tudo."

## Direção de arte (Bah City como referência, não como fonte de assets)
- Estilo limpo, estilizado maduro, cores vivas mas não infantis; silhueta legível, textura leve, luz quente de fim de tarde.
- NÃO copiar/extrair modelos, texturas ou animações do Bah City ou de qualquer jogo. Recriar a linguagem visual com assets CC0/licença compatível (crédito registrado) e modelagem procedural própria.
- Proporção adulta natural nos personagens; proibido blocky/Roblox, cabeça gigante, braço de muleta.

## Critério "sem muletas" (vale PC, Navegador e Unity; reprova a build se falhar)
1. Idle vivo: respiração, peso trocando de pé, braços relaxados com leve balanço, cabeça olhando o ambiente.
2. Andar/correr: joelho e cotovelo dobrando, braço oposto à perna, tronco com leve inclinação, pé sem deslizar (deslize medido ~0), velocidade da animação casada com a do corpo.
3. Virar/parar: transição suave, sem giro robótico nem parada seca; agachar/pular/aterrissar com amortecimento.
4. Interações: abrir porta do carro sincronizado com entrar/sair; Rafaela passageira entra/sai junto; skate, escalada/vault com corpo articulado.
5. NPCs: variação de corpo/roupa/ritmo, nunca clone do protagonista, nunca marcha robótica sincronizada.
6. Evidência: print/clipe antes/depois no mesmo ponto + QA de deslocamento com tecla real. Print com mesh/textura/HUD bugado reprova, mesmo com QA verde.

## Fase 2 — Estabilidade (critério de saída)
- Navegador: usuário anda com Charles e Rafaela na RX 550 (reparo getGamepads já entregue; rodada de personagens/cidade gaúcha em andamento na conversa principal).
- PC: v4.0 reparada aguardando a build da manhã com 150 testes; zip só com gate visual+sistemas perfeito no escopo.
- Erro de sistema nunca congela andar/câmera/controle nem é escondido por queda de qualidade; log com origem.

## Fase 3 — Performance (aplicar na próxima rodada segura de cada frente)
- Presets: Eco 720p, sem sombra/mínima, visão 60–80 m · Equilibrado 900p, sombra 512, 90–110 m · Visual 1080p, sombra 1024, ~120 m. Sombra atual do Godot (2048) cai nesses tetos.
- Medição real no chip/QA: fps, frame time (orçamento 33,3 ms a 30 fps), draw calls por setor com alarme, memória quando disponível.
- Adaptação automática com histerese (sobe só com folga sustentada, desce rápido no tropeço, sem oscilar).
- Instancing/MultiMesh, merge, frustum/occlusion culling, LOD e setores: medir antes/depois, um gargalo por vez (skill performance-optimization).
