#!/usr/bin/env python3
"""Vida Gaucha — cenario spike rodada 2 (Blender headless, 100% procedural/autoral).

Uso:
  blender -b --python build_environment.py
  blender -b environment.blend --python render_environment.py

Convencoes (todos os assets):
  - metros, origem no chao (Z=0), frente do asset = -Y no Blender
  - export GLB Y-up (padrao glTF): frente vira +Z no glTF/Godot; no Godot, girar
    o no importado 180 graus em Y se quiser frente = -Z (convencao Godot)
  - bevel 1-2 segmentos nas quinas que pegam luz, shade smooth com arestas
    sharp acima de ~35 graus (equivale ao Smooth by Angle 30-35) e
    Weighted Normal (Face Area, weight 50, keep sharp) depois do bevel
  - texturas procedurais PIL de gen_textures.py (nenhuma de terceiros)
Direcao de arte: estilizado limpo tipo Bah City como INSPIRACAO de leitura;
nenhum asset copiado de jogo — tudo modelado aqui por codigo.
"""
import bpy, bmesh, json, math, os, random, subprocess, sys
from mathutils import Vector, Matrix, Euler, Quaternion

HERE = os.path.dirname(os.path.abspath(__file__))
TEXDIR = os.path.join(HERE, "textures")
EXPORTS = os.path.normpath(os.path.join(HERE, "..", "exports"))
os.makedirs(EXPORTS, exist_ok=True)
random.seed(20261222)

