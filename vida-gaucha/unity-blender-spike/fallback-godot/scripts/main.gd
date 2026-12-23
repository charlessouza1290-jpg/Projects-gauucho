extends Node3D
const World := preload("res://scripts/world.gd")
const SpikeCharacter := preload("res://scripts/character.gd")
## SPIKE v2 modelagem Blender (não-Unity) — Setor 1, modelos GLB.
## WASD andar · Shift correr · Space pular · C agachar · T trocar
## Charles/Rafaela · V 1ª/3ª pessoa · F1/F2/F3 presets · Esc solta mouse.
## QA automatizado: rodar com -- --qa (prints em qa/, log QA_RESULT).

var charles
var rafaela
var active
var cam: Camera3D
var sun: DirectionalLight3D
var hud_label: Label
var cam_yaw := PI   # atrás do Charles, olhando p/ Dorival (+Z)
var cam_pitch := deg_to_rad(14.0)
var cam_dist := 4.6
var first_person := false
var preset_name := "Equilibrado"
var fps_smooth := 30.0
var qa_mode := false
var _cam_smooth := Vector3.ZERO
var _cam_init := false

func _ready() -> void:
	qa_mode = "--qa" in OS.get_cmdline_user_args()
	Engine.max_fps = 30
	add_child(World.build())
	_setup_sun_sky()
	_setup_camera()
	charles = _spawn("Charles", 1.78, false,
		Color(0.80, 0.60, 0.45), Color(0.16, 0.12, 0.09),
		Color(0.16, 0.45, 0.50), Color(0.22, 0.30, 0.48),
		Color(0.90, 0.90, 0.88), World.spawn_point(), 180.0)
	rafaela = _spawn("Rafaela", 1.66, true,
		Color(0.86, 0.66, 0.52), Color(0.20, 0.13, 0.09),
		Color(0.85, 0.38, 0.32), Color(0.20, 0.20, 0.26),
		Color(0.95, 0.85, 0.80), World.spawn_point() + Vector3(0.0, 0, -1.6), 180.0)
	_setup_hud()
	_set_active(charles)
	_apply_preset(1)
	if not qa_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		_run_qa()

func _spawn(p_name: String, h: float, female: bool, skin: Color, hair: Color,
		shirt: Color, pants: Color, shoes: Color, pos: Vector3,
		yaw: float):
	var c := SpikeCharacter.new()
	c.setup(p_name, h, female, skin, hair, shirt, pants, shoes)
	add_child(c)
	c.teleport(pos, yaw)
	return c

func _setup_sun_sky() -> void:
	sun = DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.92, 0.80)
	sun.light_energy = 1.1
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	sun.rotation_degrees = Vector3(-48, -35, 0)
	add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.78, 0.92)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.72)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.82, 0.90)
	env.fog_sun_scatter = 0.2
	env.fog_density = 0.0
	env.fog_depth_begin = 65.0
	env.fog_depth_end = 100.0
	we.environment = env
	add_child(we)

func _setup_camera() -> void:
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.08
	cam.far = 100.0
	add_child(cam)
	cam.current = true

func _setup_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.45)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 16)
	hud_label.add_theme_color_override("font_color", Color.WHITE)
	panel.add_child(hud_label)

