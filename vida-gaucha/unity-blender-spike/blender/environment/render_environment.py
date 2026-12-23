#!/usr/bin/env python3
"""Renders de prova Cycles CPU (Workbench/Eevee falham sem EGL neste ambiente).
Uso: blender -b environment.blend --python render_environment.py [-- shot ...]
Sem argumentos renderiza todos; com nomes, so os pedidos (iteracao no mesmo angulo).
"""
import bpy, math, os, sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "renders")
os.makedirs(OUT, exist_ok=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 16
scene.cycles.use_denoising = True
scene.cycles.device = 'CPU'
scene.render.resolution_percentage = 100
try:
    scene.view_settings.view_transform = 'AgX'
    scene.view_settings.look = 'AgX - Medium High Contrast'
except Exception:
    pass

# camera reutilizavel
cam_data = bpy.data.cameras.new("CameraProva")
cam_data.lens = 38
cam = bpy.data.objects.new("CameraProva", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam

ALL_COLLS = [c.name for c in scene.collection.children]

# chao neutro so p/ sombra nos renders isolados (nao entra em bbox nem export)
_gm = bpy.data.materials.new("chao_render")
_gm.use_nodes = True
_gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.32, 0.36, 0.38, 1)
_gm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1.0
bpy.ops.mesh.primitive_plane_add(size=90, location=(0, 0, -0.01))
_ground = bpy.context.active_object
_ground.name = "_chao_render"
_ground.data.materials.append(_gm)


def bbox(coll_names):
    dg = bpy.context.evaluated_depsgraph_get()
    lo = Vector((1e9, 1e9, 1e9))
    hi = Vector((-1e9, -1e9, -1e9))
    for cn in coll_names:
        coll = bpy.data.collections[cn]
        for obj in coll.all_objects:
            if obj.type != 'MESH':
                continue
            for corner in obj.bound_box:
                w = obj.matrix_world @ Vector(corner)
                lo = Vector(map(min, lo, w))
                hi = Vector(map(max, hi, w))
    return lo, hi


def shoot(name, coll_names, direction, res=(880, 620), dist_factor=1.06,
          target_z=None, lens=38):
    for cn in ALL_COLLS:
        bpy.data.collections[cn].hide_render = cn not in coll_names
    lo, hi = bbox(coll_names)
    center = (lo + hi) / 2
    if target_z is not None:
        center.z = target_z
    cam_data.lens = lens
    vfov = 2 * math.atan(12.0 / lens)          # sensor vertical 24 mm
    hfov = 2 * math.atan(18.0 / lens)
    d = Vector(direction).normalized()
    right = d.cross(Vector((0, 0, 1))).normalized()
    up = right.cross(d).normalized()
    corners = [Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y)
               for z in (lo.z, hi.z)]
    half_w = max(abs((c - center).dot(right)) for c in corners)
    half_h = max(abs((c - center).dot(up)) for c in corners)
    depth = max((c - center).dot(d) for c in corners)
    dist = max(half_w / math.tan(hfov / 2), half_h / math.tan(vfov / 2)) * dist_factor + depth
    cam.location = center + d * dist
    look = (center - cam.location).normalized()
    cam.rotation_euler = look.to_track_quat('-Z', 'Y').to_euler()
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("RENDER", name, "dist", round(dist, 1), "centro", tuple(round(v, 1) for v in center))


SHOTS = {
    # casas olham p/ -Y (frente); comercios estao girados, frente p/ +Y
    "casa_charles_frente": (["casa_charles"], (0.12, -1, 0.30), (880, 660), 1.05),
    "casa_charles_34": (["casa_charles"], (-0.78, -1, 0.48), (880, 660), 1.02),
    "casas_variantes": (["casa_popular_a", "casa_popular_b", "casa_popular_c"],
                        (0.05, -1, 0.42), (1100, 560), 1.02),
    "comercios": (["comercio_padaria", "comercio_mercadinho", "comercio_farmacia"],
                  (-0.08, 1, 0.40), (1100, 560), 1.02),
    # carro na rua com frente p/ +X
    "carro_frente34": (["carro_hatch"], (1.0, -0.85, 0.42), (880, 620), 1.05),
    "carro_traseira34": (["carro_hatch"], (-1.0, 0.85, 0.42), (880, 620), 1.05),
    "arvore_poste": (["arvore", "poste"], (-0.35, -1, 0.30), (880, 700), 0.86),
    "rua_amostra": (ALL_COLLS, (-0.85, -0.62, 0.48), (1180, 620), 1.0),
}

wanted = [a for a in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []
for name, (colls, direction, res, df) in SHOTS.items():
    if wanted and name not in wanted:
        continue
    shoot(name, colls, direction, res=res, dist_factor=df,
          lens=30 if name == "rua_amostra" else 38)
print("OK renders em", OUT)
