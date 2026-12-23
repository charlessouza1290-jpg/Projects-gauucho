#!/usr/bin/env python3
"""Prévias de layout/proporção do spike Unity com PIL.
ATENÇÃO: são diagramas gerados por script, NÃO screenshots do Unity
(o editor não pôde ser ativado sem login — ver RELATORIO-SPIKE.md)."""
import math
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "previews")
os.makedirs(OUT, exist_ok=True)
FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 22)
FONT_B = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 28)


def banner(img, text):
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, img.width, 52], fill=(20, 24, 32))
    d.text((16, 12), text, fill=(255, 220, 120), font=FONT_B)


def iso_layout():
    W, H = 1400, 900
    img = Image.new("RGB", (W, H), (140, 190, 225))
    d = ImageDraw.Draw(img)
    # projeção isométrica simples: x p/ direita-baixo, z p/ esquerda-baixo
    def P(x, z, y=0):
        return (W / 2 + (x - z) * 5.2, 470 + (x + z) * 2.6 - y * 9)
    # chão
    d.polygon([P(-85, -85), P(85, -85), P(85, 85), P(-85, 85)], fill=(87, 133, 71))
    # Dorival (eixo X)
    d.polygon([P(-75, -6), P(75, -6), P(75, 6), P(-75, 6)], fill=(58, 58, 64))
    d.polygon([P(-75, -0.7), P(75, -0.7), P(75, 0.7), P(-75, 0.7)], fill=(87, 133, 71))
    # Esperança curva (eixo Z)
    for z in range(-72, 72, 4):
        cx = 6 * math.sin(z / 55)
        d.polygon([P(cx - 3.5, z), P(cx + 3.5, z), P(cx + 3.5, z + 4.2),
                   P(cx - 3.5, z + 4.2)], fill=(58, 58, 64))
    def house(x, z, w, dep, h, wall, roof=(158, 76, 51)):
        # caixa iso: frente (-z), lado (+x), topo/telhado
        d.polygon([P(x - w/2, z - dep/2, 0), P(x + w/2, z - dep/2, 0),
                   P(x + w/2, z - dep/2, h), P(x - w/2, z - dep/2, h)], fill=wall)
        side = tuple(int(c * 0.78) for c in wall)
        d.polygon([P(x + w/2, z - dep/2, 0), P(x + w/2, z + dep/2, 0),
                   P(x + w/2, z + dep/2, h), P(x + w/2, z - dep/2, h)], fill=side)
        d.polygon([P(x - w/2 - .5, z - dep/2 - .5, h), P(x + w/2 + .5, z - dep/2 - .5, h),
                   P(x + w/2 + .5, z, h + 1.7), P(x - w/2 - .5, z, h + 1.7)], fill=roof)
        d.polygon([P(x + w/2 + .5, z - dep/2 - .5, h), P(x + w/2 + .5, z + dep/2 + .5, h),
                   P(x + w/2 + .5, z, h + 1.7)], fill=tuple(int(c * .8) for c in roof))
    colors = [(237, 217, 173), (204, 224, 230), (240, 194, 179), (199, 224, 189),
              (245, 230, 204), (217, 199, 235), (235, 209, 148), (189, 214, 219)]
    i = 0
    z = -62.0
    while z <= 62:
        for side in (-1, 1):
            if abs(z) < 13 or (side > 0 and abs(z + 25) < 6):
                continue
            house(6 * math.sin(z / 55) + side * 11.5, z, 8, 7, 3.1, colors[i % 8])
            i += 1
        z += 12.5
    # casa do Charles (2 andares, madeira em cima)
    cx = 6 * math.sin(-26 / 55) + 11.5
    house(cx, -26, 8, 7, 3.1, (240, 224, 194))
    house(cx, -26, 7.6, 6.4, 5.8, (140, 97, 61))
    d.text(P(cx, -26, 8.2), "casa do Charles", fill=(20, 20, 20), font=FONT)
    # comércio Dorival norte
    for x, label, wall in [(-30, "PADARIA", (245, 204, 115)),
                           (-17, "MERCADINHO", (166, 217, 179)),
                           (18, "FARMÁCIA", (235, 240, 245)),
                           (31, "LANCHERIA", (242, 179, 153))]:
        house(x, 13.5, 11, 8, 4, wall)
        d.text(P(x, 9.2, 4.6), label, fill=(20, 20, 20), font=FONT)
    for x in range(-44, 45, 12):
        if abs(x) >= 12:
            house(x, -14.5, 8, 7, 3.1, colors[i % 8]); i += 1
    # spawn
    sx, sy = P(6 * math.sin(-26 / 55) + 4.6, -26, 0)
    d.ellipse([sx - 9, sy - 9, sx + 9, sy + 9], fill=(255, 210, 60),
              outline=(20, 20, 20), width=3)
    d.text((sx + 14, sy - 12), "spawn", fill=(20, 20, 20), font=FONT)
    d.text(P(-70, -10, 0), "Av. Dorival →", fill=(255, 255, 255), font=FONT)
    d.text(P(14, -58, 0), "Rua Esperança", fill=(255, 255, 255), font=FONT)
    banner(img, "PREVIEW DE LAYOUT — NÃO é screenshot do Unity")
    img.save(os.path.join(OUT, "preview-1-layout-setor1.png"))


