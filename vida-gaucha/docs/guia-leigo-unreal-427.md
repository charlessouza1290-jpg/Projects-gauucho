# GravataChaos v2.0 — Guia leigo pra abrir na Unreal 4.27

Feito pra quem nunca programou. Tu não precisa escrever código nem
compilar nada: o projeto vai pronto, tu só abre, aperta o play e me
conta o que viu. Se der erro, tira print e me manda.

## Antes de começar (uma vez só)

1. Instala a **Unreal Engine 4.27** pelo Epic Games Launcher
   (aba "Unreal Engine" → "Biblioteca" → botão "+" → escolhe 4.27).
   É grande, uns 30 GB com o download. Deixa baixar tranquilo.
2. Não precisa instalar Visual Studio nem nada de programação.
   Nosso projeto é feito pra abrir sem compilar código.

## Quando eu te mandar o pacote do projeto

1. Baixa o arquivo `.zip` que eu te enviar.
2. Clica com o botão direito nele → **"Extrair tudo..."** →
   escolhe uma pasta fácil, tipo `Documentos\GravataChaos`.
   Nunca abre o projeto de dentro do zip.
3. Dentro da pasta extraída, procura o arquivo que termina em
   **`.uproject`** (ex.: `GravataChaos.uproject`).
4. Dá **dois cliques** nele. A Unreal abre sozinha.
   - Se o Windows perguntar com qual programa abrir, escolhe
     "Unreal Engine" / "UE4Editor".
   - A primeira abertura demora alguns minutos (ela prepara os
     arquivos). É normal, não travou.
   - Se aparecer uma janela pedindo pra **reconstruir/compilar**
     módulos, clica em **"Não"** e me manda print — projeto nosso
     não deve pedir isso; se pedir, eu corrijo do meu lado.

## Pra jogar/testar

1. Com o projeto aberto, aperta o botão **▶ Play** no topo da tela
   (ou a tecla **Alt+P**).
2. O jogo abre numa janela dentro do editor. Clica dentro dela pra
   o mouse e o teclado responderem ao jogo.
3. Controles: **WASD** anda, **mouse** vira a câmera, **Shift**
   corre, **Espaço** pula, **E** interage, **Esc** sai do teste.
4. Pra parar o teste: aperta **Esc** ou o botão **■** no topo.

## Se der qualquer erro

1. Não tenta consertar sozinho e não apaga nada.
2. Tira um **print da tela inteira** mostrando a mensagem.
3. Me manda o print aqui no chat e escreve o que tu fez antes
   (ex.: "dei dois cliques no .uproject e apareceu isso").
4. Eu corrijo e te mando o pacote atualizado. Tu só substitui a
   pasta e abre de novo.

## Regras de segurança (pra não fuder teu PC)

- Só abre pacotes que eu te mandar aqui nesta conversa.
- Nunca me manda senha, código de acesso remoto ou dados pessoais.
- O projeto não instala nada no Windows: pra remover, apaga a pasta.
- Se o antivírus ou o SmartScreen avisar sobre algum arquivo meu,
  me manda print antes de liberar qualquer coisa.

## O que eu faço do meu lado

- Escrevo o jogo inteiro: cidade de Gravataí, Charlie, sistemas,
  veículos, NPCs, missões.
- Modelo no Blender (personagens com esqueleto e animações, casas,
  comércio, carro) e exporto em FBX, que a Unreal importa direto.
  Os mesmos modelos servem no Godot, na Unity e na Unreal.
- Testo e confiro cada pacote antes de te entregar.
- Corrijo a partir dos teus prints e do teu teste jogado — quem diz
  se tá bom é tu, na tua RX 550.

## Como os modelos entram na Unreal (integração, quando a gente abrir essa frente)

Tu não vai modelar nem arrastar peça por peça. O pacote que eu te
mandar já vem com os modelos em FBX e um script que faz a importação
sozinho. Teu trabalho é só este:

1. Extrai o zip do pacote numa pasta fácil (nunca abre de dentro
   do zip).
2. Abre o projeto dando dois cliques no arquivo `.uproject`.
   Na primeira vez demora: a Unreal está preparando os arquivos e
   compilando os shaders (os efeitos de luz/material). Deixa ela
   terminar, não fecha no meio.
3. Se aparecer um aviso de que o plugin **Python Editor Script**
   está desativado, clica em ativar e reinicia o editor quando ele
   pedir. É esse plugin que deixa meu script trabalhar por ti.
4. No menu do topo, vai em **File → Execute Python Script...**
   (em português pode aparecer como "Executar Script Python") e
   escolhe o arquivo `importar_modelos.py` dentro da pasta do
   pacote. Ele importa personagens, casas e carro, monta o mapa
   do Setor 1 e salva tudo.
5. Quando terminar, aperta **▶ Play** e joga: WASD anda, mouse
   vira a câmera, Shift corre, Espaço pula, Esc sai do teste.
6. Se qualquer passo mostrar erro, print da tela inteira e me
   manda. Não tenta consertar sozinho: eu corrijo o script/pacote
   aqui e te mando de volta.

### Deixando leve na tua RX 550

Se o jogo ficar pesado no editor, clica no botão **Settings**
(engrenagem no topo) → **Engine Scalability Settings** e escolhe
**Medium** ou **Low**. Isso baixa sombra e efeitos sem mudar o
jogo. Me conta em qual ficou liso: é essa medida que vale, não
a do meu ambiente sem placa de vídeo.

### O que cada um faz

- **Eu, aqui:** modelo no Blender, animo, exporto FBX, escrevo o
  script de importação e a lógica, testo no Godot e te mando o
  pacote conferido.
- **Tu, aí:** abre, roda o script, aperta Play e me diz o que viu
  (print vale mais que mil palavras).
- **Ninguém:** mexe na tua conta, senha ou PC remotamente. Sem
  licença pirata, sem código de acesso: a Unreal é a tua, baixada
  da Epic, e o jogo é nosso.
