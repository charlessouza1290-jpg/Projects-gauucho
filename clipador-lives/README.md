# Clipador de Lives 🎬

Ferramenta gratuita e de código aberto para transformar lives, vídeos longos
do YouTube e **gameplays dos seus reels do Instagram** em **clipes verticais (1080×1920)** prontos para Reels, Shorts e
Facebook — com fundo desfocado, título no topo e legenda automática opcional.

Feita para rodar leve em PC modesto (CPU, sem placa de vídeo forte).

## Como usar (do jeito fácil)

Você não precisa programar. É só pedir para o Muse, por exemplo:

> "Clipa minha live de ontem do minuto 12:30 ao 13:05, com legenda e o
> título 'O BOSS CAIU!'"

> "Pega os 3 melhores momentos dessa live automaticamente"

> "Clipa essa gameplay do meu Instagram" + link do reel
> (instagram.com/reel/...) — ou manda o arquivo do vídeo aqui no chat

O Muse roda a ferramenta e te entrega os MP4 prontos para postar.

## O que ela faz

1. **Baixa só o trecho** da live/vídeo (yt-dlp) — não baixa o vídeo inteiro.
2. **Modo automático**: analisa o áudio e acha os picos de energia
   (grito, risada, explosão, reação) — geralmente onde está o highlight.
3. **Corta vertical 9:16** (FFmpeg): vídeo no meio, fundo desfocado
   preenchendo a tela, igual aos clipes profissionais.
4. **Legenda automática** opcional em português (faster-whisper, roda na CPU),
   queimada no vídeo em estilo Reels.
5. **Título grande** opcional no topo do clipe.

## Para quem programa (uso manual)

```bash
python3 -m venv .venv && .venv/bin/pip install yt-dlp
# legenda automática (opcional): .venv/bin/pip install faster-whisper
# precisa do FFmpeg instalado no sistema

# trecho exato
.venv/bin/python clipador.py "URL_DA_LIVE" --inicio 12:30 --fim 13:05 --titulo "O BOSS CAIU"

# automático: 3 highlights de 35s pelos picos de áudio
.venv/bin/python clipador.py "URL_DA_LIVE" --automatico --quantidade 3 --duracao 35

# reel do Instagram (link direto do reel, não do perfil)
.venv/bin/python clipador.py "https://www.instagram.com/reel/SEU_REEL/" --automatico --quantidade 2 --duracao 20

# arquivo local com legenda
.venv/bin/python clipador.py minha-live.mp4 --inicio 0 --fim 40 --legenda
```

Os clipes saem na pasta `saida/`.

## Ferramentas abertas usadas (licenças)

| Ferramenta | Para quê | Licença |
|---|---|---|
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | baixar trecho da live/vídeo | Unlicense (domínio público) |
| [FFmpeg](https://ffmpeg.org) | corte, vertical, legenda queimada | LGPL/GPL |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | legenda automática PT (opcional) | MIT |

Projetos de clipping estudados como referência (não copiados):
AI-Youtube-Shorts-Generator (MIT), LiveClipper (GPL-2.0, detecção por chat),
lxgic-clipper (MIT). A escolha foi compor as ferramentas consagradas acima,
mais leves e mantidas, em vez de adotar um projeto inteiro pesado/com LLM pago.

## Limites honestos

- O modo automático acha **picos de áudio** — acerta muito em live de jogo,
  mas não "entende" a piada. Revisar os clipes antes de postar continua valendo.
- Legenda automática erra nomes próprios e gírias de vez em quando.
- Live ainda no ar: o yt-dlp baixa o que já foi transmitido; para clipar
  "ao vivo em tempo real" seria outro fluxo (gravar a live e clipar depois).
- **Instagram**: passe o link direto de um reel seu — link de perfil não
  funciona (extrator de perfil do yt-dlp está quebrado). O Instagram pode
  pedir login/limitar o download; a ferramenta avisa em português e não
  contorna bloqueio. Nesse caso, conecte seu Instagram ao Muse ou mande o
  arquivo do vídeo, que o clipe sai do arquivo do mesmo jeito.
- **Só clipe conteúdo seu ou com permissão.** Republicar live de terceiros
  como sua viola copyright e as regras de monetização do Facebook
  (conteúdo reutilizado pode derrubar a monetização da página/perfil).
