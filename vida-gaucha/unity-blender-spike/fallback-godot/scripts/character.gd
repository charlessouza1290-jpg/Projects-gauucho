extends CharacterBody3D
## Charles/Rafaela v2: modelo GLB do Blender (rig + clips Idle/Walk/Run/
## Jump/Crouch, in-place) com o mesmo controlador da rodada 1
## (WASD/Shift/Space/C/T/V/F1-F3, companheiro, cápsula).
## Frente do GLB = +Z (glTF); o nó do modelo gira 180° em Y para a
## frente local ficar -Z (convenção Godot, igual ao corpo de primitivas).
## 1ª pessoa: o corpo é uma mesh única (Corpo_Charles/Corpo_Rafaela,
## cabeça inclusa) + acessórios; não dá para esconder só a cabeça sem
## deixar o rosto flutuando, então o main esconde o visual inteiro do
## personagem ativo (set_head_visible abaixo esconde só os acessórios
## da cabeça, caso um dia o corpo venha separado).

const WALK_SPEED := 2.4   # velocidade de calibração do clip Walk
const RUN_SPEED := 5.6    # velocidade de calibração do clip Run
const CROUCH_SPEED := 1.3
const JUMP_HEIGHT := 1.05
const GRAVITY := 19.0
const BLEND := 0.2        # crossfade entre clips (s)

const HEAD_PARTS := ["Cabelo", "CabeloLongoCostas", "MechaFrontal",
	"Olho", "Iris", "Pupila", "Brilho", "Sobrancelha", "Palpebra",
	"Delineado", "Nariz", "Narinas", "Labios", "LinhaBoca", "Orelha",
	"Bigode", "Cavanhaque", "Costeleta", "Blush", "Brinco"]

var display_name := "Charles"
var height_m := 1.78
var female := false
var is_active := false
var crouching := false
var planar_speed := 0.0
var qa_move := Vector3.ZERO      # usado só pelo QA automatizado
var qa_jump := false
var qa_crouch := false

var visual: Node3D
var model: Node3D
var anim: AnimationPlayer
var current_clip := ""
var head_meshes: Array[MeshInstance3D] = []
var collision: CollisionShape3D
var capsule_shape: CapsuleShape3D

var _coyote := 0.0
var _jump_buffer := 0.0
var _was_grounded := true
var _fall_speed := 0.0
var _land_squash := 0.0

func setup(p_name: String, p_height: float, p_female: bool, _skin: Color,
		_hair: Color, _shirt: Color, _pants: Color, _shoes: Color) -> void:
	display_name = p_name
	height_m = p_height
	female = p_female
	name = p_name
	var s := height_m / 1.78

	capsule_shape = CapsuleShape3D.new()
	capsule_shape.radius = 0.30 * s
	capsule_shape.height = height_m * 0.96
	collision = CollisionShape3D.new()
	collision.shape = capsule_shape
	collision.position = Vector3(0, capsule_shape.height * 0.5, 0)
	add_child(collision)
	floor_snap_length = 0.35

	visual = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	var path := "res://models/rafaela.glb" if female else "res://models/charles.glb"
	var scene := load(path) as PackedScene
	model = scene.instantiate() as Node3D
	model.name = "ModeloGLB"
	model.rotation_degrees = Vector3(0, 180, 0) # frente +Z do glTF -> -Z local
	visual.add_child(model)
	anim = _find_anim(model)
	for clip in ["Idle", "Walk", "Run", "Crouch"]:
		if anim.has_animation(clip):
			anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	if anim.has_animation("Jump"):
		anim.get_animation("Jump").loop_mode = Animation.LOOP_NONE
	_collect_head_meshes(model)
	_play("Idle", 0.0)

