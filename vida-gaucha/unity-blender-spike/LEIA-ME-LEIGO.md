# LEIA-ME — Spike Unity do Vida Gaúcha (guia leigo)

Tchê, resumo honesto: eu tentei a Unity de verdade aqui do meu lado.
Baixei o Unity Hub e a ferramenta oficial, mas na hora de ativar a
licença gratuita (Personal) ela pede **login na tua conta Unity** —
e conta/senha são só tuas, eu não crio nem peço. Então:

- **Pra jogar hoje:** usa o **FALLBACK jogável** (zip
  `VidaGaucha-Spike-FALLBACK-jogavel-PC.zip`). É o mesmo pedacinho do
  Setor 1 (Rua Esperança + Dorival, Charles e Rafaela trocáveis),
  feito em outro motor e **rotulado como fallback** — não é Unity e
  não finge ser. Extrai o zip e abre o `.exe`. Sem instalar nada.
- **Pra virar Unity de verdade:** segue os passos abaixo uma vez só.
  Depois disso eu consigo gerar o build Unity aqui e te entregar
  igual ao do Godot.

## Passo a passo pra ativar a Unity (uma vez, ~30–60 min de download)

1. Entra em **unity.com/download** e baixa o **Unity Hub** (Windows).
   Instala normal (próximo, próximo, concluir).
2. Abre o Hub. Ele pede login: clica em **Create account** se ainda
   não tens conta (é grátis, usa teu e-mail) ou entra com a tua.
   **Nunca me passa a senha** — login é só aí no teu PC.
3. No Hub: **Licenses** (ou Settings → Licenses) → **Add license** →
   **Get a free personal license** → aceita os termos. Pronto, licença
   Personal ativa.
4. **Installs → Install Editor**: escolhe a versão **6000.0.46f1**
   (LTS; se aparecer uma 6000.0 mais nova, pode ser ela). Na tela de
   módulos, marca **Windows Build Support (Mono)** e desmarca o resto
   (Android, WebGL etc. só pesam). Clica Install.
   - Tamanho: editor ~4,5 GB + módulo ~0,5 GB de download; instalado
     ocupa bem mais (conta ~10–15 GB livres no HD). No teu HD vai
     demorar — deixa baixando e vai tomar um chimarrão.
   - Aviso: o **editor** da Unity é pesado pra RX 550/HD (abre devagar,
     usa bastante memória). O **jogo buildado** é leve; quem sofre é
     só a ferramenta, e só quando tu abrir ela.
5. Baixa o zip do projeto (`VidaGaucha-Unity-Spike-projeto.zip`),
   extrai numa pasta (ex.: `Documentos\VidaGaucha-Unity`).
6. No Hub: **Projects → Add → Add project from disk** → escolhe a
   pasta extraída. Clica no projeto pra abrir (a primeira abertura
   demora, ele monta o cache).
7. Dentro da Unity, no painel Project abre
   `Assets → Scenes → Setor1` (dois cliques) e aperta o **Play**
   (triângulo no topo). WASD anda, Shift corre, Space pula, C agacha,
   **T troca Charles/Rafaela**, V muda a câmera, F1/F2/F3 qualidade.
8. Pra gerar o jogo portátil: menu **Vida Gaúcha → Build Windows 64
   (portátil)**. Ele cria a pasta `Builds\VidaGaucha-Unity` com o
   `.exe` dentro — é só zipar e mandar/jogar.

## Se travar em algum passo

Me manda print da tela onde travou (igual tu faz com os builds) que eu
te digo o próximo clique. E o veredito de sempre vale aqui também:
quem diz se ficou bom e se roda liso na tua RX 550 és tu jogando —
meu teste interno não decide nada sozinho.
