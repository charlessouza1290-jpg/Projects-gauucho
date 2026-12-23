import bpy, sys, math, os
from mathutils import Vector

argv = sys.argv[sys.argv.index("--")+1:]
out_front, out_34 = argv[0], argv[1]
sc = bpy.context.scene
# bbox of all mesh verts in world
pts = []
for ob in bpy.data.objects:
    if ob.type == 'MESH' and not ob.hide_render:
        pts += [ob.matrix_world @ Vector(c) for c in ob.bound_box]
mins = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
maxs = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
center = (mins + maxs) / 2
size = maxs - mins
print(f"BBOX mins={tuple(mins)} maxs={tuple(maxs)} center={tuple(center)} size={tuple(size)}")

# hide armature display in render (bones don't render anyway), keep meshes
cam_data = bpy.data.cameras.new("QA_Cam")
cam = bpy.data.objects.new("QA_Cam", cam_data)
sc.collection.objects.link(cam)
sc.camera = cam
cam_data.type = 'ORTHO'
cam_data.ortho_scale = max(size.z, size.x) * 1.15
cam_data.clip_start = 0.01
cam_data.clip_end = 1000

sc.render.engine = 'CYCLES'
sc.cycles.samples = 24
sc.cycles.device = 'CPU'
sc.cycles.use_denoising = True
# clay override (nao salva o arquivo)
clay = bpy.data.materials.new('QA_Clay'); clay.use_nodes = True
bsdf = clay.node_tree.nodes['Principled BSDF']
bsdf.inputs['Base Color'].default_value = (0.72, 0.62, 0.55, 1)
bsdf.inputs['Roughness'].default_value = 0.75
for ob in bpy.data.objects:
    if ob.type == 'MESH':
        ob.data.materials.clear(); ob.data.materials.append(clay)
sun_data = bpy.data.lights.new('QA_Sun', 'SUN'); sun_data.energy = 3.5
sun = bpy.data.objects.new('QA_Sun', sun_data); sc.collection.objects.link(sun)
sun.rotation_euler = (0.9, 0.2, -0.6)
fill_data = bpy.data.lights.new('QA_Fill', 'SUN'); fill_data.energy = 1.0
fill = bpy.data.objects.new('QA_Fill', fill_data); sc.collection.objects.link(fill)
fill.rotation_euler = (1.2, -0.3, 2.6)
sc.render.resolution_x = 700
sc.render.resolution_y = 900
sc.render.resolution_percentage = 100
sc.render.image_settings.file_format = 'PNG'
sc.render.film_transparent = False
if sc.world is None:
    sc.world = bpy.data.worlds.new("W")
sc.world.use_nodes = True
bg = sc.world.node_tree.nodes['Background']
bg.inputs[0].default_value = (0.16, 0.17, 0.20, 1); bg.inputs[1].default_value = 0.6

def look_at(obj, target):
    d = target - obj.location
    obj.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()

dist = max(size) * 4 + 5
# front: camera on -Y looking toward +Y (Blender front view)
cam.location = center + Vector((0, -dist, 0))
look_at(cam, center)
sc.render.filepath = out_front
bpy.ops.render.render(write_still=True)
print("RENDERED", out_front)
# 3/4: front-right-above
cam.location = center + Vector((dist*0.62, -dist*0.72, size.z*0.35))
look_at(cam, center)
cam_data.ortho_scale = max(size.z, size.x) * 1.25
sc.render.filepath = out_34
bpy.ops.render.render(write_still=True)
print("RENDERED", out_34)
