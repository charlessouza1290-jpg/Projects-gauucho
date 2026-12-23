extends RefCounted
const Prim := preload("res://scripts/prim.gd")
## Setor 1 v2: Rua Esperança (curva leve, eixo Z) x Av. Dorival (eixo X).
## Ruas/calçadas/parada/luminárias/relevo = primitivas da rodada 1.
## Casas/comércios/carro/árvores/postes = GLB do Blender (frente +Z no
## glTF; yaw abaixo já vira a frente para a rua).
## Draw calls: cada GLB tem 20–230 peças; instanciar peça a peça daria
## >2000 draws. Em vez disso, _place_glb funde todas as peças estáticas
## por material em poucas ArrayMesh (geometria em coordenadas do mundo),
## mantendo colisor em caixa simples por construção/carro/árvore/poste.

const GRASS := Color(0.34, 0.52, 0.28)
const ASPHALT := Color(0.23, 0.23, 0.25)
const SIDEWALK := Color(0.72, 0.70, 0.66)
const CURB := Color(0.55, 0.54, 0.50)
const LINE_W := Color(0.92, 0.92, 0.88)
const LINE_Y := Color(0.95, 0.78, 0.25)
const WOOD := Color(0.55, 0.38, 0.24)
const METAL := Color(0.35, 0.37, 0.40)

# Medidas reais dos GLB (bbox): front = z máx. (ponta da calçada do lote),
# muro_z = linha do muro/portão, gate_x = centro do portão, width = lote.
const POPULARES := [
	{"path": "res://models/casa_popular_a.glb", "front": 5.85,
		"muro_z": 4.15, "gate_x": -1.55, "width": 9.26,
		"body": Vector3(7.6, 3.2, 6.4), "body_cz": -0.7},
	{"path": "res://models/casa_popular_b.glb", "front": 6.65,
		"muro_z": 4.90, "gate_x": -2.95, "width": 11.33,
		"body": Vector3(8.6, 3.4, 7.6), "body_cz": -0.7},
	{"path": "res://models/casa_popular_c.glb", "front": 5.65,
		"muro_z": 3.90, "gate_x": -2.45, "width": 12.28,
		"body": Vector3(9.0, 3.2, 5.8), "body_cz": -0.7},
]
const COMERCIOS := [
	"res://models/comercio_padaria.glb",
	"res://models/comercio_mercadinho.glb",
	"res://models/comercio_farmacia.glb",
	"res://models/comercio_mercadinho.glb", # 4ª loja repete variante
]

static var _merge: Dictionary = {}
static var _scene_cache: Dictionary = {}

static func esperanca_x(z: float) -> float:
	return 6.0 * sin(z / 55.0)

static func esperanca_yaw(z: float) -> float:
	return rad_to_deg(atan(6.0 / 55.0 * cos(z / 55.0)))

static func spawn_point() -> Vector3:
	# Calçada em frente ao portão da casa do Charles (gate em z=-26)
	return Vector3(esperanca_x(-26.0) + 4.6, 0.15, -26.0)

static func build() -> Node3D:
	var root := Node3D.new()
	root.name = "Setor1_RuaEsperanca_x_Dorival"
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	_merge.clear()
	_ground(root)
	_esperanca(root)
	_dorival(root, rng)
	_houses_esperanca(root, rng)
	_commerce_dorival(root, rng)
	_bus_stop(root, Vector3(esperanca_x(-14.0) + 5.2, 0, -14.0), 90.0)
	# Carros GLB: frente +Z; yaw = yaw da primitiva + 180°
	_car(root, Vector3(esperanca_x(-33.0) + 2.4, 0, -33.0),
		esperanca_yaw(-33.0) + 180.0)
	_car(root, Vector3(-24, 0, 4.6), 90.0)
	_flush_merge(root)
	return root

