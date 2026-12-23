# Relatório — Spike Unity do Vida Gaúcha (+ fallback jogável)

Data: 2026-12-22 (noite) · Escopo: Setor 1, Rua Esperança + 1 quadra
da Av. Dorival, Charles/Rafaela trocáveis, presets Eco/Equilibrado/
Visual, alvo 30 fps na RX 550. Frentes Godot principal e Navegador
**não foram tocadas**.

## (a) Tentativa Unity real — onde travou, com evidência

1. Ambiente: Ubuntu 24.04 em VM, sem GPU, 7,8 GB RAM, 141 GB livres,
   sem Unity instalada.
2. Baixei o **Unity Hub 4.0.4 oficial** do repositório deb da Unity
   (49.471.360 bytes, SHA256 conferido com o índice do repo) e extraí
   em pasta própria. O Hub 4 não roda mais comandos headless: ele
   próprio aponta para a **Unity CLI** oficial.
3. Instalei a **Unity CLI 1.4.0** pelo instalador oficial
   (`unity.com/install.sh`, script lido antes de rodar, checksum
   verificado pelo instalador), em pasta própria.
4. `unity install 6000.0.46f1 -m windows-mono --dry-run`:
   editor **4.501.470.156 bytes** + módulo Windows Mono
   **513.706.880 bytes** = **5.015.177.036 bytes** de download.
   (Não baixei os 5 GB: o passo seguinte já mostra que sem login o
   editor não ativa — seria ~40 min de download pra bater na mesma
   parede. Se o dono ativar a conta, o download é esse.)
5. `unity license activate --personal --accept-eula` →
   **`Error: Sign in with unity auth login, or pass --serial...`**
   Licença Personal exige login do dono; ativação manual (`.alf`,
   gerado aqui com 811 bytes) não cobre Personal, só Pro/Enterprise.
   Não criei conta em nome do usuário, não pedi senha, nada pirata.
6. Conclusão: **build Unity impossível sem o login dele** — passo
   leigo exato em `LEIA-ME-LEIGO.md`.

## (b) Projeto Unity pronto (aguardando licença)

Projeto completo em `vida-gaucha-unity-spike/` (zip entregue):
cena mínima `Setor1.unity` (câmera + Bootstrap por GUID), mundo
procedural em runtime, Charles/Rafaela articulados em proporção
adulta com animação procedural anti-deslize, câmera 3ª/1ª pessoa,
presets F1/F2/F3, HUD com fps, menu de build Windows 64 Mono +
método batch. Built-in RP + Input clássico = zero pacotes externos.
QA estático sem editor: **51/51** (`QA-RESULTADO.txt`), incluindo
GUIDs únicos, referências proibidas ausentes, proporção 7,4 cabeças
e deslize de pé estimado (0,13 m/s andando; 0,60 correndo, modelo
simplificado). Diagramas em `previews/` são **previews de layout,
não screenshots**.

## (c) Fallback jogável entregue (não-Unity, rotulado)

Mesmo escopo em Godot 4.3, projeto separado em `fallback-godot/`,
exportado Windows 64 portátil (exe único, pck embutido).
QA jogando de verdade (xvfb, sequência automatizada + prints
olhados, 2 rodadas com correção e reteste no mesmo ponto):

- Andar Charles: 2,56 m medidos, 2,40 m/s; correr 5,60 m/s;
  pulo 0,99 m; agachar cápsula 1,71→1,10 m; troca p/ Rafaela
  andando 2,40 m/s com Charles seguindo (dist. 4,0 m ao fim).
- Defeitos vistos nos prints e corrigidos: spawn dentro do portão
  (→ calçada, olhando p/ Dorival), 1ª pessoa dentro do peito
  (→ corpo oculto), carro-blob (→ carroceria/cabine menores),
  grama neon/exposição (→ tons mais fundos), barba grande (→ menor),
  draw calls 1656 → **647** (sombra ortogonal + sombra off em peças
  finas). Correções espelhadas no projeto Unity.
- **Não verificado:** fps real (VM sem GPU rende 7–10 fps por
  software — não representa a RX 550), sensação de controle com
  mouse/teclado reais, abertura no Windows dele. Veredito é o
  playtest dele.

## (d) Comparativo e próximo passo

Ver `COMPARATIVO-GODOT.md`. Resumo: Unity não resolve draw calls/
cidade sozinha; o ganho dela (Animator/IK, NavMesh) aparece com
modelo rigado e setor maior. Custo operacional alto (download,
editor pesado no HD, licença na conta). **Próximo passo:** dono joga
o fallback e diz se a rua/animação convencem; se quiser seguir na
Unity, ativa a conta pelo guia leigo e eu gero o build Unity do
mesmo spike pra comparar no mesmo trecho, mesmos critérios.

## Arquivos / recursos / problemas restantes

- Entregas em `files/`: zip do projeto Unity, zip do fallback
  jogável, este relatório, prints do QA do fallback e previews.
- Recursos usados: Hub/CLI oficiais (pasta `~/workspace/tools/
  unity-spike/`, fora do projeto), Godot 4.3 + templates já presentes.
- Problemas restantes: sem build Unity até o login; animação ainda
  procedural simples (sem IK de pé no chão irregular); draw calls do
  fallback ainda altos p/ o tamanho da cena; comércio/casas são
  recorte de spike, não o Setor 1 inteiro do Godot principal.