func _set_active(pc) -> void:
	active = pc
	charles.is_active = pc == charles
	rafaela.is_active = pc == rafaela
	charles.visual.visible = not (first_person and pc == charles)
	rafaela.visual.visible = not (first_person and pc == rafaela)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= event.relative.x * 0.0045
		cam_pitch = clampf(cam_pitch + event.relative.y * 0.0045,
			deg_to_rad(-38.0), deg_to_rad(55.0))
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_dist = clampf(cam_dist - 0.45, 2.2, 7.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_dist = clampf(cam_dist + 0.45, 2.2, 7.5)
		elif Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not qa_mode:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if Input.is_key_pressed(KEY_T) and not _t_held:
		_set_active(rafaela if active == charles else charles)
	_t_held = Input.is_key_pressed(KEY_T)
	if Input.is_key_pressed(KEY_V) and not _v_held:
		first_person = not first_person
		_set_active(active)
	_v_held = Input.is_key_pressed(KEY_V)
	if Input.is_key_pressed(KEY_F1): _apply_preset(0)
	if Input.is_key_pressed(KEY_F2): _apply_preset(1)
	if Input.is_key_pressed(KEY_F3): _apply_preset(2)
	if Input.is_key_pressed(KEY_ESCAPE):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var cam_basis := Basis.from_euler(Vector3(-cam_pitch, cam_yaw, 0))
	active.tick_active(cam_basis, delta)
	var companion = rafaela if active == charles else charles
	companion.tick_companion(active, delta)

var _t_held := false
var _v_held := false

func _process(delta: float) -> void:
	fps_smooth = lerpf(fps_smooth, 1.0 / maxf(delta, 0.0001), delta * 3.0)
	_update_camera(delta)
	var ms := 1000.0 / maxf(fps_smooth, 1.0)
	hud_label.text = "VIDA GAÚCHA — SPIKE v2 modelagem Blender (não-Unity)\n" \
		+ "Setor 1: Rua Esperança x Av. Dorival · Jogando com: %s · %s · Preset %s (F1/F2/F3)\n" \
		% [active.display_name, "1ª pessoa" if first_person else "3ª pessoa", preset_name] \
		+ "%d fps (%.1f ms)\n" % [roundi(fps_smooth), ms] \
		+ "WASD andar · Shift correr · Space pular · C agachar · T trocar · V câmera · Esc soltar mouse"

func _update_camera(delta: float) -> void:
	var rot := Basis.from_euler(Vector3(-cam_pitch, cam_yaw, 0))
	if first_person:
		cam.global_position = active.global_position \
			+ Vector3.UP * (active.height_m * 0.92) + rot * Vector3(0, 0.02, -0.06)
		cam.global_transform.basis = rot
		return
	var pivot: Vector3 = active.global_position + Vector3.UP * (active.height_m * 0.82)
	var desired: Vector3 = pivot + rot * Vector3(0.58, 0.12, cam_dist)
	# Colisão da câmera: encurta se houver parede no caminho
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(pivot, desired)
	query.exclude = [charles.get_rid(), rafaela.get_rid()]
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		desired = pivot + (desired - pivot).normalized() \
			* maxf(0.6, pivot.distance_to(hit.position) - 0.15)
	if not _cam_init:
		_cam_smooth = desired
		_cam_init = true
	_cam_smooth = _cam_smooth.lerp(desired, 1.0 - exp(-18.0 * delta))
	cam.global_position = _cam_smooth
	cam.global_transform.basis = rot

## Presets iguais aos do Unity/Godot principal p/ comparação (30 fps).
func _apply_preset(p: int) -> void:
	match p:
		0:
			preset_name = "Eco"
			_set_res(1280, 720)
			sun.shadow_enabled = false
			cam.far = 70.0
		1:
			preset_name = "Equilibrado"
			_set_res(1600, 900)
			sun.shadow_enabled = true
			ProjectSettings.set_setting(
				"rendering/lights_and_shadows/directional_shadow/size", 512)
			sun.directional_shadow_max_distance = 55.0
			cam.far = 100.0
		_:
			preset_name = "Visual"
			_set_res(1920, 1080)
			sun.shadow_enabled = true
			ProjectSettings.set_setting(
				"rendering/lights_and_shadows/directional_shadow/size", 1024)
			sun.directional_shadow_max_distance = 75.0
			cam.far = 120.0

func _set_res(w: int, h: int) -> void:
	if not qa_mode:
		DisplayServer.window_set_size(Vector2i(w, h))

# ---------------- QA automatizado ----------------

func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := ProjectSettings.globalize_path("res://qa")
	DirAccess.make_dir_recursive_absolute(dir)
	img.save_png(dir + "/" + file_name)
	print("QA_SHOT ", file_name, " ", img.get_size())

func _wait_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _run_qa() -> void:
	await _wait_frames(30)
	await _shot("01-spawn-charles.png")
	var start: Vector3 = charles.global_position
	# Anda p/ a rua (-X) por ~2 s
	charles.qa_move = Vector3(-1, 0, 0)
	await _wait_frames(60)
	await _shot("02-charles-andando.png")
	var walked: float = start.distance_to(charles.global_position)
	print("QA_RESULT andar_charles_m=%.2f speed=%.2f clip=%s" % [walked, charles.planar_speed, charles.current_clip])
	# Corre
	charles.qa_move = Vector3(-2, 0, 0)
	await _wait_frames(45)
	await _shot("03-charles-correndo.png")
	print("QA_RESULT correr_speed=%.2f clip=%s" % [charles.planar_speed, charles.current_clip])
	charles.qa_move = Vector3.ZERO
	await _wait_frames(20)
	# Pula
	var ground_y: float = charles.global_position.y
	charles.qa_jump = true
	await _wait_frames(14)
	charles.qa_jump = false
	await _shot("04-charles-pulando.png")
	print("QA_RESULT pulo_altura_m=%.2f clip=%s" % [charles.global_position.y - ground_y, charles.current_clip])
	await _wait_frames(50)
	# Agacha
	charles.qa_crouch = true
	await _wait_frames(30)
	await _shot("05-charles-agachado.png")
	print("QA_RESULT agachar_capsula=%.2f clip=%s" % [charles.capsule_shape.height, charles.current_clip])
	charles.qa_crouch = false
	await _wait_frames(20)
	# Troca p/ Rafaela e anda com ela; Charles segue
	_set_active(rafaela)
	rafaela.qa_move = Vector3(0, 0, -1)
	await _wait_frames(60)
	await _shot("06-rafaela-andando.png")
	print("QA_RESULT rafaela_speed=%.2f clip=%s charles_segue_dist=%.2f charles_clip=%s" % [
		rafaela.planar_speed, rafaela.current_clip,
		charles.global_position.distance_to(rafaela.global_position),
		charles.current_clip])
	rafaela.qa_move = Vector3.ZERO
	# Câmera 1ª pessoa e vista da Dorival/comércio
	first_person = true
	_set_active(rafaela)
	await _wait_frames(10)
	await _shot("07-primeira-pessoa.png")
	first_person = false
	_set_active(charles)
	charles.teleport(Vector3(2, 0.15, -16), 180.0)
	rafaela.teleport(Vector3(3.2, 0.15, -14.5), 180.0)
	cam_yaw = deg_to_rad(180.0)
	cam_pitch = deg_to_rad(10.0)
	_cam_init = false
	await _wait_frames(25)
	await _shot("08-dorival-comercio.png")
	# Presets
	_apply_preset(0)
	await _wait_frames(10)
	await _shot("09-preset-eco.png")
	_apply_preset(2)
	await _wait_frames(10)
	await _shot("10-preset-visual.png")
	# Close dos personagens: frente e lado (confere rosto/frente +Z)
	_apply_preset(1)
	charles.teleport(World.spawn_point(), 180.0)
	rafaela.teleport(World.spawn_point() + Vector3(1.3, 0, 0.2), 180.0)
	cam_yaw = 0.0
	cam_pitch = deg_to_rad(4.0)
	cam_dist = 3.0
	_cam_init = false
	await _wait_frames(25)
	await _shot("11-personagens-frente.png")
	cam_yaw = deg_to_rad(90.0)
	_cam_init = false
	await _wait_frames(20)
	await _shot("12-personagens-lado.png")
	# Carro de perto (estacionado na Esperança, z=-33)
	var car_pos := Vector3(World.esperanca_x(-33.0) + 2.4, 0, -33.0)
	charles.teleport(car_pos + Vector3(-3.2, 0.15, 1.5), -90.0)
	rafaela.teleport(car_pos + Vector3(-3.2, 0.15, 3.2), -90.0)
	cam_yaw = deg_to_rad(-90.0)
	cam_pitch = deg_to_rad(10.0)
	cam_dist = 4.2
	_cam_init = false
	await _wait_frames(25)
	await _shot("13-carro-perto.png")
	# Casa do Charles de perto (da calçada, olhando p/ leste)
	charles.teleport(World.spawn_point(), -90.0)
	rafaela.teleport(World.spawn_point() + Vector3(0, 0, -1.6), -90.0)
	cam_yaw = deg_to_rad(-90.0)
	cam_pitch = deg_to_rad(8.0)
	cam_dist = 5.5
	_cam_init = false
	await _wait_frames(25)
	await _shot("14-casa-charles-perto.png")
	# Comércio de perto (placa da padaria legível de frente)
	charles.teleport(Vector3(-30, 0.15, 3.0), 180.0)
	rafaela.teleport(Vector3(-28.6, 0.15, 2.6), 180.0)
	cam_yaw = deg_to_rad(180.0)
	cam_pitch = deg_to_rad(6.0)
	cam_dist = 6.0
	_cam_init = false
	await _wait_frames(25)
	await _shot("15-comercio-perto.png")
	print("QA_RESULT fim draw_calls=%d objetos=%d" % [
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	get_tree().quit()
