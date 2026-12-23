"""Exporta FBX (Unity/Unreal 4.27) de cada colecao de cenario do environment.blend.
Escala em metros, eixo -Z/Y, texturas embutidas. Uso:
blender -b environment/environment.blend --python export_fbx_env.py
"""
import bpy, os

OUT = os.path.join(os.path.dirname(bpy.data.filepath), "..", "exports")
os.makedirs(OUT, exist_ok=True)
WANTED = ["casa_popular_a", "casa_popular_b", "casa_popular_c",
          "comercio_padaria", "comercio_mercadinho", "comercio_farmacia",
          "arvore", "poste"]
for name in WANTED:
    col = bpy.data.collections.get(name)
    if not col:
        print("MISSING", name); continue
    bpy.ops.object.select_all(action='DESELECT')
    for ob in col.all_objects:
        ob.select_set(True)
    path = os.path.join(OUT, name + ".fbx")
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True,
        apply_unit_scale=True, apply_scale_options='FBX_SCALE_ALL',
        axis_forward='-Z', axis_up='Y', embed_textures=True,
        path_mode='COPY', bake_anim=False, add_leaf_bones=False)
    print("FBX_OK", name, os.path.getsize(path))
