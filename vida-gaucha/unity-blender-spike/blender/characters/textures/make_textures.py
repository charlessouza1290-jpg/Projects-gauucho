#!/usr/bin/env python3
"""Gera texturas originais das camisetas (PIL). Arte fictícia, sem marcas reais.
Uso: python3 make_textures.py  (grava PNGs ao lado deste arquivo)"""
import math, os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
S = 512

def font(size, bold=True):
    paths = ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else
             "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
             "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"]
    for p in paths:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def fabric(img, base=(16, 16, 18)):
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, S, S], fill=base)
    # trama sutil determinística
    for y in range(0, S, 3):
        for x in range(0, S, 3):
            v = ((x * 7 + y * 13) % 9) - 4
            d.point((x, y), fill=tuple(max(0, c + v) for c in base))
    return d

def centered(d, text, y, f, fill):
    w = d.textlength(text, font=f)
    d.text(((S - w) / 2, y), text, font=f, fill=fill)

def charles():
    img = Image.new("RGB", (S, S))
    d = fabric(img)
    bone = (216, 208, 192); dim = (150, 142, 128); red = (168, 32, 36)
    cx, cy = S // 2, 215
    # guitarra geométrica atrás (corpo + braço diagonal)
    d.polygon([(cx-95, cy+95), (cx-30, cy+150), (cx+55, cy+105), (cx+30, cy+35),
               (cx-45, cy+30)], fill=(40, 40, 46), outline=dim, width=3)
    d.polygon([(cx+30, cy+40), (cx+150, cy-120), (cx+172, cy-108), (cx+58, cy+58)],
              fill=(52, 44, 38), outline=dim, width=3)
    for i in range(4):  # cordas
        d.line([(cx-60+i*8, cy+120), (cx+158, cy-112+i*5)], fill=(190, 190, 190), width=1)
    # caveira geométrica
    d.ellipse([cx-78, cy-105, cx+78, cy+55], fill=bone)
    d.polygon([(cx-52, cy+30), (cx+52, cy+30), (cx+40, cy+105), (cx-40, cy+105)], fill=bone)
    d.ellipse([cx-58, cy-45, cx-12, cy+8], fill=(10, 10, 12))   # olho E
    d.ellipse([cx+12, cy-45, cx+58, cy+8], fill=(10, 10, 12))   # olho D
    d.polygon([(cx, cy-8), (cx-14, cy+34), (cx+14, cy+34)], fill=(10, 10, 12))  # nariz
    for i in range(-2, 3):  # dentes
        x = cx + i * 17
        d.line([(x, cy+58), (x, cy+98)], fill=(10, 10, 12), width=4)
    d.line([(cx-42, cy+58), (cx+42, cy+58)], fill=(10, 10, 12), width=4)
    # rachadura
    d.line([(cx+30, cy-100), (cx+18, cy-70), (cx+34, cy-52)], fill=(90, 84, 72), width=3)
    # chamas estilizadas nas laterais
    for sgn in (-1, 1):
        for k in range(3):
            bx = cx + sgn * (105 + k * 22)
            d.polygon([(bx-12, cy+95), (bx, cy+20-k*28), (bx+12, cy+95)], fill=red if k % 2 == 0 else (210, 110, 30))
    centered(d, "MORTE LENTA", 58, font(52), bone)
    centered(d, "TOUR DO SUL • 2026", 418, font(27), dim)
    d.line([(90, 405), (S-90, 405)], fill=red, width=3)
    img.save(os.path.join(HERE, "camiseta_charles.png"))

def rafaela():
    img = Image.new("RGB", (S, S))
    d = fabric(img, base=(14, 13, 17))
    silver = (205, 208, 220); violet = (138, 110, 190); rose = (196, 110, 140)
    cx, cy = S // 2, 235
    # lua crescente
    d.ellipse([cx-95, cy-110, cx+95, cy+80], fill=silver)
    d.ellipse([cx-45, cy-125, cx+135, cy+65], fill=(14, 13, 17))
    # estrelas
    for (x, y, r, c) in [(cx+80, cy-80, 16, violet), (cx+120, cy-10, 11, rose),
                         (cx-125, cy+30, 12, violet), (cx+40, cy+95, 10, silver),
                         (cx-90, cy-95, 9, rose)]:
        pts = []
        for i in range(8):
            ang = i * math.pi / 4
            rad = r if i % 2 == 0 else r * 0.38
            pts.append((x + rad * math.cos(ang), y + rad * math.sin(ang)))
        d.polygon(pts, fill=c)
    # morcego simples
    d.polygon([(cx-70, cy+120), (cx-28, cy+98), (cx-8, cy+118), (cx, cy+104),
               (cx+8, cy+118), (cx+28, cy+98), (cx+70, cy+120), (cx+34, cy+138),
               (cx+10, cy+130), (cx-10, cy+130), (cx-34, cy+138)], fill=violet)
    centered(d, "NOITE ETERNA", 66, font(44), silver)
    centered(d, "GRAVATAÍ • RS", 425, font(25), (150, 145, 165))
    img.save(os.path.join(HERE, "camiseta_rafaela.png"))

if __name__ == "__main__":
    charles(); rafaela()
    print("texturas geradas em", HERE)
