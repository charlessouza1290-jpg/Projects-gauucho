extends RefCounted
## Primitivas compostas + cache de materiais. Tudo autoral/procedural,
## nenhum asset externo. Espelho do Prim.cs do projeto Unity.

static var _cache: Dictionary = {}

static func mat(c: Color, roughness: float = 0.85) -> StandardMaterial3D:
	var key := "%s|%s" % [c.to_html(), roughness]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = roughness
	_cache[key] = m
	return m

static func _add(parent: Node3D, mesh: Mesh, pos: Vector3, euler_deg: Vector3,
		c: Color, roughness: float = 0.85) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(c, roughness)
	mi.position = pos
	mi.rotation_degrees = euler_deg
	parent.add_child(mi)
	return mi

static func _collider(parent: Node3D, pos: Vector3, size: Vector3, euler_deg: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = euler_deg
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)

static func box(parent: Node3D, pos: Vector3, size: Vector3, c: Color,
		euler_deg: Vector3 = Vector3.ZERO, collider: bool = false,
		roughness: float = 0.85) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := _add(parent, mesh, pos, euler_deg, c, roughness)
	if minf(size.x, minf(size.y, size.z)) < 0.16:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if collider:
		_collider(parent, pos, size, euler_deg)
	return mi

static func capsule(parent: Node3D, pos: Vector3, radius: float, length: float,
		c: Color, euler_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	# CapsuleMesh: height = altura total (cilindro + tampas)
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(length, radius * 2.0 + 0.01)
	mesh.radial_segments = 12
	mesh.rings = 6
	return _add(parent, mesh, pos, euler_deg, c, 0.7)

static func sphere(parent: Node3D, pos: Vector3, size: Vector3, c: Color,
		euler_deg: Vector3 = Vector3.ZERO, roughness: float = 0.8) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 10
	var mi := _add(parent, mesh, pos, euler_deg, c, roughness)
	mi.scale = size
	return mi

static func cylinder(parent: Node3D, pos: Vector3, radius: float, height: float,
		c: Color, euler_deg: Vector3 = Vector3.ZERO, collider: bool = false) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	var mi := _add(parent, mesh, pos, euler_deg, c, 0.8)
	if collider:
		_collider(parent, pos, Vector3(radius * 2.0, height, radius * 2.0), euler_deg)
	return mi

## Telhado de duas águas (prisma), cumeeira no eixo X.
static func roof(parent: Node3D, pos: Vector3, width: float, depth: float,
		height: float, c: Color, yaw_deg: float = 0.0) -> MeshInstance3D:
	var hw := width * 0.5
	var hd := depth * 0.5
	var v := PackedVector3Array([
		Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd),
		Vector3(-hw, 0, hd), Vector3(hw, 0, hd),
		Vector3(-hw, height, 0), Vector3(hw, height, 0)])
	var tris := PackedInt32Array([
		2, 5, 3, 2, 4, 5,   # água +Z
		1, 4, 0, 1, 5, 4,   # água -Z
		0, 4, 2,            # empena esquerda
		3, 5, 1,            # empena direita
		0, 3, 1, 0, 2, 3])  # base
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_INDEX] = tris
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	# normais por face via SurfaceTool seria mais bonito; flat shading resolve
	var st := SurfaceTool.new()
	st.create_from(mesh, 0)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat(c, 0.95)
	mi.position = pos
	mi.rotation_degrees = Vector3(0, yaw_deg, 0)
	parent.add_child(mi)
	return mi

static func sign(parent: Node3D, pos: Vector3, text: String, c: Color,
		font_size: int = 96, yaw_deg: float = 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = font_size
	l.pixel_size = 0.004
	l.modulate = c
	l.outline_size = 12
	l.outline_modulate = Color(0, 0, 0, 0.55)
	l.position = pos
	l.rotation_degrees = Vector3(0, yaw_deg, 0)
	l.no_depth_test = false
	parent.add_child(l)
	return l

static func wire(parent: Node3D, a: Vector3, b: Vector3, sag: float = 0.55) -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	var n := 9
	for i in n:
		var t := float(i) / float(n - 1)
		var p := a.lerp(b, t)
		p.y -= sin(t * PI) * sag
		mesh.surface_add_vertex(p)
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.08, 0.08, 0.09)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