static func _node(parent: Node3D, name: String, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var n := Node3D.new()
	n.name = name
	n.position = pos
	n.rotation_degrees = Vector3(0, yaw, 0)
	parent.add_child(n)
	return n

# ---------------- GLB: posicionar + fundir por material ----------------

## Coloca o GLB em pos/yaw (frente +Z do modelo) fundindo a geometria
## por material. Devolve um nó-holder (pos/yaw, sem escala) p/ colisores
## em coordenadas locais do modelo.
static func _place_glb(root: Node3D, path: String, pos: Vector3,
		yaw_deg: float, scl: Vector3 = Vector3.ONE) -> Node3D:
	if not _scene_cache.has(path):
		_scene_cache[path] = load(path) as PackedScene
	var inst := (_scene_cache[path] as PackedScene).instantiate() as Node3D
	var basis := Basis.from_euler(Vector3(0, deg_to_rad(yaw_deg), 0)).scaled(scl)
	_collect(inst, Transform3D(basis, pos))
	inst.free()
	return _node(root, path.get_file().get_basename(), pos, yaw_deg)

static func _collect(node: Node, parent_xf: Transform3D) -> void:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh:
			for s in mi.mesh.get_surface_count():
				if mi.mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
					continue
				var mat := mi.get_surface_override_material(s)
				if mat == null:
					mat = mi.mesh.surface_get_material(s)
				_append_surface(mi.mesh.surface_get_arrays(s), mat, xf)
	for child in node.get_children():
		_collect(child, xf)

static func _append_surface(arrays: Array, mat: Material, xf: Transform3D) -> void:
	var src_v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if src_v.is_empty():
		return
	var key := mat.get_instance_id() if mat else 0
	if not _merge.has(key):
		_merge[key] = {"mat": mat, "v": PackedVector3Array(),
			"n": PackedVector3Array(), "uv": PackedVector2Array(),
			"uv2": PackedVector2Array(), "idx": PackedInt32Array(),
			"min": Vector3(INF, INF, INF), "max": Vector3(-INF, -INF, -INF)}
	var b: Dictionary = _merge[key]
	var verts: PackedVector3Array = b["v"]
	var norms: PackedVector3Array = b["n"]
	var uvs: PackedVector2Array = b["uv"]
	var uv2s: PackedVector2Array = b["uv2"]
	var idx: PackedInt32Array = b["idx"]
	var offset := verts.size()
	var src_n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] \
		if arrays[Mesh.ARRAY_NORMAL] else PackedVector3Array()
	var src_uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] \
		if arrays[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
	var src_uv2: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2] \
		if arrays[Mesh.ARRAY_TEX_UV2] else PackedVector2Array()
	var nmat := xf.basis.inverse().transposed()
	var mn: Vector3 = b["min"]
	var mx: Vector3 = b["max"]
	for i in src_v.size():
		var w := xf * src_v[i]
		verts.append(w)
		mn = mn.min(w)
		mx = mx.max(w)
		norms.append((nmat * src_n[i]).normalized() if i < src_n.size()
			else Vector3.UP)
		uvs.append(src_uv[i] if i < src_uv.size() else Vector2.ZERO)
		uv2s.append(src_uv2[i] if i < src_uv2.size() else Vector2.ZERO)
	var src_idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] \
		if arrays[Mesh.ARRAY_INDEX] else PackedInt32Array()
	if src_idx.is_empty():
		for i in src_v.size():
			idx.append(offset + i)
	else:
		for i in src_idx:
			idx.append(offset + i)
	b["v"] = verts
	b["n"] = norms
	b["uv"] = uvs
	b["uv2"] = uv2s
	b["idx"] = idx
	b["min"] = mn
	b["max"] = mx

static func _flush_merge(root: Node3D) -> void:
	for key in _merge:
		var b: Dictionary = _merge[key]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = b["v"]
		arrays[Mesh.ARRAY_NORMAL] = b["n"]
		arrays[Mesh.ARRAY_TEX_UV] = b["uv"]
		arrays[Mesh.ARRAY_TEX_UV2] = b["uv2"]
		arrays[Mesh.ARRAY_INDEX] = b["idx"]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if b["mat"]:
			mesh.surface_set_material(0, b["mat"])
		var mi := MeshInstance3D.new()
		mi.name = "GLB_fundido"
		mi.mesh = mesh
		mi.custom_aabb = AABB(b["min"], b["max"] - b["min"]).grow(0.2)
		root.add_child(mi)
	_merge.clear()

