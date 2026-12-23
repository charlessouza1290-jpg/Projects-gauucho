#!/usr/bin/env python3
"""Clipador de lives — pipeline open source (yt-dlp + FFmpeg + faster-whisper opcional).

Uso:
  python3 clipador.py <URL-ou-arquivo> --inicio 01:23 --fim 02:10
  python3 clipador.py "https://www.instagram.com/reel/XXXX/" --automatico
  (Instagram: passe o link de UM reel/vídeo seu, não o do perfil)
  python3 clipador.py <URL-ou-arquivo> --automatico --quantidade 3 --duracao 35
  python3 clipador.py <URL-ou-arquivo> --inicio 0 --fim 30 --legenda

Saída: MP4 vertical 1080x1920 (fundo desfocado + vídeo no meio), pronto p/ Reels/Shorts.
Só clipe conteúdo seu ou com permissão/licença.
"""
import argparse, math, os, re, subprocess, sys, wave
from pathlib import Path

BASE = Path(__file__).resolve().parent
SAIDA = BASE / "saida"
VENV_YTDLP = BASE / ".venv" / "bin" / "yt-dlp"

def run(cmd):
    print("+", " ".join(str(c) for c in cmd))
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout[-2000:]); print(r.stderr[-2000:], file=sys.stderr)
        raise SystemExit(f"Falhou ({r.returncode}): {cmd[0]}")
    return r

def parse_tempo(s):
    if s is None: return None
    partes = [float(p) for p in str(s).split(":")]
    seg = 0
    for p in partes: seg = seg * 60 + p
    return seg

def _ytdlp_cmd():
    import shutil
    cmd = [str(VENV_YTDLP) if VENV_YTDLP.exists() else "yt-dlp", "--no-playlist"]
    if shutil.which("node"):  # YouTube exige runtime JS p/ liberar formatos
        cmd += ["--js-runtimes", "node"]
    return cmd

def _erro_amigavel(stderr, url):
    e = stderr.lower()
    if "instagram" in url:
        if any(k in e for k in ("login", "log in", "cookies", "401", "403", "rate-limit", "rate limit", "429", "checkpoint", "please wait")):
            return ("O Instagram pediu login ou limitou o acesso a esse vídeo.\n"
                    "Não contornamos bloqueio: conecte seu Instagram ao Muse ou mande o arquivo/link do reel aqui no chat que eu clipo do arquivo.")
        if "unable to extract" in e or "unsupported url" in e:
            return ("Não consegui ler esse link do Instagram (o extrator do yt-dlp para perfil está quebrado).\n"
                    "Passe o link direto de um reel seu (instagram.com/reel/...) — link de perfil não funciona. Se o reel direto também falhar, conecte seu Instagram ao Muse ou mande o arquivo do vídeo.")
    return None

def run_ytdlp(cmd, url):
    print("+", " ".join(str(c) for c in cmd))
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        msg = _erro_amigavel(r.stderr + r.stdout, url)
        if msg: raise SystemExit(msg)
        print(r.stdout[-2000:]); print(r.stderr[-2000:], file=sys.stderr)
        raise SystemExit(f"Falhou ({r.returncode}): {cmd[0]}")
    return r

def baixar(url, inicio, fim, destino):
    if "instagram.com" in url and "/reel/" not in url and "/p/" not in url and "/tv/" not in url:
        raise SystemExit("Isso é link de perfil do Instagram, e o extrator de perfil do yt-dlp está quebrado.\n"
                         "Abra o reel da sua gameplay, copie o link dele (instagram.com/reel/...) e passe esse link — ou mande o arquivo do vídeo.")
    if inicio is not None and fim is not None:
        # Seek direto no stream: baixa só os segundos do trecho (muito mais rápido
        # que --download-sections, que pode puxar o vídeo quase inteiro).
        r = run_ytdlp(_ytdlp_cmd() + ["-f", "bv*[height<=1080][ext=mp4]+ba[ext=m4a]/bv*[height<=1080]+ba/b[ext=mp4]/b",
                                "-g", url], url)
        streams = [l for l in r.stdout.strip().splitlines() if l.startswith("http")]
        cmd = ["ffmpeg", "-y"]
        for s in streams[:2]:
            cmd += ["-ss", str(inicio), "-i", s]
        cmd += ["-t", str(fim - inicio), "-map", "0:v", "-c:v", "copy"]
        if len(streams) > 1:
            cmd += ["-map", "1:a", "-c:a", "copy"]
        cmd.append(str(destino))
        run(cmd)
        return destino
    cmd = _ytdlp_cmd() + ["-f", "bv*[height<=1080][ext=mp4]+ba[ext=m4a]/b[height<=1080][ext=mp4]/b",
                          "--merge-output-format", "mp4", "-o", str(destino), url]
    run_ytdlp(cmd, url)
    if not destino.exists():  # yt-dlp pode trocar a extensão
        cands = sorted(destino.parent.glob(destino.stem + ".*"))
        if cands: return cands[0]
        raise SystemExit("Download não gerou arquivo.")
    return destino