if not os.path.exists(os.path.join(TEXDIR, "telha_terracota.png")):
    subprocess.run([sys.executable if "python" in sys.executable else "python3",
                    os.path.join(HERE, "gen_textures.py")], check=False)
    if not os.path.exists(os.path.join(TEXDIR, "telha_terracota.png")):
        subprocess.run(["python3", os.path.join(HERE, "gen_textures.py")], check=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'
scene.unit_settings.scale_length = 1.0

# ---------------------------------------------------------------- materiais
_mats = {}


def srgb(c):
    def f(v):
        v = v / 255.0 if v > 1 else v
        return ((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92
    return tuple(f(v) for v in c) + (1.0,)


def mat(name, color=(200, 200, 200), rough=0.85, metal=0.0, tex=None,
        alpha=1.0, emission=None, emission_strength=0.0):
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = srgb(color)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Alpha"].default_value = alpha
    if emission is not None:
        bsdf.inputs["Emission Color"].default_value = srgb(emission)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    if tex:
        img = bpy.data.images.load(os.path.join(TEXDIR, tex))
        img.colorspace_settings.name = 'sRGB'
        node = m.node_tree.nodes.new("ShaderNodeTexImage")
        node.image = img
        node.extension = 'REPEAT'
        m.node_tree.links.new(node.outputs["Color"], bsdf.inputs["Base Color"])
    _mats[name] = m
    return m


# paleta compartilhada (materiais reusados entre assets = menos draw calls)
M = {
    'branco':    mat('branco', (242, 240, 234), 0.8),
    'creme_trim': mat('creme_trim', (238, 226, 200), 0.8),
    'cinza_claro': mat('cinza_claro', (188, 188, 184), 0.9),
    'concreto':  mat('concreto', (164, 162, 156), 0.95),
    'concreto_esc': mat('concreto_esc', (120, 118, 114), 0.95),
    'preto':     mat('preto', (34, 34, 38), 0.7),
    'ferro':     mat('ferro', (52, 54, 58), 0.55, metal=0.6),
    'ferro_verde': mat('ferro_verde', (38, 84, 62), 0.55, metal=0.4),
    'ferro_azul': mat('ferro_azul', (40, 78, 120), 0.55, metal=0.4),
    'cromado':   mat('cromado', (210, 214, 218), 0.25, metal=0.9),
    'vidro':     mat('vidro', (168, 204, 216), 0.08, metal=0.1, alpha=0.30),
    'vidro_carro': mat('vidro_carro', (70, 105, 125), 0.06, metal=0.2, alpha=0.55),
    'interior_escuro': mat('interior_escuro', (52, 46, 42), 0.95),
    'cortina':   mat('cortina', (232, 220, 196), 0.95),
    'caixa_agua': mat('caixa_agua', (44, 92, 150), 0.6),
    'caixa_agua_preta': mat('caixa_agua_preta', (40, 42, 46), 0.65),
    'tronco':    mat('tronco', (102, 76, 54), 0.95),
    'folha1':    mat('folha1', (74, 128, 58), 0.95),
    'folha2':    mat('folha2', (92, 148, 66), 0.95),
    'folha3':    mat('folha3', (58, 108, 50), 0.95),
    'poste':     mat('poste_concreto', (158, 156, 150), 0.95),
    'fio':       mat('fio', (26, 26, 28), 0.8),
    'lampada':   mat('lampada', (255, 240, 200), 0.4, emission=(255, 220, 150), emission_strength=1.6),
    'carroceria': mat('carroceria_azul', (46, 100, 156), 0.36, metal=0.5),
    'pneu':      mat('pneu', (30, 30, 32), 0.95),
    'calota':    mat('calota', (196, 200, 204), 0.35, metal=0.7),
    'farol':     mat('farol', (235, 242, 245), 0.15, metal=0.3, emission=(220, 235, 255), emission_strength=0.35),
    'lanterna':  mat('lanterna', (178, 30, 34), 0.25, emission=(200, 30, 30), emission_strength=0.5),
    'seta':      mat('seta', (232, 140, 36), 0.3, emission=(232, 140, 36), emission_strength=0.4),
    'banco_carro': mat('banco_carro', (74, 82, 96), 0.95),
    'painel_carro': mat('painel_carro', (44, 46, 52), 0.85),
    'calcada':   mat('calcada', tex='calcada.png', rough=0.95),
    'asfalto':   mat('asfalto', tex='asfalto.png', rough=0.97),
    'grama':     mat('grama', tex='grama.png', rough=1.0),
    'telha_terracota': mat('telha_terracota', tex='telha_terracota.png', rough=0.9),
    'telha_marrom': mat('telha_marrom', tex='telha_marrom.png', rough=0.9),
    'telha_cinza': mat('telha_cinza', tex='telha_cinza.png', rough=0.9),
    'madeira_clara': mat('madeira_clara', tex='madeira_clara.png', rough=0.85),
    'madeira_escura': mat('madeira_escura', tex='madeira_escura.png', rough=0.85),
    'madeira_porta': mat('madeira_porta', tex='madeira_porta.png', rough=0.8),
    'forro':     mat('forro_madeira', (150, 116, 80), 0.9),
}
for _n in ('creme', 'azul', 'verde', 'rosa', 'branco', 'amarelo', 'cinza'):
    M['reboco_' + _n] = mat('reboco_' + _n, tex=f'reboco_{_n}.png', rough=0.92)

# ---------------------------------------------------------------- helpers
ASSETS = {}   # nome -> (colecao, root empty)


def new_asset(name):
    coll = bpy.data.collections.new(name)
    scene.collection.children.link(coll)
    root = bpy.data.objects.new(name, None)
    root.empty_display_type = 'PLAIN_AXES'
    root.empty_display_size = 0.4
    coll.objects.link(root)
    ASSETS[name] = (coll, root)
    return coll, root


def _finish(obj, bevel=0.0, bevel_seg=1, weighted=True):
    me = obj.data
    for p in me.polygons:
        p.use_smooth = True
    # arestas sharp acima de ~35 graus (smooth by angle manual, exporta limpo)
    bm = bmesh.new()
    bm.from_mesh(me)
    for e in bm.edges:
        if len(e.link_faces) == 2:
            try:
                if e.calc_face_angle() > math.radians(35):
                    e.smooth = False
            except ValueError:
                pass
    bm.to_mesh(me)
    bm.free()
    if bevel > 0:
        mod = obj.modifiers.new("bevel", 'BEVEL')
        mod.width = bevel
        mod.segments = bevel_seg
        mod.limit_method = 'ANGLE'
        mod.angle_limit = math.radians(35)
        if hasattr(mod, 'harden_normals'):
            mod.harden_normals = True
    if weighted:
        wn = obj.modifiers.new("weighted_normal", 'WEIGHTED_NORMAL')
        wn.mode = 'FACE_AREA'
        wn.weight = 50
        wn.keep_sharp = True
    return obj


def _uv_boxproj(me, tile):
    """UV por projecao em caixa: texel density constante (tile = metros por textura)."""
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        others = [i for i in range(3) if i != ax]
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            uv.data[li].uv = (co[others[0]] / tile, co[others[1]] / tile)


def _link(coll, root, obj, loc, rot=(0, 0, 0)):
    coll.objects.link(obj)
    obj.location = loc
    obj.rotation_euler = Euler(rot)
    if root is not None:
        obj.parent = root
    return obj


def box(coll, root, name, loc, dims, material, bevel=0.008, seg=1, rot=(0, 0, 0), tile=2.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * dims[0], v.co.y * dims[1], v.co.z * dims[2]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    _uv_boxproj(me, tile)
    if material:
        me.materials.append(material)
    obj = bpy.data.objects.new(name, me)
    _link(coll, root, obj, loc, rot)
    b = min(bevel, min(dims) * 0.42) if bevel else 0
    return _finish(obj, bevel=b, bevel_seg=seg)


def cyl(coll, root, name, loc, radius, depth, material, verts=12, rot=(0, 0, 0),
        radius2=None, bevel=0.0, tile=2.0):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=verts,
                          radius1=radius, radius2=radius if radius2 is None else radius2,
                          depth=depth)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    _uv_boxproj(me, tile)
    if material:
        me.materials.append(material)
    obj = bpy.data.objects.new(name, me)
    _link(coll, root, obj, loc, rot)
    return _finish(obj, bevel=bevel)


def sphere(coll, root, name, loc, radius, material, scale=(1, 1, 1), subdiv=2, jitter=0.0):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=radius)
    if jitter:
        for v in bm.verts:
            n = v.co.normalized()
            v.co += n * random.uniform(-jitter, jitter) * radius
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    _uv_boxproj(me, 2.0)
    if material:
        me.materials.append(material)
    obj = bpy.data.objects.new(name, me)
    _link(coll, root, obj, loc)
    obj.scale = scale
    return _finish(obj, weighted=False)


def plane(coll, root, name, loc, w, h, material, rot=(0, 0, 0)):
    """Plano vertical de frente p/ -Y, UV 0-1 (placas/emblemas)."""
    hw, hh = w / 2, h / 2
    verts = [(-hw, 0, -hh), (hw, 0, -hh), (hw, 0, hh), (-hw, 0, hh)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], [(0, 1, 2, 3)])
    me.update()
    uv = me.uv_layers.new(name="UVMap")
    for li, c in enumerate([(0, 0), (1, 0), (1, 1), (0, 1)]):
        uv.data[li].uv = c
    if material:
        me.materials.append(material)
    obj = bpy.data.objects.new(name, me)
    _link(coll, root, obj, loc, rot)
    return _finish(obj, weighted=False)


def beam(coll, root, name, p1, p2, thick, material, verts=8, square=False):
    """Cilindro/caixa entre dois pontos (galho, pilar inclinado, mao francesa)."""
    p1, p2 = Vector(p1), Vector(p2)
    mid = (p1 + p2) / 2
    d = p2 - p1
    length = d.length
    if square:
        obj = box(coll, root, name, mid, (thick, thick, length), material, bevel=0.004)
    else:
        obj = cyl(coll, root, name, mid, thick / 2, length, material, verts=verts)
    obj.rotation_mode = 'QUATERNION'
    obj.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    return obj


class Placer:
    """Posiciona pecas num referencial local (origem + giro em Z): fachadas e laterais."""

    def __init__(self, coll, root, prefix, origin, rot_z=0.0):
        self.coll, self.root, self.prefix = coll, root, prefix
        self.origin = Vector(origin)
        self.rot = rot_z
        self._m = Matrix.Rotation(rot_z, 4, 'Z')

    def _loc(self, local):
        return self.origin + self._m @ Vector(local)

    def box(self, name, local, dims, material, **kw):
        rot = kw.pop('rot', (0, 0, 0))
        return box(self.coll, self.root, f"{self.prefix}_{name}", self._loc(local),
                   dims, material, rot=(rot[0], rot[1], rot[2] + self.rot), **kw)

    def cyl(self, name, local, radius, depth, material, **kw):
        rot = kw.pop('rot', (0, 0, 0))
        return cyl(self.coll, self.root, f"{self.prefix}_{name}", self._loc(local),
                   radius, depth, material, rot=(rot[0], rot[1], rot[2] + self.rot), **kw)

    def plane(self, name, local, w, h, material, **kw):
        rot = kw.pop('rot', (0, 0, 0))
        return plane(self.coll, self.root, f"{self.prefix}_{name}", self._loc(local),
                     w, h, material, rot=(rot[0], rot[1], rot[2] + self.rot))


# ---------------------------------------------------------------- pecas de casa
def roof(coll, root, prefix, cx, cy, w, d, z_base, z_ridge, telha, gable_mat,
         ridge='x', overhang=0.55, fascia_mat=None):
    """Telhado duas aguas solido: aguas de telha, empenas de parede, beiral com forro."""
    fascia_mat = fascia_mat or M['branco']
    W, D = w + 2 * overhang, d + 2 * overhang
    if ridge == 'y':
        W, D = D, W  # constroi igual e gira o objeto
    hw, hd = W / 2, D / 2
    # vertices locais: 0-3 beiral, 4-5 cumeeira
    v = [(-hw, -hd, 0), (hw, -hd, 0), (hw, hd, 0), (-hw, hd, 0),
         (-hw, 0, z_ridge - z_base), (hw, 0, z_ridge - z_base)]
    slope = math.hypot(hd, z_ridge - z_base)
    faces = [  # (verts, material_index) 0=telha 1=empena 2=forro
        ((0, 1, 5, 4), 0),   # agua da frente (-Y)
        ((2, 3, 4, 5), 0),   # agua de tras
        ((3, 0, 4), 1),      # empena esquerda
        ((1, 2, 5), 1),      # empena direita
        ((3, 2, 1, 0), 2),   # forro do beiral
    ]
    me = bpy.data.meshes.new(prefix + "_telhado")
    me.from_pydata(v, [], [f[0] for f in faces])
    me.update()
    me.materials.append(telha)
    me.materials.append(gable_mat)
    me.materials.append(M['forro'])
    uv = me.uv_layers.new(name="UVMap")
    for poly, (_, mi) in zip(me.polygons, faces):
        poly.material_index = mi
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if mi == 0:   # u ao longo da cumeeira, v descendo a agua (tile 2 m)
                t = abs(co.y) / hd if hd else 0
                uv.data[li].uv = (co.x / 2.0, (1 - t) * slope / 2.0)
            else:
                uv.data[li].uv = (co.y / 2.0, co.z / 2.0)
    obj = bpy.data.objects.new(prefix + "_telhado", me)
    rot = (0, 0, math.pi / 2) if ridge == 'y' else (0, 0, 0)
    _link(coll, root, obj, (cx, cy, z_base), rot)
    _finish(obj, bevel=0.015, bevel_seg=1)
    # cumeeira (meio cilindro de telha) + testeiras do beiral + calha frontal
    along_x = (ridge == 'x')
    L = (w if along_x else d) + 2 * overhang
    cyl(coll, root, prefix + "_cumeeira", (cx, cy, z_ridge + 0.01), 0.10, L,
        telha, verts=10, rot=(0, math.pi / 2, 0) if along_x else (math.pi / 2, 0, 0))
    for s in (-1, 1):
        off = (d / 2 + overhang) if along_x else (w / 2 + overhang)
        loc = (cx, cy + s * off, z_base - 0.05) if along_x else (cx + s * off, cy, z_base - 0.05)
        dims = (L, 0.05, 0.16) if along_x else (0.05, L, 0.16)
        box(coll, root, prefix + f"_testeira{s:+d}", loc, dims, fascia_mat, bevel=0.01)
    # calha na agua da frente + condutor num canto
    if along_x:
        cyl(coll, root, prefix + "_calha", (cx, cy - d / 2 - overhang - 0.03, z_base - 0.10),
            0.055, L, M['concreto_esc'], verts=8, rot=(0, math.pi / 2, 0))
        cyl(coll, root, prefix + "_condutor", (cx + w / 2 - 0.15, cy - d / 2 - 0.10, z_base / 2),
            0.04, z_base, M['concreto_esc'], verts=8)
    return obj


def window(pl, name, x, z, w=1.2, h=1.2, frame=None, bars=False, shutters=False,
           curtain=True, y=0.0):
    """Janela rasa: marco em 4 pecas + vidro recuado + fundo escuro/cortina + peitoril."""
    frame = frame or M['branco']
    fw = 0.09
    for s_ in (-1, 1):
        pl.box(f"{name}_marco{s_:+d}", (x + s_ * (w / 2 + fw / 2 - 0.01), y - 0.04, z),
               (fw, 0.10, h + 2 * fw), frame, bevel=0)
    for s_ in (-1, 1):
        pl.box(f"{name}_marco_h{s_:+d}", (x, y - 0.04, z + s_ * (h / 2 + fw / 2 - 0.01)),
               (w, 0.10, fw), frame, bevel=0)
    pl.box(name + "_fundo", (x, y + 0.03, z), (w, 0.03, h),
           M['cortina'] if curtain else M['interior_escuro'], bevel=0)
    pl.box(name + "_vidro", (x, y - 0.035, z), (w, 0.025, h), M['vidro'], bevel=0)
    pl.box(name + "_montante_v", (x, y - 0.055, z), (0.055, 0.04, h), frame, bevel=0)
    pl.box(name + "_montante_h", (x, y - 0.055, z), (w, 0.04, 0.055), frame, bevel=0)
    pl.box(name + "_peitoril", (x, y - 0.09, z - h / 2 - 0.10), (w + 0.24, 0.20, 0.07),
           M['concreto'], bevel=0.012)
    if bars:
        n = max(3, int(w / 0.18))
        for i in range(n):
            bx = x - w / 2 + (i + 0.5) * w / n
            pl.box(f"{name}_grade{i}", (bx, y - 0.13, z), (0.028, 0.028, h + 0.06),
                   M['ferro'], bevel=0)
        for dz in (-h * 0.28, h * 0.28):
            pl.box(name + "_grade_h", (x, y - 0.13, z + dz), (w + 0.04, 0.028, 0.028),
                   M['ferro'], bevel=0)
    if shutters:
        for s_ in (-1, 1):
            pl.box(f"{name}_veneziana{s_:+d}", (x + s_ * (w / 2 + 0.24), y - 0.05, z),
                   (0.42, 0.045, h + 0.08), M['ferro_verde'], bevel=0.01, tile=0.6)


def door(pl, name, x, z_base, w=0.95, h=2.12, leaf_mat=None, frame=None, y=0.0, glass_top=False):
    frame = frame or M['branco']
    leaf_mat = leaf_mat or M['madeira_porta']
    for s_ in (-1, 1):
        pl.box(f"{name}_batente{s_:+d}", (x + s_ * (w / 2 + 0.045), y - 0.04, z_base + h / 2),
               (0.11, 0.11, h + 0.06), frame, bevel=0)
    pl.box(name + "_batente_topo", (x, y - 0.04, z_base + h + 0.045), (w + 0.2, 0.11, 0.11),
           frame, bevel=0)
    pl.box(name + "_folha", (x, y - 0.045, z_base + h / 2), (w, 0.055, h),
           leaf_mat, bevel=0.01, tile=1.2)
    # almofadas da folha (relevos rasos)
    for dz in (0.45, 1.35):
        if glass_top and dz > 1:
            continue
        pl.box(f"{name}_almofada{dz}", (x, y - 0.078, z_base + dz), (w * 0.68, 0.02, 0.72),
               leaf_mat, bevel=0.008, tile=1.2)
    if glass_top:
        pl.box(name + "_vidro", (x, y - 0.08, z_base + h * 0.76), (w * 0.62, 0.03, h * 0.34),
               M['vidro'], bevel=0)
        pl.box(name + "_vidro_fundo", (x, y - 0.01, z_base + h * 0.76),
               (w * 0.62, 0.02, h * 0.34), M['cortina'], bevel=0)
    pl.box(name + "_macaneta", (x + w / 2 - 0.13, y - 0.13, z_base + 1.02),
           (0.16, 0.045, 0.045), M['cromado'], bevel=0.015)
    pl.box(name + "_degrau", (x, y - 0.28, z_base - 0.045), (w + 0.35, 0.55, 0.09),
           M['concreto'], bevel=0.015)


def gate(coll, root, prefix, cx, cy, w, h, material, solid=False):
    """Portao de grade: quadro + barras verticais modeladas + trilho."""
    p = Placer(coll, root, prefix, (cx, cy, 0))
    for s in (-1, 1):
        p.box(f"montante{s:+d}", (s * (w / 2 - 0.03), 0, h / 2), (0.06, 0.06, h), material, bevel=0.008)
    for z in (0.10, h - 0.08):
        p.box(f"travessa{z:.2f}", (0, 0, z), (w, 0.05, 0.07), material, bevel=0.008)
    if solid:
        p.box("chapa", (0, 0.012, h / 2), (w - 0.08, 0.025, h - 0.16), material, bevel=0.01)
        for i in range(5):
            p.box(f"friso{i}", (-w / 2 + (i + 0.5) * w / 5, -0.012, h / 2),
                  (0.05, 0.03, h - 0.2), material, bevel=0.008)
    else:
        n = max(5, int(w / 0.16))
        for i in range(n):
            bx = -w / 2 + (i + 0.5) * w / n
            p.box(f"barra{i}", (bx, 0, h / 2), (0.032, 0.032, h - 0.14), material, bevel=0)
    p.box("fechadura", (w / 2 - 0.16, -0.06, 1.0), (0.09, 0.07, 0.22), M['preto'], bevel=0.01)


def front_wall(coll, root, prefix, lot_w, y, gate_x, gate_w, h, wall_mat,
               gate_mat, gate_solid=False, grade_top=False, number_tex=None):
    """Muro frontal com pilares, portao e placa de numero."""
    x0, x1 = -lot_w / 2, lot_w / 2
    gx0, gx1 = gate_x - gate_w / 2, gate_x + gate_w / 2
    for i, (a, b) in enumerate([(x0, gx0 - 0.14), (gx1 + 0.14, x1)]):
        if b - a < 0.2:
            continue
        cx = (a + b) / 2
        box(coll, root, f"{prefix}_muro{i}", (cx, y, h / 2), (b - a, 0.18, h),
            wall_mat, bevel=0.015, tile=2.0)
        box(coll, root, f"{prefix}_muro{i}_cap", (cx, y, h + 0.035), (b - a + 0.06, 0.26, 0.07),
            M['concreto'], bevel=0.015)
        if grade_top:
            n = max(4, int((b - a) / 0.30))
            for j in range(n):
                bx = a + (j + 0.5) * (b - a) / n
                box(coll, root, f"{prefix}_muro{i}_grade{j}", (bx, y, h + 0.30),
                    (0.03, 0.03, 0.55), gate_mat, bevel=0)
            box(coll, root, f"{prefix}_muro{i}_grade_rail", (cx, y, h + 0.58),
                (b - a, 0.04, 0.05), gate_mat, bevel=0.008)
    for s, px in ((-1, gx0 - 0.07), (1, gx1 + 0.07)):
        box(coll, root, f"{prefix}_pilar{s:+d}", (px, y, (h + 0.28) / 2),
            (0.28, 0.30, h + 0.28), wall_mat, bevel=0.02, tile=2.0)
        box(coll, root, f"{prefix}_pilar{s:+d}_cap", (px, y, h + 0.32),
            (0.38, 0.40, 0.09), M['concreto'], bevel=0.02)
    gate(coll, root, prefix + "_portao", gate_x, y, gate_w, h + 0.18, gate_mat, solid=gate_solid)
    if number_tex:
        nm = mat('numero_' + number_tex, tex=number_tex, rough=0.6)
        plane(coll, root, prefix + "_numero", (gx1 + 0.07, y - 0.16, h - 0.05), 0.34, 0.34, nm)
    # caixa de correio + medidor no muro
    box(coll, root, prefix + "_correio", (gx0 - 0.55, y - 0.16, 1.05), (0.34, 0.14, 0.42),
        M['ferro_azul'], bevel=0.02)
    box(coll, root, prefix + "_medidor", (x0 + 0.55, y - 0.13, 1.45), (0.42, 0.10, 0.55),
        M['cinza_claro'], bevel=0.015)


def water_tank(coll, root, prefix, x, y, z_base, material=None, r=0.55, h=0.82):
    material = material or M['caixa_agua']
    cyl(coll, root, prefix + "_caixa", (x, y, z_base + h / 2), r, h, material,
        verts=16, bevel=0.02, radius2=r * 0.94)
    cyl(coll, root, prefix + "_caixa_tampa", (x, y, z_base + h + 0.06), r * 0.98, 0.12,
        material, verts=16, radius2=r * 0.72)
    cyl(coll, root, prefix + "_caixa_cano", (x + r * 0.7, y, z_base - 0.35), 0.035, 0.75,
        M['branco'], verts=8)


def bush(coll, root, name, x, y, r=0.42, z=None):
    sphere(coll, root, name, (x, y, (z if z is not None else r * 0.72)), r,
           random.choice([M['folha1'], M['folha2'], M['folha3']]),
           scale=(1.15, 1.0, 0.78), subdiv=1, jitter=0.16)


def build_house(name, cfg):
    coll, root = new_asset(name)
    w, d = cfg['w'], cfg['d']
    cy = cfg.get('cy', 0.7)              # centro da casa no lote
    front_y = cy - d / 2
    gh = cfg['ground_h']
    floor_z = 0.14
    lot_w = w + cfg.get('lot_extra', 3.0)
    muro_y = front_y - cfg.get('yard', 2.1)
    # terreno do lote + calcada + caminho
    box(coll, root, name + "_lote", (0, (muro_y + cy + d / 2) / 2, 0.03),
        (lot_w, cy + d / 2 - muro_y + 0.4, 0.06), M['grama'], bevel=0, tile=2.0)
    box(coll, root, name + "_calcada", (0, muro_y - 0.85, 0.06), (lot_w, 1.7, 0.12),
        M['calcada'], bevel=0.01, tile=2.0)
    box(coll, root, name + "_meio_fio", (0, muro_y - 1.72, 0.07), (lot_w, 0.16, 0.14),
        M['concreto_esc'], bevel=0.01)
    if cfg.get('driveway'):
        box(coll, root, name + "_entrada_carro", (cfg['driveway'], (muro_y + front_y) / 2, 0.075),
            (2.7, front_y - muro_y + 0.3, 0.05), M['calcada'], bevel=0, tile=2.0)
    else:
        box(coll, root, name + "_caminho", (cfg['door_x'], (muro_y + front_y) / 2, 0.075),
            (1.25, front_y - muro_y + 0.3, 0.05), M['calcada'], bevel=0, tile=2.0)
    # fundacao + terreo
    box(coll, root, name + "_fundacao", (0, cy, floor_z / 2), (w + 0.24, d + 0.24, floor_z),
        M['concreto'], bevel=0.015)
    box(coll, root, name + "_terreo", (0, cy, floor_z + gh / 2), (w, d, gh),
        cfg['wall'], bevel=0.02, seg=1, tile=2.0)
    # faixa de cor no pe da parede (rodape externo)
    box(coll, root, name + "_rodape", (0, cy, floor_z + 0.22), (w + 0.05, d + 0.05, 0.44),
        cfg.get('trim', M['concreto_esc']), bevel=0.01, tile=2.0)
    top_z = floor_z + gh
    if cfg.get('upper'):
        uh = cfg['upper_h']
        box(coll, root, name + "_laje", (0, cy, top_z + 0.07), (w + 0.18, d + 0.18, 0.14),
            M['concreto'], bevel=0.015)
        box(coll, root, name + "_superior", (0, cy + 0.15, top_z + 0.14 + uh / 2),
            (w - 0.3, d - 0.3, uh), cfg['upper'], bevel=0.02, tile=1.2)
        top_z = top_z + 0.14 + uh
        upper_front_y = cy + 0.15 - (d - 0.3) / 2
    roof(coll, root, name, 0, cy + (0.15 if cfg.get('upper') else 0),
         w - (0.3 if cfg.get('upper') else 0), d - (0.3 if cfg.get('upper') else 0),
         top_z, top_z + cfg['roof_h'], cfg['roof'], cfg.get('gable', cfg['wall']),
         ridge=cfg.get('ridge', 'x'), overhang=cfg.get('overhang', 0.55))
    # fachada terreo
    pf = Placer(coll, root, name + "_frente", (0, front_y, 0))
    door(pf, "porta", cfg['door_x'], floor_z, glass_top=cfg.get('door_glass', False))
    for i, (wx, ww, wh) in enumerate(cfg.get('windows_front', [])):
        window(pf, f"janela{i}", wx, floor_z + 1.62, w=ww, h=wh,
               bars=cfg.get('bars', False), shutters=cfg.get('shutters', False))
    # laterais + fundo (janelas menores, leitura de rua)
    for s, rot in ((-1, -math.pi / 2), (1, math.pi / 2)):
        pl = Placer(coll, root, name + f"_lado{s:+d}", (s * w / 2, cy, 0), rot_z=rot)
        window(pl, "janela0", -d * 0.18, floor_z + 1.62, w=1.0, h=1.05, bars=cfg.get('bars', False))
        if d > 6:
            window(pl, "janela1", d * 0.24, floor_z + 1.62, w=0.85, h=0.95, bars=cfg.get('bars', False))
    pb = Placer(coll, root, name + "_fundo", (0, cy + d / 2, 0), rot_z=math.pi)
    window(pb, "janela0", -w * 0.22, floor_z + 1.62, w=1.1, h=1.1)
    door(pb, "porta_fundo", w * 0.26, floor_z, w=0.85, h=2.05)
    if cfg.get('upper'):
        pu = Placer(coll, root, name + "_sup", (0, upper_front_y, 0))
        uz = floor_z + gh + 0.14
        for i, wx in enumerate(cfg.get('windows_upper', [])):
            window(pu, f"janela{i}", wx, uz + 1.55, w=1.15, h=1.25)
        if cfg.get('balcony'):
            bx, bw = cfg['balcony']
            box(coll, root, name + "_sacada_laje", (bx, upper_front_y - 0.55, uz + 0.02),
                (bw, 1.25, 0.14), M['concreto'], bevel=0.02)
            door(pu, "porta_sacada", bx, uz + 0.09, w=0.9, h=2.05, glass_top=True)
            rail_z = uz + 0.09
            for s in (-1, 1):
                box(coll, root, name + f"_sacada_lateral{s:+d}",
                    (bx + s * (bw / 2 - 0.03), upper_front_y - 0.55, rail_z + 0.48),
                    (0.05, 1.15, 0.06), M['ferro'], bevel=0.008)
                for j in range(5):
                    box(coll, root, name + f"_sacada_lat{s:+d}_{j}",
                        (bx + s * (bw / 2 - 0.03), upper_front_y - 1.05 + j * 0.26, rail_z + 0.47),
                        (0.03, 0.03, 0.9), M['ferro'], bevel=0)
            box(coll, root, name + "_sacada_corrimao", (bx, upper_front_y - 1.12, rail_z + 0.95),
                (bw, 0.07, 0.07), M['madeira_escura'], bevel=0.015, tile=1.2)
            n = int(bw / 0.17)
            for j in range(n):
                box(coll, root, name + f"_sacada_balaustre{j}",
                    (bx - bw / 2 + (j + 0.5) * bw / n, upper_front_y - 1.12, rail_z + 0.47),
                    (0.032, 0.032, 0.9), M['ferro'], bevel=0)
            # vaso de planta na sacada
            cyl(coll, root, name + "_sacada_vaso", (bx + bw / 2 - 0.35, upper_front_y - 0.85, rail_z + 0.18),
                0.17, 0.34, mat('terracota_vaso', (168, 92, 60), 0.9), verts=10, radius2=0.13)
            bush(coll, root, name + "_sacada_planta", bx + bw / 2 - 0.35, upper_front_y - 0.85,
                 r=0.30, z=rail_z + 0.52)
    if cfg.get('porch'):
        px, pw = cfg['porch']
        pz = floor_z + 2.42
        box(coll, root, name + "_varanda_telhado", (px, front_y - 0.78, pz + 0.22),
            (pw + 0.5, 1.95, 0.09), cfg['roof'], bevel=0.015, rot=(math.radians(13), 0, 0), tile=2.0)
        for s in (-1, 1):
            cyl(coll, root, name + f"_varanda_pilar{s:+d}", (px + s * (pw / 2 - 0.12), front_y - 1.45, pz / 2),
                0.07, pz, M['branco'], verts=10)
        box(coll, root, name + "_varanda_piso", (px, front_y - 0.72, 0.09),
            (pw + 0.3, 1.6, 0.18), M['calcada'], bevel=0.015, tile=2.0)
    if cfg.get('carport'):
        px = cfg['carport']
        pz = 2.55
        box(coll, root, name + "_garagem_cobertura", (px, cy - 0.4, pz),
            (3.1, 5.2, 0.10), M['telha_cinza'], bevel=0.015, rot=(0, math.radians(4), 0), tile=2.0)
        for sx in (-1.35, 1.35):
            for sy in (-2.3, 2.3):
                cyl(coll, root, name + "_garagem_pilar", (px + sx, cy - 0.4 + sy, pz / 2),
                    0.06, pz, M['ferro'], verts=8)
    if cfg.get('annex'):
        ax, aw, ah = cfg['annex']
        box(coll, root, name + "_anexo", (ax, cy + 0.3, floor_z + ah / 2), (aw, d - 1.2, ah),
            cfg.get('annex_wall', cfg['wall']), bevel=0.02, tile=2.0)
        box(coll, root, name + "_anexo_telhado", (ax, cy + 0.3, floor_z + ah + 0.16),
            (aw + 0.5, d - 0.7, 0.09), cfg['roof'], bevel=0.015,
            rot=(0, math.radians(7 if ax > 0 else -7), 0), tile=2.0)
        pa = Placer(coll, root, name + "_anexo_frente", (0, cy + 0.3 - (d - 1.2) / 2, 0))
        window(pa, "janela", ax, floor_z + 1.5, w=0.95, h=1.0, bars=cfg.get('bars', False))
    # caixa d'agua
    tx, ty, tz = cfg['tank']
    if cfg.get('tank_tower'):
        for sx in (-0.55, 0.55):
            for sy in (-0.55, 0.55):
                box(coll, root, name + "_torre_caixa", (tx + sx, ty + sy, tz / 2),
                    (0.12, 0.12, tz), M['concreto'], bevel=0.01)
        box(coll, root, name + "_torre_laje", (tx, ty, tz + 0.06), (1.5, 1.5, 0.12),
            M['concreto'], bevel=0.015)
        water_tank(coll, root, name, tx, ty, tz + 0.12, cfg.get('tank_mat'))
    else:
        box(coll, root, name + "_base_caixa", (tx, ty, tz - 0.18), (1.35, 1.35, 0.5),
            M['concreto'], bevel=0.02)
        water_tank(coll, root, name, tx, ty, tz + 0.07, cfg.get('tank_mat'))
    # ar-condicionado split na fachada/lateral
    if cfg.get('ac'):
        ax, ay, az, arot = cfg['ac']
        box(coll, root, name + "_ar_condicionado", (ax, ay, az), (0.85, 0.28, 0.60),
            M['branco'], bevel=0.03, rot=(0, 0, arot))
        cyl(coll, root, name + "_ac_ventoinha", (ax, ay - 0.15 if arot == 0 else ay, az),
            0.19, 0.03, M['concreto_esc'], verts=14, rot=(math.pi / 2, 0, arot))
    front_wall(coll, root, name, lot_w, muro_y, cfg.get('gate_x', cfg['door_x']),
               cfg.get('gate_w', 1.25), cfg.get('fence_h', 1.15), cfg.get('fence_wall', cfg['wall']),
               cfg.get('gate_mat', M['ferro']), gate_solid=cfg.get('gate_solid', False),
               grade_top=cfg.get('grade_top', False), number_tex=cfg.get('number'))
    for i, (bx, by, br) in enumerate(cfg.get('bushes', [])):
        bush(coll, root, name + f"_arbusto{i}", bx, by, r=br)
    return coll, root


# ---------------------------------------------------------------- comercio
def build_commerce(name, sign_tex, wall, accent, awning_tex, kind):
    coll, root = new_asset(name)
    w, d, h = 8.6, 7.0, 3.7
    cy = 0.6
    front_y = cy - d / 2
    accent_mat = mat(name + "_destaque", accent, 0.75)
    awning_mat = mat(name + "_toldo", tex=awning_tex, rough=0.9)
    sign_mat = mat(name + "_placa", tex=sign_tex, rough=0.55)
    box(coll, root, name + "_calcada", (0, front_y - 1.05, 0.06), (w + 1.6, 2.1, 0.12),
        M['calcada'], bevel=0.01, tile=2.0)
    box(coll, root, name + "_meio_fio", (0, front_y - 2.12, 0.07), (w + 1.6, 0.16, 0.14),
        M['concreto_esc'], bevel=0.01)
    box(coll, root, name + "_corpo", (0, cy, h / 2 + 0.10), (w, d, h), wall, bevel=0.02, tile=2.0)
    # platibanda + placa
    box(coll, root, name + "_platibanda", (0, front_y - 0.02, h + 0.55), (w + 0.15, 0.34, 1.15),
        accent_mat, bevel=0.02)
    box(coll, root, name + "_placa_fundo", (0, front_y - 0.24, h + 0.55), (w - 0.7, 0.10, 0.98),
        M['branco'], bevel=0.02)
    plane(coll, root, name + "_placa", (0, front_y - 0.30, h + 0.55), w - 0.85, 0.90, sign_mat)
    box(coll, root, name + "_laje", (0, cy + 0.25, h + 0.16), (w - 0.3, d - 0.6, 0.14),
        M['concreto_esc'], bevel=0.015)
    water_tank(coll, root, name, w / 2 - 1.1, cy + 1.9, h + 0.23,
               M['caixa_agua_preta'] if kind != 'farmacia' else M['caixa_agua'], r=0.62, h=0.9)
    # vitrine: interior escuro sugerido + prateleiras + vidro + caixilhos
    vit_w, vit_h, vit_z = w - 2.3, 2.25, 1.42
    box(coll, root, name + "_interior", (-0.55, front_y + 0.95, vit_z), (vit_w, 0.5, vit_h),
        M['interior_escuro'], bevel=0)
    shelf_colors = [(206, 84, 60), (84, 150, 96), (232, 196, 96), (96, 140, 200), (220, 220, 214)]
    for si in range(2):
        sx = -0.55 - vit_w / 2 + 1.15 + si * (vit_w - 2.2)
        box(coll, root, name + f"_prateleira{si}", (sx, front_y + 0.40, 1.05),
            (1.9, 0.34, 1.9), mat(name + "_movel", (228, 224, 216), 0.85), bevel=0.015)
        for row in range(3):
            for ci in range(5):
                c = shelf_colors[(si * 3 + row + ci) % len(shelf_colors)]
                box(coll, root, name + f"_produto{si}_{row}_{ci}",
                    (sx - 0.72 + ci * 0.36, front_y + 0.17, 0.52 + row * 0.55),
                    (0.26, 0.16, 0.40), mat(f"produto_{c[0]}_{c[1]}", c, 0.8), bevel=0)
    if kind == 'padaria':
        box(coll, root, name + "_balcao", (-0.55, front_y + 0.30, 0.62), (vit_w - 1.2, 0.55, 1.05),
            mat('balcao_padaria', (196, 150, 104), 0.7), bevel=0.03, tile=1.2)
        box(coll, root, name + "_balcao_vidro", (-0.55, front_y + 0.16, 1.28),
            (vit_w - 1.4, 0.30, 0.42), M['vidro'], bevel=0.01)
    box(coll, root, name + "_vitrine_vidro", (-0.55, front_y - 0.06, vit_z),
        (vit_w, 0.04, vit_h), M['vidro'], bevel=0)
    for i in range(5):
        mx = -0.55 - vit_w / 2 + i * vit_w / 4
        box(coll, root, name + f"_vitrine_montante{i}", (mx, front_y - 0.09, vit_z),
            (0.09, 0.09, vit_h + 0.1), accent_mat, bevel=0)
    for dz in (-vit_h / 2, vit_h / 2):
        box(coll, root, name + "_vitrine_travessa", (-0.55, front_y - 0.09, vit_z + dz),
            (vit_w + 0.1, 0.09, 0.10), accent_mat, bevel=0.01)
    box(coll, root, name + "_soleira", (-0.55, front_y - 0.16, 0.16), (vit_w + 0.3, 0.34, 0.20),
        M['concreto'], bevel=0.015)
    # porta de vidro com puxador
    dx = w / 2 - 0.95
    pf = Placer(coll, root, name + "_entrada", (0, front_y, 0))
    pf.box("batente", (dx, -0.03, 1.22), (1.14, 0.12, 2.34), accent_mat, bevel=0.015)
    pf.box("porta_vidro", (dx, -0.07, 1.22), (0.98, 0.05, 2.20), M['vidro'], bevel=0)
    pf.box("porta_faixa", (dx, -0.10, 0.62), (0.98, 0.04, 0.55), accent_mat, bevel=0.01)
    pf.box("puxador", (dx - 0.36, -0.16, 1.12), (0.045, 0.045, 0.62), M['cromado'], bevel=0.015)
    # toldo inclinado listrado + maos francesas
    box(coll, root, name + "_toldo", (-0.55, front_y - 0.62, 2.86), (vit_w + 0.5, 1.45, 0.06),
        awning_mat, bevel=0.01, rot=(math.radians(24), 0, 0), tile=0.9)
    box(coll, root, name + "_toldo_babado", (-0.55, front_y - 1.24, 2.48),
        (vit_w + 0.5, 0.05, 0.30), awning_mat, bevel=0.01, tile=0.9)
    for s in (-1, 1):
        beam(coll, root, name + f"_toldo_apoio{s:+d}",
             (-0.55 + s * (vit_w / 2 - 0.2), front_y - 0.05, 2.30),
             (-0.55 + s * (vit_w / 2 - 0.2), front_y - 1.18, 2.62), 0.045, M['ferro'], verts=6)
    # detalhes: AC, grade de enrolar enrolada, luminaria, lixeira, vaso
    box(coll, root, name + "_ar_condicionado", (-w / 2 + 0.75, front_y - 0.20, 3.05),
        (0.9, 0.30, 0.62), M['branco'], bevel=0.03)
    cyl(coll, root, name + "_grade_enrolar", (-0.55, front_y - 0.16, 2.68), 0.14, vit_w,
        M['cinza_claro'], verts=12, rot=(0, math.pi / 2, 0))
    cyl(coll, root, name + "_lixeira", (w / 2 - 0.4, front_y - 1.55, 0.42), 0.26, 0.72,
        accent_mat, verts=12, radius2=0.22)
    bush(coll, root, name + "_vaso_planta", -w / 2 + 0.45, front_y - 1.45, r=0.38)
    # janela lateral + porta de servico atras
    pl = Placer(coll, root, name + "_lado", (w / 2, cy, 0), rot_z=math.pi / 2)
    window(pl, "janela", -1.4, 2.0, w=1.3, h=1.1, bars=True)
    pb = Placer(coll, root, name + "_fundo", (0, cy + d / 2, 0), rot_z=math.pi)
    door(pb, "porta_servico", -1.6, 0.10, w=0.9, h=2.1, leaf_mat=M['ferro'])
    window(pb, "janela", 1.7, 2.1, w=1.1, h=0.95, bars=True)
    return coll, root


# ---------------------------------------------------------------- carro hatch
def extrude_profile(coll, root, name, points, width, material, bevel=0.03, seg=2,
                    taper=None, loc=(0, 0, 0)):
    """Extrusa perfil (y,z) na largura X. Frente = -Y. taper(y,z)->fator de largura."""
    n = len(points)
    verts = []
    for side in (-1, 1):
        for (y, z) in points:
            f = taper(y, z) if taper else 1.0
            verts.append((side * width / 2 * f, y, z))
    faces = []
    faces.append(tuple(reversed(range(n))))          # lado esquerdo
    faces.append(tuple(range(n, 2 * n)))             # lado direito
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, n + j, n + i))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    _uv_boxproj(me, 2.0)
    if material:
        me.materials.append(material)
    obj = bpy.data.objects.new(name, me)
    _link(coll, root, obj, loc)
    return _finish(obj, bevel=bevel, bevel_seg=seg)


