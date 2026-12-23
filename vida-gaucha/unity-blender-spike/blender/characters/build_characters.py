#!/usr/bin/env python3
"""Vida Gaúcha — construtor reproduzível de Charles e Rafaela (Blender 5.2 headless).

Deriva os dois personagens jogáveis da base fornecida pelo usuário
(../base-usuario/BASEmodel.blend, Blender 2.82, metade + Mirror X, A-pose),
limpa/renomeia o rig, modela rosto/cabelo/roupa/acessórios por código,
anima 5 actions a 24 fps e exporta GLB/FBX + .blend.

Uso:
  blender -b --python build_characters.py -- [charles|rafaela|all]
Saídas: ./charles.blend ./rafaela.blend ../exports/{charles,rafaela}.{glb,fbx}
Texturas: textures/make_textures.py (PIL, arte original fictícia).
Frente do personagem = -Y (como na base). Pés no chão, origem no chão, metros.
"""
import bpy, bmesh, json, math, os, sys
from mathutils import Vector, Matrix, Quaternion, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
BASE = os.path.join(HERE, "..", "base-usuario", "BASEmodel.blend")
EXPORTS = os.path.join(HERE, "..", "exports")
TEX = os.path.join(HERE, "textures")

RENAME = {
    "wiest": "Hips", "hip": "Spine", "chest": "Chest", "neck": "Neck", "head": "Head",
    "KTF": "Shoulder", "upperarm": "UpperArm", "lowerarm": "Forearm", "hand": "Hand",
    "upperleg": "Thigh", "lowerleg": "Shin", "foot": "Foot", "toose": "Toe",
    "upfinger": "Pinky1", "midfinger": "Pinky2", "lowerfinger": "Pinky3",
    "upfinger2": "Ring1", "midfinger2": "Ring2", "lowerfinger2": "Ring3",
    "upfinger3": "Middle1", "midfinger3": "Middle2", "lowerfinger3": "Middle3",
    "upfinger4": "Index1", "midfinger4": "Index2", "lowerfinger4": "Index3",
    "tooseup": "Thumb1", "toosemid": "Thumb2", "lowertoose": "Thumb3",
}

def rename_bone(name):
    if "." in name:
        base, side = name.rsplit(".", 1)
        if base in RENAME and side in ("L", "R"):
            return f"{RENAME[base]}.{side}"
    return RENAME.get(name, name)

def clamp(v, a=0.0, b=1.0):
    return max(a, min(b, v))

def gauss(x, mu, sigma):
    return math.exp(-0.5 * ((x - mu) / sigma) ** 2)

def smoothstep(a, b, x):
    t = clamp((x - a) / (b - a))
    return t * t * (3 - 2 * t)

# ---------------------------------------------------------------- materiais
def mat(name, color, rough=0.75, metallic=0.0, alpha=1.0, tex=None, sss=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metallic
    if alpha < 1.0:
        bsdf.inputs["Alpha"].default_value = alpha
        try:
            m.surface_render_method = 'DITHERED'
        except Exception:
            pass
    if sss > 0:
        try:
            bsdf.inputs["Subsurface Weight"].default_value = sss
            bsdf.inputs["Subsurface Radius"].default_value = (0.6, 0.25, 0.15)
        except Exception:
            pass
    if tex:
        img = bpy.data.images.load(os.path.join(TEX, tex))
        img.pack()
        node = m.node_tree.nodes.new("ShaderNodeTexImage")
        node.image = img
        node.interpolation = 'Linear'
        m.node_tree.links.new(node.outputs["Color"], bsdf.inputs["Base Color"])
    return m

def make_materials(cfg):
    skin = cfg["skin"]
    return {
        "skin":   mat("Pele", skin, 0.62, sss=0.25),
        "skin_d": mat("PeleSombra", tuple(c * 0.88 for c in skin), 0.65, sss=0.2),
        "shirt":  mat("Camiseta", (0.03, 0.03, 0.035), 0.92, tex=cfg["shirt_tex"]),
        "pants":  mat("Calca", cfg["pants"], 0.95),
        "shoe":   mat("Tenis", (0.025, 0.025, 0.03), 0.7),
        "sole":   mat("Sola", (0.75, 0.74, 0.72), 0.85),
        "accent": mat("DetalheTenis", cfg["accent"], 0.6),
        "hair":   mat("Cabelo", cfg["hair"], 0.55),
        "eye_w":  mat("OlhoBranco", (0.92, 0.90, 0.87), 0.25),
        "iris":   mat("Iris", cfg["iris"], 0.2),
        "pupil":  mat("Pupila", (0.01, 0.01, 0.01), 0.15),
        "lips":   mat("Labios", cfg["lips"], 0.45),
        "mouth":  mat("Boca", (0.16, 0.05, 0.05), 0.6),
        "metal":  mat("Metal", (0.34, 0.36, 0.40), 0.35, metallic=0.9),
        "belt":   mat("Cinto", (0.05, 0.035, 0.03), 0.8),
        "blush":  mat("Blush", (0.80, 0.42, 0.42), 0.9, alpha=0.15),
        "liner":  mat("Delineado", (0.015, 0.012, 0.02), 0.5),
    }

# ---------------------------------------------------------------- primitivas skinned
ARM = None  # armature do personagem em construção

def finish_obj(obj, material, weights):
    """weights: dict bone->w  ou  callable(Vector)->dict. Bake transform, skin, smooth."""
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me = obj.data
    if material:
        me.materials.append(material)
    groups = {}
    for v in me.vertices:
        w = weights(v.co) if callable(weights) else weights
        for bone, val in w.items():
            if val <= 0.001:
                continue
            if bone not in groups:
                groups[bone] = obj.vertex_groups.new(name=bone)
            groups[bone].add([v.index], val, 'REPLACE')
    mod = obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = ARM
    obj.parent = ARM
    try:
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(42))
    except Exception:
        bpy.ops.object.shade_smooth()
    obj.select_set(False)
    return obj

def ellipsoid(name, center, radii, material, weights, rot=(0, 0, 0), seg=12, rings=8):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, location=center)
    o = bpy.context.active_object
    o.name = name
    o.scale = radii
    o.rotation_euler = rot
    return finish_obj(o, material, weights)

def beveled_box(name, center, dims, material, weights, rot=(0, 0, 0), bevel=0.006):
    bpy.ops.mesh.primitive_cube_add(location=center)
    o = bpy.context.active_object
    o.name = name
    o.dimensions = dims
    o.rotation_euler = rot
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    mod = o.modifiers.new("Bevel", 'BEVEL')
    mod.width = min(bevel, min(dims) * 0.42)
    mod.segments = 2
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return finish_obj(o, material, weights)