def picos_de_audio(video, quantidade, duracao):
    """Acha janelas com maior energia de áudio (RMS) — heurística de highlight."""
    wav = SAIDA / "_audio.wav"
    run(["ffmpeg", "-y", "-i", str(video), "-vn", "-ac", "1", "-ar", "16000", str(wav)])
    with wave.open(str(wav)) as w:
        n, taxa = w.getnframes(), w.getframerate()
        dados = w.readframes(n)
    import struct
    amostras = struct.unpack(f"<{len(dados)//2}h", dados)
    janela = taxa // 2  # 0,5 s
    rms = []
    for i in range(0, len(amostras) - janela, janela):
        trecho = amostras[i:i+janela]
        rms.append(math.sqrt(sum(a*a for a in trecho) / len(trecho)))
    total_seg = len(amostras) / taxa
    passo = max(1, int(duracao * 2))
    janelas = []
    for i in range(0, max(1, len(rms) - passo), passo // 2):
        janelas.append((sum(rms[i:i+passo]) / passo, i / 2))
    janelas.sort(reverse=True)
    escolhidas = []
    for energia, ini in janelas:
        if all(abs(ini - e) >= duracao for e in escolhidas):
            escolhidas.append(ini)
        if len(escolhidas) >= quantidade: break
    return sorted(escolhidas), total_seg

def legenda_whisper(video, destino_srt):
    try:
        from faster_whisper import WhisperModel
    except ImportError:
        print("faster-whisper não instalado — clipe sai sem legenda automática.")
        print("Para ativar: pip install faster-whisper  (modelo 'small', CPU int8)")
        return None
    modelo = WhisperModel("small", device="cpu", compute_type="int8")
    segmentos, _ = modelo.transcribe(str(video), language="pt", vad_filter=True)
    def ts(s):
        h, m = int(s // 3600), int(s % 3600 // 60)
        return f"{h:02d}:{m:02d}:{s % 60:06.3f}".replace(".", ",")
    linhas = []
    for i, seg in enumerate(segmentos, 1):
        linhas += [str(i), f"{ts(seg.start)} --> {ts(seg.end)}", seg.text.strip(), ""]
    destino_srt.write_text("\n".join(linhas), encoding="utf-8")
    return destino_srt

def renderizar(video, inicio, duracao, saida, srt=None, titulo=None):
    filtro = ("[0:v]split[a][b];"
              "[a]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=40:5[bg];"
              "[b]scale=1080:-2[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2")
    if titulo:
        titulo_esc = titulo.replace("'", "").replace(":", " -")
        filtro += (f",drawtext=text='{titulo_esc}':fontsize=54:fontcolor=white:"
                   "borderw=3:bordercolor=black:x=(w-text_w)/2:y=120")
    if srt:
        caminho = str(srt).replace(":", "\\:")
        filtro += (f",subtitles='{caminho}':force_style='FontSize=22,Bold=1,"
                   "PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,Outline=2,Alignment=2,MarginV=60'")
    filtro += "[v]"
    cmd = ["ffmpeg", "-y"]
    if inicio: cmd += ["-ss", str(inicio)]
    cmd += ["-i", str(video)]
    if duracao: cmd += ["-t", str(duracao)]
    cmd += ["-filter_complex", filtro, "-map", "[v]", "-map", "0:a?",
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "20",
            "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", str(saida)]
    run(cmd)
    return saida

def main():
    ap = argparse.ArgumentParser(description="Clipador de lives (vertical 9:16)")
    ap.add_argument("fonte", help="URL do YouTube ou de um reel do Instagram (conteúdo seu/autorizado), ou arquivo local")
    ap.add_argument("--inicio"); ap.add_argument("--fim")
    ap.add_argument("--automatico", action="store_true", help="achar highlights por picos de áudio")
    ap.add_argument("--quantidade", type=int, default=3)
    ap.add_argument("--duracao", type=float, default=35, help="duração de cada clipe (s)")
    ap.add_argument("--legenda", action="store_true", help="legenda automática (faster-whisper)")
    ap.add_argument("--titulo", help="texto grande no topo do clipe")
    ap.add_argument("--nome", default="clipe")
    args = ap.parse_args()
    SAIDA.mkdir(exist_ok=True)
    inicio, fim = parse_tempo(args.inicio), parse_tempo(args.fim)
    eh_url = args.fonte.startswith("http")

    if args.automatico:
        fonte = baixar(args.fonte, None, None, SAIDA / "_fonte.mp4") if eh_url else Path(args.fonte)
        inicios, total = picos_de_audio(fonte, args.quantidade, args.duracao)
        print(f"Vídeo de {total:.0f}s — highlights em: {[f'{i:.0f}s' for i in inicios]}")
        trechos = [(i, args.duracao) for i in inicios]
    elif eh_url:
        fonte = baixar(args.fonte, inicio, fim, SAIDA / "_trecho.mp4")
        trechos = [(0, None)]
    else:
        fonte = Path(args.fonte)
        trechos = [(inicio or 0, (fim - inicio) if fim else None)]

    gerados = []
    for idx, (ini, dur) in enumerate(trechos, 1):
        srt = None
        if args.legenda:
            bruto = SAIDA / f"_bruto{idx}.mp4"
            run(["ffmpeg", "-y", "-ss", str(ini), "-i", str(fonte),
                 *(["-t", str(dur)] if dur else []), "-c", "copy", str(bruto)])
            srt = legenda_whisper(bruto, SAIDA / f"{args.nome}{idx}.srt")
        saida = SAIDA / f"{args.nome}{idx}.mp4"
        renderizar(fonte, ini, dur, saida, srt, args.titulo)
        gerados.append(saida)
        print("OK:", saida)
    print(f"\n{len(gerados)} clipe(s) em {SAIDA}")

if __name__ == "__main__":
    main()