def build_car(name="carro_hatch"):
    coll, root = new_asset(name)
    body = M['carroceria']
    # perfil inferior com arcos de roda recortados (nada de caixa com rodas)
    pts = [(-2.00, 0.64), (-1.94, 0.78), (-1.58, 0.87), (-0.84, 0.94),
           (1.42, 0.97), (1.84, 0.94), (2.00, 0.80), (2.01, 0.40), (1.88, 0.26),
           (1.66, 0.26)]
    for a in range(0, 181, 30):   # arco traseiro, centro y=1.25
        r = math.radians(a)
        pts.append((1.25 + 0.41 * math.cos(r), 0.31 + 0.41 * math.sin(r)))
    pts += [(-0.84, 0.26)]
    for a in range(0, 181, 30):   # arco dianteiro, centro y=-1.25
        r = math.radians(a)
        pts.append((-1.25 + 0.41 * math.cos(r), 0.31 + 0.41 * math.sin(r)))
    pts += [(-1.92, 0.30), (-2.01, 0.42)]

    def taper_low(y, z):
        f = 1.0 - 0.07 * max(0.0, (z - 0.35)) / 0.62
        if y < -1.7:
            f *= 0.94
        if y > 1.8:
            f *= 0.96
        return f
    extrude_profile(coll, root, name + "_carroceria", pts, 1.74, body,
                    bevel=0.045, seg=2, taper=taper_low)
    # cabine de vidro (para-brisa, laterais, vidro do hatch)
    cabin = [(-0.82, 0.92), (-0.30, 1.40), (0.76, 1.44), (1.66, 0.99), (1.52, 0.93)]
    extrude_profile(coll, root, name + "_vidros", cabin, 1.58, M['vidro_carro'],
                    bevel=0.035, seg=2,
                    taper=lambda y, z: 1.0 - 0.13 * max(0.0, z - 0.92) / 0.52)
    # teto na cor da carroceria
    roof_pts = [(-0.38, 1.415), (0.84, 1.455), (0.92, 1.415), (-0.28, 1.375)]
    extrude_profile(coll, root, name + "_teto", roof_pts, 1.42, body, bevel=0.035, seg=2,
                    taper=lambda y, z: 0.97)
    # pilares A/B/C por cima do vidro
    for s in (-1, 1):
        beam(coll, root, name + f"_pilarA{s:+d}", (s * 0.76, -0.80, 0.94),
             (s * 0.68, -0.30, 1.41), 0.085, body, square=True)
        box(coll, root, name + f"_pilarB{s:+d}", (s * 0.745, 0.22, 1.18),
            (0.05, 0.09, 0.52), body, bevel=0.015)
        beam(coll, root, name + f"_pilarC{s:+d}", (s * 0.68, 0.80, 1.43),
             (s * 0.77, 1.62, 1.00), 0.13, body, square=True)
    # interior sugerido (visivel pelo vidro translucido)
    box(coll, root, name + "_assoalho", (0, 0.35, 0.52), (1.45, 2.5, 0.10),
        M['painel_carro'], bevel=0.02)
    box(coll, root, name + "_painel", (0, -0.62, 0.88), (1.42, 0.34, 0.26),
        M['painel_carro'], bevel=0.05, seg=1)
    for s in (-1, 1):
        box(coll, root, name + f"_banco_frente{s:+d}", (s * 0.38, 0.02, 0.68),
            (0.56, 0.55, 0.16), M['banco_carro'], bevel=0.06, seg=1)
        box(coll, root, name + f"_encosto_frente{s:+d}", (s * 0.38, 0.32, 0.98),
            (0.56, 0.16, 0.62), M['banco_carro'], bevel=0.06, seg=1, rot=(math.radians(10), 0, 0))
    box(coll, root, name + "_banco_tras", (0, 1.02, 0.70), (1.35, 0.52, 0.18),
        M['banco_carro'], bevel=0.06, seg=1)
    box(coll, root, name + "_encosto_tras", (0, 1.30, 0.98), (1.35, 0.16, 0.58),
        M['banco_carro'], bevel=0.06, seg=1, rot=(math.radians(12), 0, 0))
    # volante (torus) lado esquerdo
    bpy.ops.mesh.primitive_torus_add(major_radius=0.185, minor_radius=0.022,
                                     major_segments=18, minor_segments=6,
                                     location=(-0.38, -0.38, 0.92),
                                     rotation=(math.radians(68), 0, 0))
    vol = bpy.context.active_object
    vol.name = name + "_volante"
    for c in list(vol.users_collection):
        c.objects.unlink(vol)
    coll.objects.link(vol)
    vol.parent = root
    vol.data.materials.append(M['painel_carro'])
    _uv_boxproj(vol.data, 1.0)
    _finish(vol, weighted=False)
    # portas dianteiras separadas, pivo na dobradica (frente da porta)
    for s, tag in ((-1, 'esq'), (1, 'dir')):
        door_pts = [(0.0, 0.36), (0.0, 0.925), (1.02, 0.94), (1.04, 0.38), (0.92, 0.33)]
        d = extrude_profile(coll, root, f"{name}_porta_{tag}", door_pts, 0.045, body,
                            bevel=0.018, seg=1, loc=(s * 0.862, -0.74, 0))
        box(coll, root, f"{name}_porta_{tag}_macaneta", (s * 0.895, 0.16, 0.86),
            (0.035, 0.17, 0.04), M['preto'], bevel=0.012)
        # porta traseira (painel fixo + macaneta + vinco)
        rear_pts = [(0.36, 0.36), (0.34, 0.94), (1.28, 0.96), (1.34, 0.60), (1.20, 0.34)]
        extrude_profile(coll, root, f"{name}_porta_tras_{tag}", rear_pts, 0.04, body,
                        bevel=0.018, seg=1, loc=(s * 0.858, 0, 0))
        box(coll, root, f"{name}_porta_tras_{tag}_macaneta", (s * 0.89, 1.12, 0.87),
            (0.035, 0.16, 0.04), M['preto'], bevel=0.012)
        # friso lateral + soleira escura + repetidor de seta
        box(coll, root, name + f"_friso{s:+d}", (s * 0.878, 0.02, 0.58),
            (0.025, 1.95, 0.07), M['preto'], bevel=0.01)
        box(coll, root, name + f"_seta_lateral{s:+d}", (s * 0.875, -0.88, 0.74),
            (0.025, 0.13, 0.055), M['seta'], bevel=0.01)
        # retrovisor
        beam(coll, root, name + f"_retrovisor_haste{s:+d}", (s * 0.80, -0.72, 0.98),
             (s * 0.95, -0.74, 1.04), 0.045, body, square=True)
        box(coll, root, name + f"_retrovisor{s:+d}", (s * 0.99, -0.74, 1.05),
            (0.09, 0.20, 0.13), body, bevel=0.03, seg=1)
        box(coll, root, name + f"_retrovisor_espelho{s:+d}", (s * 0.99, -0.635, 1.05),
            (0.07, 0.015, 0.10), M['cromado'], bevel=0.008)
    # para-choques + grade + farois + lanternas
    box(coll, root, name + "_parachoque_frente", (0, -1.99, 0.40), (1.72, 0.24, 0.34),
        body, bevel=0.09, seg=1)
    box(coll, root, name + "_saia_frente", (0, -2.02, 0.20), (1.55, 0.16, 0.16),
        M['preto'], bevel=0.05, seg=1)
    box(coll, root, name + "_grade", (0, -2.03, 0.68), (0.78, 0.07, 0.17),
        M['preto'], bevel=0.03, seg=1)
    box(coll, root, name + "_grade_cromo", (0, -2.07, 0.70), (0.70, 0.03, 0.045),
        M['cromado'], bevel=0.012)
    cyl(coll, root, name + "_emblema_frente", (0, -2.08, 0.70), 0.055, 0.03,
        M['cromado'], verts=14, rot=(math.pi / 2, 0, 0))
    for s in (-1, 1):
        box(coll, root, name + f"_farol{s:+d}", (s * 0.58, -1.97, 0.69),
            (0.46, 0.13, 0.19), M['farol'], bevel=0.055, seg=1, rot=(0, 0, s * math.radians(-6)))
        cyl(coll, root, name + f"_farol_lente{s:+d}", (s * 0.52, -2.045, 0.69), 0.062, 0.03,
            M['cromado'], verts=12, rot=(math.pi / 2, 0, 0))
        box(coll, root, name + f"_seta_frente{s:+d}", (s * 0.80, -1.94, 0.62),
            (0.14, 0.10, 0.09), M['seta'], bevel=0.03, seg=1)
        cyl(coll, root, name + f"_neblina{s:+d}", (s * 0.60, -2.10, 0.34), 0.055, 0.04,
            M['farol'], verts=12, rot=(math.pi / 2, 0, 0))
    box(coll, root, name + "_parachoque_tras", (0, 1.99, 0.42), (1.72, 0.24, 0.36),
        body, bevel=0.09, seg=1)
    box(coll, root, name + "_faixa_tras", (0, 2.005, 0.88), (1.30, 0.05, 0.20),
        M['preto'], bevel=0.03, seg=1)
    for s in (-1, 1):
        box(coll, root, name + f"_lanterna{s:+d}", (s * 0.62, 2.00, 0.84),
            (0.42, 0.09, 0.20), M['lanterna'], bevel=0.05, seg=1)
        box(coll, root, name + f"_lanterna_re{s:+d}", (s * 0.62, 2.05, 0.80),
            (0.30, 0.03, 0.06), M['farol'], bevel=0.015)
    # placas + emblema parodia autoral
    placa_mat = mat('placa_carro', tex='placa_carro.png', rough=0.45)
    emblema_mat = mat('emblema_carro', tex='emblema_carro.png', rough=0.5)
    plane(coll, root, name + "_placa_tras", (0, 2.12, 0.52), 0.46, 0.145, placa_mat,
          rot=(0, 0, math.pi))
    plane(coll, root, name + "_placa_frente", (0, -2.125, 0.40), 0.46, 0.145, placa_mat)
    plane(coll, root, name + "_emblema_tras", (0, 2.035, 0.88), 0.92, 0.115, emblema_mat,
          rot=(0, 0, math.pi))
    # limpadores, antena tubarao, escapamento, tampa do tanque
    for s in (-1, 1):
        beam(coll, root, name + f"_limpador{s:+d}", (s * 0.30, -0.80, 0.96),
             (s * 0.52, -0.55, 1.22), 0.028, M['preto'], square=True)
    beam(coll, root, name + "_limpador_tras", (0.0, 1.60, 1.02), (0.34, 1.30, 1.22),
         0.028, M['preto'], square=True)
    box(coll, root, name + "_antena", (0, 0.68, 1.50), (0.05, 0.22, 0.09),
        body, bevel=0.03, seg=1, rot=(math.radians(-14), 0, 0))
    cyl(coll, root, name + "_escapamento", (0.55, 2.06, 0.22), 0.045, 0.18,
        M['cromado'], verts=10, rot=(math.pi / 2, 0, 0))
    cyl(coll, root, name + "_tampa_tanque", (0.875, 1.52, 0.80), 0.075, 0.02,
        body, verts=14, rot=(0, math.pi / 2, 0))
    # rodas 16 lados: pneu + calota + furos, pivo no cubo de cada roda
    for sx in (-1, 1):
        for sy, tag in ((-1.25, 'dianteira'), (1.25, 'traseira')):
            wx = sx * 0.79
            cyl(coll, root, f"{name}_roda_{tag}_{sx:+d}_pneu", (wx, sy, 0.31), 0.31, 0.21,
                M['pneu'], verts=14, rot=(0, math.pi / 2, 0), bevel=0.025)
            cyl(coll, root, f"{name}_roda_{tag}_{sx:+d}_calota", (wx + sx * 0.012, sy, 0.31),
                0.185, 0.215, M['calota'], verts=14, rot=(0, math.pi / 2, 0))
            for k in range(5):
                a = k * 2 * math.pi / 5 + 0.3
                box(coll, root, f"{name}_roda_{tag}_{sx:+d}_furo{k}",
                    (wx + sx * 0.125, sy + 0.105 * math.cos(a), 0.31 + 0.105 * math.sin(a)),
                    (0.025, 0.075, 0.075), M['preto'], bevel=0)
            cyl(coll, root, f"{name}_roda_{tag}_{sx:+d}_centro", (wx + sx * 0.13, sy, 0.31),
                0.05, 0.03, M['preto'], verts=10, rot=(0, math.pi / 2, 0))
            # moldura do arco de roda (meio torus)
            bpy.ops.mesh.primitive_torus_add(major_radius=0.40, minor_radius=0.032,
                                             major_segments=14, minor_segments=5,
                                             location=(sx * 0.865, sy, 0.31),
                                             rotation=(0, math.pi / 2, 0))
            arc = bpy.context.active_object
            arc.name = f"{name}_arco_roda_{tag}_{sx:+d}"
            for c in list(arc.users_collection):
                c.objects.unlink(arc)
            coll.objects.link(arc)
            arc.parent = root
            bm = bmesh.new()
            bm.from_mesh(arc.data)
            kill = [f for f in bm.faces if all(v.co.x > 0.02 for v in f.verts)]
            bmesh.ops.delete(bm, geom=kill, context='FACES')
            bm.to_mesh(arc.data)
            bm.free()
            arc.data.materials.append(M['preto'])
            _uv_boxproj(arc.data, 1.0)
            _finish(arc, weighted=False)
    return coll, root