def torus(name, center, major, minor, material, weights, rot=(0, 0, 0), scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_torus_add(major_segments=22, minor_segments=7,
                                     major_radius=major, minor_radius=minor, location=center)
    o = bpy.context.active_object
    o.name = name
    o.rotation_euler = rot
    o.scale = scale
    return finish_obj(o, material, weights)

def tube(name, points, radius, material, weights, taper=1.0):
    """Curva com bevel convertida em malha (correntes, mechas)."""
    cu = bpy.data.curves.new(name, 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = radius
    cu.bevel_resolution = 2
    cu.resolution_u = 5
    sp = cu.splines.new('BEZIER')
    sp.bezier_points.add(len(points) - 1)
    for bp, p in zip(sp.bezier_points, points):
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = 'AUTO'
        bp.radius = 1.0
    if taper != 1.0:
        n = len(sp.bezier_points)
        for i, bp in enumerate(sp.bezier_points):
            bp.radius = 1.0 + (taper - 1.0) * (i / max(1, n - 1))
    o = bpy.data.objects.new(name, cu)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.convert(target='MESH')
    o = bpy.context.active_object
    o.name = name
    return finish_obj(o, material, weights)

def mesh_from_data(name, verts, faces, material, weights, solidify=0.0):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.update()
    # UV planar simples (materiais sólidos não dependem dela)
    uv = me.uv_layers.new(name="UVMap")
    for loop in me.loops:
        co = me.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = (co.x * 2 + 0.5, co.z * 0.5)
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    if solidify > 0:
        mod = o.modifiers.new("Solidify", 'SOLIDIFY')
        mod.thickness = solidify
        mod.offset = 0.0
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return finish_obj(o, material, weights)

# ---------------------------------------------------------------- base
def load_base(height):
    """Abre a base do usuário, aplica mirror, limpa e reescala p/ metros."""
    global ARM
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(BASE))
    for o in list(bpy.data.objects):
        if o.type in ('CAMERA', 'LIGHT'):
            bpy.data.objects.remove(o, do_unlink=True)
    body = bpy.data.objects["Cube"]
    arm = bpy.data.objects["Armature"]
    ARM = arm
    # remove constraints (IK + copy-rotation dos dedos) e bones IK
    for pb in arm.pose.bones:
        for c in list(pb.constraints):
            pb.constraints.remove(c)
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    # modificadores: fica Mirror + 1 Armature; os 3 mortos (object=None) saem
    for m in list(body.modifiers):
        if m.type == 'ARMATURE' and m.object is None:
            body.modifiers.remove(m)
    bpy.context.view_layer.objects.active = body
    body.select_set(True)
    bpy.ops.object.modifier_apply(modifier="Mirror")
    body.select_set(False)
    # desparenta mantendo transform; depois assa mundo*escala nos dados
    mw_body, mw_arm = body.matrix_world.copy(), arm.matrix_world.copy()
    body.parent = None
    body.matrix_world = mw_body
    # altura atual avaliada
    zs = [(mw_body @ v.co).z for v in body.data.vertices]
    s = height / (max(zs) - min(zs))
    zmin = min(zs)
    S = Matrix.Diagonal((s, s, s, 1.0)) @ Matrix.Translation((0, 0, -zmin))
    body.data.transform(S @ mw_body)
    body.matrix_world = Matrix.Identity(4)
    # armature: transforma bones em edit mode
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    for eb in arm.data.edit_bones:
        if eb.name.startswith("hellikk"):
            arm.data.edit_bones.remove(eb)
    M = S @ mw_arm
    # snapshot + desconecta: atribuir tail arrasta a cabeça de filhos conectados,
    # o que transformaria os filhos duas vezes
    snap = {eb.name: (M @ eb.head, M @ eb.tail, eb.use_connect)
            for eb in arm.data.edit_bones}
    for eb in arm.data.edit_bones:
        eb.use_connect = False
    for eb in arm.data.edit_bones:
        eb.head, eb.tail = snap[eb.name][0], snap[eb.name][1]
    for eb in arm.data.edit_bones:
        eb.use_connect = snap[eb.name][2]
    bpy.ops.object.mode_set(mode='OBJECT')
    arm.matrix_world = Matrix.Identity(4)
    arm.select_set(False)
    # renomeia bones e grupos; remove órfãos (Bone*, hellikk*)
    for b in arm.data.bones:
        b.name = rename_bone(b.name)
    bone_names = {b.name for b in arm.data.bones}
    for g in list(body.vertex_groups):
        g.name = rename_bone(g.name)
    for g in list(body.vertex_groups):
        if g.name not in bone_names:
            body.vertex_groups.remove(g)
    # pesos: no máximo 4 influências, normalizados
    gname = {g.index: g.name for g in body.vertex_groups}
    for v in body.data.vertices:
        ws = sorted(((g.weight, g.group) for g in v.groups), reverse=True)[:4]
        total = sum(w for w, _ in ws) or 1.0
        for g in list(v.groups):
            body.vertex_groups[g.group].remove([v.index])
        for w, gi in ws:
            body.vertex_groups[gi].add([v.index], w / total, 'REPLACE')
    body.name = "Corpo"
    arm.name = "Rig"
    mod = [m for m in body.modifiers if m.type == 'ARMATURE'][0]
    mod.object = arm
    body.parent = arm
    return body, arm

def dominant(body, v):
    if not v.groups:
        return None
    g = max(v.groups, key=lambda g: g.weight)
    return body.vertex_groups[g.group].name

def weight_map(body):
    """nome do grupo -> peso, por vértice (lista de dicts)."""
    names = {g.index: g.name for g in body.vertex_groups}
    return [{names[g.group]: g.weight for g in v.groups} for v in body.data.vertices]

# ---------------------------------------------------------------- deformação do corpo
def deform_body(body, cfg):
    H = cfg["height"]
    wmap = weight_map(body)
    fem = cfg["female"]
    for v, w in zip(body.data.vertices, wmap):
        co = v.co
        t = co.z / H
        dom = max(w, key=w.get) if w else ""
        # --- cabeça um pouco menor (proporção ~7,5 cabeças) e rosto
        if w.get("Head", 0) > 0.35:
            pivot = Vector((0, 0.005, 0.862 * H))
            k = 0.94 if not fem else 0.925
            co[:] = pivot + (co - pivot) * k
            # mandíbula: Charles fina/angular; Rafaela suave
            jaw = smoothstep(0.925 * H, 0.865 * H, co.z)  # 1 embaixo
            co.x *= 1.0 - (0.13 if not fem else 0.16) * jaw
            if co.y < -0.02:  # queixo levemente projetado (Charles)
                co.y -= (0.006 if not fem else 0.0) * jaw
        # --- pinch do pescoço: expande o anel estrangulado
        neck_w = w.get("Neck", 0) + 0.5 * w.get("Head", 0)
        if neck_w > 0.15 and 0.80 * H < co.z < 0.885 * H:
            g = gauss(co.z, 0.845 * H, 0.022 * H) * clamp(neck_w)
            c = Vector((0, 0.012, co.z))
            co.x = c.x + (co.x - c.x) * (1 + 0.38 * g)
            co.y = c.y + (co.y - c.y) * (1 + 0.30 * g)
        # --- tronco/pernas por sexo
        torso_w = sum(w.get(b, 0) for b in ("Hips", "Spine", "Chest", "Shoulder.L", "Shoulder.R"))
        if torso_w > 0.3:
            if fem:
                fx = 1.0
                fx += 0.16 * gauss(t, 0.535, 0.045)   # quadril
                fx -= 0.15 * gauss(t, 0.635, 0.040)   # cintura
                fx += 0.05 * gauss(t, 0.735, 0.045)   # busto (largura)
                fx -= 0.07 * gauss(t, 0.815, 0.035)   # ombros mais estreitos
                co.x *= 1.0 + (fx - 1.0) * torso_w
                # busto: projeta a frente em dois montes suaves
                if co.y < -0.015:
                    bust = gauss(t, 0.725, 0.038) * gauss(abs(co.x), 0.068, 0.055)
                    co.y -= 0.030 * bust * torso_w
                    co.z -= 0.006 * bust
                # glúteo
                if co.y > 0.02:
                    co.y += 0.016 * gauss(t, 0.535, 0.04) * torso_w
            else:
                fx = 1.0 - 0.07 * gauss(t, 0.63, 0.09) + 0.03 * gauss(t, 0.78, 0.05)
                co.x *= 1.0 + (fx - 1.0) * torso_w  # magro, ombro presente
                co.y *= 1.0 - 0.05 * torso_w * gauss(t, 0.66, 0.12)
        leg_w = sum(w.get(b, 0) for b in
                    ("Thigh.L", "Thigh.R", "Shin.L", "Shin.R"))
        if leg_w > 0.3:
            side = 1 if co.x >= 0 else -1
            cx = side * 0.058 * H
            if fem:  # coxa mais cheia, tornozelo fino
                k = 1.0 + 0.13 * gauss(t, 0.40, 0.09) - 0.10 * gauss(t, 0.10, 0.05)
            else:
                k = 1.0 - 0.06 * gauss(t, 0.35, 0.16)
            co.x = cx + (co.x - cx) * (1.0 + (k - 1.0) * leg_w)
        arm_w = sum(w.get(b, 0) for b in
                    ("UpperArm.L", "UpperArm.R", "Forearm.L", "Forearm.R"))
        if arm_w > 0.3 and fem:
            side = 1 if co.x >= 0 else -1
            # afina o braço em direção ao seu eixo (aprox. pelo ombro)
            sh = Vector((side * 0.115 * H, 0.01, 0.80 * H))
            d = co - sh
            co[:] = sh + d * (1.0 - 0.10 * arm_w) + Vector((0, 0, d.length * 0.10 * arm_w * 0.9))
    body.data.update()

def clothing_inflate(body, cfg):
    """Roupa como volume sobre o corpo contínuo (offset por normal com falloff)."""
    H = cfg["height"]
    wmap = weight_map(body)
    body.data.calc_loop_triangles()
    normals = [v.normal.copy() for v in body.data.vertices]
    waist = cfg["waist_t"] * H
    for v, w, n in zip(body.data.vertices, wmap, normals):
        co = v.co
        t = co.z / H
        off = 0.0
        torso_w = sum(w.get(b, 0) for b in ("Hips", "Spine", "Chest", "Shoulder.L", "Shoulder.R"))
        # camiseta: tronco entre barra e gola
        hem = cfg["hem_t"]
        neckline = cfg["neckline_front_t"] if co.y < 0 else cfg["neckline_back_t"]
        shirt = torso_w * smoothstep(hem - 0.012, hem + 0.02, t) * \
            (1 - smoothstep(neckline - 0.015, neckline + 0.02, t))
        # manga: parte proximal do braço
        sleeve = 0.0
        for side in ("L", "R"):
            uw = w.get(f"UpperArm.{side}", 0)
            if uw > 0.05:
                bone = ARM.data.bones[f"UpperArm.{side}"]
                a, b = bone.head_local, bone.tail_local
                along = clamp((co - a).dot(b - a) / (b - a).length_squared)
                sleeve = max(sleeve, uw * (1 - smoothstep(cfg["sleeve_t"] - 0.08,
                                                          cfg["sleeve_t"] + 0.05, along)))
        off = max(off, 0.011 * max(shirt, sleeve))
        # calça: quadril + pernas até o tornozelo
        leg_w = sum(w.get(b, 0) for b in ("Hips", "Thigh.L", "Thigh.R", "Shin.L", "Shin.R"))
        pants = leg_w * smoothstep(0.055, 0.085, t) * (1 - smoothstep(cfg["waist_t"] - 0.005,
                                                                       cfg["waist_t"] + 0.025, t))
        # não inflar o cavalo por dentro
        if abs(co.x) < 0.02 and t < 0.52:
            pants *= 0.35
        off = max(off, cfg["pants_bulk"] * pants)
        # tênis: pé inteiro, sola achatada depois
        foot_w = sum(w.get(b, 0) for b in ("Foot.L", "Foot.R", "Toe.L", "Toe.R"))
        off = max(off, 0.015 * foot_w)
        if off > 0:
            co[:] = co + n * off
        if foot_w > 0.4 and co.z < 0.018:
            co.z = max(co.z, 0.0015)
    body.data.update()

def assign_materials(body, cfg, mats):
    H = cfg["height"]
    wmap = weight_map(body)
    order = ["skin", "shirt", "pants", "shoe", "sole", "accent"]
    for key in order:
        body.data.materials.append(mats[key])
    idx = {k: i for i, k in enumerate(order)}
    uv = body.data.uv_layers.active
    for poly in body.data.polygons:
        vs = [body.data.vertices[i] for i in poly.vertices]
        c = sum((v.co for v in vs), Vector()) / len(vs)
        t = c.z / H
        w = {}
        for i in poly.vertices:
            for k, val in wmap[i].items():
                w[k] = w.get(k, 0) + val / len(vs)
        foot_w = sum(w.get(b, 0) for b in ("Foot.L", "Foot.R", "Toe.L", "Toe.R"))
        leg_w = sum(w.get(b, 0) for b in ("Hips", "Thigh.L", "Thigh.R", "Shin.L", "Shin.R"))
        torso_w = sum(w.get(b, 0) for b in ("Hips", "Spine", "Chest", "Shoulder.L", "Shoulder.R"))
        sleeve_w = 0.0
        for side in ("L", "R"):
            uw = w.get(f"UpperArm.{side}", 0)
            if uw > 0.05:
                bone = ARM.data.bones[f"UpperArm.{side}"]
                a, b = bone.head_local, bone.tail_local
                along = clamp((c - a).dot(b - a) / (b - a).length_squared)
                if along < cfg["sleeve_t"]:
                    sleeve_w = max(sleeve_w, uw)
        neckline = cfg["neckline_front_t"] if c.y < 0 else cfg["neckline_back_t"]
        if foot_w > 0.45:
            if poly.normal.z < -0.45 or c.z < 0.016:
                key = "sole"
            elif c.y < -0.132 * H / 1.78 and c.z < 0.030:  # biqueira
                key = "accent"
            else:
                key = "shoe"
        elif leg_w > 0.45 and 0.062 < t < cfg["waist_t"] + 0.004:
            key = "pants"
        elif (torso_w > 0.32 and cfg["hem_t"] - 0.004 < t < neckline) or (sleeve_w > 0.32 and abs(c.x) > 0.085):
            key = "shirt"
        else:
            key = "skin"
        poly.material_index = idx[key]
        poly.use_smooth = True
        # UV da camiseta: projeção frontal; costas/laterais caem no preto da textura
        if key == "shirt" and uv:
            for li in poly.loop_indices:
                co = body.data.vertices[body.data.loops[li].vertex_index].co
                if poly.normal.y < -0.25:  # frente: arte
                    u = 0.5 + co.x / (0.335 * H / 1.78)
                    v = 0.06 + 0.86 * (co.z / H - cfg["hem_t"]) / (cfg["neckline_front_t"] - cfg["hem_t"])
                    uv.data[li].uv = (clamp(u, 0.02, 0.98), clamp(v, 0.02, 0.98))
                else:  # resto: canto preto da textura
                    uv.data[li].uv = (0.03, 0.03)
    try:
        bpy.context.view_layer.objects.active = body
        body.select_set(True)
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(50))
        body.select_set(False)
    except Exception:
        pass