static func _collider_box(holder: Node3D, center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = center
	body.add_child(shape)
	holder.add_child(body)

## Colisores de casa: corpo + muro em 2 trechos (portão livre p/ entrar).
static func _house_colliders(holder: Node3D, width: float, muro_z: float,
		gate_x: float, body: Vector3, body_cz: float) -> void:
	_collider_box(holder, Vector3(0, body.y * 0.5, body_cz), body)
	var left_w := (gate_x - 0.65) + width * 0.5
	var right_w := width * 0.5 - (gate_x + 0.65)
	if left_w > 0.1:
		_collider_box(holder, Vector3(-width * 0.5 + left_w * 0.5, 0.55, muro_z),
			Vector3(left_w, 1.1, 0.3))
	if right_w > 0.1:
		_collider_box(holder, Vector3(width * 0.5 - right_w * 0.5, 0.55, muro_z),
			Vector3(right_w, 1.1, 0.3))

static func _popular(root: Node3D, pos: Vector3, yaw: float, variant: int) -> void:
	var v: Dictionary = POPULARES[variant % POPULARES.size()]
	var holder := _place_glb(root, v["path"], pos, yaw)
	_house_colliders(holder, v["width"], v["muro_z"], v["gate_x"],
		v["body"], v["body_cz"])

# ---------------- ruas e relevo (rodada 1, sem mudança) ----------------

static func _ground(root: Node3D) -> void:
	var g := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(190, 190)
	g.mesh = plane
	g.material_override = Prim.mat(GRASS, 0.95)
	root.add_child(g)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(190, 0.2, 190)
	shape.shape = box
	shape.position = Vector3(0, -0.1, 0)
	body.add_child(shape)
	root.add_child(body)
	for h in [Vector3(-78, -3.2, -62), Vector3(82, -4.0, -48), Vector3(-84, -3.6, 58),
			Vector3(78, -3.0, 66), Vector3(0, -5.0, -95), Vector3(-30, -4.4, 92)]:
		Prim.sphere(root, h, Vector3(64, 13, 48), Color(0.38, 0.58, 0.32))

static func _esperanca(root: Node3D) -> void:
	var z := -72.5
	while z < 72.5:
		var zm := z + 2.5
		var seg := _node(root, "EsperancaSeg",
			Vector3(esperanca_x(zm), 0, zm), esperanca_yaw(zm))
		Prim.box(seg, Vector3(0, 0.02, 0), Vector3(7, 0.04, 5.15), ASPHALT)
		if absf(zm) > 8.0:
			Prim.box(seg, Vector3(0, 0.045, 0), Vector3(0.16, 0.01, 2.2), LINE_Y)
		for side in [-1.0, 1.0]:
			Prim.box(seg, Vector3(side * 4.45, 0.06, 0), Vector3(1.9, 0.12, 5.15),
				SIDEWALK, Vector3.ZERO, true)
			Prim.box(seg, Vector3(side * 3.55, 0.05, 0), Vector3(0.18, 0.14, 5.15), CURB)
		z += 5.0
	for i in range(-3, 4):
		Prim.box(root, Vector3(esperanca_x(-8.6) + i * 0.95, 0.05, -8.6),
			Vector3(0.55, 0.01, 2.6), LINE_W)

static func _dorival(root: Node3D, rng: RandomNumberGenerator) -> void:
	Prim.box(root, Vector3(0, 0.015, 0), Vector3(150, 0.03, 12), ASPHALT)
	Prim.box(root, Vector3(0, 0.09, 0), Vector3(150, 0.18, 1.4), GRASS,
		Vector3.ZERO, true)
	for side in [-1.0, 1.0]:
		Prim.box(root, Vector3(0, 0.06, side * 7.1), Vector3(150, 0.12, 2.2),
			SIDEWALK, Vector3.ZERO, true)
		Prim.box(root, Vector3(0, 0.035, side * 3.0), Vector3(150, 0.01, 0.15), LINE_W)
	var x := -66.0
	while x <= 66.0:
		if absf(x) >= 9.0:
			_tree(root, Vector3(x, 0.15, 0), 0.68, rng)
			_street_light(root, Vector3(x + 6, 0, -6.6), 180.0)
			_street_light(root, Vector3(x + 6, 0, 6.6), 0.0)
		x += 12.0

# ---------------- casas da Esperança + postes + árvores ----------------

static func _houses_esperanca(root: Node3D, rng: RandomNumberGenerator) -> void:
	var idx := 0
	var z := -62.0
	while z <= 62.0:
		for side in [-1.0, 1.0]:
			if absf(z) < 13.0:
				continue
			if side > 0.0 and absf(z + 24.5) < 6.0:
				continue # lote da casa do Charles
			var variant := idx % POPULARES.size()
			var front: float = POPULARES[variant]["front"]
			# Centro recuado: ponta da calçada do lote encosta na borda
			# externa da calçada da rua (5,4 m do eixo), sem invadir.
			var hx: float = esperanca_x(z) + side * (5.4 + front)
			var yaw: float = -90.0 if side > 0.0 else 90.0 # frente +Z p/ rua
			_popular(root, Vector3(hx, 0, z + rng.randf_range(-0.3, 0.3)),
				yaw, variant)
			idx += 1
		_pole(root, z)
		if absf(z) > 14.0:
			_tree(root, Vector3(esperanca_x(z) - 5.7, 0.1, z + 4.0),
				rng.randf_range(0.72, 1.0), rng)
		z += 12.5
	_charles_house(root)

## Casa do Charles: térreo + andar de madeira com sacada (GLB).
## Centro em z=-24,1 para o portão (x local -1,9) cair em z=-26 (spawn).
static func _charles_house(root: Node3D) -> void:
	var holder := _place_glb(root, "res://models/casa_charles.glb",
		Vector3(esperanca_x(-24.1) + 5.4 + 6.35, 0, -24.1), -90.0)
	_house_colliders(holder, 10.66, 4.65, -1.9, Vector3(8.8, 5.8, 7.2), -0.95)

## Poste GLB com fios ±7 m no eixo X local: gira p/ os fios acompanharem
## a rua (e o braço da luminária apontar p/ ela) e escala o eixo dos
## fios p/ emendar no poste vizinho (12,5 m). Sem Prim.wire duplicado.
static func _pole(root: Node3D, z: float) -> void:
	var px := esperanca_x(z) + 5.6
	var dx := esperanca_x(z + 12.5) - esperanca_x(z)
	var dist := sqrt(12.5 * 12.5 + dx * dx)
	var yaw := rad_to_deg(atan2(-12.5, dx)) # +X local -> direção do vizinho
	var holder := _place_glb(root, "res://models/poste.glb",
		Vector3(px, 0, z), yaw, Vector3(dist / 14.0, 1, 1))
	_collider_box(holder, Vector3(0, 3.5, 0), Vector3(0.45, 7.0, 0.45))

static func _tree(root: Node3D, pos: Vector3, sc: float,
		rng: RandomNumberGenerator) -> void:
	var holder := _place_glb(root, "res://models/arvore.glb", pos,
		rng.randf_range(0.0, 360.0), Vector3.ONE * sc)
	_collider_box(holder, Vector3(0, 1.1 * sc, 0),
		Vector3(0.55, 2.2, 0.55) * sc)

# ---------------- comércio da Dorival ----------------

static func _commerce_dorival(root: Node3D, rng: RandomNumberGenerator) -> void:
	var shop_x := [-30.0, -17.0, 18.0, 31.0]
	for i in shop_x.size():
		# Frente +Z p/ avenida = yaw 180; calçada do lote (z máx 5,0)
		# encosta na borda externa da calçada da avenida (8,2 m).
		var holder := _place_glb(root, COMERCIOS[i],
			Vector3(shop_x[i], 0, 8.2 + 5.0), 180.0)
		_collider_box(holder, Vector3(0, 1.9, -0.6), Vector3(8.6, 3.8, 7.0))
	var idx := 1
	var x := -44.0
	while x <= 44.0:
		if absf(x) >= 12.0:
			var variant := idx % POPULARES.size()
			var front: float = POPULARES[variant]["front"]
			_popular(root, Vector3(x, 0, -(8.2 + front)), 0.0, variant)
			idx += 1
		x += 12.5

static func _street_light(root: Node3D, pos: Vector3, yaw: float) -> void:
	var l := _node(root, "Luminaria", pos, yaw)
	Prim.cylinder(l, Vector3(0, 3, 0), 0.09, 6, METAL, Vector3.ZERO, true)
	Prim.box(l, Vector3(0, 5.95, -0.85), Vector3(0.08, 0.08, 1.8), METAL)
	Prim.box(l, Vector3(0, 5.88, -1.7), Vector3(0.32, 0.12, 0.6),
		Color(1, 0.92, 0.70))

static func _bus_stop(root: Node3D, pos: Vector3, yaw: float) -> void:
	var b := _node(root, "ParadaDeOnibus", pos, yaw)
	for s in [-1.6, 1.6]:
		Prim.cylinder(b, Vector3(s, 1.25, 0), 0.06, 2.5, METAL, Vector3.ZERO, true)
	Prim.box(b, Vector3(0, 2.55, 0), Vector3(3.9, 0.1, 1.5),
		Color(0.20, 0.45, 0.70), Vector3(6, 0, 0))
	Prim.box(b, Vector3(0, 0.55, 0.25), Vector3(3.2, 0.09, 0.45), WOOD,
		Vector3.ZERO, true)
	Prim.sign(b, Vector3(0, 2.15, -0.35), "PARADA", Color.WHITE, 96, 180.0)

static func _car(root: Node3D, pos: Vector3, yaw: float) -> void:
	var holder := _place_glb(root, "res://models/carro_hatch.glb", pos, yaw)
	_collider_box(holder, Vector3(0, 0.7, 0), Vector3(1.9, 1.4, 4.3))
