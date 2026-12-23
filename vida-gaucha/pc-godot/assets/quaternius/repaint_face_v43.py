#!/usr/bin/env python3
"""Repinta rosto/maos das texturas CC0 Quaternius (v4.3).
Olho amendoado com palpebra/iris/pupila, nariz, boca, sombra de
mandibula e mao na cor da pele. Arte original sobre base CC0.
"""
from PIL import Image, ImageDraw, ImageFilter
import os

BASE = os.path.dirname(os.path.abspath(__file__))
# centros medidos no UV do glTF (olho esq/dir, nariz, boca)
LAYOUT = {
    "m": dict(eye_y=171, eye_x=(148, 234), nose=(191, 242), mouth=(191, 286), chin=332),
    "f": dict(eye_y=172, eye_x=(145, 231), nose=(188, 232), mouth=(188, 270), chin=318),
}

def soft(draw_img, box, color):
    layer = Image.new("RGBA", draw_img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse(box, fill=color)
    layer = layer.filter(ImageFilter.GaussianBlur(9))
    draw_img.alpha_composite(layer)

for sex in "mf":
    for tone in ("light", "dark"):
        src = os.path.join(BASE, f"skin_{sex}_{tone}.jpg")
        im = Image.open(src).convert("RGBA")
        # reduz contraste da musculatura superhero (corpo inteiro)
        small = im.convert("RGB")
        px = small.load()
        for y in range(small.height):
            for x in range(small.width):
                r, g, b = px[x, y]
                m = (r + g + b) / 3.0
                px[x, y] = tuple(int(c + (m - c) * 0.16) for c in (r, g, b))
        im = small.convert("RGBA")
        L = LAYOUT[sex]
        dark = tone == "dark"
        skin_shadow = (92, 58, 42, 70) if dark else (150, 96, 70, 62)
        blush = (150, 78, 66, 46) if dark else (205, 120, 100, 44)
        # maos: ilhas claras no topo-centro do atlas -> tom de pele
        overlay = Image.new("RGBA", im.size, (0, 0, 0, 0))
        od = ImageDraw.Draw(overlay)
        od.rectangle([330, 0, 730, 360], fill=(168, 112, 82, 92) if not dark else (104, 66, 46, 110))
        overlay = overlay.filter(ImageFilter.GaussianBlur(18))
        im.alpha_composite(overlay)
        # bochecha, sombra de orbita e mandibula
        for cx in L["eye_x"]:
            soft(im, [cx - 52, L["eye_y"] - 34, cx + 52, L["eye_y"] + 40], skin_shadow)
            soft(im, [cx - 58, L["eye_y"] + 34, cx + 58, L["eye_y"] + 104], blush)
        soft(im, [96, L["chin"] - 58, 286, L["chin"] + 26], skin_shadow)
        d = ImageDraw.Draw(im, "RGBA")
        for cx in L["eye_x"]:
            ey = L["eye_y"]
            # olho amendoado: esclera nao-branca, iris, pupila, brilho
            d.ellipse([cx - 23, ey - 11, cx + 23, ey + 11], fill=(238, 232, 222, 255))
            d.ellipse([cx - 12, ey - 12, cx + 12, ey + 12], fill=(96, 58, 34, 255))
            d.ellipse([cx - 6, ey - 6, cx + 6, ey + 6], fill=(18, 12, 10, 255))
            d.ellipse([cx - 5, ey - 8, cx + 1, ey - 2], fill=(255, 255, 255, 235))
            # palpebra superior (linha + dobra) e inferior leve
            d.arc([cx - 29, ey - 17, cx + 29, ey + 13], 180, 360, fill=(52, 34, 28, 255), width=5)
            d.arc([cx - 30, ey - 26, cx + 30, ey + 4], 195, 345, fill=(120, 78, 60, 150), width=3)
            d.arc([cx - 24, ey - 8, cx + 24, ey + 16], 15, 165, fill=(140, 92, 72, 130), width=2)
            # sobrancelha pintada sob a malha de sobrancelha
            brow_y = ey - 34
            d.line([(cx - 30, brow_y + 4), (cx - 8, brow_y - 3), (cx + 24, brow_y + 1)],
                   fill=(58, 40, 30, 165), width=5)
        nx, ny = L["nose"]
        d.line([(nx - 4, ny - 52), (nx - 7, ny - 8)], fill=(255, 226, 198, 42), width=4)
        d.line([(nx + 7, ny - 46), (nx + 10, ny - 6)], fill=(140, 90, 66, 110), width=5)
        d.ellipse([nx - 15, ny - 4, nx - 3, ny + 6], fill=(96, 58, 44, 190))
        d.ellipse([nx + 3, ny - 4, nx + 15, ny + 6], fill=(96, 58, 44, 190))
        mx, my = L["mouth"]
        lip = (154, 74, 72, 255) if sex == "m" else (176, 70, 78, 255)
        d.ellipse([mx - 30, my - 9, mx + 30, my + 3], fill=lip)
        d.ellipse([mx - 24, my - 1, mx + 24, my + 12], fill=tuple(min(255, c + 26) for c in lip[:3]) + (255,))
        d.line([(mx - 30, my), (mx + 30, my)], fill=(92, 44, 44, 255), width=3)
        d.line([(mx - 14, my + 5), (mx + 10, my + 5)], fill=(255, 210, 190, 110), width=3)
        out = os.path.join(BASE, f"skin_{sex}_{tone}_v43.jpg")
        im.convert("RGB").save(out, quality=90)
        print(out)