# ---------------------------------------------------------------- rosto / cabelo / acessórios
def ray_y(x, z, sign=-1):
    """y da superfície do corpo num raio horizontal (frente sign=-1)."""
    dg = bpy.context.evaluated_depsgraph_get()
    hit, loc, *_ = bpy.context.scene.ray_cast(dg, Vector((x, sign * 1.5, z)),
                                              Vector((0, -sign, 0)))
    return loc.y if hit else sign * 0.09

def ray_x(y, z, sign=1):
    dg = bpy.context.evaluated_depsgraph_get()
    hit, loc, *_ = bpy.context.scene.ray_cast(dg, Vector((sign * 1.5, y, z)),
                                              Vector((-sign, 0, 0)))
    return loc.x if hit else sign * 0.15

def head_landmarks(body, cfg):
    H = cfg["height"]
    wmap = weight_map(body)
    head = [v.co for v, w in zip(body.data.vertices, wmap) if w.get("Head", 0) > 0.6]
    chin = min(c.z for c in head)
    top = max(c.z for c in head)
    hh = top - chin
    hw = max(abs(c.x) for c in head)
    lm = {
        "chin": chin, "top": top, "hh": hh, "hw": hw,
        "eye_z": chin + 0.545 * hh, "brow_z": chin + 0.635 * hh,
        "nose_z": chin + 0.40 * hh, "mouth_z": chin + 0.245 * hh,
        "ear_z": chin + 0.50 * hh, "eye_x": 0.185 * H * (0.94 if cfg["female"] else 1.0) * 0.185 / 0.185,
    }
    lm["eye_x"] = hw * 0.42
    return lm

