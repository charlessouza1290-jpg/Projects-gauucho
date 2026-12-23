#!/usr/bin/env python3
"""Renders de conferência (Cycles CPU) dos personagens. Não salva nos .blend.
Uso: blender -b --python render_characters.py -- [charles|rafaela|duo|all] [filtro]
Saída: renders/*.png"""
import bpy, math, os, sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "renders")

def look_at(obj, target):
    d = Vector(target) - obj.location
    obj.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()

def studio():
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.samples = 12
    sc.cycles.use_denoising = True
    sc.cycles.device = 'CPU'
    sc.view_settings.view_transform = 'Standard'
    world = bpy.data.worlds.new("Studio")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.32, 0.36, 0.42, 1)
    bg.inputs[1].default_value = 0.42
    # chão
    bpy.ops.mesh.primitive_plane_add(size=30, location=(0, 0, 0))
    ground = bpy.context.active_object
    ground.name = "ChaoStudio"
    m = bpy.data.materials.new("Chao")
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.20, 0.21, 0.23, 1)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.95
    ground.data.materials.append(m)
    # luzes: sol + preenchimento frontal + recorte
    bpy.ops.object.light_add(type='SUN', location=(2.5, -3, 4))
    sun = bpy.context.active_object
    sun.data.energy = 2.4
    sun.rotation_euler = (math.radians(52), math.radians(8), math.radians(28))
    bpy.ops.object.light_add(type='AREA', location=(-2.2, -3.2, 2.0))
    fill = bpy.context.active_object
    fill.data.energy = 150
    fill.data.size = 3.0
    look_at(fill, (0, 0, 0.9))
    bpy.ops.object.light_add(type='AREA', location=(1.8, 2.6, 2.6))
    rim = bpy.context.active_object
    rim.data.energy = 220
    rim.data.size = 2.0
    look_at(rim, (0, 0, 1.1))
    bpy.ops.object.camera_add()
    cam = bpy.context.active_object
    sc.camera = cam
    return sc, cam

def set_pose(arm, action, frame):
    if arm.animation_data is None:
        arm.animation_data_create()
    act = bpy.data.actions.get(action) or bpy.data.actions.get(action + ".001")
    arm.animation_data.action = act
    bpy.context.scene.frame_set(frame)
    bpy.context.view_layer.update()

def render(sc, cam, name, cam_loc, target, lens=46, res=(720, 900)):
    cam.location = cam_loc
    cam.data.lens = lens
    look_at(cam, target)
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("RENDER", name)

def render_one(key, filt=""):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(HERE, f"{key}.blend"))
    sc, cam = studio()
    arm = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
    H = 1.78 if key == "charles" else 1.66
    shots = [
        ("frente", "Idle", 1, (0, -3.15, 1.0), (0, 0, 0.88), 46, (720, 900)),
        ("tres-quartos", "Idle", 13, (-1.9, -2.6, 1.3), (0, 0, 0.86), 46, (720, 900)),
        ("rosto", "Idle", 1, (0.34, -0.92, H - 0.14), (0, 0, H - 0.17), 55, (700, 700)),
        ("andando-lado", "Walk", 6, (4.1, -0.15, 0.98), (0, 0, 0.86), 46, (900, 760)),
        ("correndo", "Run", 4, (-3.1, -2.9, 1.15), (0, 0, 0.85), 46, (900, 760)),
        ("agachado", "Crouch", 1, (-2.3, -3.1, 0.95), (0, 0, 0.62), 46, (820, 820)),
        ("pulo", "Jump", 17, (-2.7, -3.2, 1.25), (0, 0, 0.95), 46, (820, 900)),
    ]
    for name, act, frame, loc, tgt, lens, res in shots:
        if filt and filt not in name:
            continue
        set_pose(arm, act, frame)
        render(sc, cam, f"{key}-{name}", loc, tgt, lens, res)
    # stress test de deformação: ombro alto, cotovelo/joelho bem dobrados
    if not filt or "stress" in filt:
        sys.path.insert(0, HERE)
        import build_characters as bc
        bc.ARM = arm
        bc.cache_rest()
        arm.animation_data.action = None
        bc.reset_pose()
        bc.apply_pose(dict(hips=(0, 0, -0.16), hips_rot=(8, 0, 6), spine=10, chest=10,
                           neck=-12, thighL=78, kneeL=112, ankleL=-16,
                           thighR=-24, kneeR=18, armL=152, elbowL=118, arm_abd=18,
                           armR=-42, elbowR=132, curl=34, hair=14))
        bpy.context.view_layer.update()
        render(sc, cam, f"{key}-stress", (-2.4, -2.9, 1.2), (0, 0, 0.82), 46, (820, 900))

def render_duo(filt=""):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(HERE, "charles.blend"))
    # anexa Rafaela
    with bpy.data.libraries.load(os.path.join(HERE, "rafaela.blend")) as (src, dst):
        dst.objects = list(src.objects)
    for o in dst.objects:
        if o is not None and o.name not in bpy.context.collection.objects:
            try:
                bpy.context.collection.objects.link(o)
            except RuntimeError:
                pass
    sc, cam = studio()
    arms = {o.name: o for o in bpy.data.objects if o.type == 'ARMATURE'}
    charles = arms.get("Rig_Charles")
    rafaela = arms.get("Rig_Rafaela")
    charles.location.x = -0.46
    rafaela.location.x = 0.46
    # ações da Rafaela vieram com sufixo .001
    set_pose(charles, "Idle", 1)
    set_pose(rafaela, "Idle.001", 13)
    if not filt or "frente" in filt:
        render(sc, cam, "dupla-frente", (0, -3.7, 1.02), (0, 0, 0.90), 46, (900, 900))
    set_pose(charles, "Walk", 6)
    set_pose(rafaela, "Walk.001", 11)
    if not filt or "andando" in filt:
        render(sc, cam, "dupla-andando", (-2.4, -3.0, 1.25), (0, 0, 0.88), 46, (900, 900))

if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    which = argv[0] if argv else "all"
    filt = argv[1] if len(argv) > 1 else ""
    os.makedirs(OUT, exist_ok=True)
    if which in ("charles", "all"):
        render_one("charles", filt)
    if which in ("rafaela", "all"):
        render_one("rafaela", filt)
    if which in ("duo", "all"):
        render_duo(filt)