def characters():
    W, H = 1400, 760
    img = Image.new("RGB", (W, H), (226, 233, 240))
    d = ImageDraw.Draw(img)
    scale = 330  # px por metro
    ground = H - 90
    def person(cx, height, female, shirt, pants, hair, label):
        s = height / 1.78
        hip_y = ground - height * 0.53 * scale
        shoulder_y = ground - height * 0.80 * scale
        head_cy = ground - height * 0.93 * scale
        head_h = 0.24 * s * scale
        # pernas
        for side in (-1, 1):
            knee = (cx + side * 0.10 * scale, ground - 0.44 * s * scale)
            d.line([(cx + side * 0.09 * scale, hip_y), knee],
                   fill=pants, width=int(0.15 * scale))
            d.line([knee, (cx + side * 0.11 * scale, ground - 0.05 * scale)],
                   fill=pants, width=int(0.11 * scale))
            d.ellipse([cx + side * 0.11 * scale - 26, ground - 16,
                       cx + side * 0.11 * scale + 30, ground],
                      fill=(235, 235, 230), outline=(90, 90, 90))
        # tronco
        sw = (0.40 if female else 0.46) * s * scale / 2
        d.polygon([(cx - sw, shoulder_y), (cx + sw, shoulder_y),
                   (cx + sw * 0.72, hip_y), (cx - sw * 0.72, hip_y)], fill=shirt)
        # braços relaxados, cotovelo levemente dobrado
        for side in (-1, 1):
            sh = (cx + side * sw, shoulder_y + 8)
            el = (cx + side * (sw + 0.05 * scale), shoulder_y + 0.30 * s * scale)
            ha = (cx + side * (sw + 0.02 * scale), shoulder_y + 0.57 * s * scale)
            d.line([sh, el], fill=shirt, width=int(0.11 * scale))
            d.line([el, ha], fill=(214, 168, 133), width=int(0.085 * scale))
        # cabeça oval + cabelo
        hw = 0.195 * s * scale / 2
        d.ellipse([cx - hw, head_cy - head_h / 2, cx + hw, head_cy + head_h / 2],
                  fill=(214, 168, 133))
        d.pieslice([cx - hw - 4, head_cy - head_h / 2 - 6, cx + hw + 4,
                    head_cy + head_h / 2], 180, 360, fill=hair)
        if female:
            d.rounded_rectangle([cx - hw - 8, head_cy - 10, cx - hw + 14,
                                 shoulder_y + 0.42 * scale], 12, fill=hair)
            d.rounded_rectangle([cx + hw - 14, head_cy - 10, cx + hw + 8,
                                 shoulder_y + 0.42 * scale], 12, fill=hair)
        # régua de cabeças
        for k in range(8):
            y = ground - k * head_h
            d.line([(cx + sw + 60, y), (cx + sw + 95, y)], fill=(120, 130, 145), width=2)
        d.text((cx - 90, ground + 18), label, fill=(25, 30, 40), font=FONT_B)
    person(360, 1.78, False, (41, 115, 128), (56, 77, 122), (41, 31, 23),
           "Charles 1,78 m")
    person(880, 1.66, True, (217, 97, 82), (51, 51, 66), (51, 33, 23),
           "Rafaela 1,66 m")
    d.text((1060, 300), "régua:\n7,4 cabeças\n(proporção\nadulta)", fill=(70, 80, 95), font=FONT)
    banner(img, "PREVIEW DE PROPORÇÃO — NÃO é screenshot do Unity")
    img.save(os.path.join(OUT, "preview-2-personagens.png"))