def build_face(cfg, mats, lm):
    H = cfg["height"]; fem = cfg["female"]
    head_w = {"Head": 1.0}
    eye_z, eye_x = lm["eye_z"], lm["eye_x"]
    for side in (-1, 1):
        x = side * eye_x
        fy = ray_y(x, eye_z)
        # globo ocular + íris + pupila + brilho + pálpebra superior
        ellipsoid(f"Olho{'L' if side>0 else 'R'}", (x, fy + 0.0075, eye_z),
                  (0.0165, 0.012, 0.0135), mats["eye_w"], head_w)
        ellipsoid(f"Iris{'L' if side>0 else 'R'}", (x, fy - 0.0035, eye_z),
                  (0.0082, 0.0045, 0.0082), mats["iris"], head_w, seg=18, rings=12)
        ellipsoid(f"Pupila{'L' if side>0 else 'R'}", (x, fy - 0.0068, eye_z),
                  (0.0038, 0.0025, 0.0038), mats["pupil"], head_w, seg=14, rings=10)
        ellipsoid(f"Brilho{'L' if side>0 else 'R'}", (x - 0.003, fy - 0.0085, eye_z + 0.004),
                  (0.0018, 0.0012, 0.0018), mats["eye_w"], head_w, seg=10, rings=8)
        ellipsoid(f"Palpebra{'L' if side>0 else 'R'}", (x, fy + 0.004, eye_z + 0.0105),
                  (0.0175, 0.010, 0.009), mats["skin"], head_w)
        if fem:  # delineado: anel fino ao redor do olho
            torus(f"Delineado{'L' if side>0 else 'R'}", (x, fy - 0.001, eye_z + 0.001),
                  0.0165, 0.0015, mats["liner"], head_w,
                  rot=(math.radians(90), 0, 0), scale=(1.12, 1, 0.68))
        # sobrancelha
        by = ray_y(x, lm["brow_z"])
        tilt = math.radians(-9 if not fem else -13) * side
        beveled_box(f"Sobrancelha{'L' if side>0 else 'R'}",
                    (x + side * 0.004, by - 0.001, lm["brow_z"]),
                    (0.040, 0.009, 0.0065 if not fem else 0.0048),
                    mats["hair"], head_w, rot=(0, 0, tilt), bevel=0.003)
        # orelha
        ellipsoid(f"Orelha{'L' if side>0 else 'R'}",
                  (side * (lm["hw"] - 0.004), 0.004, lm["ear_z"]),
                  (0.009, 0.020, 0.031), mats["skin"], head_w)
        if fem:  # blush sutil
            cy = ray_y(side * lm["hw"] * 0.62, lm["mouth_z"] + 0.035)
            ellipsoid(f"Blush{'L' if side>0 else 'R'}",
                      (side * lm["hw"] * 0.62, cy + 0.004, lm["mouth_z"] + 0.035),
                      (0.018, 0.005, 0.011), mats["blush"], head_w)
    # nariz modelado: dorso + ponta + sombra das narinas
    ny = ray_y(0, lm["nose_z"] + 0.02)
    ellipsoid("NarizDorso", (0, ny + 0.013, lm["nose_z"] + 0.018),
              (0.0115, 0.014, 0.024), mats["skin"], head_w, rot=(math.radians(14), 0, 0))
    ellipsoid("NarizPonta", (0, ny - 0.001, lm["nose_z"] - 0.006),
              (0.0125, 0.0095, 0.0095), mats["skin"], head_w)
    beveled_box("Narinas", (0, ny + 0.002, lm["nose_z"] - 0.020),
                (0.024, 0.010, 0.005), mats["skin_d"], head_w, bevel=0.002)
    # boca: lábios + linha
    my = ray_y(0, lm["mouth_z"])
    torus("Labios", (0, my + 0.007, lm["mouth_z"]), 0.0145 if fem else 0.0165,
          0.0036 if fem else 0.0028, mats["lips"], head_w,
          rot=(math.radians(90), 0, 0), scale=(1.35 if fem else 1.22, 1, 0.62))
    beveled_box("LinhaBoca", (0, my - 0.002, lm["mouth_z"]),
                (0.040, 0.005, 0.0032), mats["mouth"], head_w, bevel=0.0015)
    if not fem:
        # cavanhaque: massa ao redor de boca/queixo + bigode + costeletas
        cy = ray_y(0, lm["chin"] + 0.030)
        torus("CavanhaqueAnel", (0, my + 0.017, lm["mouth_z"] - 0.012), 0.020, 0.006,
              mats["hair"], head_w, rot=(math.radians(90), 0, 0), scale=(1.12, 1, 1.35))
        ellipsoid("Cavanhaque", (0, cy + 0.016, lm["chin"] + 0.038),
                  (0.027, 0.014, 0.030), mats["hair"], head_w)
        ellipsoid("Bigode", (0, my + 0.006, lm["mouth_z"] + 0.016),
                  (0.027, 0.009, 0.006), mats["hair"], head_w)
        for side in (-1, 1):
            beveled_box(f"Costeleta{'L' if side>0 else 'R'}",
                        (side * (lm["hw"] - 0.010), -0.018, lm["ear_z"] - 0.035),
                        (0.006, 0.016, 0.034), mats["hair"], head_w, bevel=0.004)
        # brinco argola (orelha esquerda do personagem, +X)
        torus("BrincoArgola", (lm["hw"] + 0.002, 0.004, lm["ear_z"] - 0.036),
              0.0115, 0.0022, mats["metal"], head_w, rot=(0, math.radians(90), 0))