# ---------------------------------------------------------------- arvore e poste
def build_tree(name="arvore"):
    coll, root = new_asset(name)
    # tronco afilado com leve inclinacao em 3 segmentos + raizes
    pts = [(0, 0, 0), (0.06, 0.02, 1.1), (0.16, 0.05, 2.1), (0.30, 0.08, 2.9)]
    radii = [0.24, 0.185, 0.14, 0.095]
    for i in range(3):
        mid = tuple((pts[i][j] + pts[i + 1][j]) / 2 for j in range(3))
        seg = cyl(coll, root, f"{name}_tronco{i}", mid, radii[i],
                  Vector(pts[i + 1]).distance if False else
                  (Vector(pts[i + 1]) - Vector(pts[i])).length + 0.12,
                  M['tronco'], verts=9, radius2=radii[i + 1], bevel=0.01)
        seg.rotation_mode = 'QUATERNION'
        seg.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(
            (Vector(pts[i + 1]) - Vector(pts[i])).normalized())
    for k in range(5):
        a = k * 2 * math.pi / 5 + 0.4
        beam(coll, root, f"{name}_raiz{k}", (0, 0, 0.22),
             (0.42 * math.cos(a), 0.42 * math.sin(a), 0.02), 0.13, M['tronco'], verts=7)
    branches = [((0.24, 0.06, 2.55), (-0.85, -0.55, 3.65), 0.11),
                ((0.28, 0.07, 2.80), (1.15, -0.35, 3.95), 0.10),
                ((0.30, 0.08, 2.90), (0.35, 0.95, 4.15), 0.095),
                ((0.20, 0.05, 2.35), (-0.55, 0.75, 3.35), 0.09),
                ((0.30, 0.08, 2.90), (0.55, -0.85, 4.05), 0.085)]
    for i, (p1, p2, t) in enumerate(branches):
        beam(coll, root, f"{name}_galho{i}", p1, p2, t, M['tronco'], verts=7)
    # copa: 5 volumes deformados, verdes variados (nada de bolinha unica)
    blobs = [((0.25, 0.0, 4.35), 1.35, (1.15, 1.05, 0.88), M['folha1'], 2),
             ((-0.95, -0.45, 3.85), 0.95, (1.1, 1.0, 0.85), M['folha2'], 2),
             ((1.30, -0.30, 4.05), 1.0, (1.05, 1.1, 0.9), M['folha3'], 2),
             ((0.30, 0.95, 4.25), 0.92, (1.0, 1.05, 0.85), M['folha2'], 1),
             ((0.55, -0.90, 4.15), 0.88, (1.08, 1.0, 0.88), M['folha1'], 1)]
    for i, (loc, r, sc, m, sub) in enumerate(blobs):
        sphere(coll, root, f"{name}_copa{i}", loc, r, m, scale=sc, subdiv=sub, jitter=0.13)
    cyl(coll, root, name + "_canteiro", (0, 0, 0.05), 0.62, 0.10, M['concreto'],
        verts=14, bevel=0.015)
    return coll, root