def gait():
    W, H = 1400, 620
    img = Image.new("RGB", (W, H), (226, 233, 240))
    d = ImageDraw.Draw(img)
    ground = H - 80
    scale = 250
    def shape(ph):
        return math.asin(0.92 * math.sin(ph)) / math.asin(0.92)
    for idx in range(6):
        ph = idx / 6 * 2 * math.pi
        cx = 150 + idx * 215
        hip = (cx, ground - 0.94 * scale + abs(math.cos(ph)) * -0.035 * scale)
        shoulder = (cx + 14, hip[1] - 0.52 * scale)
        head = (shoulder[0] + 4, shoulder[1] - 0.24 * scale)
        d.ellipse([head[0] - 24, head[1] - 30, head[0] + 24, head[1] + 30],
                  fill=(214, 168, 133))
        d.line([hip, shoulder], fill=(41, 115, 128), width=34)
        swing = math.asin(0.72 * 0.5 / 0.863) * 0.85
        for leg_ph, col in [(ph, (56, 77, 122)), (ph + math.pi, (86, 107, 152))]:
            thigh = shape(leg_ph) * swing
            knee_bend = 0.08 + max(0.0, -math.cos(leg_ph) * .5 + .5) ** 1.6 * 0.95
            knee = (hip[0] + math.sin(thigh) * 0.44 * scale,
                    hip[1] + math.cos(thigh) * 0.44 * scale)
            shin_ang = thigh - knee_bend
            foot = (knee[0] + math.sin(shin_ang) * 0.42 * scale,
                    knee[1] + math.cos(shin_ang) * 0.42 * scale)
            d.line([hip, knee], fill=col, width=24)
            d.line([knee, foot], fill=col, width=18)
            d.line([foot, (foot[0] + 30, foot[1])], fill=(235, 235, 230), width=12)
        for arm_ph, col in [(ph + math.pi, (41, 115, 128)), (ph, (71, 145, 158))]:
            a = shape(arm_ph) * 0.55
            elbow = (shoulder[0] + math.sin(a) * 0.30 * scale,
                     shoulder[1] + math.cos(a) * 0.30 * scale)
            bend = 0.28 + max(0.0, math.sin(arm_ph)) * 0.35
            hand = (elbow[0] + math.sin(a + bend) * 0.27 * scale,
                    elbow[1] + math.cos(a + bend) * 0.27 * scale)
            d.line([shoulder, elbow], fill=col, width=20)
            d.line([elbow, hand], fill=(214, 168, 133), width=15)
        d.text((cx - 40, ground + 26), f"fase {idx + 1}/6", fill=(70, 80, 95), font=FONT)
    d.line([(60, ground + 4), (W - 60, ground + 4)], fill=(120, 130, 145), width=3)
    banner(img, "PREVIEW DO CICLO DE MARCHA (mesma matemática do animator) — NÃO é screenshot")
    img.save(os.path.join(OUT, "preview-3-marcha.png"))


if __name__ == "__main__":
    iso_layout()
    characters()
    gait()
    print("previews em", OUT)