def hair_cap(cfg, mats, lm, name="Cabelo"):
    """Calota de cabelo a partir de esfera recortada pela linha do cabelo."""
    fem = cfg["female"]
    grow = 0.020 if fem else 0.011
    center = Vector((0, 0.012, lm["eye_z"] + 0.030))
    radii = Vector((lm["hw"] + grow, lm["hw"] * 1.14 + grow, lm["hh"] * 0.52 + grow * 0.6))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40 if not fem else 34,
                                         ring_count=24 if not fem else 20, location=center)
    o = bpy.context.active_object
    o.name = name
    o.scale = radii
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    me = o.data
    # jitter determinístico p/ quebrar o capacete
    for i, v in enumerate(me.vertices):
        n = v.co.normalized()
        v.co += n * 0.0022 * math.sin(i * 12.9898) * (1.6 if fem else 1.0)
    bm = bmesh.new()
    bm.from_mesh(me)
    kill = []
    for f in bm.faces:
        c = f.calc_center_median()
        d = Vector((c.x / radii.x, c.y / radii.y, c.z / radii.z)).normalized()
        # linha do cabelo: frente alta, laterais acima da orelha, nuca baixa
        thr = 0.10 - 0.42 * d.y
        if fem:
            thr = -0.06 - 0.44 * d.y - 0.20 * abs(d.x)  # laterais descem mais
        thr += 0.070 * math.sin(math.atan2(d.x, -d.y) * 3.0 + 0.6)  # ondulação natural
        if d.z < thr:
            kill.append(f)
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    # remove vértices soltos
    loose = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose, context='VERTS')
    bm.to_mesh(me)
    bm.free()
    mod = o.modifiers.new("Solidify", 'SOLIDIFY')
    mod.thickness = 0.009 if fem else 0.007
    mod.offset = 0.0
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return finish_obj(o, mats["hair"], {"Head": 1.0})

def rafaela_long_hair(cfg, mats, lm):
    """Massa longa nas costas (loft) + mechas frontais; pesos Head->Hair."""
    H = cfg["height"]
    rings = 12
    arc = 15
    verts, faces = [], []
    z_top, z_bot = lm["top"] - 0.06, 0.545 * H
    for i in range(rings):
        t = i / (rings - 1)
        z = z_top + (z_bot - z_top) * (t ** 1.08)
        wdt = (0.105 + 0.035 * math.sin(t * math.pi * 0.85)) * (1 - 0.18 * t)
        cy = 0.030 + 0.055 * t          # afasta das costas ao descer
        dep = 0.085 - 0.028 * t
        for j in range(arc):
            phi = -1.25 + 2.5 * j / (arc - 1)   # arco atrás da cabeça/tronco
            x = wdt * math.sin(phi)
            y = cy + dep * math.cos(phi)
            zz = z + (0.018 * math.sin(phi * 4.0) if i == rings - 1 else 0.0)  # pontas onduladas
            zz += 0.006 * math.sin(phi * 6.0 + t * 9.0) * t  # ondulação das mechas
            verts.append((x, y, zz))
    for i in range(rings - 1):
        for j in range(arc - 1):
            a = i * arc + j
            faces.append((a, a + 1, a + arc + 1, a + arc))
    def weights(co):
        k = clamp((co.z - 0.60 * H) / (0.34 * H))
        return {"Head": k, "Hair": 1.0 - k}
    mesh_from_data("CabeloLongoCostas", verts, faces, mats["hair"], weights, solidify=0.013)
    # mechas frontais ao lado do rosto até o peito
    for side in (-1, 1):
        x0 = side * (lm["hw"] + 0.012)
        pts = [(x0, -0.020, lm["eye_z"] + 0.060),
               (side * (lm["hw"] + 0.030), -0.036, lm["chin"] + 0.02),
               (side * 0.118, -0.062, 0.745 * H),
               (side * 0.104, -0.078, 0.655 * H),
               (side * 0.110, -0.072, 0.585 * H)]
        def w_front(co, H=H):
            k = clamp((co.z - 0.66 * H) / (0.30 * H))
            return {"Head": k, "Chest": 1.0 - k}
        tube(f"MechaFrontal{'L' if side>0 else 'R'}", pts, 0.027, mats["hair"],
             w_front, taper=0.5)