def wire(coll, root, name, p1, p2, sag=0.55):
    """Fio em catenaria aproximada (parabola), curva com bevel fino -> mesh."""
    cu = bpy.data.curves.new(name, 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = 0.014
    cu.bevel_resolution = 0
    cu.resolution_u = 1
    sp = cu.splines.new('POLY')
    n = 9
    sp.points.add(n - 1)
    for i in range(n):
        t = i / (n - 1)
        x = p1[0] + (p2[0] - p1[0]) * t
        y = p1[1] + (p2[1] - p1[1]) * t
        z = p1[2] + (p2[2] - p1[2]) * t - sag * 4 * t * (1 - t)
        sp.points[i].co = (x, y, z, 1.0)
    obj = bpy.data.objects.new(name, cu)
    coll.objects.link(obj)
    obj.parent = root
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.convert(target='MESH')
    obj = bpy.context.active_object
    obj.name = name
    obj.data.materials.append(M['fio'])
    _uv_boxproj(obj.data, 2.0)
    _finish(obj, weighted=False)
    obj.select_set(False)
    return obj


def build_pole(name="poste"):
    coll, root = new_asset(name)
    cyl(coll, root, name + "_fuste", (0, 0, 4.25), 0.17, 8.5, M['poste'],
        verts=10, radius2=0.11, bevel=0.01)
    box(coll, root, name + "_base", (0, 0, 0.14), (0.62, 0.62, 0.28), M['concreto'], bevel=0.02)
    # cruzeta + isoladores
    box(coll, root, name + "_cruzeta", (0, 0, 7.95), (0.12, 2.1, 0.14),
        M['madeira_escura'], bevel=0.015, tile=1.2)
    box(coll, root, name + "_cruzeta2", (0, 0, 7.45), (0.12, 1.7, 0.13),
        M['madeira_escura'], bevel=0.015, tile=1.2)
    wire_pts = []
    for i, yy in enumerate((-0.92, 0.0, 0.92)):
        cyl(coll, root, name + f"_isolador{i}", (0, yy, 8.10), 0.055, 0.16,
            mat('isolador', (96, 64, 48), 0.35), verts=10, radius2=0.04)
        cyl(coll, root, name + f"_isolador{i}_saia", (0, yy, 8.06), 0.085, 0.035,
            mat('isolador', (96, 64, 48), 0.35), verts=10)
        wire_pts.append((0, yy, 8.20))
    for i, yy in enumerate((-0.72, 0.72)):
        cyl(coll, root, name + f"_isolador_b{i}", (0, yy, 7.58), 0.05, 0.14,
            mat('isolador', (96, 64, 48), 0.35), verts=10, radius2=0.038)
        wire_pts.append((0, yy, 7.67))
    # fios saindo p/ os dois lados (vao de 14 m: encaixa poste a poste)
    for i, p in enumerate(wire_pts):
        wire(coll, root, name + f"_fio_esq{i}", p, (-7.0, p[1], p[2]), sag=0.5)
        wire(coll, root, name + f"_fio_dir{i}", p, (7.0, p[1], p[2]), sag=0.5)
    # transformador + buchas
    cyl(coll, root, name + "_transformador", (0.48, 0.35, 6.55), 0.34, 0.95,
        mat('transformador', (112, 122, 126), 0.5, metal=0.5), verts=14, bevel=0.02)
    for i in range(3):
        cyl(coll, root, name + f"_bucha{i}", (0.48 + (i - 1) * 0.18, 0.35, 7.12),
            0.04, 0.20, M['preto'], verts=8, radius2=0.025)
    box(coll, root, name + "_suporte_trafo", (0.24, 0.35, 6.25), (0.55, 0.10, 0.10),
        M['ferro'], bevel=0.01)
    # luminaria voltada p/ a rua (frente -Y)
    beam(coll, root, name + "_braco_luminaria", (0, -0.10, 7.05), (0, -1.55, 7.42),
         0.07, M['ferro'], verts=8)
    box(coll, root, name + "_luminaria", (0, -1.72, 7.44), (0.30, 0.72, 0.13),
        M['cinza_claro'], bevel=0.04, seg=2)
    box(coll, root, name + "_luminaria_lente", (0, -1.72, 7.36), (0.24, 0.60, 0.035),
        M['lampada'], bevel=0.015)
    # placa de identificacao + degraus de subida
    plane(coll, root, name + "_placa_id", (0, -0.185, 2.6), 0.30, 0.42,
          mat('placa_poste', (232, 196, 60), 0.6))
    for i in range(4):
        box(coll, root, name + f"_degrau{i}", (0.20, 0, 2.2 + i * 0.85),
            (0.22, 0.05, 0.05), M['ferro'], bevel=0.008)
    return coll, root


# ---------------------------------------------------------------- instancia os assets
build_house("casa_charles", dict(
    w=7.0, d=6.5, ground_h=2.7, wall=M['reboco_creme'],
    upper=M['madeira_clara'], upper_h=2.55, gable=M['madeira_clara'],
    roof=M['telha_terracota'], roof_h=1.75, door_x=-1.9, door_glass=True,
    windows_front=[(0.35, 1.5, 1.3), (2.45, 1.2, 1.3)],
    windows_upper=[-2.35, 2.4], balcony=(-0.1, 3.6),
    tank=(4.35, 1.9, 3.05), tank_tower=True, lot_extra=3.6,
    fence_h=1.12, gate_w=1.3, grade_top=True, number='numero_59.png',
    ac=(3.62, -0.6, 2.15, math.pi / 2),
    bushes=[(-3.6, -3.9, 0.5), (3.4, -3.95, 0.44), (-0.6, -4.05, 0.38)],
))
build_house("casa_popular_a", dict(
    w=6.0, d=5.5, ground_h=2.8, wall=M['reboco_azul'],
    roof=M['telha_marrom'], roof_h=1.5, door_x=-1.55,
    windows_front=[(0.75, 1.45, 1.25), (2.25, 0.95, 1.25)], shutters=True,
    porch=(-0.35, 3.6), tank=(1.85, 1.65, 3.55), lot_extra=3.2,
    fence_h=1.05, gate_mat=M['ferro_verde'], number='numero_63.png',
    ac=(-2.35, -2.28, 2.35, 0),
    bushes=[(-3.5, -3.5, 0.46), (3.55, -3.45, 0.5)],
))
build_house("casa_popular_b", dict(
    w=5.4, d=7.0, ground_h=3.05, wall=M['reboco_verde'],
    roof=M['telha_terracota'], roof_h=1.65, ridge='y', door_x=1.15,
    windows_front=[(-1.35, 1.3, 1.3), (2.18, 0.78, 1.0)], bars=True,
    carport=-3.95, driveway=-3.95, tank=(3.65, 2.3, 2.95), tank_tower=True,
    tank_mat=M['caixa_agua_preta'], lot_extra=4.8,
    fence_h=1.68, gate_x=-3.95, gate_w=3.05, gate_solid=True,
    gate_mat=M['ferro_verde'], grade_top=True, number='numero_67.png',
    bushes=[(4.3, -4.15, 0.48), (-0.4, -4.2, 0.4)],
))
build_house("casa_popular_c", dict(
    w=7.6, d=5.0, ground_h=2.6, wall=M['reboco_amarelo'],
    roof=M['telha_cinza'], roof_h=1.35, door_x=-2.45, door_glass=True,
    windows_front=[(-0.45, 1.75, 1.25), (1.95, 1.4, 1.25)],
    annex=(4.9, 2.0, 2.25), annex_wall=M['reboco_rosa'],
    tank=(-2.6, 1.45, 3.18), lot_extra=4.6,
    fence_h=0.55, gate_mat=M['ferro_azul'], grade_top=True, number='numero_71.png',
    bushes=[(-4.9, -3.25, 0.5), (2.9, -3.3, 0.44), (5.5, -3.2, 0.4)],
))
build_commerce("comercio_padaria", 'placa_padaria.png', M['reboco_creme'],
               (196, 92, 40), 'toldo_vermelho.png', 'padaria')
build_commerce("comercio_mercadinho", 'placa_mercadinho.png', M['reboco_branco'],
               (52, 148, 76), 'toldo_verde.png', 'mercadinho')
build_commerce("comercio_farmacia", 'placa_farmacia.png', M['reboco_azul'],
               (36, 130, 110), 'toldo_azul.png', 'farmacia')
build_car("carro_hatch")
build_tree("arvore")
build_pole("poste")

# ---------------------------------------------------------------- export + stats
def asset_objects(name):
    coll, root = ASSETS[name]
    return [root] + list(root.children_recursive)


def count_tris(name):
    dg = bpy.context.evaluated_depsgraph_get()
    total = 0
    for obj in asset_objects(name):
        if obj.type != 'MESH':
            continue
        ev = obj.evaluated_get(dg)
        me = ev.to_mesh()
        total += sum(len(p.vertices) - 2 for p in me.polygons)
        ev.to_mesh_clear()
    return total


stats = {}
for name in ASSETS:
    bpy.ops.object.select_all(action='DESELECT')
    for obj in asset_objects(name):
        obj.select_set(True)
    bpy.context.view_layer.objects.active = ASSETS[name][1]
    glb = os.path.join(EXPORTS, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB',
                              use_selection=True, export_apply=True, export_yup=True)
    stats[name] = {"tris": count_tris(name),
                   "objetos": len([o for o in asset_objects(name) if o.type == 'MESH']),
                   "glb_bytes": os.path.getsize(glb)}
    print(f"EXPORT {name}: {stats[name]['tris']} tris, {stats[name]['glb_bytes']} bytes")

for name in ("casa_charles", "carro_hatch"):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in asset_objects(name):
        obj.select_set(True)
    bpy.context.view_layer.objects.active = ASSETS[name][1]
    fbx = os.path.join(EXPORTS, name + ".fbx")
    bpy.ops.export_scene.fbx(filepath=fbx, use_selection=True, apply_unit_scale=True,
                             axis_forward='-Z', axis_up='Y', bake_space_transform=True,
                             mesh_smooth_type='FACE', use_mesh_modifiers=True,
                             path_mode='COPY', embed_textures=True)
    stats[name]["fbx_bytes"] = os.path.getsize(fbx)
    print(f"EXPORT {name}.fbx: {stats[name]['fbx_bytes']} bytes")

with open(os.path.join(HERE, "stats.json"), "w") as f:
    json.dump(stats, f, indent=2)

# ---------------------------------------------------------------- rua de amostra
street = bpy.data.collections.new("_rua_amostra")
scene.collection.children.link(street)


def place(name, loc, rot_z=0.0):
    root = ASSETS[name][1]
    root.location = loc
    root.rotation_euler = (0, 0, rot_z)


def duplicate(name, loc, rot_z=0.0, tag="copia"):
    """Copia vinculada (mesma malha) so p/ compor a rua de amostra; nao exporta."""
    src_root = ASSETS[name][1]
    root = bpy.data.objects.new(f"{name}_{tag}", None)
    street.objects.link(root)
    root.location = loc
    root.rotation_euler = (0, 0, rot_z)
    for obj in src_root.children_recursive:
        if obj.type != 'MESH':
            continue
        cp = obj.copy()
        street.objects.link(cp)
        cp.parent = root
    return root


place("casa_charles", (-16.5, 8.6, 0))
place("casa_popular_a", (-6.2, 8.6, 0))
place("casa_popular_b", (3.6, 8.6, 0))
place("casa_popular_c", (14.8, 8.6, 0))
place("comercio_padaria", (-11.0, -9.8, 0), math.pi)
place("comercio_mercadinho", (0.0, -9.8, 0), math.pi)
place("comercio_farmacia", (11.0, -9.8, 0), math.pi)
place("carro_hatch", (-3.0, -0.55, 0.02), math.pi / 2)   # frente -Y -> +X
place("arvore", (-11.2, 3.05, 0))
place("poste", (-7.0, 3.15, 0))
duplicate("arvore", (8.6, 3.25, 0), 1.2, "copia1")
duplicate("arvore", (-19.0, -4.05, 0), 2.4, "copia2")
duplicate("arvore", (18.2, -4.05, 0), 0.7, "copia3")
duplicate("poste", (7.0, 3.15, 0), 0, "copia1")
duplicate("poste", (0.0, -4.35, 0), math.pi, "copia2")
duplicate("casa_popular_b", (-26.5, 8.6, 0), 0, "copia_rua")
duplicate("casa_popular_a", (24.6, 8.6, 0), 0, "copia_rua")
duplicate("comercio_mercadinho", (-21.5, -9.8, 0), math.pi, "copia_rua")
duplicate("comercio_padaria", (21.5, -9.8, 0), math.pi, "copia_rua")

box(street, None, "_rua_grama", (0, 0, -0.04), (58, 36, 0.06), M['grama'], bevel=0, tile=2.0)
box(street, None, "_rua_asfalto", (0, -1.3, 0.005), (58, 6.6, 0.05), M['asfalto'], bevel=0, tile=2.0)
for i in range(17):
    box(street, None, f"_rua_faixa{i}", (-24 + i * 3.0, -1.3, 0.035), (1.5, 0.16, 0.012),
        M['branco'], bevel=0)
for i in range(6):
    box(street, None, f"_rua_travessia{i}", (19.5, -3.9 + i * 1.05, 0.035), (2.6, 0.55, 0.012),
        M['branco'], bevel=0)

# luz do dia p/ renders de prova
world = bpy.data.worlds.new("Ceu")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes["Background"]
bg.inputs[0].default_value = srgb((148, 190, 224))
bg.inputs[1].default_value = 0.55
sun_data = bpy.data.lights.new("Sol", 'SUN')
sun_data.energy = 3.2
sun_data.angle = math.radians(2.0)
sun = bpy.data.objects.new("Sol", sun_data)
scene.collection.objects.link(sun)
sun.rotation_euler = Euler((math.radians(52), math.radians(8), math.radians(-38)))

bpy.ops.object.select_all(action='DESELECT')
try:
    bpy.ops.file.pack_all()
except Exception as e:
    print("pack_all falhou (segue sem empacotar):", e)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "environment.blend"))
print("OK environment.blend salvo; assets:", ", ".join(ASSETS))
