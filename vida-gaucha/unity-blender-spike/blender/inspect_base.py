import bpy, json, sys
from mathutils import Vector

out = {}
out["blender_version"] = bpy.app.version_string
out["filepath"] = bpy.data.filepath
sc = bpy.context.scene
out["unit_system"] = sc.unit_settings.system
out["unit_scale_length"] = sc.unit_settings.scale_length
out["render_engine_in_file"] = sc.render.engine
out["objects"] = []
dg = bpy.context.evaluated_depsgraph_get()
for ob in bpy.data.objects:
    info = {"name": ob.name, "type": ob.type,
            "location": [round(v,4) for v in ob.location],
            "scale": [round(v,4) for v in ob.scale],
            "rotation_euler_deg": [round(v*57.29578,2) for v in ob.rotation_euler],
            "dimensions": [round(v,4) for v in ob.dimensions],
            "parent": ob.parent.name if ob.parent else None,
            "modifiers": [{"name": m.name, "type": m.type} for m in ob.modifiers],
            "materials": [s.material.name if s.material else None for s in ob.material_slots],
            "vertex_groups": [g.name for g in ob.vertex_groups]}
    # world bbox
    corners = [ob.matrix_world @ Vector(c) for c in ob.bound_box] if hasattr(ob, "bound_box") and ob.type in ('MESH','ARMATURE','CURVE') else []
    if corners:
        xs=[c.x for c in corners]; ys=[c.y for c in corners]; zs=[c.z for c in corners]
        info["world_bbox"] = {"x":[round(min(xs),3),round(max(xs),3)],"y":[round(min(ys),3),round(max(ys),3)],"z":[round(min(zs),3),round(max(zs),3)]}
    if ob.type == 'MESH':
        me = ob.data
        me.calc_loop_triangles()
        info["mesh"] = {"verts": len(me.vertices), "edges": len(me.edges),
                        "polys": len(me.polygons), "tris": len(me.loop_triangles),
                        "uv_layers": [u.name for u in me.uv_layers],
                        "color_attributes": [c.name for c in me.color_attributes],
                        "shape_keys": [k.name for k in me.shape_keys.key_blocks] if me.shape_keys else [],
                        "materials_in_data": [m.name if m else None for m in me.materials]}
        ev = ob.evaluated_get(dg)
        eme = ev.to_mesh()
        eme.calc_loop_triangles()
        info["mesh_evaluated"] = {"verts": len(eme.vertices), "polys": len(eme.polygons), "tris": len(eme.loop_triangles)}
        ev.to_mesh_clear()
        # vert world extremes (pose as saved)
        wv = [ob.matrix_world @ v.co for v in me.vertices]
        if wv:
            info["vert_world"] = {"x":[round(min(v.x for v in wv),3),round(max(v.x for v in wv),3)],
                                  "y":[round(min(v.y for v in wv),3),round(max(v.y for v in wv),3)],
                                  "z":[round(min(v.z for v in wv),3),round(max(v.z for v in wv),3)]}
    if ob.type == 'ARMATURE':
        bones = []
        for b in ob.data.bones:
            head = ob.matrix_world @ b.head_local
            tail = ob.matrix_world @ b.tail_local
            bones.append({"name": b.name, "parent": b.parent.name if b.parent else None,
                          "head_world": [round(v,3) for v in head], "tail_world": [round(v,3) for v in tail],
                          "use_deform": b.use_deform})
        info["bones"] = bones
        info["bone_count"] = len(bones)
        info["pose_bones_with_constraints"] = {pb.name: [c.type for c in pb.constraints] for pb in ob.pose.bones if pb.constraints}
    out["objects"].append(info)
out["materials"] = [{"name": m.name, "use_nodes": bool(m.use_nodes),
                     "diffuse_color": [round(v,3) for v in m.diffuse_color]} for m in bpy.data.materials]
out["images"] = [i.name for i in bpy.data.images]
out["actions"] = [{"name": a.name, "frame_range": [a.frame_range[0], a.frame_range[1]]} for a in bpy.data.actions]
out["cameras"] = [o.name for o in bpy.data.objects if o.type=='CAMERA']
out["lights"] = [o.name for o in bpy.data.objects if o.type=='LIGHT']
print("INSPECT_JSON_BEGIN")
print(json.dumps(out, indent=1, ensure_ascii=False))
print("INSPECT_JSON_END")