def build_accessories(cfg, mats, lm):
    H = cfg["height"]; fem = cfg["female"]
    waist_z = cfg["waist_t"] * H
    # cinto + fivela
    rx = abs(ray_x(0.0, waist_z - 0.01, 1)) + 0.004
    ry = abs(ray_y(0.0, waist_z - 0.01)) + 0.004
    torus("Cinto", (0, 0.004, waist_z - 0.012), 1.0, 0.085, mats["belt"],
          {"Hips": 1.0}, scale=(rx, ry, 0.20))
    beveled_box("Fivela", (0, -ry - 0.004, waist_z - 0.012), (0.045, 0.012, 0.034),
                mats["metal"], {"Hips": 1.0}, bevel=0.004)
    if not fem:
        # bolsos cargo nas coxas + aba
        for side in (-1, 1):
            sname = 'L' if side > 0 else 'R'
            z = 0.432 * H
            xo = abs(ray_x(0.0, z, side))
            beveled_box(f"BolsoCargo{sname}", (side * (xo + 0.010), 0.0, z),
                        (0.036, 0.120, 0.145), mats["pants"], {f"Thigh.{sname}": 1.0},
                        bevel=0.010)
            beveled_box(f"AbaBolso{sname}", (side * (xo + 0.014), 0.0, z + 0.062),
                        (0.038, 0.122, 0.038), mats["pants"], {f"Thigh.{sname}": 1.0},
                        bevel=0.008)
            beveled_box(f"BotaoBolso{sname}", (side * (xo + 0.034), 0.0, z + 0.058),
                        (0.008, 0.016, 0.016), mats["metal"], {f"Thigh.{sname}": 1.0},
                        bevel=0.003)
        # corrente de carteira: cinto frente -> bolso traseiro, com barriga
        pts = [(-rx * 0.82, -ry * 0.72, waist_z - 0.02),
               (-rx - 0.045, -0.045, waist_z - 0.17),
               (-rx - 0.038, 0.045, waist_z - 0.185),
               (-rx * 0.72, ry * 0.80, waist_z - 0.05)]
        def w_chain(co):
            k = clamp((waist_z - co.z) / 0.20)
            return {"Hips": 1 - 0.55 * k, "Thigh.R": 0.55 * k}
        tube("CorrenteCarteira", pts, 0.0038, mats["metal"], w_chain)
        # pingente: cordão em V + medalha
        neck_z = 0.845 * H
        pts = [(0, 0.075, neck_z + 0.01), (-0.062, 0.030, neck_z - 0.015),
               (-0.058, -0.062, neck_z - 0.075), (0, -0.098, neck_z - 0.105),
               (0.058, -0.062, neck_z - 0.075), (0.062, 0.030, neck_z - 0.015),
               (0, 0.075, neck_z + 0.01)]
        tube("CordaoPingente", pts, 0.0022, mats["metal"],
             lambda co: {"Chest": 0.75, "Neck": 0.25})
        bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.013, depth=0.004,
                                            location=(0, -0.100, neck_z - 0.128))
        medal = bpy.context.active_object
        medal.name = "Pingente"
        medal.rotation_euler = (math.radians(78), 0, 0)
        finish_obj(medal, mats["metal"], {"Chest": 1.0})
        ellipsoid("PingentePedra", (0, -0.104, neck_z - 0.128), (0.007, 0.003, 0.007),
                  mats["accent"], {"Chest": 1.0}, seg=14, rings=10)
    else:
        # pulseira + brinco pequeno + colar fino
        wrist = ARM.data.bones["Forearm.L"].tail_local
        torus("Pulseira", tuple(wrist + Vector((0.012, 0, -0.012))), 0.030, 0.004,
              mats["metal"], {"Forearm.L": 1.0},
              rot=(math.radians(18), math.radians(52), 0))
        for side in (-1, 1):
            ellipsoid(f"Brinco{'L' if side>0 else 'R'}",
                      (side * (lm["hw"] + 0.001), 0.004, lm["ear_z"] - 0.034),
                      (0.004, 0.004, 0.006), mats["metal"], {"Head": 1.0}, seg=12, rings=8)
        neck_z = 0.845 * H
        pts = [(0, 0.068, neck_z + 0.008), (-0.052, 0.022, neck_z - 0.012),
               (-0.046, -0.052, neck_z - 0.058), (0, -0.082, neck_z - 0.095),
               (0.046, -0.052, neck_z - 0.058), (0.052, 0.022, neck_z - 0.012),
               (0, 0.068, neck_z + 0.008)]
        tube("Colar", pts, 0.0022, mats["metal"], lambda co: {"Chest": 0.8, "Neck": 0.2})
        ellipsoid("ColarLua", (0, -0.086, neck_z - 0.112), (0.009, 0.003, 0.011),
                  mats["metal"], {"Chest": 1.0}, seg=16, rings=12)
    # cadarços
    for side in (-1, 1):
        sname = 'L' if side > 0 else 'R'
        fx = ARM.data.bones[f"Foot.{sname}"].head_local.x
        for i in range(3):
            beveled_box(f"Cadarco{sname}{i}", (fx, -0.052 - i * 0.026, 0.082 - i * 0.013),
                        (0.040, 0.011, 0.006), mats["sole"], {f"Foot.{sname}": 1.0},
                        rot=(math.radians(-24), 0, 0), bevel=0.003)

def add_hair_bone(cfg):
    H = cfg["height"]
    bpy.context.view_layer.objects.active = ARM
    ARM.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = ARM.data.edit_bones.new("Hair")
    eb.head = (0, 0.085, 0.905 * H)
    eb.tail = (0, 0.135, 0.62 * H)
    eb.parent = ARM.data.edit_bones["Head"]
    eb.use_deform = True
    bpy.ops.object.mode_set(mode='OBJECT')
    ARM.select_set(False)
    ARM.pose.bones["Hair"].rotation_mode = 'QUATERNION'

# ---------------------------------------------------------------- animação
# Convenções (frente = -Y): swing>0 = membro p/ frente; flexão de joelho/cotovelo >0;
# lean>0 = tronco p/ frente. Rotações de tronco/cabeça/quadril em graus no espaço
# do armature, convertidas p/ o espaço local de cada bone.
REST = {}

def cache_rest():
    REST.clear()
    for b in ARM.data.bones:
        REST[b.name] = (b.matrix_local.to_3x3().normalized(),
                        (b.tail_local - b.head_local).normalized())

def _parent_delta(name):
    """Rotação mundial acumulada dos ancestrais (q local próprio ainda identidade)."""
    bpy.context.view_layer.update()
    pb = ARM.pose.bones[name]
    R = REST[name][0]
    return pb.matrix.to_3x3().normalized() @ R.inverted()

def _set_q_world_equiv(name, q_we):
    R = REST[name][0]
    ARM.pose.bones[name].rotation_quaternion = \
        R.inverted().to_quaternion() @ q_we @ R.to_quaternion()

def set_bone_rot(name, q_world):
    """q_world: rotação no espaço do armature aplicada sobre a pose de descanso,
    já compensando o que os ancestrais giraram."""
    Dp = _parent_delta(name)
    _set_q_world_equiv(name, Dp.inverted().to_quaternion() @ q_world)

def rot_euler(rx=0, ry=0, rz=0):
    return Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ').to_quaternion()

def aim_bone(name, direction):
    """Gira o bone (arco mais curto) p/ apontar na direção dada (armature space),
    compensando a rotação dos ancestrais já posados."""
    rest_dir = REST[name][1]
    Dp = _parent_delta(name)
    target = (Dp.inverted() @ Vector(direction).normalized()).normalized()
    _set_q_world_equiv(name, rest_dir.rotation_difference(target))

def limb_dir(side, swing_deg, abduct_deg):
    s, a = math.radians(swing_deg), math.radians(abduct_deg)
    return Vector((side * math.sin(a), -math.sin(s), -math.cos(s) * math.cos(a))).normalized()

FINGERS = [f"{f}{i}.{s}" for s in "LR" for f in
           ("Thumb", "Index", "Middle", "Ring", "Pinky") for i in (1, 2, 3)]
POSED = (["Hips", "Spine", "Chest", "Neck", "Head", "Shoulder.L", "Shoulder.R"] +
         [f"{b}.{s}" for s in "LR" for b in
          ("UpperArm", "Forearm", "Hand", "Thigh", "Shin", "Foot", "Toe")] + FINGERS)

