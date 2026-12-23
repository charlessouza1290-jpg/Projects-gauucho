#!/usr/bin/env python3
"""Gera quadros de animação (andar/golpe/dano/animais) a partir dos sprites
base recortados do atlas do usuário, compondo pernas/braços/tronco/cabeça
em camadas deslocadas quadro a quadro."""
import math, os
from PIL import Image, ImageDraw

BASE = '/home/hatch/workspace/colheita-maldita/v05/Colheita_Maldita/assets/sprites'
PADX, PADY = 16, 12

def load(name):
    return Image.open(f'{BASE}/{name}.png').convert('RGBA')

def canvas_like(im):
    return Image.new('RGBA', (im.width + PADX * 2, im.height + PADY * 2), (0, 0, 0, 0))

def paste(dst, src, box, dx=0, dy=0, angle=0, center=None, scale_y=1.0):
    part = src.crop(box)
    if scale_y != 1.0:
        part = part.resize((part.width, max(1, round(part.height * scale_y))), Image.LANCZOS)
    if angle:
        c = center or (part.width / 2, part.height)
        part = part.rotate(angle, resample=Image.BICUBIC, center=c)
    dst.alpha_composite(part, (round(box[0] + PADX + dx), round(box[1] + PADY + dy)))

def humanoid_walk(name, direction, phase, zombie=False):
    im = load(name); w, h = im.size
    bb = im.getbbox(); x0, y0, x1, y1 = bb
    bw, bh = x1 - x0, y1 - y0; cx = (x0 + x1) // 2
    leg_top = round(y0 + bh * 0.695)
    swing = [0, 1, 0, -1][phase]
    amp = 1.35 if zombie else 1.0
    bob = -abs(swing) * (2.2 if zombie else 3.0)
    out = canvas_like(im)
    # pernas
    if direction == 'side':
        stride = 4.2 if zombie else 6
        paste(out, im, (x0, leg_top, cx, y1), dx=-swing * stride, dy=-max(-swing, 0) * 3)
        paste(out, im, (cx, leg_top, x1, y1), dx=swing * stride, dy=-max(swing, 0) * 3)
    else:
        lift_l = max(swing, 0) * 7 * amp; lift_r = max(-swing, 0) * 7 * amp
        paste(out, im, (x0, leg_top, cx, y1), dx=-1.5, dy=-lift_l,
              scale_y=1 - lift_l / max(1, (y1 - leg_top)) * 0.55)
        paste(out, im, (cx, leg_top, x1, y1), dx=1.5, dy=-lift_r,
              scale_y=1 - lift_r / max(1, (y1 - leg_top)) * 0.55)
    # tronco + cabeça (com balanço e inclinação)
    sway = swing * (2.6 if zombie else 1.6)
    tilt = swing * (3.2 if zombie else 1.6)
    torso_box = (x0, y0, x1, leg_top + 7)
    paste(out, im, torso_box, dx=sway, dy=bob, angle=tilt,
          center=(bw / 2, torso_box[3] - torso_box[1]))
    if zombie:  # cabeça pende mais que o corpo
        head_box = (x0, y0, x1, round(y0 + bh * 0.44))
        paste(out, im, head_box, dx=sway * 1.7, dy=bob + 1.5, angle=swing * 5.0,
              center=(bw / 2, head_box[3] - head_box[1]))
    # braços balançam ao contrário das pernas
    arm_top, arm_bot = round(y0 + bh * 0.40), round(y0 + bh * 0.75)
    if direction == 'side':
        ax0, ax1 = round(x0 + bw * 0.30), round(x0 + bw * 0.72)
        paste(out, im, (ax0, arm_top, ax1, arm_bot),
              dx=-swing * (3 if zombie else 5) + sway, dy=bob + abs(swing) * 1.5,
              angle=swing * 7 * amp, center=((ax1 - ax0) / 2, 4))
    else:
        aw = round(bw * 0.30)
        paste(out, im, (x0, arm_top, x0 + aw, arm_bot),
              dx=sway - 1, dy=bob + swing * 5.5 * amp, angle=swing * 5 * amp,
              center=(aw / 2, 4))
        paste(out, im, (x1 - aw, arm_top, x1, arm_bot),
              dx=sway + 1, dy=bob - swing * 5.5 * amp, angle=-swing * 5 * amp,
              center=(aw / 2, 4))
    return out

def humanoid_attack(name, direction, frame):
    im = load(name); bb = im.getbbox(); x0, y0, x1, y1 = bb
    out = canvas_like(im)
    if direction == 'side':
        angle = [-9, 11, 3][frame]        # prepara, golpeia, volta
        paste(out, im, bb, angle=angle, center=((x1 - x0) / 2, y1 - y0))
    else:
        sy = [0.93, 1.04, 0.99][frame]; dy = [4, -3, 1][frame]
        paste(out, im, bb, dy=dy, scale_y=sy)
    return out

def humanoid_hurt(name, direction):
    im = load(name); bb = im.getbbox(); x0, y0, x1, y1 = bb
    out = canvas_like(im)
    paste(out, im, bb, angle=-7 if direction == 'side' else 4,
          center=((x1 - x0) / 2, y1 - y0), dy=2)
    red = Image.new('RGBA', out.size, (200, 40, 30, 0))
    alpha = out.split()[3].point(lambda a: int(a * 0.38))
    red.putalpha(alpha)
    out.alpha_composite(red)
    return out

