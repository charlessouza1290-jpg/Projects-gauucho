#!/usr/bin/env python3
"""Texturas procedurais autorais (PIL) — Vida Gaucha, cenario spike rodada 2.
Nenhuma textura de terceiros: tudo desenhado por codigo. Rodar com python3 do sistema
(o Python do Blender nao tem PIL); build_environment.py chama este script via subprocess.
Saida: ./textures/*.png  (tile em metros documentado no README-environment.md)
"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "textures")
os.makedirs(OUT, exist_ok=True)
random.seed(20261222)
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_R = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def save(img, name):
    img.save(os.path.join(OUT, name))
    print("tex", name, img.size)


def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c)


def noise_overlay(img, amp=10, blur=1.2):
    w, h = img.size
    n = Image.new("L", (w // 2, h // 2))
    n.putdata([random.randint(128 - amp, 128 + amp) for _ in range((w // 2) * (h // 2))])
    n = n.resize((w, h)).filter(ImageFilter.GaussianBlur(blur))
    base = img.convert("RGB")
    px, np_ = base.load(), n.load()
    for y in range(h):
        for x in range(w):
            d = np_[x, y] - 128
            r, g, b = px[x, y]
            px[x, y] = (max(0, min(255, r + d)), max(0, min(255, g + d)), max(0, min(255, b + d)))
    return base


def telha(name, base):
    """Telha ceramica: fileiras com sombreamento curvo. Tile = 2,0 m (8 colunas x 6 fileiras)."""
    S = 512
    img = Image.new("RGB", (S, S), shade(base, 0.55))
    d = ImageDraw.Draw(img)
    cols, rows = 8, 6
    cw, rh = S // cols, S // rows
    for r in range(rows + 1):
        y0 = r * rh - rh // 3
        for c in range(cols):
            x0 = c * cw
            f = random.uniform(0.86, 1.10)
            # corpo da telha com gradiente horizontal (curva)
            for i in range(cw):
                t = i / cw
                g = 0.62 + 0.55 * math.sin(t * math.pi)
                d.line([(x0 + i, y0), (x0 + i, y0 + rh)], fill=shade(base, f * g))
            d.line([(x0, y0 + rh - 3), (x0 + cw, y0 + rh - 3)], fill=shade(base, 0.42), width=4)
            d.line([(x0, y0 + rh - 7), (x0 + cw, y0 + rh - 7)], fill=shade(base, 1.12), width=2)
    save(noise_overlay(img, 7), name)


def madeira(name, base, horizontal=False):
    """Tabuas de madeira. Tile = 1,2 m (8 tabuas de 15 cm)."""
    S = 512
    img = Image.new("RGB", (S, S), base)
    d = ImageDraw.Draw(img)
    n = 8
    pw = S // n
    for p in range(n):
        f = random.uniform(0.88, 1.08)
        d.rectangle([p * pw, 0, (p + 1) * pw - 1, S], fill=shade(base, f))
        for _ in range(26):  # veio
            x = p * pw + random.randint(3, pw - 4)
            y = random.randint(0, S - 90)
            ln = random.randint(40, 110)
            d.line([(x, y), (x + random.randint(-2, 2), y + ln)],
                   fill=shade(base, f * random.uniform(0.72, 0.9)), width=1)
        if random.random() < 0.6:  # no
            cx, cy = p * pw + pw // 2 + random.randint(-8, 8), random.randint(40, S - 40)
            for rr in (7, 4, 2):
                d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=shade(base, 0.62))
        d.line([(p * pw, 0), (p * pw, S)], fill=shade(base, 0.5), width=3)
        d.line([(p * pw + 2, 0), (p * pw + 2, S)], fill=shade(base, 1.15), width=1)
    if horizontal:
        img = img.rotate(90)
    save(noise_overlay(img, 6), name)


def reboco(name, base):
    """Parede rebocada pintada: variacao sutil + sujeira leve embaixo. Tile = 2,0 m."""
    S = 512
    img = Image.new("RGB", (S, S), base)
    d = ImageDraw.Draw(img)
    for _ in range(60):
        x, y, r = random.randint(0, S), random.randint(0, S), random.randint(18, 90)
        d.ellipse([x - r, y - r, x + r, y + r], fill=shade(base, random.uniform(0.97, 1.03)))
    img = img.filter(ImageFilter.GaussianBlur(6))
    img = noise_overlay(img, 5)
    d = ImageDraw.Draw(img)
    for i in range(14):  # sujeira bem leve no pe (tile repete: nada de faixa marcada)
        d.line([(0, S - 1 - i), (S, S - 1 - i)], fill=shade(base, 0.96))
    save(img, name)


def calcada(name="calcada.png", base=(168, 164, 156)):
    """Calcada de placas de concreto 1x1 m. Tile = 2,0 m (2x2 placas)."""
    S = 512
    img = Image.new("RGB", (S, S), base)
    d = ImageDraw.Draw(img)
    for py in range(2):
        for px in range(2):
            f = random.uniform(0.94, 1.04)
            d.rectangle([px * 256 + 3, py * 256 + 3, (px + 1) * 256 - 4, (py + 1) * 256 - 4],
                        fill=shade(base, f))
    for _ in range(2600):
        x, y = random.randint(0, S - 1), random.randint(0, S - 1)
        d.point((x, y), fill=shade(base, random.uniform(0.7, 1.25)))
    d.line([(0, 0), (S, 0)], fill=shade(base, 0.55), width=5)
    d.line([(0, 256), (S, 256)], fill=shade(base, 0.55), width=5)
    d.line([(0, 0), (0, S)], fill=shade(base, 0.55), width=5)
    d.line([(256, 0), (256, S)], fill=shade(base, 0.55), width=5)
    save(noise_overlay(img, 6), name)


def asfalto(name="asfalto.png"):
    S = 512
    base = (74, 74, 78)
    img = Image.new("RGB", (S, S), base)
    d = ImageDraw.Draw(img)
    for _ in range(5200):
        x, y = random.randint(0, S - 1), random.randint(0, S - 1)
        d.point((x, y), fill=shade(base, random.uniform(0.65, 1.5)))
    for _ in range(14):
        x, y, r = random.randint(0, S), random.randint(0, S), random.randint(24, 90)
        d.ellipse([x - r, y - r // 2, x + r, y + r // 2], fill=shade(base, random.uniform(0.85, 1.1)))
    save(noise_overlay(img.filter(ImageFilter.GaussianBlur(1)), 5), name)


def grama(name="grama.png"):
    S = 512
    base = (72, 110, 54)
    img = Image.new("RGB", (S, S), base)
    d = ImageDraw.Draw(img)
    for _ in range(9000):
        x, y = random.randint(0, S - 1), random.randint(0, S - 1)
        d.line([(x, y), (x + random.randint(-2, 2), y - random.randint(3, 7))],
               fill=shade(base, random.uniform(0.65, 1.45)))
    save(img, name)


def toldo(name, c1, c2=(242, 240, 234)):
    S = 256
    img = Image.new("RGB", (S, S), c2)
    d = ImageDraw.Draw(img)
    for i in range(8):
        if i % 2 == 0:
            d.rectangle([i * 32, 0, (i + 1) * 32 - 1, S], fill=c1)
    save(noise_overlay(img, 4), name)


def placa_comercio(name, titulo, sub, bg, fg, accent, icon):
    """Placa de fachada 2048x256 (proporcao 8:1 da testeira), nome ficticio generico."""
    W, H = 2048, 256
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    d.rectangle([0, H - 26, W, H], fill=accent)
    d.rectangle([10, 10, W - 11, H - 37], outline=shade(bg, 0.8), width=3)
    # icone simples desenhado a mao (autoral)
    cx, cy, r = 118, 112, 74
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=accent)
    if icon == "cruz":
        d.rectangle([cx - 20, cy - 52, cx + 20, cy + 52], fill=(245, 245, 245))
        d.rectangle([cx - 52, cy - 20, cx + 52, cy + 20], fill=(245, 245, 245))
    elif icon == "pao":
        d.ellipse([cx - 52, cy - 30, cx + 52, cy + 34], fill=(238, 196, 120))
        for i in (-30, 0, 30):
            d.line([(cx + i - 10, cy - 22), (cx + i + 10, cy + 6)], fill=(196, 138, 66), width=7)
    elif icon == "cesta":
        d.polygon([(cx - 52, cy - 8), (cx + 52, cy - 8), (cx + 38, cy + 46), (cx - 38, cy + 46)],
                  fill=(245, 245, 245))
        d.line([(cx - 34, cy - 8), (cx, cy - 48), (cx + 34, cy - 8)], fill=(245, 245, 245), width=9)
        for i in (-28, 0, 28):
            d.line([(cx + i, cy + 2), (cx + i - 4, cy + 38)], fill=accent, width=6)
    size = 126
    while size > 30:
        f1 = ImageFont.truetype(FONT_B, size)
        if d.textbbox((0, 0), titulo, font=f1)[2] <= W - 252:
            break
        size -= 4
    f2 = ImageFont.truetype(FONT_R, 50)
    tw = d.textbbox((0, 0), titulo, font=f1)[2]
    tx = 224 + max(0, (W - 252 - tw) // 2)
    d.text((tx, 26), titulo, font=f1, fill=fg)
    d.text((tx + 4, 162), sub, font=f2, fill=shade(fg, 0.92))
    save(img, name)


def placa_carro(name="placa_carro.png"):
    """Placa Mercosul generica ficticia."""
    W, H = 512, 160
    img = Image.new("RGB", (W, H), (246, 246, 244))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 34], fill=(28, 74, 160))
    d.text((18, 3), "BRASIL", font=ImageFont.truetype(FONT_B, 26), fill=(255, 255, 255))
    d.rectangle([4, 4, W - 5, H - 5], outline=(30, 30, 30), width=5)
    d.text((52, 48), "VGA2D26", font=ImageFont.truetype(FONT_B, 92), fill=(22, 22, 24))
    save(img, name)


def emblema_carro(name="emblema_carro.png"):
    """Nome parodia autoral na traseira — nenhuma marca real."""
    W, H = 1024, 128
    img = Image.new("RGB", (W, H), (0, 0, 0))
    d = ImageDraw.Draw(img)
    d.text((24, 18), "BRASILEIRINHO 1.0", font=ImageFont.truetype(FONT_B, 84), fill=(225, 228, 232))
    save(img, name)


def numero_casa(name, num, bg=(38, 84, 124)):
    S = 256
    img = Image.new("RGB", (S, S), bg)
    d = ImageDraw.Draw(img)
    d.rectangle([8, 8, S - 9, S - 9], outline=(245, 245, 245), width=6)
    f = ImageFont.truetype(FONT_B, 118)
    bb = d.textbbox((0, 0), num, font=f)
    d.text(((S - (bb[2] - bb[0])) / 2 - bb[0], (S - (bb[3] - bb[1])) / 2 - bb[1] - 8),
           num, font=f, fill=(255, 255, 255))
    save(img, name)


if __name__ == "__main__":
    telha("telha_terracota.png", (168, 84, 52))
    telha("telha_marrom.png", (128, 72, 50))
    telha("telha_cinza.png", (112, 104, 98))
    madeira("madeira_clara.png", (172, 128, 84))
    madeira("madeira_escura.png", (118, 82, 52))
    madeira("madeira_porta.png", (138, 94, 58))
    reboco("reboco_creme.png", (232, 216, 184))
    reboco("reboco_azul.png", (148, 186, 208))
    reboco("reboco_verde.png", (164, 198, 158))
    reboco("reboco_rosa.png", (226, 182, 168))
    reboco("reboco_branco.png", (238, 236, 230))
    reboco("reboco_amarelo.png", (236, 204, 128))
    reboco("reboco_cinza.png", (176, 174, 168))
    calcada()
    asfalto()
    grama()
    toldo("toldo_vermelho.png", (178, 52, 44))
    toldo("toldo_verde.png", (44, 128, 84))
    toldo("toldo_azul.png", (46, 96, 168))
    placa_comercio("placa_padaria.png", "Padaria do Ponto", "pão quentinho todo dia",
                   (250, 240, 220), (122, 66, 30), (196, 92, 40), "pao")
    placa_comercio("placa_mercadinho.png", "Mercadinho Esperança", "preço bom no bairro",
                   (240, 248, 236), (30, 96, 52), (52, 148, 76), "cesta")
    placa_comercio("placa_farmacia.png", "Farmácia Popular", "saúde perto de você",
                   (236, 246, 250), (24, 84, 128), (36, 150, 92), "cruz")
    placa_carro()
    emblema_carro()
    numero_casa("numero_59.png", "59")
    numero_casa("numero_63.png", "63", bg=(128, 60, 44))
    numero_casa("numero_67.png", "67", bg=(52, 110, 70))
    numero_casa("numero_71.png", "71", bg=(96, 76, 140))
    print("OK texturas em", OUT)