def apply_pose(p):
    """p: dict de parâmetros (ver defaults). Braços descem da A-pose p/ o corpo."""
    d = dict(hips=(0, 0, 0), hips_rot=(0, 0, 0), spine=2, chest=2, chest_yaw=0,
             neck=-2, head=0, head_yaw=0,
             thighL=0, thighR=0, kneeL=4, kneeR=4, ankleL=0, ankleR=0, toeL=0, toeR=0,
             leg_abd=3.5, armL=0, armR=0, elbowL=11, elbowR=11, arm_abd=10,
             shrugL=0, shrugR=0, curl=16, hair=0, hair_side=0)
    d.update(p)
    # quadril (raiz): translação + rotação
    pb = ARM.pose.bones["Hips"]
    R = REST["Hips"][0]
    pb.location = R.inverted() @ Vector(d["hips"])
    set_bone_rot("Hips", rot_euler(*d["hips_rot"]))
    set_bone_rot("Spine", rot_euler(d["spine"]))
    set_bone_rot("Chest", rot_euler(d["chest"], 0, d["chest_yaw"]))
    set_bone_rot("Neck", rot_euler(d["neck"]))
    set_bone_rot("Head", rot_euler(d["head"], 0, d["head_yaw"]))
    for side, sgn in (("L", 1), ("R", -1)):
        set_bone_rot(f"Shoulder.{side}", rot_euler(0, sgn * d[f"shrug{side}"], 0))
        aim_bone(f"UpperArm.{side}", limb_dir(sgn, d[f"arm{side}"], d["arm_abd"]))
        aim_bone(f"Forearm.{side}",
                 limb_dir(sgn, d[f"arm{side}"] + d[f"elbow{side}"], d["arm_abd"] - 2))
        aim_bone(f"Hand.{side}",
                 limb_dir(sgn, d[f"arm{side}"] + d[f"elbow{side}"] + 4, d["arm_abd"] - 2))
        aim_bone(f"Thigh.{side}", limb_dir(sgn, d[f"thigh{side}"], d["leg_abd"]))
        shin_swing = d[f"thigh{side}"] - d[f"knee{side}"]
        aim_bone(f"Shin.{side}", limb_dir(sgn, shin_swing, d["leg_abd"]))
        # pé: compensa a canela p/ ficar plano; ankle>0 = ponta p/ baixo (toe-off)
        set_bone_rot(f"Foot.{side}", rot_euler(shin_swing * 0.92 + d[f"ankle{side}"]))
        set_bone_rot(f"Toe.{side}", rot_euler(d[f"toe{side}"]))
    for name in FINGERS:
        seg = int(name[-3]) if name[-3].isdigit() else 1
        curl = d["curl"] * (0.7 if "Thumb" in name else 1.0) * (1.0, 1.25, 0.9)[seg - 1]
        ARM.pose.bones[name].rotation_quaternion = \
            Quaternion((1, 0, 0), math.radians(curl))
    if "Hair" in ARM.pose.bones:
        set_bone_rot("Hair", rot_euler(d["hair"], d["hair_side"], 0))

def reset_pose():
    for pb in ARM.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)

def make_action(name, keys):
    """keys: [(frame, pose_dict), ...]"""
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    if not ARM.animation_data:
        ARM.animation_data_create()
    ARM.animation_data.action = act
    posed = POSED + (["Hair"] if "Hair" in ARM.pose.bones else [])
    for frame, pose in keys:
        reset_pose()
        apply_pose(pose)
        for bn in posed:
            ARM.pose.bones[bn].keyframe_insert("rotation_quaternion", frame=frame)
        ARM.pose.bones["Hips"].keyframe_insert("location", frame=frame)
    # interpolação suave (Bezier) em todas as curvas
    try:
        fcurves = act.layers[0].strips[0].channelbag.fcurves
    except Exception:
        fcurves = getattr(act, "fcurves", [])
    for fc in fcurves:
        for kp in fc.keyframe_points:
            kp.interpolation = 'BEZIER'
            kp.handle_left_type = kp.handle_right_type = 'AUTO_CLAMPED'
    reset_pose()
    return act

def gait_keys(cycle_frames, swing, knee_peak, arm_swing, elbow_base, elbow_amp,
              lean, bob_amp, bob_base, hip_yaw, hair_amp=0):
    keys = []
    n = cycle_frames
    for f in range(1, n + 2, 2):
        p = 2 * math.pi * (f - 1) / n
        def leg(ph):
            thigh = swing * math.sin(ph)
            # joelho dobra na passagem (swing-through) + leve flexão de apoio
            knee = 6 + knee_peak * max(0.0, math.cos(ph)) ** 1.6 \
                   + 7 * max(0.0, math.sin(ph - 0.5)) ** 3
            ankle = -8 * math.sin(ph + 0.7) + (16 if math.sin(ph) < -0.82 else 0)
            return thigh, knee, ankle
        tL, kL, aL = leg(p)
        tR, kR, aR = leg(p + math.pi)
        keys.append((f, dict(
            hips=(0.012 * math.sin(p), 0, bob_base + bob_amp * math.cos(2 * p)),
            hips_rot=(2, 3.5 * math.sin(p), hip_yaw * math.sin(p)),
            spine=lean * 0.45, chest=lean * 0.55, chest_yaw=-hip_yaw * 0.8 * math.sin(p),
            neck=-lean * 0.55, head=-lean * 0.25,
            thighL=tL, thighR=tR, kneeL=kL, kneeR=kR, ankleL=aL, ankleR=aR,
            toeL=18 * max(0.0, -math.sin(p)) ** 4, toeR=18 * max(0.0, math.sin(p)) ** 4,
            armL=-arm_swing * math.sin(p), armR=arm_swing * math.sin(p),
            elbowL=elbow_base + elbow_amp * max(0.0, -math.sin(p)),
            elbowR=elbow_base + elbow_amp * max(0.0, math.sin(p)),
            curl=20, hair=hair_amp * math.sin(2 * p - 1.1),
            hair_side=hair_amp * 0.5 * math.sin(p - 0.9))))
    return keys