def quadruped_walk(name, phase, tail=False):
    im = load(name); bb = im.getbbox(); x0, y0, x1, y1 = bb
    bw, bh = x1 - x0, y1 - y0
    swing = [0, 1, 0, -1][phase]
    leg_top = round(y0 + bh * 0.66)
    out = canvas_like(im)
    # pernas traseiras e dianteiras alternando
    paste(out, im, (x0, leg_top, round(x0 + bw * 0.42), y1), dx=-swing * 4, dy=-max(-swing, 0) * 2.5)
    paste(out, im, (round(x0 + bw * 0.58), leg_top, x1, y1), dx=swing * 4, dy=-max(swing, 0) * 2.5)
    paste(out, im, (x0, y0, x1, leg_top + 6), dy=-abs(swing) * 2.4, dx=swing * 1.2)
    if tail:  # rabo abanando
        tw = round(bw * 0.20)
        paste(out, im, (x0, y0, x0 + tw, round(y0 + bh * 0.62)),
              angle=[-14, 10, -14, 10][phase], center=(tw * 0.85, bh * 0.45),
              dy=-abs(swing) * 2.4)
    return out

def chicken_frame(phase):
    im = load('chicken'); bb = im.getbbox(); x0, y0, x1, y1 = bb
    bw, bh = x1 - x0, y1 - y0
    out = canvas_like(im)
    paste(out, im, bb, dy=[0, 1, 0, 1][phase])
    if phase in (1, 3):  # bica o chão: cabeça desce
        head = (round(x0 + bw * 0.42), y0, x1, round(y0 + bh * 0.55))
        paste(out, im, head, dx=5, dy=11, angle=-26, center=(4, bh * 0.4))
    return out

def save(im, name):
    im = im.crop((6, 4, im.width - 6, im.height - 10))
    im.save(f'{BASE}/{name}.png', optimize=True)

made = []
# jogador + NPCs
humans = ['player'] + [f'npc_{n}' for n in ('marta','jorge','lucia','tome','rita','anselmo','cida','beto','nina','onofre')]
for base in humans:
    for d in ('front', 'back', 'side'):
        for ph in range(4):
            save(humanoid_walk(f'{base}_{d}', d, ph), f'{base}_{d}_walk{ph}')
            made.append(f'{base}_{d}_walk{ph}')
for d in ('front', 'back', 'side'):
    for fr in range(3):
        save(humanoid_attack(f'player_{d}', d, fr), f'player_{d}_atk{fr}')
        made.append(f'player_{d}_atk{fr}')
    save(humanoid_hurt(f'player_{d}', d), f'player_{d}_hurt')
    made.append(f'player_{d}_hurt')
# infectados (só os arquivos que existem)
for f in sorted(os.listdir(BASE)):
    if f.startswith('zombie') and f.endswith('.png') and '_walk' not in f and '_atk' not in f:
        name = f[:-4]
        d = 'side' if name.endswith('_side') else 'back' if name.endswith('_back') else 'front'
        for ph in range(4):
            save(humanoid_walk(name, d, ph, zombie=True), f'{name}_walk{ph}')
            made.append(f'{name}_walk{ph}')
        save(humanoid_attack(name, d, 1), f'{name}_atk')
        made.append(f'{name}_atk')
# cachorro e animais
for ph in range(4):
    save(quadruped_walk('dog', ph, tail=True), f'dog_walk{ph}'); made.append(f'dog_walk{ph}')
    save(chicken_frame(ph), f'chicken_walk{ph}'); made.append(f'chicken_walk{ph}')
for animal in ('cow', 'pig', 'sheep', 'horse'):
    for ph in range(4):
        save(quadruped_walk(animal, ph), f'{animal}_walk{ph}'); made.append(f'{animal}_walk{ph}')

print(len(made), 'quadros gerados')

# folha de contato para QA visual
rows = [('player_front', 'Elias frente'), ('player_side', 'Elias lado'),
        ('player_back', 'Elias costas'), ('npc_marta_front', 'Marta'),
        ('zombie1_front', 'Infectado'), ('zombie1_side', 'Infectado lado'),
        ('dog', 'Cachorro'), ('cow', 'Vaca'), ('chicken', 'Galinha')]
cell_w, cell_h = 118, 158
sheet = Image.new('RGB', (cell_w * 5 + 130, cell_h * len(rows)), (74, 102, 60))
dr = ImageDraw.Draw(sheet)
for r, (base, label) in enumerate(rows):
    dr.text((8, r * cell_h + 70), label, fill=(255, 240, 200))
    for c in range(5):
        name = base if c == 0 else f'{base}_walk{c - 1}'
        im = load(name); im.thumbnail((cell_w - 14, cell_h - 16))
        x = 130 + c * cell_w + (cell_w - im.width) // 2
        y = r * cell_h + cell_h - im.height - 6
        sheet.paste(im, (x, y), im)
    dr.line([(0, (r + 1) * cell_h), (sheet.width, (r + 1) * cell_h)], fill=(60, 84, 48))
sheet.save('/home/hatch/workspace/colheita-maldita/qa/anim-sheet-v05.png')

# GIF de prévia: ciclos andando lado a lado
gif_rows = ['player_side', 'npc_lucia_side', 'zombie1_side', 'dog']
frames = []
for ph in range(4):
    fr = Image.new('RGB', (560, 190), (86, 116, 66))
    d2 = ImageDraw.Draw(fr)
    d2.rectangle([0, 150, 560, 190], fill=(70, 96, 54))
    for i, base in enumerate(gif_rows):
        im = load(f'{base}_walk{ph}')
        scale = 1.35
        im = im.resize((round(im.width * scale), round(im.height * scale)), Image.NEAREST)
        x = 30 + i * 138; y = 158 - im.height
        fr.paste(im, (x, y), im)
    frames.append(fr)
frames[0].save('/home/hatch/workspace/colheita-maldita/qa/anim-preview-v05.gif',
               save_all=True, append_images=frames[1:], duration=150, loop=0)
print('folha e gif ok')