func _find_anim(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_anim(child)
		if found:
			return found
	return null

func _collect_head_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		for part in HEAD_PARTS:
			if node.name.begins_with(part):
				head_meshes.append(node)
				break
	for child in node.get_children():
		_collect_head_meshes(child)

func facing() -> Vector3:
	return -visual.global_transform.basis.z

func teleport(pos: Vector3, yaw_deg: float) -> void:
	global_position = pos
	visual.rotation_degrees = Vector3(0, yaw_deg, 0)
	velocity = Vector3.ZERO

func set_head_visible(v: bool) -> void:
	for m in head_meshes:
		m.visible = v

# ---------------- controle (igual à rodada 1) ----------------

func tick_active(cam_basis: Basis, delta: float) -> void:
	var ix := 0.0
	var iz := 0.0
	if Input.is_key_pressed(KEY_D): ix += 1.0
	if Input.is_key_pressed(KEY_A): ix -= 1.0
	if Input.is_key_pressed(KEY_W): iz += 1.0
	if Input.is_key_pressed(KEY_S): iz -= 1.0
	var fwd := -cam_basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	var right := cam_basis.x
	right.y = 0
	right = right.normalized()
	var wish := fwd * iz + right * ix
	if wish.length() > 1.0:
		wish = wish.normalized()
	if qa_move != Vector3.ZERO:
		wish = qa_move
	var run := Input.is_key_pressed(KEY_SHIFT)
	crouching = Input.is_key_pressed(KEY_C) or Input.is_key_pressed(KEY_CTRL) or qa_crouch
	var speed := CROUCH_SPEED if crouching else (RUN_SPEED if run else WALK_SPEED)
	if qa_move != Vector3.ZERO and qa_move.length() > 1.01:
		speed = RUN_SPEED
		wish = wish.normalized()
	if Input.is_key_pressed(KEY_SPACE) or qa_jump:
		_jump_buffer = 0.14
	else:
		_jump_buffer -= delta
	_coyote = 0.12 if is_on_floor() else _coyote - delta
	_apply_gravity(delta, true)
	velocity.x = wish.x * speed
	velocity.z = wish.z * speed
	move_and_slide()
	planar_speed = Vector2(velocity.x, velocity.z).length()
	if wish.length() > 0.01:
		_face_towards(wish, delta)
	_update_crouch_height(delta)
	_animate(delta)

func tick_companion(leader, delta: float) -> void:
	var anchor: Vector3 = leader.global_position - leader.facing() * 1.7 \
		+ Vector3.UP.cross(leader.facing()) * 0.85
	var to: Vector3 = anchor - global_position
	to.y = 0
	var dist: float = to.length()
	var sep: Vector3 = global_position - leader.global_position
	sep.y = 0
	if sep.length() < 0.85 and sep.length() > 0.01:
		to += sep.normalized() * (0.85 - sep.length()) * 2.0
	var speed := 0.0
	if dist > 7.0:
		speed = RUN_SPEED
	elif dist > 2.4:
		speed = WALK_SPEED * 1.25
	var move: Vector3 = to.normalized() * speed if dist > 0.05 else Vector3.ZERO
	crouching = leader.crouching and dist < 3.0
	_apply_gravity(delta, false)
	velocity.x = move.x
	velocity.z = move.z
	move_and_slide()
	planar_speed = Vector2(velocity.x, velocity.z).length()
	if move.length() > 0.1:
		_face_towards(move, delta)
	else:
		_face_towards(leader.facing(), delta * 0.6)
	_update_crouch_height(delta)
	_animate(delta)

func _apply_gravity(delta: float, allow_jump: bool) -> void:
	if is_on_floor() and velocity.y < 0.0:
		if not _was_grounded and _fall_speed > 2.5:
			_land_squash = clampf(_fall_speed / 9.0, 0.0, 1.0)
		velocity.y = -2.0
	if allow_jump and _jump_buffer > 0.0 and _coyote > 0.0 and not crouching:
		velocity.y = sqrt(2.0 * GRAVITY * JUMP_HEIGHT)
		_jump_buffer = 0.0
		_coyote = 0.0
	velocity.y -= GRAVITY * delta
	_fall_speed = -velocity.y
	_was_grounded = is_on_floor()

func _update_crouch_height(delta: float) -> void:
	var target := height_m * (0.62 if crouching else 0.96)
	capsule_shape.height = move_toward(capsule_shape.height, target, delta * 4.0)
	collision.position.y = capsule_shape.height * 0.5

func _face_towards(dir: Vector3, delta: float) -> void:
	dir.y = 0
	if dir.length() < 0.01:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw,
		1.0 - exp(-11.0 * delta))

# ---------------- animação por clips do GLB ----------------

func _play(clip: String, blend: float = BLEND) -> void:
	if anim == null or not anim.has_animation(clip):
		return
	anim.play(clip, blend)
	current_clip = clip

func _animate(delta: float) -> void:
	_land_squash = move_toward(_land_squash, 0.0, delta * 5.0)
	# Aterrissagem: leve achatamento do visual (some em ~0,2 s)
	visual.scale = Vector3(1.0 + _land_squash * 0.06,
		1.0 - _land_squash * 0.10, 1.0 + _land_squash * 0.06)
	if anim == null:
		return
	if not is_on_floor():
		if current_clip != "Jump":
			_play("Jump", 0.12)
			if velocity.y < 0.5 and anim.has_animation("Jump"):
				# Caiu de uma borda (sem pular): entra no meio do clip
				anim.seek(anim.get_animation("Jump").length * 0.45, true)
		anim.speed_scale = 1.0
		return
	var target := "Idle"
	var scale := 1.0
	if crouching:
		target = "Crouch"
		# Clip Crouch calibrado p/ andar agachado a CROUCH_SPEED;
		# parado agachado, congela na pose (speed_scale ~0).
		scale = clampf(planar_speed / CROUCH_SPEED, 0.0, 1.4)
	elif planar_speed > 3.4:
		target = "Run"
		scale = clampf(planar_speed / RUN_SPEED, 0.7, 1.4)
	elif planar_speed > 0.12:
		target = "Walk"
		scale = clampf(planar_speed / WALK_SPEED, 0.6, 1.6)
	if target != current_clip:
		_play(target)
	anim.speed_scale = scale