def build_actions(cfg):
    """24 fps. Walk: ciclo 20f=0,833s, passada ~1,0m -> ~2,4 m/s.
    Run: ciclo 14f=0,583s, passada efetiva c/ voo ~1,63m -> ~5,6 m/s."""
    fem = cfg["female"]
    hair = 7 if fem else 0
    # Idle vivo: respiração, troca de peso, micro-movimentos (2 s, loop)
    idle = []
    for f in (1, 13, 25, 37, 49):
        p = 2 * math.pi * (f - 1) / 48
        idle.append((f, dict(
            hips=(0.014 * math.sin(p), 0, -0.006 + 0.004 * math.sin(2 * p)),
            hips_rot=(0, 1.6 * math.sin(p), 1.2 * math.sin(p)),
            spine=2 + 0.8 * math.sin(2 * p), chest=2.5 + 1.6 * math.sin(2 * p + 0.4),
            neck=-2.5, head=1.5 * math.sin(p + 1.0), head_yaw=4 * math.sin(p * 0.5),
            armL=2.5 * math.sin(2 * p), armR=-2.5 * math.sin(2 * p),
            elbowL=9 + 3 * math.sin(2 * p), elbowR=9 - 3 * math.sin(2 * p), arm_abd=11,
            thighL=1.5, thighR=-1.5, kneeL=5, kneeR=5, curl=14,
            hair=2.5 * math.sin(2 * p - 0.8))))
    make_action("Idle", idle)
    make_action("Walk", gait_keys(20, swing=34, knee_peak=40, arm_swing=23,
                                  elbow_base=20, elbow_amp=14, lean=5,
                                  bob_amp=0.016, bob_base=-0.024, hip_yaw=6,
                                  hair_amp=hair))
    make_action("Run", gait_keys(14, swing=52, knee_peak=82, arm_swing=40,
                                 elbow_base=68, elbow_amp=26, lean=13,
                                 bob_amp=0.034, bob_base=-0.038, hip_yaw=8,
                                 hair_amp=hair * 2.2))
    # Jump: antecipação -> impulsão -> voo -> queda -> pouso com squash -> recupera
    jump = [
        (1,  dict(hips=(0, 0, -0.01), spine=3, chest=3, neck=-3, elbowL=16, elbowR=16)),
        (7,  dict(hips=(0, 0.03, -0.19), hips_rot=(10, 0, 0), spine=14, chest=12,
                  neck=-14, thighL=52, thighR=52, kneeL=78, kneeR=78, ankleL=-18,
                  ankleR=-18, armL=-38, armR=-38, elbowL=10, elbowR=10, curl=26)),
        (11, dict(hips=(0, -0.02, 0.10), spine=-4, chest=-5, neck=4,
                  thighL=-14, thighR=-14, kneeL=8, kneeR=8, ankleL=34, ankleR=34,
                  toeL=24, toeR=24, armL=150, armR=150, elbowL=12, elbowR=12,
                  arm_abd=16, curl=8, hair=-16 if fem else 0)),
        (17, dict(hips=(0, -0.03, 0.34), spine=4, chest=5, neck=-5,
                  thighL=38, thighR=22, kneeL=62, kneeR=48, ankleL=18, ankleR=18,
                  armL=105, armR=88, elbowL=30, elbowR=42, arm_abd=20,
                  hair=-10 if fem else 0)),
        (23, dict(hips=(0, -0.02, 0.16), spine=8, chest=8, neck=-8,
                  thighL=30, thighR=30, kneeL=42, kneeR=42, ankleL=8, ankleR=8,
                  armL=48, armR=48, elbowL=24, elbowR=24, arm_abd=15,
                  hair=8 if fem else 0)),
        (27, dict(hips=(0, 0.02, -0.16), hips_rot=(9, 0, 0), spine=15, chest=13,
                  neck=-15, thighL=56, thighR=56, kneeL=84, kneeR=84, ankleL=-14,
                  ankleR=-14, armL=22, armR=22, elbowL=34, elbowR=34, arm_abd=14,
                  curl=28, hair=18 if fem else 0)),
        (32, dict(hips=(0, 0, -0.07), spine=7, chest=7, neck=-7,
                  thighL=22, thighR=22, kneeL=34, kneeR=34,
                  armL=8, armR=8, elbowL=22, elbowR=22, hair=6 if fem else 0)),
        (37, dict(hips=(0, 0, -0.01), spine=3, chest=3, neck=-3, elbowL=16, elbowR=16)),
    ]
    make_action("Jump", jump)
    # Crouch: idle agachado (quadril a ~55% da altura em pé), respiração e balanço
    crouch = []
    for f in (1, 7, 13, 19, 25):
        p = 2 * math.pi * (f - 1) / 24
        crouch.append((f, dict(
            hips=(0.010 * math.sin(p), 0.045, -0.308 + 0.008 * math.sin(2 * p)),
            hips_rot=(16, 2 * math.sin(p), 0),
            spine=16, chest=14 + 1.5 * math.sin(2 * p), neck=-20, head=4,
            thighL=68, thighR=64, kneeL=88, kneeR=84, ankleL=-10, ankleR=-10,
            leg_abd=9, armL=26 + 3 * math.sin(2 * p), armR=26 - 3 * math.sin(2 * p),
            elbowL=26, elbowR=26, arm_abd=12, curl=20,
            hair=5 * math.sin(2 * p - 0.8) if fem else 0)))
    make_action("Crouch", crouch)

# ---------------------------------------------------------------- montagem/export
CONFIGS = {
    "charles": dict(
        height=1.78, female=False, skin=(0.36, 0.20, 0.13), hair=(0.014, 0.010, 0.008),
        iris=(0.10, 0.055, 0.03), lips=(0.19, 0.085, 0.075), pants=(0.009, 0.010, 0.016),
        accent=(0.55, 0.07, 0.07), shirt_tex="camiseta_charles.png",
        waist_t=0.578, hem_t=0.562, neckline_front_t=0.822, neckline_back_t=0.845,
        sleeve_t=0.52, pants_bulk=0.016),
    "rafaela": dict(
        height=1.66, female=True, skin=(0.42, 0.24, 0.16), hair=(0.016, 0.010, 0.012),
        iris=(0.16, 0.08, 0.035), lips=(0.33, 0.11, 0.13), pants=(0.007, 0.007, 0.011),
        accent=(0.30, 0.16, 0.45), shirt_tex="camiseta_rafaela.png",
        waist_t=0.588, hem_t=0.590, neckline_front_t=0.800, neckline_back_t=0.835,
        sleeve_t=0.40, pants_bulk=0.009),
}

def stats():
    tris = 0
    for o in bpy.data.objects:
        if o.type == 'MESH':
            o.data.calc_loop_triangles()
            tris += len(o.data.loop_triangles)
    return tris

def build(key):
    cfg = CONFIGS[key]
    body, arm = load_base(cfg["height"])
    arm.name = f"Rig_{key.capitalize()}"
    body.name = f"Corpo_{key.capitalize()}"
    if cfg["female"]:
        add_hair_bone(cfg)
    deform_body(body, cfg)
    clothing_inflate(body, cfg)
    mats = make_materials(cfg)
    assign_materials(body, cfg, mats)
    lm = head_landmarks(body, cfg)
    print(f"[{key}] landmarks:", {k: round(v, 3) for k, v in lm.items()})
    build_face(cfg, mats, lm)
    hair_cap(cfg, mats, lm)
    if cfg["female"]:
        rafaela_long_hair(cfg, mats, lm)
    build_accessories(cfg, mats, lm)
    cache_rest()
    build_actions(cfg)
    # cena limpa p/ export: 24 fps, Idle no frame 1 como pose de apresentação
    sc = bpy.context.scene
    sc.render.fps = 24
    sc.frame_start, sc.frame_end = 1, 49
    arm.animation_data.action = bpy.data.actions["Idle"]
    sc.frame_set(1)
    tris = stats()
    os.makedirs(EXPORTS, exist_ok=True)
    blend_path = os.path.join(HERE, f"{key}.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    for o in bpy.data.objects:
        o.select_set(True)
    glb = os.path.join(EXPORTS, f"{key}.glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True,
                              export_yup=True, export_apply=False,
                              export_animations=True, export_animation_mode='ACTIONS',
                              export_skins=True, export_influence_nb=4,
                              export_materials='EXPORT', export_cameras=False,
                              export_lights=False)
    fbx = os.path.join(EXPORTS, f"{key}.fbx")
    bpy.ops.export_scene.fbx(filepath=fbx, use_selection=True, apply_unit_scale=True,
                             apply_scale_options='FBX_SCALE_ALL',
                             object_types={'ARMATURE', 'MESH'},
                             use_mesh_modifiers=True, mesh_smooth_type='FACE',
                             add_leaf_bones=False, use_armature_deform_only=True,
                             bake_anim=True, bake_anim_use_all_actions=True,
                             bake_anim_use_nla_strips=False,
                             bake_anim_force_startend_keying=True,
                             path_mode='COPY', embed_textures=True,
                             axis_forward='-Z', axis_up='Y')
    info = {
        "personagem": key, "altura_m": cfg["height"], "tris": tris,
        "bones": len(arm.data.bones),
        "objetos_malha": sum(1 for o in bpy.data.objects if o.type == 'MESH'),
        "actions": {a.name: [int(a.frame_range[0]), int(a.frame_range[1])]
                    for a in bpy.data.actions},
        "blend": blend_path,
        "glb_bytes": os.path.getsize(glb), "fbx_bytes": os.path.getsize(fbx),
    }
    print("STATS_JSON", json.dumps(info, ensure_ascii=False))
    return info

if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    which = argv[0] if argv else "all"
    for key in (["charles", "rafaela"] if which == "all" else [which]):
        build(key)
