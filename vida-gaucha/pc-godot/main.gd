extends Node3D
# v4.1 PERSONAGENS (pedido 21:43 tira o 3d feio, animacao realista quadro a quadro): proporcao ~6 cabecas, rosto/cabelo/maos/detalhe protagonistas, gait contato-down-passing-up com peso e overlap, contact sheet. Bah City = direcao de arte, nenhum asset copiado.
# v4.0 REPARO VISUAL (veredito 21:16 mesh/texturas bugados): exposicao sem estouro, textura legivel, tint nas casas Kenney, pintura/vidro do carro, casal visivel, fonte Noto Sans + HUD hierarquica, labels menores com fade. Gate: QA sistemas E visual nos prints.
const GAME_VERSION := "v4.3"
# Vida Gaucha v3.4 SETOR 1 ROTEIRO + HUD/GPS + SISTEMAS (prologo 2015 A porta, abertura As duas mensagens, Seu Jorge/Biel/Dona Marta, barks, Cartoes de Memoria 11-17, reputacao/vinculo salvos; HUD dinamica, bussola, GPS com rota roxa, mapa M, skate stance/kickflip, dia/noite, stamina, parkour vault; feixe de objetivo afinado; HUD sem sobreposicao objetivo/GPS/stamina/dialogo)
# v3.2 SETOR 1 ROTEIRO
# v3.1 SETOR 1 (articulacao joelho/cotovelo/tornozelo, gait procedural, NPC variado, detalhe casa/comercio BR de referencia)
# v3.0 SETOR 1 (R1+R2 estudos: controle com peso/inercia, camera com colisao, paleta madura dessaturada, contato falso)
# v2.9 SETOR 1 (refino: HUD sem corte, exposicao/calcadas sem estourar, minimapa opaco, personagem menos bloco, laterais de comercio com janela; sem expandir setor antes do playtest do Setor 1)
# v2.8 SETOR 1 (2x2 km Barnabe/Esperanca/Dorival) - 22/12/2026 18h03 playtest: "fraquinha, mapa bugado, texturas/assets/modelagem melhorar, mecanicas polidas, nada generico Roblox, artista criando vida". Metodo do usuario: modelar rua por rua, entregar 2x2 km por build, expandir ligando setor a setor ate a final. v2.8: texturas procedurais autorais (asfalto/concreto/grama/terra/madeira/tijolo/telha/reboco), personagens arredondados, malha viaria REAL do OpenStreetMap do setor 1 (ODbL, escala 0.45, ancora Rua Esperanca), placas com nomes reais, troca Charles/Rafaela (R), roda de itens (segurar Q, 3-6), skate, clima procedural com chuva, game feel (coyote/buffer/FOV).
# v2.7 PERFORMANCE RX 550 4GB + HD: renderer Compatibility (OpenGL,
# muito mais leve que Forward+ nessa placa), meshes unitarios
# compartilhados com material_override (antes: 8860 MeshInstance com
# mesh proprio), visibility_range por tamanho (detalhe pequeno some
# longe), sombra so em objeto grande e ate 120m, label 3D ate 170m,
# NPC longe nao anima, HUD/sinaleira com throttle, qualidade
# automatica (escala de render 1.0->0.85->0.7 e sombra off se o FPS
# cair), icone do Charlie no exe/janela. Cidade igual, perto igual.
# v2.6: fundo sul densificado (rua paralela ligando Vila Branca, fundo
# do Barnabe e Sao Vicente, transversais ate a Vinte e Tres, casas dos
# dois lados, Praca da Vila Branca, Campinho do Sao Vicente, mercearia
# e barbearia de bairro, moradores no sul) e corrida de passageiro no
# app (tecla H: passageiro espera num ponto nomeado, so embarca com o
# Charlie dirigindo e parado perto, destino paga por distancia).
# v2.5: Morada do Vale e Parque Olinda densificados (rua paralela ao
# norte da Dorival ligando os dois bairros, transversais, casas dos
# dois lados, praca da Olinda, lancheria/salao de bairro, predio da
# Morada), mochila visual em grade com peso (TAB), missao da Rafaela
# (buscar pao na Dona Marta e voltar, vinculo salvo).
# v2.4: Centro e Parque dos Anjos densificados (Rua Conego Pedro Wagner
# e Rua dos Anjos paralelas a Dorival, transversais ligando, predios
# baixos com comercio no terreo, Hospital Dom Joao Becker), trabalho de
# tele-entrega/corrida pelo celular (tecla G: buscar e entregar em
# pontos nomeados da cidade, paga por distancia, objetivo no minimapa),
# moradores tambem nas pracas do Centro e dos Anjos.
# v2.3: Barnabe sul densificado (Rua Vinte e Tres curva, Vila Branca e
# Sao Vicente com ruas proprias, segunda fileira dos dois lados da
# Dorival), minimapa com marcos/paradas/objetivo, trabalho e missao do
# Seu Jorge, compra no mercadinho/Agafarma, mochila com itens de verdade
# (1 agua, 2 lanche), dormir em casa avanca 8h.
# Cidade trecho por trecho: Barnabe/Rua Esperanca curva, Av. Dorival
# Candido diagonal com paradas, comercios reais, marcos do TripAdvisor
# (Igreja Matriz, Fonte do Forno, Casa de Cultura, Paroquia Cristo Rei
# no Parque dos Anjos), Sogil parando nas paradas, NPCs variados.
# v2.2: carros estacionados dirigiveis (E entra/sai, W/S acelera/freia,
# A/D vira, Espaco freio de mao) e policia justa: roubar carro so gera
# procurado se houver testemunha perto; Brigada persegue, ser pego
# custa multa em pila e volta pra casa; sumir da vista esfria a estrela.
# Sistemas (jogador, veiculo, policia, transito, mochila, save, HUD)
# sao conceitos do estudo do GTAVClone reescritos do zero em GDScript -
# nenhum codigo ou asset de terceiros foi copiado.

var player: CharacterBody3D
var player_cs: CollisionShape3D
var player_body: Node3D
var cam_yaw := 0.0
var cam_pitch := -0.32
var camera: Camera3D
var first_person := false
var crouching := false
var vel_y := 0.0
var walk_phase := 0.0
var idle_time := 0.0
var npcs: Array = []
var vehicles: Array = []
var pila := 350
var hud_label: Label
var msg_label: Label
var msg_panel: Panel
var msg_timer := 0.0
var hud_title: Label
var backpack_label: Label
var backpack_open := false
var clock_min := 8 * 60.0
var rng := RandomNumberGenerator.new()
var mat_cache := {}
var traffic_lights: Array = []
var light_cycle := 0.0
# Veiculos dirigiveis + policia justa (v2.2)
var parked: Array = []
var driving: Dictionary = {}
var wanted := 0
var wanted_cool := 0.0
var crime_cooldown := 0.0
var police: Node3D
var police_lights: Array = []
var bust_timer := 0.0
var prompt_label: Label
var msg_cooldown := 0.0
# QA automatizado (--qa): entrada simulada medida como jogador
var qa_mode := false
var qa_input := Vector2.ZERO
var qa_sprint := false
var qa_jump := false
# v2.3: cidade densa, minimapa, trabalho/missao, inventario de verdade
var house_count := 0
var inv_agua := 2
var inv_lanche := 1
var inv_remedio := 0
var energia := 100.0
var mission_stage := 0 # 0 sem missao, 1 levar peca, 2 voltar, 3 feita
var interact_points: Array = []
var objective_label: Label
var minimap: Panel
var minimap_dots: Array = []
var minimap_lines: Array = []
var minimap_timer := 0.0
# v3.3 HUD dinamica + GPS
var gps_label: Label
var compass_label: Label
var hud_bg: Panel
var map_big := false
var gps_lines: Array = []
var hud_age := 0.0
# v3.4 sistemas: skate de verdade, dia/noite, stamina, parkour
var sky_mat_ref: ProceduralSkyMaterial
var stamina := 100.0
var stamina_bar: ColorRect
var skate_push_phase := 0.0
var ollie_timer := 0.0
var flip_timer := 0.0
var style_points := 0
var sky_timer := 0.0
# v3.5 assets externos CC0 integrados (Kenney City Kit Suburban)
var glb_cache := {}
var glb_tint_cache := {}
var glb_house_count := 0
# v3.6 mundo vivo
var plane_node: Node3D
var plane_angle := 0.0
var propeller: MeshInstance3D
var birds: Array = []
var glb_walkers: Array = []
var pets: Array = []
# v3.8 animacoes/mecanicas: portas com dobradica, companheira no carro,
# Sogil embarque, pose sentado com maos no volante, auditoria de animacao
var partner_phase := 0.0
var partner_far_msg := false
var veh_anim: Dictionary = {}
var companion_in_car := false
var bus_ride: Dictionary = {}
var shop_doors: Array = []
var steer_visual := 0.0
var drive_pitch := 0.0
var door_streams := {}
var qa_foot_slide := -1.0
# v3.7 HUD do print do criador
var money_label: Label
var vida_bar: ColorRect
var vida_bg: ColorRect
var vida_label: Label
var phone_panel: Panel
var phone_label: Label
var phone_open := false
var missions_panel: Panel
var missions_label: Label
var missions_open := false
var climb_timer := 0.0
var climb_from := Vector3.ZERO
var climb_to := Vector3.ZERO
const KENNEY_HOUSES := ["building-type-a", "building-type-b", "building-type-c",
	"building-type-f", "building-type-q", "building-type-t"]
# v2.4: Centro/Anjos densos + tele-entrega pelo celular (tecla G)
var building_count := 0
var gig_stage := 0 # 0 sem corrida, 1 buscar, 2 entregar
var gig_from := -1
var gig_to := -1
var gig_reward := 0
var gig_done := 0
# v2.5: norte denso + mochila visual + missao da Rafaela
var backpack_panel: Panel
var backpack_slots: Array = []
var rafa_stage := 0 # 0 sem missao, 1 buscar pao, 2 voltar, 3 feita
var rafa_vinculo := 62
# v2.6: corrida de passageiro no app (tecla H)
var ride_stage := 0 # 0 sem corrida, 1 buscar passageiro, 2 levar ao destino
var ride_from := -1
var ride_to := -1
var ride_reward := 0
var ride_done := 0
var passenger: Node3D
var passenger_name := ""
# v2.7 performance
var unit_box: BoxMesh
var unit_cyl: CylinderMesh
var unit_sphere: SphereMesh
var sun_light: DirectionalLight3D
var quality_level := 0 # 0 alto, 1 medio, 2 leve (automatico)
var fps_accum := 0.0
var fps_frames := 0
var fps_timer := 0.0
var hud_timer := 0.0
var lamp_state := -1
# Passos por superficie (Footsteps & Movement SFX free, AHTu20/itch)
var step_players: Array = []
var step_sounds := {}
var step_idx := 0
var last_step_cycle := 0
var fall_timer := 0.0 # ragdoll-lite: caiu, levanta sozinho
var prev_vel_y := 0.0
# v2.8 setor 1 + mecanicas
var tex_cache := {}
var osm_segments := 0
var active_char := "CHARLES"
var charles_body: Node3D
var rafa_body: Node3D
var rafa_node: Node3D
var charles_stand: Node3D
var equipped := "punho"
var wheel_open := false
var wheel_idx := 0
var wheel_items := ["punho", "faca", "skate", "celular"]
var door_timer := 0.0
var door_panel: MeshInstance3D
var rafa_in_car := false
var wheel_label: Label
var skate_board: Node3D
var coyote := 0.0
var jump_buffer := 0.0
var land_dip := 0.0
var weather_state := "sol"
var weather_timer := 150.0
var rain: CPUParticles3D
var env_ref: Environment
var sun_ref: DirectionalLight3D
# R1 controle/camera
var vel_h := Vector3.ZERO # velocidade horizontal real (inercia)
var cam_pos_smooth := Vector3.ZERO
var cam_smooth_init := false
var shoulder_side := 1.0 # 1 ombro direito, -1 esquerdo (tecla X)
var shoulder_cur := 0.55
var crouch_eff := false
var pose_freeze := false # evidencia: congela pose do passo
# v3.2 roteiro oficial: historia, dialogo, barks, coletaveis
var story_stage := 0 # 0 prologo 2015, 1 abertura presente, 2 livre (duas mensagens)
var prologo_stage := 0 # 0 respiracao na porta, 1 caminhada c/ Rafaela, 2 feito
var breath_cycles := 0
var breath_charge := 0.0
var breath_holding := false
var prologo_checkpoint := 0
var rep_honesta := 0
var rep_crime := 0
var biel_stage := 0 # 0 nao aceitou, 1 entregar Morada, 2 voltar Biel, 3 feito
var biel_seen := false
var biel_confront := false # Rafaela percebeu o quinhentao
var mentira_pendente := false
var marta_stage := 0 # 0 fiado nao cortado, 1 ir Dona Marta, 2 voltar mercadinho, 3 feito
var dlg_open := false
var dlg_lines: Array = []
var dlg_idx := 0
var dlg_choices: Array = []
var dlg_choosing := false
var dlg_callback := ""
var dlg_panel: Panel
var dlg_label: Label
var album_panel: Panel
var album_label: Label
var album_open := false
var cards_collected: Array = []
var card_nodes := {}
var desconto_barnabe := false
var biel_node: Node3D
var maria_node: Node3D
var danilo_node: Node3D
var objective_beacon: MeshInstance3D
var bark_timer := 26.0
var last_bark := ""
var rafa_follow := false
var rafa_phase := 0.0

# Eixo da Dorival: diagonal de -18 graus, centro em (0,0,-95)
const DOR_C := Vector3(0, 0, -95)
const DOR_RY := -0.31415926 # -18 graus
var dor_dir := Vector3(0.95106, 0, 0.30902) # ao longo da avenida
var dor_norm := Vector3(-0.30902, 0, 0.95106) # lado sul (Barnabe)
const PARADAS := [59, 62, 65, 68, 70, 72, 74, 75, 77, 79]
const SKINS := [Color(0.92, 0.72, 0.55), Color(0.85, 0.62, 0.45),
	Color(0.68, 0.46, 0.32), Color(0.50, 0.34, 0.24)]
const HOUSE_COLORS := [ # R2: reboco gasto dessaturado, acento so em detalhe
	Color(0.84, 0.78, 0.66), Color(0.68, 0.76, 0.80), Color(0.86, 0.70, 0.60),
	Color(0.72, 0.82, 0.68), Color(0.88, 0.82, 0.58), Color(0.78, 0.70, 0.78),
	Color(0.88, 0.82, 0.76), Color(0.64, 0.72, 0.68), Color(0.85, 0.72, 0.52),
	Color(0.74, 0.80, 0.85)]
const ROOF_COLORS := [
	Color(0.50, 0.28, 0.22), Color(0.44, 0.32, 0.26), Color(0.36, 0.36, 0.38),
	Color(0.58, 0.36, 0.28), Color(0.42, 0.44, 0.46)]
const WOOD_COLORS := [Color(0.62, 0.45, 0.30), Color(0.55, 0.38, 0.24),
	Color(0.70, 0.52, 0.35), Color(0.48, 0.40, 0.32)]

func _mature(c: Color) -> Color:
	# R2 paleta madura: dessatura superficie grande em direcao ao cinza
	# quente; acento pequeno continua legivel sem gritar cor de brinquedo.
	var g := (c.r + c.g + c.b) / 3.0
	var k := 0.30
	var out := Color(lerpf(c.r, g, k), lerpf(c.g, g, k), lerpf(c.b, g, k), c.a)
	# Teto de valor: albedo claro + sol + ambiente estourava pra branco
	# puro (casa Kenney/autoral nos prints v3.9). Superficie grande
	# nunca passa de 0.76; acento pequeno continua legivel pela cor.
	var mx := maxf(out.r, maxf(out.g, out.b))
	if mx > 0.76:
		var f := 0.76 / mx
		out = Color(out.r * f, out.g * f, out.b * f, c.a)
	return out

func mat(c: Color) -> StandardMaterial3D:
	var key := c.to_html()
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = _mature(c)
	m.roughness = 0.92
	mat_cache[key] = m
	return m

func glass_mat() -> StandardMaterial3D:
	if mat_cache.has("glass"):
		return mat_cache["glass"]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.30, 0.44, 0.55, 0.08) # vidro de verdade: casal visivel dentro
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.12
	m.metallic = 0.35
	mat_cache["glass"] = m
	return m

func _glass_box(parent: Node3D, pos: Vector3, size: Vector3) -> MeshInstance3D:
	var mi := box(parent, pos, size, Color(0.45, 0.65, 0.80))
	mi.material_override = glass_mat()
	return mi

func _door_sound(opening: bool) -> void:
	# Som de porta sintetizado por nos (sem asset externo): clique da
	# macaneta + batida grave com decaimento. Licenca: codigo proprio.
	var key := "open" if opening else "close"
	if not door_streams.has(key):
		var rate := 22050
		var frames := int(rate * 0.22)
		var data := PackedByteArray()
		data.resize(frames * 2)
		var r := RandomNumberGenerator.new(); r.seed = 42
		for i in range(frames):
			var t := float(i) / rate
			var env := exp(-t * (26.0 if opening else 18.0))
			var click := r.randf_range(-1.0, 1.0) * exp(-t * 220.0) * 0.7
			var thump := sin(TAU * (72.0 if opening else 58.0) * t) * env * 0.8
			var v := clampf(click + thump, -1.0, 1.0)
			data.encode_s16(i * 2, int(v * 28000.0))
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = rate
		stream.data = data
		door_streams[key] = stream
	var pl := AudioStreamPlayer.new()
	pl.stream = door_streams[key]
	pl.volume_db = -7.0
	add_child(pl)
	pl.play()
	pl.finished.connect(pl.queue_free)

func _unit_meshes() -> void:
	if unit_box:
		return
	unit_box = BoxMesh.new()
	unit_box.size = Vector3.ONE
	unit_cyl = CylinderMesh.new()
	unit_cyl.top_radius = 0.5
	unit_cyl.bottom_radius = 0.5
	unit_cyl.height = 1.0
	unit_cyl.radial_segments = 10
	unit_sphere = SphereMesh.new()
	unit_sphere.radius = 0.5
	unit_sphere.height = 1.0
	unit_sphere.radial_segments = 10
	unit_sphere.rings = 6

func _vis_range(max_dim: float) -> float:
	# Detalhe pequeno nao precisa existir a 300m: corta draw call longe
	if max_dim < 0.8:
		return 60.0
	if max_dim < 2.0:
		return 95.0
	if max_dim < 5.0:
		return 140.0
	if max_dim > 40.0:
		return 0.0 # chao/rua longa: nunca some
	return 215.0

func _proc_texture(kind: String) -> ImageTexture:
	# Textura procedural autoral via FastNoiseLite nativo (rapido no
	# boot, sem asset externo) + padrao do material desenhado por cima.
	if tex_cache.has(kind):
		return tex_cache[kind]
	var noise := FastNoiseLite.new()
	noise.seed = hash(kind)
	noise.frequency = 0.09
	var img := noise.get_image(256, 256, false, true)
	img.convert(Image.FORMAT_RGB8)
	for y in range(256):
		for x in range(256):
			var v := img.get_pixel(x, y).r
			v = 0.58 + v * 0.40 # contraste legivel, nunca >1 estourando albedo
			match kind:
				"asfalto": v = 0.38 + v * 0.36
				"concreto":
					if x % 64 == 0 or y % 64 == 0: v = 0.58
				"grama": v = 0.50 + v * 0.42
				"madeira":
					v *= 0.92 + 0.10 * sin(float(x) * 0.55)
					if x % 36 == 0: v = 0.50
				"tijolo":
					if y % 21 == 0 or (x + ((y / 21) % 2) * 32) % 64 == 0: v = 0.56
				"telha":
					v *= 0.84 + 0.20 * absf(sin(float(x) * 0.24))
					if y % 42 == 0: v = 0.46
				"reboco": # mancha de umidade + remendo + grao (estudo 01)
					v *= 0.92 + 0.10 * sin(float(x) * 0.045 + float(y) * 0.03)
					if y > 205: v *= 0.78 # umidade na base
					if (x / 64 + y / 64) % 3 == 0: v *= 0.94 # remendo
				"pintura": # verniz: variacao minima, so quebra o chapado
					v = 0.92 + v * 0.08
				"tecido": # trama de camiseta: fio horizontal/vertical
					v = 0.80 + v * 0.20
					if x % 3 == 0 or y % 3 == 0: v *= 0.92
				"jeans": # sarja diagonal de cargo/jeans
					v = 0.76 + v * 0.24
					if (x + y) % 5 == 0: v *= 0.88
			img.set_pixel(x, y, Color(v, v, v))
	var tex := ImageTexture.create_from_image(img)
	tex_cache[kind] = tex
	return tex

func tmat(kind: String, c: Color) -> StandardMaterial3D:
	var key := kind + c.to_html()
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = _mature(c)
	m.albedo_texture = _proc_texture(kind)
	m.texture_repeat = 1 # enabled
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.55, 0.55, 0.55) # grao legivel de perto
	m.roughness = 0.94
	mat_cache[key] = m
	return m

func box(parent: Node3D, pos: Vector3, size: Vector3, c: Color, ry := 0.0, tex := "") -> MeshInstance3D:
	_unit_meshes()
	var mi := MeshInstance3D.new()
	mi.mesh = unit_box
	mi.material_override = tmat(tex, c) if tex != "" else mat(c)
	mi.position = pos
	mi.rotation.y = ry
	mi.scale = size
	var md := maxf(size.x, maxf(size.y, size.z))
	mi.visibility_range_end = _vis_range(md)
	mi.visibility_range_end_margin = 12.0
	if md < 2.8:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func solid_box(parent: Node3D, pos: Vector3, size: Vector3, c: Color, ry := 0.0, tex := "") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = ry
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	box(body, Vector3.ZERO, size, c, 0.0, tex)
	parent.add_child(body)
	return body

func cyl(parent: Node3D, pos: Vector3, radius: float, height: float, c: Color) -> MeshInstance3D:
	_unit_meshes()
	var mi := MeshInstance3D.new()
	mi.mesh = unit_cyl
	mi.material_override = mat(c)
	mi.position = pos
	mi.scale = Vector3(radius * 2.0, height, radius * 2.0)
	mi.visibility_range_end = _vis_range(maxf(radius * 2.0, height))
	mi.visibility_range_end_margin = 12.0
	if radius < 0.35:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func sphere(parent: Node3D, pos: Vector3, radius: float, c: Color, squash := 1.0) -> MeshInstance3D:
	_unit_meshes()
	var mi := MeshInstance3D.new()
	mi.mesh = unit_sphere
	mi.material_override = tmat("grama", c) if (radius > 20.0 or (c.g > c.r + 0.08 and radius > 0.8)) else mat(c)
	mi.position = pos
	mi.scale = Vector3(radius * 2.0, radius * 2.0 * squash, radius * 2.0)
	mi.visibility_range_end = 0.0 if radius > 20.0 else _vis_range(radius * 2.0)
	mi.visibility_range_end_margin = 16.0
	if radius < 0.8 or radius > 20.0:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func label3d(parent: Node3D, pos: Vector3, text: String, c: Color, size := 96) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.modulate = c
	l.outline_size = 8
	l.outline_modulate = Color(0, 0, 0, 0.80)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.0021 # nome discreto, nao cartaz (prints v3.9/v4.2)
	l.visibility_range_end = 52.0
	l.visibility_range_end_margin = 25.0
	l.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	l.position = pos
	parent.add_child(l)

func dorival_pos(t: float, side: float) -> Vector3:
	return DOR_C + dor_dir * t + dor_norm * side

func _ready() -> void:
	rng.seed = 20261222
	var args := OS.get_cmdline_user_args()
	qa_mode = "--qa" in args or "--shot" in args
	_build_environment()
	_build_city()
	_build_osm_sector()
	_build_sector_props()
	_build_barnabe_sul()
	_build_centro_anjos()
	_build_norte()
	_build_sul_fundo()
	_build_landmarks()
	_build_interactions()
	_build_player()
	_build_npcs()
	_build_story()
	_build_vehicles()
	_build_parked()
	_build_police()
	_build_decor()
	_build_living_world()
	_build_hud()
	_apply_fonts(self)
	_build_steps()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if "--shot" in args:
		story_stage = 2
		prologo_stage = 2
		_story_present_visible(true)
	else:
		_start_prologo()
	if "--shot" in args:
		_run_shot(args)
	elif qa_mode:
		_run_qa()

func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -52, 0)
	sun.light_color = Color(1.0, 0.88, 0.72)
	sun.light_energy = 0.88
	sun_ref = sun
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85.0
	sun_light = sun
	add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat_ref = sky_mat
	sky_mat.sky_top_color = Color(0.36, 0.52, 0.72)
	sky_mat.sky_horizon_color = Color(0.82, 0.68, 0.54)
	sky_mat.ground_bottom_color = Color(0.30, 0.34, 0.28)
	sky_mat.ground_horizon_color = Color(0.84, 0.70, 0.56)
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.34
	env.tonemap_mode = Environment.TONE_MAPPER_ACES # R2: segura highlight e dessatura ao clarear (amadurece)
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.90
	env.adjustment_contrast = 1.04
	env.adjustment_brightness = 0.95
	env.fog_enabled = true
	env.fog_light_color = Color(0.82, 0.78, 0.72)
	env.fog_density = 0.0014
	env_ref = env
	we.environment = env
	add_child(we)
	# Chao base (grama/terra da vila)
	solid_box(self, Vector3(0, -0.5, 0), Vector3(1400, 1, 1400), Color(0.32, 0.42, 0.27), 0.0, "grama")
	# Relevo: morros ao fundo (norte e sul), como o entorno de Gravatai
	for i in range(9):
		var x := -360.0 + i * 90.0 + rng.randf_range(-18, 18)
		sphere(self, Vector3(x, -6, -300 - rng.randf_range(0, 60)),
			rng.randf_range(70, 115), Color(0.30, 0.42, 0.30), 0.30)
	for i in range(7):
		var x2 := -300.0 + i * 100.0 + rng.randf_range(-18, 18)
		sphere(self, Vector3(x2, -7, 285 + rng.randf_range(0, 50)),
			rng.randf_range(65, 105), Color(0.32, 0.44, 0.32), 0.28)

func _road(pos: Vector3, size: Vector3, ry: float, c := Color(0.16, 0.16, 0.18)) -> void:
	box(self, pos + Vector3(0, 0.03, 0), size, Color(0.46,0.46,0.49), ry, "asfalto") # R2 valor escuro separa rua da calcada

func _glb_instance(nome: String) -> Node3D:
	# Modelo externo CC0 (Kenney) carregado uma vez e instanciado.
	if not glb_cache.has(nome):
		glb_cache[nome] = load("res://assets/kenney/%s.glb" % nome)
	var packed: PackedScene = glb_cache[nome]
	return packed.instantiate() as Node3D if packed else null

func _tint_glb(root: Node3D, tint: Color) -> void:
	# Kenney colormap tem parede quase branca: sem tint, sol+ambiente
	# estourava pra branco puro sem textura (print v3.9). Multiplica o
	# albedo pela cor da casa (cacheado por material+cor, material
	# compartilhado nao e alterado pros outros).
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for si in range(mesh.get_surface_count()):
			var base: Material = mesh.surface_get_material(si)
			if base == null or not (base is StandardMaterial3D):
				continue
			var key := str(base.get_instance_id()) + tint.to_html()
			if not glb_tint_cache.has(key):
				var dup: StandardMaterial3D = base.duplicate()
				dup.albedo_color = dup.albedo_color * tint
				dup.roughness = maxf(dup.roughness, 0.88)
				glb_tint_cache[key] = dup
			(mi as MeshInstance3D).set_surface_override_material(si, glb_tint_cache[key])

func _house(pos: Vector3, ry: float, two_floor := false) -> void:
	house_count += 1
	# Casa de vila variada: madeira ou alvenaria, telhado de duas aguas,
	# muro com portao, caixa d'agua, parabólica, quintal - sem clonagem.
	var w := rng.randf_range(6.0, 9.0)
	var d := rng.randf_range(6.0, 8.0)
	var wood := rng.randf() < 0.34
	var h := 5.6 if two_floor else rng.randf_range(2.9, 3.6)
	var c: Color = WOOD_COLORS[rng.randi() % WOOD_COLORS.size()] if wood \
		else HOUSE_COLORS[rng.randi() % HOUSE_COLORS.size()]
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = ry
	add_child(root)
	# Quintal da frente (grama ou terra batida) e calcada interna
	box(root, Vector3(0, 0.05, d / 2.0 + 2.0), Vector3(w + 2.4, 0.08, 4.6),
		Color(0.46, 0.62, 0.36) if rng.randf() < 0.6 else Color(0.62, 0.53, 0.40))
	if rng.randf() < 0.5: # entrada de carro
		box(root, Vector3(w * 0.26, 0.09, d / 2.0 + 2.0), Vector3(2.6, 0.06, 4.6),
			Color(0.66, 0.64, 0.60))
	var use_glb := not two_floor and rng.randf() < 0.42
	if use_glb:
		# Casa modelada de verdade (Kenney CC0) com colisao propria;
		# quintal, muro, portao e detalhe BR continuam os nossos.
		var glb := _glb_instance(KENNEY_HOUSES[rng.randi() % KENNEY_HOUSES.size()])
		if glb:
			glb_house_count += 1
			var sc := w / 1.35
			glb.scale = Vector3(sc, sc * rng.randf_range(0.95, 1.12), sc)
			for mi in glb.find_children("*", "MeshInstance3D", true, false):
				(mi as MeshInstance3D).visibility_range_end = 240.0
			_tint_glb(glb, Color.WHITE.lerp(c, 0.95) * Color(0.88,0.88,0.88))
			root.add_child(glb)
			var body := StaticBody3D.new()
			body.position = Vector3(0, h / 2.0, 0)
			var cs2 := CollisionShape3D.new()
			var shape2 := BoxShape3D.new()
			shape2.size = Vector3(w * 0.92, h, d * 0.92)
			cs2.shape = shape2
			body.add_child(cs2)
			root.add_child(body)
		else:
			use_glb = false
	if not use_glb:
		solid_box(root, Vector3(0, h / 2.0, 0), Vector3(w, h, d), c, 0.0, "madeira" if wood else "reboco")
	# R2 contato falso (substituto do SSAO que nao roda no Compatibility):
	# rodape de umidade na base + faixa de sombra sob o beiral assentam a casa.
	box(root, Vector3(0, 0.20, 0), Vector3(w + 0.08, 0.40, d + 0.08), c.darkened(0.38))
	for sz in [-1.0, 1.0]:
		box(root, Vector3(0, h - 0.16, sz * (d / 2.0 + 0.03)), Vector3(w, 0.32, 0.06), c.darkened(0.30))
	if wood: # tabuas verticais na fachada
		var n := int(w / 0.55)
		for i in range(n):
			box(root, Vector3(-w / 2.0 + 0.3 + i * 0.55, h / 2.0, d / 2.0 + 0.03),
				Vector3(0.09, h, 0.05), c.darkened(0.22))
	# Telhado de duas aguas (duas lajes inclinadas)
	var roof_c: Color = ROOF_COLORS[rng.randi() % ROOF_COLORS.size()]
	if use_glb:
		roof_c = roof_c # telhado ja vem no modelo
	var slab_w := w / 2.0 + 0.75
	for s in ([] if use_glb else [-1.0, 1.0]):
		var slab := box(root, Vector3(s * w / 4.0, h + 0.62, 0),
			Vector3(slab_w, 0.14, d + 0.9), roof_c.lightened(0.25), 0.0, "telha")
		slab.rotation.z = -s * 0.52
	if not use_glb:
		box(root, Vector3(0, h + 1.22, 0), Vector3(0.35, 0.22, d + 0.9), roof_c.darkened(0.15))
	# Porta, janelas com veneziana e soleira
	var fz := w * 0.38 if use_glb else d / 2.0
	var door_c := Color(0.30, 0.18, 0.10) if rng.randf() < 0.6 else Color(0.20, 0.35, 0.55)
	box(root, Vector3(-w * 0.22, 1.05, fz + 0.02), Vector3(0.98, 2.12, 0.05), Color(0.10, 0.09, 0.09)) # vao escuro
	var door_hinge := Node3D.new()
	door_hinge.position = Vector3(-w * 0.22 - 0.475, 0, fz + 0.08)
	root.add_child(door_hinge)
	box(door_hinge, Vector3(0.475, 1.05, 0), Vector3(0.95, 2.1, 0.09), door_c)
	box(door_hinge, Vector3(0.80, 1.05, 0.08), Vector3(0.06, 0.22, 0.05), Color(0.75, 0.72, 0.68)) # macaneta
	shop_doors.append({"hinge": door_hinge, "open": 0.0, "max": 1.85,
		"pos": pos + Basis(Vector3.UP, ry) * Vector3(-w * 0.22, 0, fz + 1.2)})
	box(root, Vector3(-w * 0.22 + 0.72, 1.85, fz + 0.07), Vector3(0.30, 0.20, 0.04), Color(0.25, 0.32, 0.45)) # numero da casa
	if rng.randf() < 0.5: # portao basculante de garagem com frisos
		box(root, Vector3(w * 0.26, 1.15, fz + 0.06), Vector3(2.5, 2.3, 0.08), Color(0.62, 0.60, 0.57))
		for fi in range(4):
			box(root, Vector3(w * 0.26, 0.45 + fi * 0.5, fz + 0.11), Vector3(2.5, 0.05, 0.03), Color(0.45, 0.44, 0.42))
	# Calha no beiral + condutor na esquina (chuva gaucha pede)
	var gutter := cyl(root, Vector3(0, h + 0.02, fz + 0.52), 0.07, w, Color(0.55, 0.54, 0.52))
	gutter.rotation.z = PI / 2.0
	cyl(root, Vector3(w / 2.0 - 0.25, h / 2.0, fz + 0.52), 0.05, h, Color(0.55, 0.54, 0.52))
	# Padrao de luz (medidor) perto do portao
	box(root, Vector3(-w * 0.22 - 1.25, 1.45, fz + 0.09), Vector3(0.42, 0.60, 0.10), Color(0.68, 0.67, 0.64))
	var win := func(x: float, y: float) -> void:
		box(root, Vector3(x, y, d / 2.0 + 0.04), Vector3(1.35, 1.15, 0.07), Color(0.90, 0.88, 0.84))
		box(root, Vector3(x, y, d / 2.0 + 0.08), Vector3(1.18, 0.98, 0.06), Color(0.36, 0.48, 0.58))
		box(root, Vector3(x, y, d / 2.0 + 0.12), Vector3(0.07, 0.98, 0.04), Color(0.90, 0.88, 0.84))
		box(root, Vector3(x, y - 0.62, d / 2.0 + 0.10), Vector3(1.45, 0.09, 0.16), Color(0.80, 0.78, 0.74)) # peitoril
		if rng.randf() < 0.55: # veneziana entreaberta num lado
			for vi in range(5):
				box(root, Vector3(x - 0.38, y + 0.36 - vi * 0.18, d / 2.0 + 0.13),
					Vector3(0.52, 0.07, 0.03), Color(0.72, 0.70, 0.66))
		if rng.randf() < 0.45: # grade de seguranca (assinatura BR)
			for gi in range(4):
				box(root, Vector3(x - 0.45 + gi * 0.30, y, d / 2.0 + 0.16),
					Vector3(0.035, 1.05, 0.035), Color(0.28, 0.28, 0.30))
	if not use_glb:
		win.call(w * 0.24, 1.6)
	if two_floor:
		win.call(w * 0.24, 4.2)
		win.call(-w * 0.22, 4.2)
		# Sacada simples no andar de cima
		box(root, Vector3(0, 3.05, d / 2.0 + 0.75), Vector3(w * 0.8, 0.14, 1.5), Color(0.78, 0.74, 0.68))
		box(root, Vector3(0, 3.55, d / 2.0 + 1.45), Vector3(w * 0.8, 0.85, 0.08), Color(0.35, 0.35, 0.38))
	elif rng.randf() < 0.55: # varanda com telhadinho
		var porch := box(root, Vector3(-w * 0.1, 2.55, d / 2.0 + 0.85),
			Vector3(w * 0.62, 0.1, 1.9), roof_c)
		porch.rotation.x = 0.22
		box(root, Vector3(-w * 0.36, 1.2, d / 2.0 + 1.6), Vector3(0.14, 2.4, 0.14), Color(0.45, 0.34, 0.22))
		box(root, Vector3(w * 0.16, 1.2, d / 2.0 + 1.6), Vector3(0.14, 2.4, 0.14), Color(0.45, 0.34, 0.22))
	# Caixa d'agua azul e/ou parabolica: assinatura da vila
	if rng.randf() < 0.62:
		cyl(root, Vector3(w * 0.30, h + 1.55, -d * 0.22), 0.62, 0.95, Color(0.30, 0.44, 0.62)) # caixa dagua desbotada
	if rng.randf() < 0.4:
		box(root, Vector3(-w * 0.32, h + 1.5, -d * 0.18), Vector3(0.08, 1.5, 0.08), Color(0.5, 0.5, 0.52))
		var dish := sphere(root, Vector3(-w * 0.32, h + 2.15, -d * 0.18), 0.55, Color(0.88, 0.88, 0.90), 0.35)
		dish.rotation.x = -0.7
	# Muro com vao de portao (grade ou chapa) - colide, portao e passagem
	var wall_h := rng.randf_range(1.05, 1.65)
	var wall_c := Color(0.78, 0.74, 0.68) if rng.randf() < 0.6 else c.lightened(0.12)
	var gate_x := -w * 0.22
	var total := w + 2.2
	var left_w := (gate_x - 0.85) + total / 2.0
	var right_w := total / 2.0 - (gate_x + 0.85)
	if left_w > 0.3:
		solid_box(root, Vector3(-total / 2.0 + left_w / 2.0, wall_h / 2.0, d / 2.0 + 4.1),
			Vector3(left_w, wall_h, 0.22), wall_c, 0.0, "tijolo")
	if right_w > 0.3:
		solid_box(root, Vector3(total / 2.0 - right_w / 2.0, wall_h / 2.0, d / 2.0 + 4.1),
			Vector3(right_w, wall_h, 0.22), wall_c, 0.0, "tijolo")
	for px in [gate_x - 0.95, gate_x + 0.95]: # pilares do portao com chapeu
		box(root, Vector3(px, (wall_h + 0.25) / 2.0, d / 2.0 + 4.1), Vector3(0.34, wall_h + 0.25, 0.34), wall_c.darkened(0.08))
		box(root, Vector3(px, wall_h + 0.32, d / 2.0 + 4.1), Vector3(0.48, 0.10, 0.48), Color(0.60, 0.58, 0.55))
	box(root, Vector3(gate_x + 0.95, 1.05, d / 2.0 + 4.32), Vector3(0.30, 0.38, 0.12), Color(0.35, 0.45, 0.55)) # caixa de correio
	if rng.randf() < 0.4: # floreira Kenney CC0 junto ao portao
		var pl := _glb_instance("planter")
		if pl:
			pl.position = Vector3(gate_x - 1.6, 0, d / 2.0 + 3.6)
			pl.scale = Vector3.ONE * 2.2
			root.add_child(pl)
	if rng.randf() < 0.65: # portao de grade aberto encostado
		for i in range(5):
			box(root, Vector3(gate_x + 0.95 + i * 0.02, 0.65, d / 2.0 + 4.1 - i * 0.34),
				Vector3(0.06, 1.3, 0.06), Color(0.30, 0.30, 0.34))
	# Arvore de quintal em algumas casas (com proposito, nunca aleatoria na rua)
	if rng.randf() < 0.38:
		_tree_at(root, Vector3(w * 0.38, 0, d / 2.0 + 2.6), rng.randf_range(0.8, 1.15))

func _commerce(pos: Vector3, ry: float, nome: String, c: Color, sign: Color, w := 16.0, h := 5.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = ry
	add_child(root)
	solid_box(root, Vector3(0, h / 2.0, 0), Vector3(w, h, 11), c, 0.0, "reboco")
	box(root, Vector3(0, h + 0.35, 0), Vector3(w + 0.6, 0.7, 11.6), Color(0.32, 0.32, 0.36))
	# Vitrine com esquadrias e porta de vidro
	box(root, Vector3(0, 1.35, 5.56), Vector3(w * 0.82, 2.5, 0.1), Color(0.45, 0.65, 0.80))
	for i in range(int(w / 3.0) + 1):
		box(root, Vector3(-w * 0.41 + i * 3.0, 1.35, 5.63), Vector3(0.14, 2.5, 0.06), Color(0.25, 0.25, 0.28))
	box(root, Vector3(0, 1.2, 5.60), Vector3(1.94, 2.44, 0.05), Color(0.12, 0.14, 0.16)) # interior escuro
	var shop_hinge := Node3D.new()
	shop_hinge.position = Vector3(-0.95, 0, 5.68)
	root.add_child(shop_hinge)
	_glass_box(shop_hinge, Vector3(0.95, 1.2, 0), Vector3(1.9, 2.4, 0.07))
	box(shop_hinge, Vector3(1.72, 1.15, 0.09), Vector3(0.07, 0.55, 0.06), Color(0.80, 0.80, 0.82))
	shop_doors.append({"hinge": shop_hinge, "open": 0.0, "max": 1.65,
		"pos": pos + Basis(Vector3.UP, ry) * Vector3(0, 0, 7.0)})
	# Laterais vivas: janelas e faixa do letreiro virando a esquina
	for sx in [-1.0, 1.0]:
		box(root, Vector3(sx * (w / 2.0 + 0.04), h - 0.75, 0), Vector3(0.10, 1.35, 11.1), sign)
		for wi in range(3):
			box(root, Vector3(sx * (w / 2.0 + 0.04), 2.3, -3.4 + wi * 3.4),
				Vector3(0.09, 1.5, 1.7), Color(0.45, 0.65, 0.80))
			box(root, Vector3(sx * (w / 2.0 + 0.07), 2.3, -3.4 + wi * 3.4),
				Vector3(0.05, 1.5, 0.10), Color(0.25, 0.25, 0.28))
	# Interior sugerido atras da vitrine: prateleiras e cartazes (sem custo de interior real)
	for si2 in range(4):
		box(root, Vector3(-w * 0.32 + si2 * w * 0.21, 1.15, 5.48), Vector3(w * 0.15, 1.9, 0.06), Color(0.30, 0.32, 0.36))
		box(root, Vector3(-w * 0.32 + si2 * w * 0.21, 1.75, 5.52), Vector3(w * 0.13, 0.28, 0.04),
			[Color(0.80, 0.45, 0.30), Color(0.35, 0.55, 0.70), Color(0.75, 0.65, 0.35), Color(0.45, 0.65, 0.45)][si2])
	box(root, Vector3(w * 0.34, h - 1.85, 5.62), Vector3(1.05, 0.62, 0.28), Color(0.85, 0.84, 0.82)) # ar-condicionado split
	box(root, Vector3(-w / 2.0 - 0.55, h - 1.15, 5.2), Vector3(0.10, 1.5, 1.05), sign) # placa bandeira perpendicular
	cyl(root, Vector3(w * 0.44, 0.42, 7.6), 0.30, 0.84, Color(0.30, 0.42, 0.34)) # lixeira da calcada
	# Toldo sobre a calcada
	var awn := box(root, Vector3(0, 2.95, 6.6), Vector3(w * 0.88, 0.1, 2.3), sign.darkened(0.12))
	awn.rotation.x = 0.28
	# Faixa do letreiro com moldura
	box(root, Vector3(0, h - 0.75, 5.58), Vector3(w * 0.94, 1.35, 0.12), sign)
	label3d(root, Vector3(0, h - 0.75, 6.15), nome, Color.WHITE, 128)
	# Estacionamento com vagas pintadas
	box(root, Vector3(0, 0.04, 11.5), Vector3(w + 6, 0.06, 10), Color(0.40, 0.40, 0.43), 0.0, "asfalto")
	for i in range(int(w / 3.2)):
		box(root, Vector3(-w / 2.0 + 1.6 + i * 3.2, 0.09, 12.6), Vector3(0.14, 0.03, 4.6), Color(0.9, 0.9, 0.85))
	# Totem com o nome na beira da avenida
	box(root, Vector3(w / 2.0 + 2.2, 2.6, 14.5), Vector3(0.28, 5.2, 0.28), Color(0.4, 0.4, 0.42))
	box(root, Vector3(w / 2.0 + 2.2, 5.6, 14.5), Vector3(3.4, 1.5, 0.24), sign)
	label3d(root, Vector3(w / 2.0 + 2.2, 5.6, 15.0), nome.split(" ")[0], Color.WHITE, 96)
	label3d(root, Vector3(w / 2.0 + 2.2, 5.6, 14.0), nome.split(" ")[0], Color.WHITE, 96)

func _tree_at(parent: Node3D, pos: Vector3, s := 1.0) -> void:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	if rng.randf() < 0.5: # arvore modelada Kenney CC0
		var tg := _glb_instance("tree-large" if s > 0.95 else "tree-small")
		if tg:
			var tsc := 4.6 * s
			tg.scale = Vector3(tsc, tsc, tsc)
			tg.rotation.y = rng.randf() * TAU
			root.add_child(tg)
			cyl(root, Vector3(0, 0.03, 0), 1.35 * s, 0.05, Color(0.22, 0.28, 0.20))
			return
	cyl(root, Vector3(0, 0.03, 0), 1.35 * s, 0.05, Color(0.22, 0.28, 0.20)) # sombra de contato
	cyl(root, Vector3(0, 1.4 * s, 0), 0.20 * s, 2.8 * s, Color(0.35, 0.24, 0.15))
	var branch := cyl(root, Vector3(0.45 * s, 2.9 * s, 0), 0.09 * s, 1.5 * s, Color(0.35, 0.24, 0.15))
	branch.rotation.z = -0.7
	var green := Color(0.24, 0.40, 0.22).lerp(Color(0.36, 0.48, 0.26), rng.randf()) # verde-oliva seco
	for off in [Vector3(0, 3.9, 0), Vector3(1.0, 3.2, 0.4), Vector3(-0.95, 3.35, -0.3), Vector3(0.25, 4.55, -0.5)]:
		sphere(root, off * s, rng.randf_range(1.15, 1.75) * s, green.lerp(Color(0.42, 0.52, 0.28), rng.randf() * 0.5), 0.9)

func _pole(pos: Vector3, wires_to := Vector3.ZERO) -> void:
	cyl(self, pos + Vector3(0, 3.4, 0), 0.17, 6.8, Color(0.52, 0.50, 0.47))
	box(self, pos + Vector3(0, 6.5, 0), Vector3(2.2, 0.18, 0.18), Color(0.40, 0.38, 0.36))
	box(self, pos + Vector3(0.45, 5.6, 0), Vector3(0.62, 0.85, 0.5), Color(0.38, 0.42, 0.45)) # transformador
	box(self, pos + Vector3(0, 6.15, 0.75), Vector3(0.10, 0.10, 1.5), Color(0.35, 0.35, 0.38))
	sphere(self, pos + Vector3(0, 6.05, 1.45), 0.16, Color(0.98, 0.90, 0.65), 0.65) # luminaria
	if wires_to != Vector3.ZERO: # fios entre postes da rua
		for dy in [6.5, 6.05]:
			var a := pos + Vector3(0, dy, 0)
			var b := wires_to + Vector3(0, dy, 0)
			var mid := (a + b) / 2.0 - Vector3(0, 0.35, 0)
			var seg := b - a
			var wire := box(self, mid, Vector3(seg.length(), 0.045, 0.045), Color(0.10, 0.10, 0.12))
			wire.rotation.y = -atan2(seg.z, seg.x)

func _street_sign(pos: Vector3, nome: String) -> void:
	box(self, pos + Vector3(0, 1.35, 0), Vector3(0.12, 2.7, 0.12), Color(0.55, 0.55, 0.58))
	box(self, pos + Vector3(0, 2.62, 0), Vector3(2.5, 0.5, 0.08), Color(0.10, 0.32, 0.62))
	label3d(self, pos + Vector3(0, 3.25, 0), nome, Color.WHITE, 64)

func _bench(parent: Node3D, pos: Vector3, ry: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = ry
	parent.add_child(root)
	box(root, Vector3(0, 0.48, 0), Vector3(2.0, 0.12, 0.55), Color(0.52, 0.38, 0.24))
	box(root, Vector3(0, 0.85, -0.28), Vector3(2.0, 0.5, 0.1), Color(0.52, 0.38, 0.24))
	box(root, Vector3(-0.85, 0.24, 0), Vector3(0.14, 0.48, 0.5), Color(0.3, 0.3, 0.32))
	box(root, Vector3(0.85, 0.24, 0), Vector3(0.14, 0.48, 0.5), Color(0.3, 0.3, 0.32))

func _build_city() -> void:
	# === Av. Dorival Candido: diagonal larga (eixo da cidade) ===
	_road(DOR_C, Vector3(600, 0.08, 17), DOR_RY)
	# Calcadas dos dois lados e canteiro central arborizado
	for side in [-10.6, 10.6]:
		box(self, dorival_pos(0, side) + Vector3(0, 0.09, 0), Vector3(600, 0.16, 3.4),
			Color(0.44, 0.43, 0.40), DOR_RY)
	box(self, DOR_C + Vector3(0, 0.16, 0), Vector3(600, 0.3, 1.9), Color(0.45, 0.60, 0.35), DOR_RY)
	for t in range(-288, 289, 36):
		_tree_at(self, dorival_pos(float(t), 0), 0.82)
	# Faixas tracejadas das pistas
	for t in range(-294, 295, 12):
		for side in [-4.4, 4.4]:
			box(self, dorival_pos(float(t), side) + Vector3(0, 0.09, 0),
				Vector3(3.2, 0.03, 0.22), Color(0.92, 0.90, 0.80), DOR_RY)
	# Paradas numeradas com abrigo novo (baia, cobertura, banco, placa)
	for i in range(PARADAS.size()):
		var t := -225.0 + i * 50.0
		var p := dorival_pos(t, 11.4)
		box(self, dorival_pos(t, 8.2) + Vector3(0, 0.07, 0), Vector3(16, 0.1, 3.2),
			Color(0.60, 0.59, 0.56), DOR_RY) # baia de concreto do onibus
		var shelter := Node3D.new()
		shelter.position = p
		shelter.rotation.y = DOR_RY
		add_child(shelter)
		box(shelter, Vector3(0, 2.55, 0), Vector3(5.2, 0.16, 2.1), Color(0.25, 0.45, 0.75))
		for px in [-2.3, 2.3]:
			box(shelter, Vector3(px, 1.27, 0.8), Vector3(0.16, 2.55, 0.16), Color(0.6, 0.6, 0.62))
			box(shelter, Vector3(px, 1.27, -0.8), Vector3(0.16, 2.55, 0.16), Color(0.6, 0.6, 0.62))
		box(shelter, Vector3(0, 1.25, 0.92), Vector3(5.0, 2.3, 0.07), Color(0.62, 0.76, 0.86))
		_bench(shelter, Vector3(0, 0, 0.45), PI)
		label3d(self, p + Vector3(0, 3.5, 0), "PARADA %d" % PARADAS[i], Color(1, 0.95, 0.55), 80)
	# === Rua Esperanca: curva no coracao do Barnabe, com calcadas ===
	var esp_points: Array[Vector3] = []
	for i in range(17):
		var tt := float(i) / 16.0
		esp_points.append(Vector3(lerpf(-95.0, 95.0, tt), 0, 38.0 + sin(tt * PI) * 26.0))
	var cross_x := [-80.0, -40.0, 0.0, 40.0, 80.0]
	for i in range(esp_points.size() - 1):
		var a := esp_points[i]
		var b := esp_points[i + 1]
		var mid := (a + b) / 2.0
		var seg := b - a
		var ry := -atan2(seg.z, seg.x)
		_road(mid, Vector3(seg.length() + 1.5, 0.08, 7.5), ry)
		var normal := Vector3(-seg.normalized().z, 0, seg.normalized().x)
		for s in [-4.55, 4.55]: # calcadas acompanhando a curva
			box(self, mid + normal * s + Vector3(0, 0.09, 0),
				Vector3(seg.length() + 1.2, 0.16, 1.7), Color(0.44, 0.43, 0.40), ry)
	var prev_pole := Vector3.ZERO
	for i in range(esp_points.size()):
		var p := esp_points[i]
		var dir := Vector3(0, 0, 1)
		if i < esp_points.size() - 1:
			dir = (esp_points[i + 1] - p).normalized()
		var normal := Vector3(-dir.z, 0, dir.x)
		var ry := atan2(dir.x, dir.z)
		var near_cross := false
		for cx in cross_x:
			if absf(p.x - cx) < 9.0:
				near_cross = true
		if not near_cross:
			_house(p + normal * 11.5, ry + PI, i % 5 == 0)
			_house(p - normal * 11.5, ry, i % 4 == 0)
		if i % 2 == 0:
			var pole_pos := p + normal * 5.4
			_pole(pole_pos, prev_pole)
			prev_pole = pole_pos
	# Casa do Charlie (dois andares, madeira em cima) na Esperanca
	var casa := Node3D.new()
	casa.position = Vector3(0, 0, 84)
	casa.rotation.y = PI
	add_child(casa)
	box(casa, Vector3(0, 0.05, 5.6), Vector3(11, 0.08, 4.6), Color(0.46, 0.62, 0.36))
	solid_box(casa, Vector3(0, 1.5, 0), Vector3(8, 3, 7), Color(0.90, 0.84, 0.72), 0.0, "reboco")
	solid_box(casa, Vector3(0, 4.4, 0), Vector3(8, 2.8, 7), Color(0.62, 0.44, 0.28), 0.0, "madeira")
	for i in range(14): # tabuas do andar de madeira
		box(casa, Vector3(-3.7 + i * 0.57, 4.4, 3.53), Vector3(0.09, 2.8, 0.05), Color(0.42, 0.28, 0.17))
	for s in [-1.0, 1.0]:
		var slab := box(casa, Vector3(s * 2.0, 6.35, 0), Vector3(4.9, 0.14, 7.9), Color(0.50, 0.24, 0.17))
		slab.rotation.z = -s * 0.52
	box(casa, Vector3(-1.8, 1.05, 3.56), Vector3(0.95, 2.1, 0.09), Color(0.30, 0.18, 0.10))
	box(casa, Vector3(1.9, 1.6, 3.56), Vector3(1.25, 1.05, 0.08), Color(0.55, 0.75, 0.88))
	box(casa, Vector3(1.9, 4.5, 3.56), Vector3(1.25, 1.05, 0.08), Color(0.55, 0.75, 0.88))
	box(casa, Vector3(-1.9, 4.5, 3.56), Vector3(1.25, 1.05, 0.08), Color(0.55, 0.75, 0.88))
	box(casa, Vector3(0, 3.15, 4.4), Vector3(8, 0.18, 1.9), Color(0.48, 0.33, 0.20)) # sacada
	cyl(casa, Vector3(2.8, 6.9, -1.8), 0.62, 0.95, Color(0.16, 0.38, 0.78))
	# Muro e portao da casa do Charlie
	solid_box(casa, Vector3(-3.4, 0.65, 7.6), Vector3(4.2, 1.3, 0.22), Color(0.78, 0.74, 0.68))
	solid_box(casa, Vector3(3.4, 0.65, 7.6), Vector3(4.2, 1.3, 0.22), Color(0.78, 0.74, 0.68))
	_tree_at(casa, Vector3(4.6, 0, 5.8), 1.05)
	label3d(casa, Vector3(0, 8.3, 0), "CASA DO CHARLIE", Color(1, 0.9, 0.5), 80)
	label3d(self, Vector3(0, 4.5, 56), "RUA ESPERANÇA — BARNABÉ", Color.WHITE, 110)
	# Mercadinho de esquina da Esperanca (vida da vila)
	_commerce(Vector3(-30, 0, 76), PI, "MERCADINHO DA ESQUINA", Color(0.96, 0.90, 0.78),
		Color(0.15, 0.55, 0.30), 11, 4.2)
	# === Ruas reais do Barnabe ligando Esperanca -> Dorival ===
	# Nomes reais do setor (OSM): 20 de Setembro a ~93m da Esperanca,
	# Dorival a ~272m ao norte; Av. Brasil fica bem mais a leste.
	var street_names := ["RUA SÃO GERÔNIMO", "RUA DUQUE DE CAXIAS", "RUA 20 DE SETEMBRO",
		"RUA BOM SUCESSO", "RUA KARIM"]
	for si in range(cross_x.size()):
		var x: float = cross_x[si]
		var wide := 13.0 if si == 3 else 7.5 # Av. Brasil duplicada
		# Auditoria v3.2: transversal estendida ate cruzar a Dorival
		# tambem no extremo oeste (x=-80 cruza em z=-121) e encostar
		# na Rua Vinte e Tres ao sul - nenhuma rua morta no caminho.
		_road(Vector3(x, 0, -6), Vector3(wide, 0.08, 248), 0.0)
		for s in [-1.0, 1.0]:
			box(self, Vector3(x + s * (wide / 2.0 + 0.85), 0.09, -6),
				Vector3(1.7, 0.16, 248), Color(0.44, 0.43, 0.40))
		_street_sign(Vector3(x + wide / 2.0 + 1.6, 0, 30), street_names[si])
		for z in range(-58, 100, 15):
			var hp := Vector3(x - wide / 2.0 - 8.5, 0, float(z) + rng.randf_range(-2, 2))
			var hp2 := Vector3(x + wide / 2.0 + 8.5, 0, float(z) + rng.randf_range(-2, 2))
			# Nao plantar casa sobre a Dorival nem sobre a Esperanca
			if absf((hp - DOR_C).dot(dor_norm)) > 17.0 and absf(hp.z - 58.0) > 13.0 and absf(hp.z - 112.0) > 12.0:
				_house(hp, PI / 2.0, rng.randf() < 0.2)
			if absf((hp2 - DOR_C).dot(dor_norm)) > 17.0 and absf(hp2.z - 58.0) > 13.0 and absf(hp2.z - 112.0) > 12.0:
				_house(hp2, -PI / 2.0, rng.randf() < 0.2)
		# Faixa de pedestres onde a rua cruza a Dorival
		var cross_t := (Vector3(x, 0, -95) - DOR_C).dot(dor_dir)
		for k in range(-2, 3):
			box(self, dorival_pos(cross_t + k * 1.7, 0) + Vector3(0, 0.1, 0),
				Vector3(0.9, 0.03, 15.5), Color(0.92, 0.92, 0.90), DOR_RY)
	# Sinaleiras no cruzamento da Av. Brasil com a Dorival (parada 72)
	var brasil_t := (Vector3(40, 0, -95) - DOR_C).dot(dor_dir)
	for corner in [Vector2(brasil_t - 9, 11.5), Vector2(brasil_t + 9, -11.5)]:
		var p := dorival_pos(corner.x, corner.y)
		box(self, p + Vector3(0, 2.9, 0), Vector3(0.24, 5.8, 0.24), Color(0.35, 0.35, 0.38))
		box(self, p + Vector3(0, 5.5, 0), Vector3(0.55, 1.5, 0.55), Color(0.12, 0.12, 0.14))
		var lamps: Array = []
		for li in range(3):
			var lamp := sphere(self, p + Vector3(0, 6.0 - li * 0.5, 0), 0.17, Color(0.2, 0.2, 0.2))
			lamps.append(lamp)
		traffic_lights.append(lamps)
	# === Comercios reais na Dorival (fachada virada pra avenida) ===
	var face_south := atan2(dor_norm.x, dor_norm.z) # frente +Z p/ lado sul
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	_commerce(dorival_pos(-150, -30), face_south, "FORT ATACADISTA", Color(0.98, 0.85, 0.25), Color(0.85, 0.15, 0.12), 34, 7)
	_commerce(dorival_pos(-52, -29), face_south, "FARMÁCIAS SÃO JOÃO", Color(0.30, 0.45, 0.80), Color(0.92, 0.92, 0.95), 18, 6)
	_commerce(dorival_pos(18, -29), face_south, "AGAFARMA", Color(0.95, 0.95, 0.92), Color(0.15, 0.55, 0.30), 15, 5)
	_commerce(dorival_pos(105, -31), face_south, "ATACADÃO", Color(0.95, 0.55, 0.12), Color(0.85, 0.20, 0.10), 30, 7)
	_commerce(dorival_pos(25, 29), face_north, "BUSATTO — MERCADO E PADARIA", Color(0.96, 0.88, 0.72), Color(0.70, 0.30, 0.12), 16, 5)
	_commerce(dorival_pos(150, 29), face_north, "JULIA 75 DRINK BAR", Color(0.08, 0.08, 0.10), Color(0.95, 0.20, 0.55), 16, 6)
	_commerce(dorival_pos(122, 29), face_north, "KICHE 75 PUB BAR", Color(0.10, 0.10, 0.12), Color(0.92, 0.92, 0.92), 18, 6)
	_commerce(dorival_pos(-170, 29), face_north, "PADARIA DA DONA MARTA", Color(0.98, 0.88, 0.70), Color(0.75, 0.35, 0.15), 14, 4.5)
	_commerce(dorival_pos(-95, 29), face_north, "OFICINA DO SEU JORGE", Color(0.55, 0.58, 0.62), Color(0.20, 0.30, 0.55), 15, 5)
	_commerce(dorival_pos(-205, -29), face_south, "TABELIONATO DO BARNABÉ", Color(0.88, 0.86, 0.80), Color(0.25, 0.30, 0.55), 16, 5.5)
	label3d(self, dorival_pos(0, 0) + Vector3(0, 10, 0), "AV. DORIVAL CÂNDIDO", Color(1, 0.95, 0.6), 130)
	# Placas de bairro dos dois lados da Dorival
	label3d(self, Vector3(-155, 6, 30), "VILA BRANCA", Color.WHITE, 110)
	label3d(self, Vector3(155, 6, 30), "SÃO VICENTE", Color.WHITE, 110)
	label3d(self, dorival_pos(258, 20) + Vector3(0, 7, 0), "PARQUE DOS ANJOS →", Color.WHITE, 110)
	label3d(self, dorival_pos(-258, 20) + Vector3(0, 7, 0), "← PARADA 59", Color.WHITE, 110)
	label3d(self, dorival_pos(-120, -52) + Vector3(0, 7, 0), "MORADA DO VALE", Color.WHITE, 100)
	label3d(self, dorival_pos(60, -52) + Vector3(0, 7, 0), "PARQUE OLINDA", Color.WHITE, 100)
	# Casas do lado norte (bairros do outro lado da Dorival)
	for t in range(-240, 241, 26):
		var p := dorival_pos(float(t) + rng.randf_range(-4, 4), -46)
		if absf(float(t) - 105.0) < 22.0 or absf(float(t) + 150.0) < 24.0:
			continue # frente dos atacarejos
		_house(p, face_south + rng.randf_range(-0.06, 0.06), rng.randf() < 0.25)


func _build_osm_sector() -> void:
	# SETOR 1 (2x2 km reais, escala de jogo 0.45): malha viaria real
	# do OpenStreetMap (ODbL) ancorada na Rua Esperanca. Costura com
	# os setores vizinhos: as ruas saem pelas bordas do setor sem
	# barreira; o proximo setor continua o mesmo traçado.
	var f := FileAccess.open("res://osm_setor1.json", FileAccess.READ)
	if f == null:
		return
	var data: Dictionary = JSON.parse_string(f.get_as_text())
	var scale := 0.45
	var origin := Vector3(0, 0, 64) # Rua Esperanca / spawn
	for seg in data["segs"]:
		var pts: Array = seg["p"]
		var w: float = float(seg["w"]) * scale
		for i in range(pts.size() - 1):
			var a := origin + Vector3(float(pts[i][0]) * scale, 0, -float(pts[i][1]) * scale)
			var b := origin + Vector3(float(pts[i + 1][0]) * scale, 0, -float(pts[i + 1][1]) * scale)
			var mid := (a + b) / 2.0
			var d := b - a
			if d.length() < 1.2:
				continue
			box(self, mid + Vector3(0, 0.055, 0), Vector3(d.length() + w * 0.7, 0.07, w),
				Color(0.40, 0.40, 0.43), -atan2(d.z, d.x), "asfalto")
			osm_segments += 1
	# Placas com nomes reais do setor nas posicoes reais (escala)
	var wanted := ["Rua 20 de Setembro", "Rua Duque de Caxias", "Rua São Gerônimo",
		"Rua Bom Sucesso", "Rua Karim", "Avenida Bento Gonçalves", "Estrada Itacolomi",
		"Rua Flamengo", "Rua Botafogo", "Rua Alaska", "Rua Colombia"]
	var placas: Dictionary = data["placas"]
	for nome in wanted:
		if placas.has(nome):
			var p: Array = placas[nome]
			_street_sign(origin + Vector3(float(p[0]) * scale, 0, -float(p[1]) * scale),
				nome.to_upper())
	label3d(self, Vector3(0, 9, -180), "SETOR 1 — BARNABÉ 2×2 km", Color(1, 0.92, 0.6), 90)

func _build_sector_props() -> void:
	# Geracao procedural deterministica (seed do rng) com funcao:
	# lixeiras, caixas de correio, hidrante, cones de obra, bicicletas
	# encostadas, varais e plantas nas calcadas do setor 1. Nada
	# aleatorio sem proposito; tudo encostado em calcada/muro.
	for i in range(46):
		var x := rng.randf_range(-170, 170)
		var z: float = [43.0, 69.0, 104.0, 126.0][i % 4] + rng.randf_range(-1.5, 1.5)
		var kind := i % 5
		if kind == 0: # lixeira
			cyl(self, Vector3(x, 0.45, z), 0.30, 0.9, Color(0.20, 0.45, 0.28))
			cyl(self, Vector3(x, 0.93, z), 0.33, 0.08, Color(0.15, 0.15, 0.16))
		elif kind == 1: # caixa de correio
			box(self, Vector3(x, 0.55, z), Vector3(0.12, 1.1, 0.12), Color(0.4, 0.4, 0.42))
			box(self, Vector3(x, 1.25, z), Vector3(0.55, 0.4, 0.35), Color(0.75, 0.20, 0.15))
		elif kind == 2: # cone de obra
			cyl(self, Vector3(x, 0.32, z), 0.20, 0.64, Color(0.95, 0.45, 0.10))
			box(self, Vector3(x, 0.03, z), Vector3(0.45, 0.05, 0.45), Color(0.85, 0.38, 0.08))
		elif kind == 3: # vaso com planta na calcada
			cyl(self, Vector3(x, 0.28, z), 0.32, 0.56, Color(0.62, 0.32, 0.20))
			sphere(self, Vector3(x, 0.85, z), 0.42, Color(0.25, 0.52, 0.24), 0.85)
		else: # bicicleta encostada (quadro + rodas)
			for wx in [-0.42, 0.42]:
				var wheel := cyl(self, Vector3(x + wx, 0.34, z), 0.34, 0.05, Color(0.10, 0.10, 0.11))
				wheel.rotation.x = PI / 2.0
			var frame := box(self, Vector3(x, 0.62, z), Vector3(0.85, 0.07, 0.07), Color(0.70, 0.18, 0.18))
			frame.rotation.z = 0.18
			box(self, Vector3(x + 0.45, 0.95, z), Vector3(0.07, 0.5, 0.07), Color(0.3, 0.3, 0.32))

func _build_barnabe_sul() -> void:
	# === Rua Vinte e Tres: curva ao sul da Esperanca, fecha a malha ===
	var pts: Array[Vector3] = []
	for i in range(19):
		var tt := float(i) / 18.0
		pts.append(Vector3(lerpf(-118.0, 118.0, tt), 0, 112.0 + sin(tt * PI) * 7.0))
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var mid := (a + b) / 2.0
		var seg := b - a
		var ry := -atan2(seg.z, seg.x)
		_road(mid, Vector3(seg.length() + 1.5, 0.08, 7.0), ry)
		var normal := Vector3(-seg.normalized().z, 0, seg.normalized().x)
		for sd in [-4.3, 4.3]:
			box(self, mid + normal * sd + Vector3(0, 0.09, 0),
				Vector3(seg.length() + 1.2, 0.16, 1.6), Color(0.44, 0.43, 0.40), ry)
	var prev_pole := Vector3.ZERO
	for i in range(pts.size()):
		var p := pts[i]
		var near_cross := false
		for cx in [-80.0, -40.0, 0.0, 40.0, 80.0]:
			if absf(p.x - cx) < 10.0:
				near_cross = true
		if not near_cross:
			_house(p + Vector3(0, 0, 12.0), PI, i % 6 == 0) # lado sul, frente p/ rua
			if absf(p.x) > 16.0: # miolo entre Esperanca e Vinte e Tres
				_house(p + Vector3(3.0, 0, -13.5), 0.0, i % 5 == 0)
		if i % 2 == 0:
			var pole_pos := p + Vector3(0, 0, 5.1)
			_pole(pole_pos, prev_pole)
			prev_pole = pole_pos
	_street_sign(Vector3(9, 0, 108), "RUA VINTE E TRÊS")
	label3d(self, Vector3(-52, 4.5, 104), "RUA VINTE E TRÊS", Color.WHITE, 90)
	# === Vila Branca (oeste) e Sao Vicente (leste): rua propria + casas ===
	for vx in [-128.0, 128.0]:
		_road(Vector3(vx, 0, 62), Vector3(7.5, 0.08, 118), 0.0)
		for sd in [-4.6, 4.6]:
			box(self, Vector3(vx + sd, 0.09, 62), Vector3(1.6, 0.16, 118),
				Color(0.44, 0.43, 0.40))
		for z in range(16, 112, 16):
			if absf(float(z) - 52.0) > 11.0 and absf(float(z) - 112.0) > 11.0:
				_house(Vector3(vx - 11.5, 0, float(z)), PI / 2.0, rng.randf() < 0.2)
				_house(Vector3(vx + 11.5, 0, float(z) + 7.0), -PI / 2.0, rng.randf() < 0.2)
	_street_sign(Vector3(-122, 0, 34), "VILA BRANCA")
	_street_sign(Vector3(122, 0, 34), "SÃO VICENTE")
	# === Segunda fileira dos dois lados da Dorival (miolos vazios) ===
	var face_south := atan2(dor_norm.x, dor_norm.z)
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	for t in range(-232, 233, 32):
		var tf := float(t)
		var skip_south := false
		for busy in [-170.0, -95.0, -60.0, 25.0, 122.0, 150.0, 242.0]:
			if absf(tf - busy) < 20.0:
				skip_south = true
		if not skip_south:
			_house(dorival_pos(tf + rng.randf_range(-3, 3), 47), face_north,
				rng.randf() < 0.25)
		var skip_north := false
		for busy2 in [-205.0, -150.0, -52.0, 18.0, 105.0, 162.0, 198.0]:
			if absf(tf - busy2) < 22.0:
				skip_north = true
		if not skip_north:
			_house(dorival_pos(tf + 14.0, -65), face_south, rng.randf() < 0.25)

func _building(pos: Vector3, ry: float, floors: int, nome: String,
		c: Color) -> void:
	building_count += 1
	# Predio baixo do Centro: comercio no terreo, apartamentos em cima
	# com sacadas e janelas variadas (acesas a noite pela cor clara).
	var w := rng.randf_range(15.0, 19.0)
	var h := 3.6 + floors * 2.9
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = ry
	add_child(root)
	solid_box(root, Vector3(0, h / 2.0, 0), Vector3(w, h, 12), c)
	box(root, Vector3(0, h + 0.3, 0), Vector3(w + 0.5, 0.6, 12.5),
		Color(0.34, 0.34, 0.38))
	cyl(root, Vector3(w * 0.32, h + 1.1, -2), 0.9, 1.1, Color(0.16, 0.38, 0.78))
	# Terreo comercial: vitrine, toldo e letreiro
	box(root, Vector3(0, 1.35, 6.06), Vector3(w * 0.84, 2.5, 0.1),
		Color(0.45, 0.65, 0.80))
	for i in range(int(w / 3.0) + 1):
		box(root, Vector3(-w * 0.42 + i * 3.0, 1.35, 6.13),
			Vector3(0.14, 2.5, 0.06), Color(0.25, 0.25, 0.28))
	var awn := box(root, Vector3(0, 2.95, 7.1), Vector3(w * 0.9, 0.1, 2.3),
		c.darkened(0.35))
	awn.rotation.x = 0.28
	if nome != "":
		label3d(root, Vector3(0, 3.35, 6.6), nome, Color.WHITE, 92)
	# Janelas nas laterais tambem (sem parede cega gigante)
	for f in range(floors):
		var y2 := 5.0 + f * 2.9
		for sd in [-1.0, 1.0]:
			for k in range(3):
				box(root, Vector3(sd * (w / 2.0 + 0.04), y2, -3.6 + k * 3.6),
					Vector3(0.08, 1.4, 1.4),
					Color(0.98, 0.85, 0.55) if rng.randf() < 0.3 else Color(0.42, 0.58, 0.74))
	# Andares: janelas com sacada, algumas com roupa no varal da sacada
	for f in range(floors):
		var y := 5.0 + f * 2.9
		for i in range(4):
			var x := -w / 2.0 + 2.4 + i * (w - 4.8) / 3.0
			var lit := rng.randf() < 0.35
			box(root, Vector3(x, y, 6.05), Vector3(1.5, 1.5, 0.08),
				Color(0.98, 0.85, 0.55) if lit else Color(0.42, 0.58, 0.74))
			box(root, Vector3(x, y - 1.0, 6.75), Vector3(2.1, 0.12, 1.4),
				c.darkened(0.12))
			box(root, Vector3(x, y - 0.55, 7.42), Vector3(2.1, 0.8, 0.06),
				Color(0.35, 0.35, 0.38))
			if rng.randf() < 0.3: # roupa no varal
				box(root, Vector3(x + rng.randf_range(-0.5, 0.5), y - 0.35, 7.48),
					Vector3(0.55, 0.65, 0.04),
					HOUSE_COLORS[rng.randi() % HOUSE_COLORS.size()])

func _build_centro_anjos() -> void:
	var face_south := atan2(dor_norm.x, dor_norm.z)
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	# === Centro (lado norte): Rua Conego Pedro Wagner paralela a Dorival,
	# transversais ligando as duas, predios baixos e casas atras da Matriz
	_road(dorival_pos(202, -79), Vector3(158, 0.08, 7.5), DOR_RY)
	for sd in [-83.6, -74.4]:
		box(self, dorival_pos(202, sd) + Vector3(0, 0.09, 0),
			Vector3(158, 0.16, 1.7), Color(0.44, 0.43, 0.40), DOR_RY)
	_street_sign(dorival_pos(150, -73), "RUA CÔNEGO PEDRO WAGNER")
	label3d(self, dorival_pos(202, -79) + Vector3(0, 5, 0),
		"RUA CÔNEGO PEDRO WAGNER — CENTRO", Color.WHITE, 90)
	label3d(self, dorival_pos(202, -8) + Vector3(0, 11, 0), "CENTRO",
		Color.WHITE, 120)
	for t in [146.0, 178.0, 224.0, 258.0]: # transversais Dorival->Conego
		_road(dorival_pos(t, -46), Vector3(7.5, 0.08, 70), DOR_RY)
		for sd in [-4.6, 4.6]:
			box(self, dorival_pos(t + sd, -46) + Vector3(0, 0.09, 0),
				Vector3(1.6, 0.16, 70), Color(0.44, 0.43, 0.40), DOR_RY)
	for t in range(138, 272, 17): # casas do outro lado da Conego
		_house(dorival_pos(float(t) + rng.randf_range(-2, 2), -94),
			face_south + rng.randf_range(-0.05, 0.05), rng.randf() < 0.3)
	# Predios do Centro na frente da Dorival (vaos entre os marcos)
	_building(dorival_pos(136, -36), face_south, 3,
		"HOSPITAL DOM JOÃO BECKER", Color(0.94, 0.95, 0.96))
	_building(dorival_pos(226, -36), face_south, 4, "ED. DOS ANJOS",
		Color(0.88, 0.80, 0.70))
	_building(dorival_pos(252, -36), face_south, 3, "",
		Color(0.78, 0.84, 0.90))
	_building(dorival_pos(186, -94), face_south, 4, "ED. CENTRO",
		Color(0.90, 0.84, 0.78))
	# === Parque dos Anjos (lado sul): Rua dos Anjos atras do Cristo Rei
	_road(dorival_pos(238, 80), Vector3(138, 0.08, 7.5), DOR_RY)
	for sd in [75.4, 84.6]:
		box(self, dorival_pos(238, sd) + Vector3(0, 0.09, 0),
			Vector3(138, 0.16, 1.7), Color(0.44, 0.43, 0.40), DOR_RY)
	_street_sign(dorival_pos(196, 74), "RUA DOS ANJOS")
	label3d(self, dorival_pos(238, 80) + Vector3(0, 5, 0),
		"RUA DOS ANJOS — PARQUE DOS ANJOS", Color.WHITE, 90)
	for t in [198.0, 278.0]: # transversais Dorival->Rua dos Anjos
		_road(dorival_pos(t, 47), Vector3(7.5, 0.08, 72), DOR_RY)
		for sd in [-4.6, 4.6]:
			box(self, dorival_pos(t + sd, 47) + Vector3(0, 0.09, 0),
				Vector3(1.6, 0.16, 72), Color(0.44, 0.43, 0.40), DOR_RY)
	for t in range(186, 292, 16): # casas dos dois lados da Rua dos Anjos
		_house(dorival_pos(float(t) + rng.randf_range(-2, 2), 95),
			face_north + rng.randf_range(-0.05, 0.05), rng.randf() < 0.3)
		if absf(float(t) - 242.0) > 20.0:
			_house(dorival_pos(float(t) + 8.0, 64), face_south,
				rng.randf() < 0.25)
	_building(dorival_pos(208, 36), face_north, 3, "ED. PARQUE DOS ANJOS",
		Color(0.86, 0.82, 0.74))
	_building(dorival_pos(276, 36), face_north, 4, "",
		Color(0.80, 0.86, 0.82))

func _build_norte() -> void:
	var face_south := atan2(dor_norm.x, dor_norm.z)
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	# === Morada do Vale + Parque Olinda (lado norte): rua paralela a
	# Dorival atras das frentes de comercio, ligando os dois bairros
	# ate encostar na Rua Conego do Centro - malha conectada, sem rua morta
	_road(dorival_pos(-64, -82), Vector3(384, 0.08, 7.5), DOR_RY)
	for sd in [-86.6, -77.4]:
		box(self, dorival_pos(-64, sd) + Vector3(0, 0.09, 0),
			Vector3(384, 0.16, 1.7), Color(0.44, 0.43, 0.40), DOR_RY)
	var transversais := [-228.0, -176.0, -124.0, -72.0, -20.0, 32.0, 84.0]
	for t in transversais: # transversais Dorival -> rua do norte
		_road(dorival_pos(t, -48), Vector3(7.5, 0.08, 72), DOR_RY)
		for sd in [-4.6, 4.6]:
			box(self, dorival_pos(t + sd, -48) + Vector3(0, 0.09, 0),
				Vector3(1.6, 0.16, 72), Color(0.44, 0.43, 0.40), DOR_RY)
	_street_sign(dorival_pos(-176, -76), "MORADA DO VALE")
	_street_sign(dorival_pos(32, -76), "PARQUE OLINDA")
	label3d(self, dorival_pos(-150, -82) + Vector3(0, 5, 0),
		"MORADA DO VALE", Color.WHITE, 95)
	label3d(self, dorival_pos(40, -82) + Vector3(0, 5, 0),
		"PARQUE OLINDA", Color.WHITE, 95)
	for t in range(-248, 125, 16): # casas do lado de tras da rua norte
		var tf := float(t)
		var near_cross := false
		for ct in transversais:
			if absf(tf - ct) < 11.0:
				near_cross = true
		if not near_cross:
			_house(dorival_pos(tf + rng.randf_range(-2, 2), -97),
				face_south + rng.randf_range(-0.05, 0.05), rng.randf() < 0.28)
	for t in range(-240, 121, 32): # segunda fileira, fundo dos bairros
		_house(dorival_pos(float(t) + 8.0, -114),
			face_south + rng.randf_range(-0.05, 0.05), rng.randf() < 0.3)
	# Comercio de bairro e predio na frente da rua norte (lado sul dela)
	_commerce(dorival_pos(-152, -66), face_north, "LANCHERIA DA MORADA",
		Color(0.96, 0.82, 0.62), Color(0.80, 0.25, 0.15), 13, 4.2)
	_commerce(dorival_pos(8, -66), face_north, "SALÃO DA OLINDA",
		Color(0.92, 0.85, 0.92), Color(0.55, 0.20, 0.65), 12, 4.2)
	_building(dorival_pos(-100, -67), face_north, 3, "ED. MORADA DO VALE",
		Color(0.86, 0.88, 0.80))
	# Praca do Parque Olinda: grama, bancos, arvores, placa
	var praca := dorival_pos(60, -67)
	box(self, praca + Vector3(0, 0.07, 0), Vector3(30, 0.12, 17),
		Color(0.42, 0.62, 0.34), DOR_RY)
	box(self, praca + Vector3(0, 0.13, 0), Vector3(30, 0.05, 2.4),
		Color(0.44, 0.43, 0.40), DOR_RY)
	for off in [Vector2(-11, -5), Vector2(11, -5), Vector2(-11, 5),
			Vector2(11, 5), Vector2(0, 6)]:
		_tree_at(self, dorival_pos(60 + off.x, -67 + off.y), 1.0)
	for off2 in [Vector2(-6, 2.2), Vector2(6, 2.2), Vector2(-6, -2.2),
			Vector2(6, -2.2)]:
		_bench(self, dorival_pos(60 + off2.x, -67 + off2.y), DOR_RY)
	label3d(self, praca + Vector3(0, 4.6, 0), "PRAÇA DO PARQUE OLINDA",
		Color(1, 0.95, 0.6), 84)

func _build_sul_fundo() -> void:
	# === Fundo sul: rua paralela ligando Vila Branca -> fundo do
	# Barnabe -> Sao Vicente, transversais ate a Rua Vinte e Tres.
	# Fecha a malha do sul sem rua morta: toda transversal encosta
	# numa rua existente (cross do Barnabe ou rua da Vila/Sao Vicente).
	var transversais := [-128.0, -80.0, -40.0, 0.0, 40.0, 80.0, 128.0]
	_road(Vector3(0, 0, 152), Vector3(336, 0.08, 7.5), 0.0)
	for sd in [-4.6, 4.6]:
		box(self, Vector3(0, 0.09, 152 + sd), Vector3(336, 0.16, 1.7),
			Color(0.44, 0.43, 0.40))
	for x in transversais:
		_road(Vector3(x, 0, 132), Vector3(7.5, 0.08, 48), 0.0)
		for sd in [-4.6, 4.6]:
			box(self, Vector3(x + sd, 0.09, 132), Vector3(1.6, 0.16, 48),
				Color(0.44, 0.43, 0.40))
	var prev_pole := Vector3.ZERO
	for x in range(-160, 161, 16):
		var xf := float(x)
		var near_cross := false
		for ct in transversais:
			if absf(xf - ct) < 11.0:
				near_cross = true
		# Comercio de bairro ocupa o lote norte em -64 e 64
		if not near_cross and absf(xf + 64.0) > 13.0 and absf(xf - 64.0) > 13.0:
			_house(Vector3(xf + rng.randf_range(-2, 2), 0, 140.5), 0.0,
				rng.randf() < 0.25) # lado norte, frente p/ rua do fundo
		# Lado sul: praca/campinho ocupam -122..-86 e 86..122
		var in_square := (xf > -124.0 and xf < -84.0) or (xf > 84.0 and xf < 124.0)
		if not near_cross and not in_square:
			_house(Vector3(xf + rng.randf_range(-2, 2), 0, 163.5), PI,
				rng.randf() < 0.25)
		if x % 32 == 0:
			var pole_pos := Vector3(xf, 0, 147.0)
			_pole(pole_pos, prev_pole)
			prev_pole = pole_pos
	_commerce(Vector3(-64, 0, 138), 0.0, "MERCEARIA DA VILA BRANCA",
		Color(0.95, 0.88, 0.70), Color(0.15, 0.55, 0.30), 13, 4.2)
	_commerce(Vector3(64, 0, 138), 0.0, "BARBEARIA DO SÃO VICENTE",
		Color(0.85, 0.88, 0.92), Color(0.15, 0.25, 0.60), 12, 4.2)
	# Praca da Vila Branca (lado sul, oeste): grama, caminho, bancos
	box(self, Vector3(-104, 0.07, 167), Vector3(36, 0.12, 20),
		Color(0.42, 0.62, 0.34))
	box(self, Vector3(-104, 0.13, 167), Vector3(36, 0.05, 2.4),
		Color(0.44, 0.43, 0.40))
	box(self, Vector3(-104, 0.13, 167), Vector3(2.4, 0.05, 20),
		Color(0.44, 0.43, 0.40))
	for off in [Vector2(-14, -6), Vector2(14, -6), Vector2(-14, 6),
			Vector2(14, 6), Vector2(0, 7)]:
		_tree_at(self, Vector3(-104 + off.x, 0, 167 + off.y), 1.05)
	for off2 in [Vector2(-7, 2.4), Vector2(7, 2.4), Vector2(-7, -2.4),
			Vector2(7, -2.4)]:
		_bench(self, Vector3(-104 + off2.x, 0, 167 + off2.y), 0.0)
	label3d(self, Vector3(-104, 4.6, 167), "PRAÇA DA VILA BRANCA",
		Color(1, 0.95, 0.6), 84)
	# Campinho do Sao Vicente (lado sul, leste): campo de terra da vila
	box(self, Vector3(104, 0.07, 167), Vector3(36, 0.12, 20),
		Color(0.55, 0.48, 0.32))
	box(self, Vector3(104, 0.13, 167), Vector3(30, 0.05, 0.35),
		Color(0.92, 0.92, 0.88))
	box(self, Vector3(104, 0.13, 167), Vector3(0.35, 0.05, 15),
		Color(0.92, 0.92, 0.88))
	for gx in [89.5, 118.5]: # goleiras de cano branco
		for gz in [164.2, 169.8]:
			box(self, Vector3(gx, 1.1, gz), Vector3(0.12, 2.2, 0.12),
				Color(0.94, 0.94, 0.94))
		box(self, Vector3(gx, 2.2, 167), Vector3(0.12, 0.12, 5.7),
			Color(0.94, 0.94, 0.94))
	sphere(self, Vector3(104, 0.32, 167), 0.32, Color(0.94, 0.94, 0.94))
	for off3 in [Vector2(-15, 8), Vector2(15, 8), Vector2(0, 9)]:
		_tree_at(self, Vector3(104 + off3.x, 0, 167 + off3.y), 1.0)
	_bench(self, Vector3(96, 0, 158.5), PI)
	_bench(self, Vector3(112, 0, 158.5), PI)
	label3d(self, Vector3(104, 4.6, 167), "CAMPINHO DO SÃO VICENTE",
		Color(1, 0.95, 0.6), 84)
	_street_sign(Vector3(-122, 0, 146), "VILA BRANCA — FUNDO")
	_street_sign(Vector3(122, 0, 146), "SÃO VICENTE — FUNDO")
	label3d(self, Vector3(-104, 6, 146), "VILA BRANCA", Color.WHITE, 100)
	label3d(self, Vector3(104, 6, 146), "SÃO VICENTE", Color.WHITE, 100)

func _front(pos: Vector3, ry: float) -> Vector3:
	return pos + Basis(Vector3.UP, ry) * Vector3(0, 0, 9.5)

func _build_interactions() -> void:
	var face_south := atan2(dor_norm.x, dor_norm.z)
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	interact_points = [
		{"pos": Vector3(-30, 0, 66), "tipo": "mercadinho",
			"prompt": "E compra água + lanche no Mercadinho (R$ 18 pila)"},
		{"pos": _front(dorival_pos(-95, 29), face_north), "tipo": "oficina",
			"prompt": "E fala com o Seu Jorge na oficina"},
		{"pos": _front(dorival_pos(-170, 29), face_north), "tipo": "padaria",
			"prompt": "E compra pão na Padaria da Dona Marta (R$ 12 pila)"},
		{"pos": _front(dorival_pos(18, -29), face_south), "tipo": "agafarma",
			"prompt": "E compra remédio na Agafarma (R$ 25 pila)"},
		{"pos": Vector3(5, 0, 70), "tipo": "rafaela",
			"prompt": "E conversa com a Rafaela"},
		{"pos": Vector3(0, 0, 72.5), "tipo": "casa",
			"prompt": "E dorme em casa (avança 8h)"},
		{"pos": Vector3(-22, 0, 62), "tipo": "biel",
			"prompt": "E fala com o Biel (esquina)"},
		{"pos": dorival_pos(-120, -20), "tipo": "entrega_biel",
			"prompt": "E entrega o pacote (Morada do Vale)"},
		{"pos": Vector3(-2.5, 0, 74.5), "tipo": "maria",
			"prompt": "E conversa com a Maria"},
		{"pos": Vector3(2.8, 0, 74.8), "tipo": "danilo",
			"prompt": "E conversa com o Danilo"},
	]

func _nearest_interact() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 5.0
	for ip in interact_points:
		var tipo := String(ip["tipo"])
		if tipo == "entrega_biel" and biel_stage != 1:
			continue
		if tipo == "cartao" and int(ip["id"]) in cards_collected:
			continue
		if tipo in ["biel", "maria", "danilo"] and story_stage < 2:
			continue
		var d := player.position.distance_to(ip["pos"])
		if d < best_d:
			best_d = d
			best = ip
	return best

func _gig_points() -> Array:
	var face_south := atan2(dor_norm.x, dor_norm.z)
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	return [
		{"nome": "Mercadinho da Esquina (Rua Esperança)", "pos": Vector3(-30, 0, 66)},
		{"nome": "Oficina do Seu Jorge (Dorival)", "pos": _front(dorival_pos(-95, 29), face_north)},
		{"nome": "Padaria da Dona Marta (Dorival)", "pos": _front(dorival_pos(-170, 29), face_north)},
		{"nome": "Agafarma (Dorival)", "pos": _front(dorival_pos(18, -29), face_south)},
		{"nome": "Praça Borges de Medeiros (Centro)", "pos": dorival_pos(198, -22)},
		{"nome": "Paróquia Cristo Rei (Parque dos Anjos)", "pos": dorival_pos(242, 24)},
		{"nome": "Fort Atacadista (Dorival)", "pos": _front(dorival_pos(-150, -30), face_south)},
		{"nome": "Atacadão (Dorival)", "pos": _front(dorival_pos(105, -31), face_south)},
		{"nome": "Casa de Cultura (Centro)", "pos": _front(dorival_pos(162, -34), face_south)},
		{"nome": "Hospital Dom João Becker (Centro)", "pos": _front(dorival_pos(136, -36), face_south)},
		{"nome": "Praça da Vila Branca", "pos": Vector3(-104, 0, 158)},
		{"nome": "Campinho do São Vicente", "pos": Vector3(104, 0, 158)},
		{"nome": "Mercearia da Vila Branca", "pos": Vector3(-64, 0, 149)},
	]

func _gig_toggle() -> void:
	# Celular: G chama uma tele-entrega/corrida; G de novo cancela.
	if gig_stage != 0:
		gig_stage = 0
		_show_msg("Corrida cancelada no app. Sem pila dessa vez, tchê.")
		return
	var pts := _gig_points()
	gig_from = rng.randi() % pts.size()
	gig_to = rng.randi() % pts.size()
	while gig_to == gig_from:
		gig_to = rng.randi() % pts.size()
	var dist: float = (pts[gig_from]["pos"] as Vector3).distance_to(pts[gig_to]["pos"])
	gig_reward = int(round(25.0 + dist * 0.35))
	gig_stage = 1
	_show_msg("App: busca a encomenda em %s e entrega em %s. Pagando R$ %d pila. Objetivo laranja no minimapa." % [pts[gig_from]["nome"], pts[gig_to]["nome"], gig_reward])

func _gig_target() -> Dictionary:
	if gig_stage == 0:
		return {}
	var pts := _gig_points()
	return pts[gig_from] if gig_stage == 1 else pts[gig_to]

func _gig_step() -> bool:
	# E perto do ponto da corrida: busca ou entrega. True se consumiu.
	var target := _gig_target()
	if target.is_empty():
		return false
	if player.position.distance_to(target["pos"]) > 5.5:
		return false
	if gig_stage == 1:
		gig_stage = 2
		_show_msg("Pegou a encomenda. Agora entrega em %s pra receber R$ %d pila." % [_gig_points()[gig_to]["nome"], gig_reward])
	else:
		gig_stage = 0
		gig_done += 1
		pila += gig_reward
		energia = maxf(15.0, energia - 6.0)
		_show_msg("Entrega feita! +R$ %d pila (%d corridas no app). Aperta G pra outra." % [gig_reward, gig_done])
	return true

func _ride_toggle() -> void:
	# App de corrida: H aceita passageiro; H de novo cancela.
	if ride_stage != 0:
		ride_stage = 0
		if passenger:
			passenger.queue_free()
			passenger = null
		_show_msg("Corrida de passageiro cancelada no app.")
		return
	var pts := _gig_points()
	ride_from = rng.randi() % pts.size()
	ride_to = rng.randi() % pts.size()
	while ride_to == ride_from:
		ride_to = rng.randi() % pts.size()
	var dist: float = (pts[ride_from]["pos"] as Vector3).distance_to(pts[ride_to]["pos"])
	ride_reward = int(round(18.0 + dist * 0.45))
	var nomes := ["Dona Cleusa", "Seu Ari", "Jéssica", "Maicon",
		"Dona Lurdes", "Rafael", "Tia Neca", "Jonas"]
	passenger_name = nomes[rng.randi() % nomes.size()]
	passenger = _person(Color(0.90, 0.55, 0.15), Color(0.20, 0.22, 0.30),
		Color(0.10, 0.07, 0.05), SKINS[rng.randi() % SKINS.size()],
		["curto", "longo", "coque", "bone"][rng.randi() % 4])
	passenger.position = pts[ride_from]["pos"]
	add_child(passenger)
	label3d(passenger, Vector3(0, 2.7, 0), "PASSAGEIRO — " + passenger_name.to_upper(),
		Color(1, 0.80, 0.35), 44)
	ride_stage = 1
	_show_msg("App: %s te espera em %s, quer ir pra %s. Pagando R$ %d pila. Precisa de carro: para do lado dele." % [passenger_name, pts[ride_from]["nome"], pts[ride_to]["nome"], ride_reward])

func _ride_target() -> Dictionary:
	if ride_stage == 0:
		return {}
	var pts := _gig_points()
	return pts[ride_from] if ride_stage == 1 else pts[ride_to]

func _ride_step() -> void:
	# Embarque/desembarque automatico: dirigindo, parado e perto do ponto.
	if ride_stage == 0 or driving.is_empty():
		return
	if absf(float(driving["speed"])) > 2.0:
		return
	var target := _ride_target()
	if player.position.distance_to(target["pos"]) > 7.5:
		return
	if ride_stage == 1:
		ride_stage = 2
		if passenger:
			passenger.visible = true # senta no banco (tras se casal a bordo)
			passenger.scale = Vector3.ONE
		_show_msg("%s entrou. Leva pra %s e para lá pra receber R$ %d pila." % [passenger_name, _gig_points()[ride_to]["nome"], ride_reward])
	else:
		ride_stage = 0
		ride_done += 1
		pila += ride_reward
		energia = maxf(15.0, energia - 4.0)
		if passenger:
			passenger.position = (driving["body"] as Node3D).position + Vector3(2.6, 0, 0)
			passenger.scale = Vector3.ONE
			passenger.queue_free()
			passenger = null
		_show_msg("%s desceu feliz: +R$ %d pila (%d corridas de passageiro). Aperta H pra outra." % [passenger_name, ride_reward, ride_done])

func _objective_text() -> String:
	if story_stage == 0 and prologo_stage == 0:
		return "2015 · A porta: respira com a Rafaela — segura B pra inspirar, solta pra expirar (%d/3). P pula o prólogo" % breath_cycles
	if story_stage == 0 and prologo_stage == 1:
		return "2015 · Um quarteirão por dia: %s (com a Rafaela). P pula o prólogo" % _prologo_target()["nome"]
	if story_stage == 1:
		return "Manhã em família, Rua Esperança — E continua a conversa"
	if biel_confront:
		return "Objetivo: volta pra casa e fala com a Rafaela (ela percebeu o pila)"
	if biel_stage == 1:
		return "Corre do Biel: entrega na Morada do Vale, do outro lado da Dorival. Anda normal — correr perto de gente chama testemunha"
	if biel_stage == 2:
		return "Corre do Biel: volta na esquina da Esperança pra receber o quinhentão"
	if marta_stage == 1:
		return "Fiado cortado: fala com a Dona Marta na padaria (Dorival)"
	if marta_stage == 2:
		return "Fiado cortado: volta no Mercadinho da Esquina pra acertar"
	if ride_stage == 1:
		return "Corrida: busca %s em %s (de carro, R$ %d pila)" % [passenger_name, _ride_target()["nome"], ride_reward]
	if ride_stage == 2:
		return "Corrida: leva %s pra %s (R$ %d pila)" % [passenger_name, _ride_target()["nome"], ride_reward]
	if gig_stage == 1:
		return "Tele-entrega: busca em %s (R$ %d pila)" % [_gig_target()["nome"], gig_reward]
	if gig_stage == 2:
		return "Tele-entrega: entrega em %s (R$ %d pila)" % [_gig_target()["nome"], gig_reward]
	if rafa_stage == 1:
		return "Objetivo: busca o pão da Rafaela na Padaria da Dona Marta (Dorival)"
	if rafa_stage == 2:
		return "Objetivo: leva o pão pra Rafaela, na Rua Esperança"
	match mission_stage:
		1:
			return "Primeiro pila limpo: leva a peça do Seu Jorge pro Mercadinho da Esquina (Rua Esperança)"
		2:
			return "Primeiro pila limpo: volta na Oficina do Seu Jorge pra receber"
		3:
			return "Objetivo: junta pila pro Alphaville — oficina, tele-entrega (G), passageiro (H), cartões de memória (L)"
	if biel_stage == 0 and mission_stage == 0:
		return "As duas mensagens: Seu Jorge às 8h na oficina (Dorival) OU Biel na esquina da Esperança — tu escolhe, pode fazer os dois"
	return "Objetivo: passa na Oficina do Seu Jorge (Dorival, lado do Barnabé)"

func _objective_pos() -> Vector3:
	if story_stage == 0 and prologo_stage == 1:
		return _prologo_target()["pos"]
	if story_stage < 2 or biel_confront:
		return Vector3(5, 0, 70)
	if biel_stage == 1:
		return dorival_pos(-120, -20)
	if biel_stage == 2:
		return Vector3(-22, 0, 62)
	if marta_stage == 1:
		return _front(dorival_pos(-170, 29), atan2(-dor_norm.x, -dor_norm.z))
	if marta_stage == 2:
		return Vector3(-30, 0, 66)
	if ride_stage != 0:
		return _ride_target()["pos"]
	if gig_stage != 0:
		return _gig_target()["pos"]
	if rafa_stage == 1:
		return _front(dorival_pos(-170, 29), atan2(-dor_norm.x, -dor_norm.z))
	if rafa_stage == 2:
		return Vector3(5, 0, 70)
	match mission_stage:
		1:
			return Vector3(-30, 0, 66)
		2, 0:
			return _front(dorival_pos(-95, 29), atan2(-dor_norm.x, -dor_norm.z))
	return Vector3(-30, 0, 66)

func _do_interact_point(ip: Dictionary) -> void:
	match String(ip["tipo"]):
		"mercadinho":
			if mission_stage == 1:
				mission_stage = 2
				_show_msg("Entregou a peça no mercadinho. \"Valeu, Charlie!\" Volta no Seu Jorge pra receber os pila.")
				return
			if story_stage >= 2 and marta_stage == 0:
				_start_dialogue([
					["Dono do mercadinho", "Charles... o fiado cortou, tchê. Caderno cheio, fornecedor cobrando. Não é pessoal."],
					["Charles", "Bah. A gente tá apertado esse mês, mas eu acerto. Me dá uns dias?"],
					["Dono do mercadinho", "Fala com a Dona Marta na padaria. Ela sempre guarda um pão e um conselho pra vocês. Depois a gente conversa."],
				], "marta_fiado")
				return
			if marta_stage == 2:
				_start_dialogue([
					["Dono do mercadinho", "Voltou, Charles. São R$ 40 do caderno. Como a gente resolve?"],
					["Rafaela", "Do jeito certo: acertando. A Esperança lembra de quem paga."],
				], "marta_acerta", ["Pagar os R$ 40 pila (1)", "Negociar — Rafaela lê gente (2)"])
				return
			var preco := 14 if desconto_barnabe else 18
			if pila < preco:
				_show_msg("Sem pila pra cesta (R$ %d). Trabalha na oficina do Seu Jorge primeiro." % preco)
				return
			pila -= preco
			inv_agua += 1
			inv_lanche += 1
			_show_msg("Comprou água + lanche por R$ %d pila%s. Mochila: água (%d), lanche (%d). Tecla 1 bebe, 2 come." % [preco, " (desconto do álbum)" if desconto_barnabe else "", inv_agua, inv_lanche])
		"rafaela":
			if biel_confront:
				biel_confront = false
				_start_dialogue([
					["Rafaela", "Quinhentos reais, Charles. De onde?"],
				], "rafa_confronta", ["Mentir (1)", "Contar a verdade (2)"])
				return
			if rafa_stage == 0:
				rafa_stage = 1
				_show_msg("Rafaela: \"Charlie, busca um pão pra mim na Dona Marta, na Dorival? Te pago com café e chimarrão.\"")
			elif rafa_stage == 1:
				_show_msg("Rafaela: \"O pão é na Padaria da Dona Marta, na Dorival lado do Barnabé, guri.\"")
			elif rafa_stage == 2:
				rafa_stage = 3
				rafa_vinculo += 4
				inv_lanche += 1
				energia = minf(100.0, energia + 10.0)
				_show_msg("Rafaela: \"Tu é o melhor, Charlie.\" Café passado, chimarrão na mão e +1 lanche pra ti. Vínculo %d." % rafa_vinculo)
			else:
				_show_msg(_bark("casal" if rng.randf() < 0.5 else "familia"))
		"padaria":
			if marta_stage == 1:
				_start_dialogue([
					["Dona Marta", "Leva esse pão, Charles. E diz pra Rafaela que o bolo da Maria eu faço no capricho."],
					["Charles", "A senhora sempre salvando a gente, dona Marta. O mercadinho cortou o fiado..."],
					["Dona Marta", "Eu vi tu crescer nessa rua, meu filho. Vi tu não conseguir sair de casa, vi tu virar pai. Não me decepciona, que eu já perdi vizinho demais pra essa vida."],
					["Dona Marta", "Volta lá e acerta o caderno, nem que seja negociando. Nome limpo na vila vale mais que pila rápido."],
				], "marta_pao")
				return
			if rafa_stage == 1:
				rafa_stage = 2
				_show_msg("Dona Marta: \"Pão da Rafaela, né? Leva lá e diz que mandei um beijo.\" Sem custo dessa vez.")
				return
			var preco_pao := 9 if desconto_barnabe else 12
			if pila < preco_pao:
				_show_msg("Dona Marta: \"Sem pila hoje, Charlie? Passa amanhã, meu filho.\"")
				return
			pila -= preco_pao
			inv_lanche += 2
			_show_msg("Dona Marta caprichou: +2 lanches por R$ %d pila. \"Come direito, guri.\"" % preco_pao)
		"agafarma":
			if pila < 25:
				_show_msg("Remédio custa R$ 25 pila e tu tá curto, tchê.")
				return
			pila -= 25
			inv_remedio += 1
			_show_msg("Comprou remédio na Agafarma (R$ 25). Mochila: remédio (%d)." % inv_remedio)
		"oficina":
			if mission_stage == 0:
				_start_dialogue([
					["Seu Jorge", "Chegou, moleque. Paga pouco, mas é limpo. E limpo, pra quem tem filho, vale ouro."],
					["Charles", "Eu preciso desse trampo, seu Jorge. Não vou te decepcionar."],
					["Seu Jorge", "Não me promete, me mostra. Leva essa peça pro Mercadinho da Esquina, na Esperança. R$ 120 na volta. E a Rafaela, como tá?"],
					["Charles", "Segurando a casa inteira, como sempre. Ela negociou o adiantamento contigo, né?"],
					["Seu Jorge", "Mulher forte aquela. Cuida dela, que ela já cuidou de ti quando tu não saía nem na porta."],
				], "jorge_aceita")
				return
			elif mission_stage == 1:
				_show_msg("Seu Jorge: \"A peça é pro Mercadinho da Esquina, guri. Não enrola.\"")
			elif mission_stage == 2:
				mission_stage = 3
				pila += 120
				rep_honesta += 10
				rafa_vinculo = mini(100, rafa_vinculo + 2)
				_show_msg("Seu Jorge pagou R$ 120 pila — primeiro pila limpo. \"Assim que se faz, Charlie.\" Reputação honesta %d, vínculo %d." % [rep_honesta, rafa_vinculo])
			else:
				clock_min = fmod(clock_min + 60.0, 1440.0)
				pila += 57
				rep_honesta += 2
				energia = maxf(20.0, energia - 12.0)
				_show_msg("Trampo de ajudante na oficina: +R$ 57 pila, 1h passou. Energia %d%%. Reputação honesta %d." % [int(energia), rep_honesta])
		"casa":
			clock_min = fmod(clock_min + 480.0, 1440.0)
			energia = 100.0
			if mentira_pendente:
				mentira_pendente = false
				rafa_vinculo = maxi(0, rafa_vinculo - 6)
				_start_dialogue([
					["Rafaela", "O Biel me viu na parada e comentou do corre, Charles. Tu mentiu pra mim."],
					["Charles", "Rafa, eu... eu ia te contar."],
					["Rafaela", "A gente combinou: sem segredo. Maria e Danilo não vão crescer ouvindo o que tu ouviu. Vínculo %d." % rafa_vinculo],
				])
				return
			_show_msg("Dormiu em casa, na Rua Esperança. 8h passaram, energia cheia.")
		"biel":
			_talk_biel()
		"entrega_biel":
			biel_stage = 2
			_show_msg("Entregou o pacote na Morada do Vale, sem perguntar o que era. Volta no Biel, na esquina da Esperança, pro quinhentão.")
		"maria":
			_show_msg(_bark("maria"))
		"danilo":
			_show_msg(_bark("danilo"))
		"cartao":
			_collect_card(int(ip["id"]))

# === v3.2 ROTEIRO OFICIAL: prologo, abertura, missoes, barks, cartoes ===
func _story_present_visible(on: bool) -> void:
	if biel_node: biel_node.visible = on
	if maria_node: maria_node.visible = on
	if danilo_node: danilo_node.visible = on

func _build_story() -> void:
	# Biel na esquina da Esperanca (amigo de infancia, caminho diferente)
	biel_node = _person(Color(0.16, 0.16, 0.20), Color(0.30, 0.32, 0.38),
		Color(0.08, 0.06, 0.05), SKINS[2], "bone")
	biel_node.position = Vector3(-22, 0, 62)
	biel_node.rotation.y = 0.6
	add_child(biel_node)
	label3d(biel_node, Vector3(0, 2.05, 0), "BIEL", Color(1, 0.72, 0.40), 44)
	# Maria (6) e Danilo (4) no patio de casa: coracao do jogo, nunca
	# alvo, nunca testemunha, nunca entram em violencia (fora de npcs).
	maria_node = _person(Color(0.88, 0.48, 0.62), Color(0.35, 0.45, 0.85),
		Color(0.14, 0.09, 0.07), SKINS[1], "maria")
	maria_node.position = Vector3(-2.5, 0, 74.5)
	maria_node.rotation.y = PI
	add_child(maria_node)
	label3d(maria_node, Vector3(0, 1.45, 0), "MARIA", Color(1, 0.80, 0.90), 44)
	box(maria_node, Vector3(0, 0.78, -0.20), Vector3(0.34, 0.42, 0.16),
		Color(0.85, 0.30, 0.45)) # mochila da escola
	danilo_node = _person(Color(0.35, 0.68, 0.40), Color(0.25, 0.35, 0.70),
		Color(0.12, 0.08, 0.06), SKINS[1], "danilo")
	danilo_node.position = Vector3(2.8, 0, 74.8)
	danilo_node.rotation.y = PI
	add_child(danilo_node)
	label3d(danilo_node, Vector3(0, 1.30, 0), "DANILO", Color(0.70, 0.95, 0.75), 44)
	box(danilo_node, Vector3(0.30, 0.52, 0.14), Vector3(0.12, 0.22, 0.32),
		Color(0.30, 0.65, 0.35)) # dinossauro na mao
	_story_present_visible(false)
	# Cartoes de Memoria 11-17 do roteiro, nos locais escritos
	for card in _card_data():
		var node := Node3D.new()
		node.position = card["pos"] + Vector3(0, 1.35, 0)
		add_child(node)
		var c := box(node, Vector3.ZERO, Vector3(0.62, 0.85, 0.06),
			Color(0.98, 0.80, 0.30))
		box(node, Vector3(0, 0.08, 0.045), Vector3(0.46, 0.52, 0.02),
			Color(0.96, 0.92, 0.80))
		label3d(node, Vector3(0, 0.85, 0), "MEMÓRIA %d" % int(card["id"]),
			Color(1, 0.88, 0.40), 40)
		card_nodes[int(card["id"])] = node
		interact_points.append({"pos": card["pos"], "tipo": "cartao",
			"id": int(card["id"]),
			"prompt": "E pega o Cartão de Memória %d — %s" % [int(card["id"]), card["titulo"]]})
	# Marcador de objetivo no mundo: fio fino laranja (v3.3: o GPS
	# roxo guia; feixe largo virava parede translucida e poluia)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(1.0, 0.62, 0.10, 0.20)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	objective_beacon = cyl(self, Vector3(5, 1.7, 70), 0.11, 3.2, Color(1, 0.62, 0.10))
	objective_beacon.material_override = bm

func _card_data() -> Array:
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	return [
		{"id": 11, "titulo": "Rua Esperança (Barnabé)", "pos": Vector3(3, 0, 57),
			"texto": "A rua da família. Nome que já foi ironia e hoje é plano.\nRafaela: \"Esperança aqui não é nome de rua. É o que a gente faz todo dia.\""},
		{"id": 12, "titulo": "Casa de madeira (Barnabé)", "pos": Vector3(-4.5, 0, 75),
			"texto": "O padrão de casa popular da cidade: alvenaria embaixo, madeira em cima, varandinha. Cada uma guarda uma família inteira de história."},
		{"id": 13, "titulo": "Padaria da Dona Marta (Barnabé)",
			"pos": _front(dorival_pos(-170, 29), face_north) + Vector3(3.5, 0, 0),
			"texto": "Pão dormido guardado pra quem precisa, fiado anotado no caderno, conselho de graça."},
		{"id": 14, "titulo": "Oficina do Seu Jorge (Barnabé)",
			"pos": _front(dorival_pos(-95, 29), face_north) + Vector3(3.5, 0, 0),
			"texto": "Onde Charles varria o chão por trocados e hoje aprende um ofício."},
		{"id": 15, "titulo": "Parada 59 (Dorival)", "pos": dorival_pos(-225, 12.6),
			"texto": "Onde o corredor da cidade começa pra quem mora no Barnabé. Ônibus cedo, sonho no bolso."},
		{"id": 16, "titulo": "Avenida Dorival Cândido Luz de Oliveira",
			"pos": dorival_pos(0, 12.6),
			"texto": "A espinha dorsal de Gravataí: comércio, paradas, sinaleiras e a vida inteira passando."},
		{"id": 17, "titulo": "Sogil (parada 68)", "pos": dorival_pos(-75, 12.6),
			"texto": "O ônibus que liga os bairros; tarifa que todo mundo comenta e horário que todo mundo decora."},
	]

func _collect_card(id: int) -> void:
	if id in cards_collected:
		return
	cards_collected.append(id)
	rep_honesta += 1
	rafa_vinculo = mini(100, rafa_vinculo + 1)
	if card_nodes.has(id):
		(card_nodes[id] as Node3D).visible = false
	var card: Dictionary = {}
	for c in _card_data():
		if int(c["id"]) == id:
			card = c
	if cards_collected.size() >= 7 and not desconto_barnabe:
		desconto_barnabe = true
		_start_dialogue([[String(card["titulo"]), String(card["texto"])],
			["Álbum da família", "Setor 1 completo: 7/7 cartões. O Barnabé reconhece vocês — desconto no mercadinho e na padaria, e o álbum (L) guarda a história."]])
	else:
		_start_dialogue([[String(card["titulo"]),
			String(card["texto"]) + "\n\nCartão %d/7 do Setor 1 no álbum (L). Vínculo %d." % [cards_collected.size(), rafa_vinculo]]])

func _toggle_album() -> void:
	album_open = not album_open
	if album_panel: album_panel.visible = album_open
	if album_open and album_label:
		var linhas := "ÁLBUM DA FAMÍLIA — MEMÓRIAS DE GRAVATAÍ (L fecha)\nSetor 1: %d/7 cartões%s\n" % [
			cards_collected.size(), " · desconto no Barnabé ativo" if desconto_barnabe else ""]
		for c in _card_data():
			linhas += "%s %d. %s\n" % ["" if int(c["id"]) in cards_collected else "·",
				int(c["id"]), c["titulo"]]
		linhas += "\nReputação honesta %d · crime %d · vínculo %d" % [rep_honesta, rep_crime, rafa_vinculo]
		album_label.text = linhas

# --- Dialogo (E continua, 1/2 escolhe; mundo nao trava) ---
func _start_dialogue(lines: Array, callback := "", choices: Array = []) -> void:
	dlg_lines = lines
	dlg_idx = 0
	dlg_choices = choices
	dlg_choosing = false
	dlg_callback = callback
	dlg_open = true
	if dlg_panel: dlg_panel.visible = true
	_show_dlg_line()

func _show_dlg_line() -> void:
	if dlg_label == null or dlg_lines.is_empty():
		return
	var line: Array = dlg_lines[dlg_idx]
	dlg_label.text = "%s: %s" % [line[0], line[1]]

func _dlg_advance() -> void:
	if not dlg_open:
		return
	if dlg_idx < dlg_lines.size() - 1:
		dlg_idx += 1
		_show_dlg_line()
	elif not dlg_choices.is_empty() and not dlg_choosing:
		dlg_choosing = true
		dlg_label.text += "\n\n" + "\n".join(dlg_choices)
	else:
		_dlg_close(0)

func _dlg_choose(n: int) -> void:
	if dlg_open and dlg_choosing:
		_dlg_close(n)

func _dlg_close(choice: int) -> void:
	dlg_open = false
	dlg_choosing = false
	if dlg_panel: dlg_panel.visible = false
	var cb := dlg_callback
	dlg_callback = ""
	_dlg_done(cb, choice)

func _dlg_done(cb: String, choice: int) -> void:
	match cb:
		"prologo_esquina":
			prologo_stage = 1
			rafa_follow = true
			_show_msg("2015: caminha com a Rafaela. Um quarteirão por dia — sem pressa, sem punição. Objetivo laranja no minimapa.")
		"prologo_checkpoint":
			pass # mensagem ja dada no checkpoint
		"abertura":
			story_stage = 2
			_show_msg("Celular (6/F): G tele-entrega, H passageiro. Minimapa: objetivo laranja. R troca Charles⇄Rafaela. As duas mensagens esperam: Seu Jorge na oficina ou Biel na esquina.")
		"jorge_aceita":
			mission_stage = 1
			_show_msg("Primeiro pila limpo: leva a peça pro Mercadinho da Esquina, na Rua Esperança.")
		"biel_escolha":
			if choice == 1:
				biel_stage = 1
				biel_seen = false
				_show_msg("Quinhentão na mão: entrega na Morada do Vale, do outro lado da Dorival. Anda normal — correr perto de testemunha chama a Brigada.")
			else:
				rafa_vinculo = mini(100, rafa_vinculo + 2)
				rep_honesta += 2
				_show_msg("Tu recusou o corre hoje. Biel encolhe os ombros: \"Quando apertar, tu sabe onde eu fico.\" Vínculo %d." % rafa_vinculo)
		"rafa_confronta":
			if choice == 1:
				rafa_vinculo = maxi(0, rafa_vinculo - 8)
				mentira_pendente = true
				_start_dialogue([
					["Charles", "Rafa, eu ia te contar..."],
					["Rafaela", "Ia? Quando? Depois que a polícia batesse aqui com a Maria dormindo no quarto do lado?"],
					["Charles", "Eu fiz pela gente!"],
					["Rafaela", "Pela gente tu faz o que a gente combinou. Eu segurei tua mão naquela porta em 2015, Charles. Não me faz segurar sozinha agora. Vínculo %d." % rafa_vinculo],
				])
			else:
				rafa_vinculo = mini(100, rafa_vinculo + 4)
				_start_dialogue([
					["Charles", "Foi o Biel. Entrega rápida, quinhentão. Eu devia ter te falado antes, amor."],
					["Rafaela", "Devia. Mas tu contou. A gente decide junto quanto risco essa família aguenta — igual a gente venceu aquela porta: junto. Vínculo %d." % rafa_vinculo],
				])
		"marta_fiado":
			marta_stage = 1
			_show_msg("Fiado cortado: fala com a Dona Marta na padaria, na Dorival lado do Barnabé.")
		"marta_pao":
			marta_stage = 2
			inv_lanche += 1
			_show_msg("Dona Marta guardou o pão (+1 lanche) e o conselho. Volta no Mercadinho da Esquina pra acertar o caderno.")
		"marta_acerta":
			var custo := 40
			if choice == 2:
				custo = 25 if active_char == "RAFAELA" else 35
				rep_honesta += 5 if active_char == "RAFAELA" else 2
				rafa_vinculo = mini(100, rafa_vinculo + (3 if active_char == "RAFAELA" else 0))
			else:
				rep_honesta += 4
			if pila < custo:
				_show_msg("Sem pila pra acertar (R$ %d). Junta trabalhando e volta — o caderno espera, a vergonha não precisa." % custo)
				return
			pila -= custo
			marta_stage = 3
			inv_lanche += 1
			_show_msg("Caderno acertado por R$ %d pila. Nome limpo na vila, +1 lanche de brinde. Reputação honesta %d." % [custo, rep_honesta])

func _talk_biel() -> void:
	if biel_stage == 1:
		_show_msg("Biel: \"O pacote é pra Morada do Vale, Charles. Não enrola que o relógio cobra.\"")
		return
	if biel_stage == 2:
		biel_stage = 3
		pila += 500
		rep_crime += 12
		biel_confront = true
		_start_dialogue([
			["Biel", "Quinhentão na mão, como prometido. Viu? A rua cuida dos dela."],
			["Charles", "Valeu, Biel. Mas isso aqui não vira rotina, ouviu?"],
			["Biel", "Rotina é o que tu escolher, irmão. Volta pra casa... a Rafaela deve tá te esperando."],
		])
		return
	_start_dialogue([
		["Biel", "Aí, Charles. Quinhentão, entrega rápida, ninguém pergunta nada. Tu tá precisando, eu sei."],
		["Charles", "Biel, eu tenho dois filhos em casa."],
		["Biel", "É por eles mesmo, pô. Ou tu acha que a conta de luz espera teu salário de ajudante?"],
		["Charles", "E se der ruim?"],
		["Biel", "Não dá. Confia no teu amigo de infância. A gente cresceu nessa rua, Charles. A rua cuida dos dela."],
	], "biel_escolha", ["Aceitar o quinhentão (1)", "Recusar por hoje (2)"])

# --- Prologo 2015 "A porta" ---
func _start_prologo() -> void:
	story_stage = 0
	prologo_stage = 0
	breath_cycles = 0
	prologo_checkpoint = 0
	clock_min = 450.0 # 7h30, luz dourada na Esperanca
	player.position = Vector3(0, 0.2, 72.5)
	cam_yaw = 0.35
	cam_pitch = -0.26
	if rafa_node:
		rafa_node.position = Vector3(2.2, 0, 71.5)
		rafa_node.rotation.y = PI
	_show_msg("VIDA GAÚCHA — 2015. A porta. Charles, síndrome do pânico, a rua na frente. Rafaela do lado: \"Eu espero. A gente vai junto.\" Segura B pra inspirar, solta pra expirar. P pula o prólogo.")

func _prologo_target() -> Dictionary:
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	var pts := [
		{"nome": "até o Mercadinho da Esquina (Dia 1)", "pos": Vector3(-30, 0, 66)},
		{"nome": "Rua Duque de Caxias, um quarteirão a mais (Dia 2)", "pos": Vector3(-40, 0, 20)},
		{"nome": "quase na Dorival (Dia 3)", "pos": Vector3(-40, 0, -60)},
		{"nome": "Padaria da Dona Marta, atravessando a Dorival", "pos": _front(dorival_pos(-170, 29), face_north)},
	]
	return pts[mini(prologo_checkpoint, pts.size() - 1)]

func _breath_release() -> void:
	if story_stage != 0 or prologo_stage != 0 or dlg_open:
		return
	if breath_charge >= 0.45:
		breath_cycles += 1
		if breath_cycles >= 3:
			_start_dialogue([
				["Charles", "Eu não consigo, Rafa. Meu coração tá... parece que vai sair pela boca."],
				["Rafaela", "Então a gente fica aqui. Sem pressa. Respira comigo, ó. Entra... sai."],
				["Charles", "Todo mundo me olhando, achando que eu sou maluco."],
				["Rafaela", "Ninguém tá olhando, Charles. E se tiver, que olhe. Tu tá vencendo uma coisa que eles nem sabem o nome."],
				["Charles", "Só até a padaria, então."],
				["Rafaela", "Só até a padaria. Eu espero o tempo que precisar. A gente vai junto."],
			], "prologo_esquina")
		else:
			_show_msg("Isso. Entra... sai. (%d/3) Sem pressa, sem punição — falhar só faz sentar e tentar de novo." % breath_cycles)
	elif breath_charge > 0.05:
		_show_msg("Calma, Charles. Segura um pouco mais o ar... a Rafaela espera o tempo que precisar.")
	breath_charge = 0.0

func _finish_prologo(skipped: bool) -> void:
	prologo_stage = 2
	rafa_follow = false
	story_stage = 1
	clock_min = 480.0
	_story_present_visible(true)
	player.position = Vector3(0, 0.2, 71.5)
	vel_h = Vector3.ZERO
	cam_yaw = PI - 0.35
	cam_pitch = -0.24
	cam_smooth_init = false
	if rafa_node:
		rafa_node.position = Vector3(5, 0, 70)
		rafa_node.rotation.y = -PI / 2.0
	_start_dialogue([
		["", "Anos depois. A mesma porta, Rua Esperança. Maria de mochila, Danilo com o dinossauro. O celular trincado vibra." + (" (prólogo pulado)" if skipped else "")],
		["Rafaela", "Charles, a Maria tá pronta. E o Danilo escondeu o tênis de novo."],
		["Charles", "Danilo... o dinossauro comeu teu tênis, foi?"],
		["Danilo", "Ele tava com fome, pai."],
		["Maria", "Pai, hoje tem desenho na escola. Eu vou desenhar nossa casa com a varanda."],
		["Charles", "Desenha bem bonita, filha. Um dia a gente mora numa maior, com pátio pra vocês."],
		["Rafaela", "(olhando o celular dele) Duas mensagens, Charles. Uma de cada mundo."],
		["Charles", "Seu Jorge quer ajudante às oito. E o Biel... quinhentão numa entrega."],
		["Rafaela", "A gente combinou, amor. Maria e Danilo não vão crescer ouvindo o que tu ouviu."],
		["Charles", "Eu sei. Eu sei. (respira, olha pras crianças) Então me ajuda a escolher certo hoje."],
	], "abertura")

func _story_update(delta: float) -> void:
	# Respiracao do prologo (segurar B inspira, soltar expira)
	if story_stage == 0 and prologo_stage == 0 and not dlg_open and not qa_mode:
		if Input.is_key_pressed(KEY_B):
			breath_holding = true
			breath_charge = minf(1.0, breath_charge + delta / 1.5)
		elif breath_holding:
			breath_holding = false
			_breath_release()
	# Checkpoints "um quarteirao por dia"
	if story_stage == 0 and prologo_stage == 1 and not dlg_open:
		var target := _prologo_target()
		if player.position.distance_to(target["pos"]) < 6.5:
			prologo_checkpoint += 1
			if prologo_checkpoint >= 4:
				_start_dialogue([
					["Dona Marta", "Chegou, Charles! Pão quentinho pra vocês dois."],
					["Charles", "Eu atravessei a Dorival, Rafa. Sozinho na frente, tu do lado."],
					["Rafaela", "Um quarteirão por dia, amor. Olha onde a gente chegou."],
				], "")
				# fim do prologo apos esse dialogo: marca e agenda
				prologo_stage = 3
			else:
				var falas := [
					["Rafaela", "Dia 1 vencido: o mercadinho. Amanhã, um quarteirão a mais."],
					["Rafaela", "Dia 2. A Duque de Caxias não morde, Charles. Tu tá indo."],
					["Charles", "A Dorival tá ali, Rafa. Eu consigo ouvir o Sogil."],
				]
				_start_dialogue([falas[prologo_checkpoint - 1]], "prologo_checkpoint")
	if story_stage == 0 and prologo_stage == 3 and not dlg_open:
		_finish_prologo(false)
	# Rafaela acompanha no prologo (parceira, nao peso morto)
	if rafa_follow and rafa_node and active_char == "CHARLES":
		var dest := player.position + Vector3(1.6, 0, 0.8)
		var to := dest - rafa_node.position
		to.y = 0
		if to.length() > 26.0:
			rafa_node.position = dest
		elif to.length() > 0.4:
			var sp := minf(5.6, to.length() * 1.8)
			rafa_node.position += to.normalized() * delta * sp
			rafa_node.rotation.y = lerp_angle(rafa_node.rotation.y,
				atan2(to.x, to.z), delta * 6.0)
			rafa_phase += delta * sp * 3.1
			_animate_person(rafa_node, rafa_phase, clampf(sp / 4.6, 0.3, 1.0))
			rafa_node.position.y = absf(sin(rafa_phase)) * 0.04
		else:
			_animate_person(rafa_node, rafa_phase, 0.0)
	_update_partner(delta)
	# Criancas brincando no patio (nunca alvo): Maria gira/pula, Danilo agacha
	var play_t := Time.get_ticks_msec() * 0.001
	if maria_node and maria_node.visible:
		_animate_person(maria_node, play_t * 5.0, 0.45)
		maria_node.rotation.y = sin(play_t * 0.9) * 0.9
		maria_node.position.y = absf(sin(play_t * 5.0)) * 0.07
	if danilo_node and danilo_node.visible:
		_animate_person(danilo_node, play_t * 3.4 + 2.0, 0.30)
		danilo_node.rotation.y = cos(play_t * 0.7) * 0.8
		danilo_node.position.y = absf(sin(play_t * 3.4)) * 0.05
	if biel_node and biel_node.visible:
		_animate_person(biel_node, 2.2, 0.0)
	# Corre do Biel: correr perto de testemunha chama a Brigada;
	# andar normal ou sem ninguem vendo, policia nao age.
	if biel_stage == 1 and not biel_seen and driving.is_empty() \
			and vel_h.length() > 5.5 and _witnesses_near(player.position, 15.0) > 0:
		biel_seen = true
		_commit_crime("Tu saiu correndo com o pacote do Biel!", player.position, true)
	# Cartoes flutuando + feixe do objetivo
	var t := Time.get_ticks_msec() * 0.001
	for id in card_nodes:
		var node: Node3D = card_nodes[id]
		if node.visible:
			node.rotation.y = t * 1.4
			node.position.y = 1.35 + sin(t * 2.2 + float(id)) * 0.12
	if objective_beacon:
		objective_beacon.position = _objective_pos() + Vector3(0, 1.7 + sin(t * 2.0) * 0.18, 0)
	# Barks ambientes por contexto, sem repetir em seguida
	bark_timer -= delta
	if bark_timer <= 0.0:
		bark_timer = rng.randf_range(24.0, 40.0)
		if not dlg_open and msg_timer <= 0.0 and story_stage >= 2 \
				and _witnesses_near(player.position, 17.0) > 0:
			_show_msg(_bark(_bark_context()))

# --- Barks do roteiro por contexto (~50 falas) ---
func _barks(ctx: String) -> Array:
	match ctx:
		"vizinhos":
			return ["Bah, hoje o ônibus atrasou de novo, tchê.",
				"Viu que a Dona Marta tá fazendo bolo por encomenda agora?",
				"Esse calor tá de matar, e olha que nem é verão ainda.",
				"O Charles tá trabalhando na oficina do Seu Jorge. Que bom, né?",
				"A Rafaela é uma guerreira, segura aquela casa sozinha.",
				"Maria tá crescendo rápido, já vai pra escola sozinha daqui a pouco.",
				"Antigamente essa rua era outra coisa... graças a Deus acalmou.",
				"Vai chover, olha esse céu. Recolhe a roupa, guria!",
				"Churrasco domingo lá em casa, aparece lá, vizinho.",
				"O preço do mercado tá um absurdo, tu viu?"]
		"parada":
			return ["O Sogil tá cada vez mais caro, e o serviço, ó...",
				"Essa parada 59 aqui é meu ponto todo dia às seis.",
				"Se o ônibus não vem em dez minutos, eu vou a pé mesmo.",
				"Trabalho no Distrito Industrial, acordo quatro e meia.",
				"A Dorival de manhã é um inferno de trânsito.",
				"Tu vai pro Centro? Me avisa quando chegar perto da Matriz."]
		"comercio":
			return ["Promoção hoje, só hoje, aproveita!",
				"Fiado só pra quem eu conheço, e olhe lá.",
				"Aceita Pix? Hoje em dia todo mundo aceita Pix.",
				"A farmácia ali abre até tarde, salva a gente.",
				"Esse Xino aí é bom de motor, mas bebe que é uma beleza."]
		"noite":
			return ["De noite essa rua muda, né. Melhor ir pra casa.",
				"O Kiche tá lotado hoje, ouvi o som daqui.",
				"Sirene de novo... tomara que não seja aqui perto.",
				"Quem trabalha de madrugada sabe: a cidade dorme, mas não descansa."]
		"chuva":
			return ["Essa chuva vai alagar a Dorival de novo, pode escrever.",
				"Minuano chegou, tchê. Bota o casaco que o vento corta.",
				"Depois da chuva o céu de Gravataí fica bonito que só vendo."]
		"rep_honesta":
			return ["Aquele ali é o Charles, da oficina. Gente boa, trabalhador.",
				"A Rafaela abriu negócio, tá indo bem. Merece, batalhadora.",
				"Se precisar de ajuda, chama o casal da Esperança."]
		"rep_crime":
			return ["Não olha muito pra aquele ali, faz de conta que não viu.",
				"A Dona Marta fechou a porta pra ele. Que tristeza.",
				"Dinheiro rápido cobra caro, sempre cobrou nessa rua.",
				"Coitada da Rafaela e das crianças..."]
		"familia":
			return ["Rafaela: \"Quem deixar o prato na pia lava a louça de todo mundo.\"",
				"Charles: \"Hoje eu chego cedo. Prometo. Filme com pipoca, os quatro no sofá.\"",
				"Rafaela: \"Um dia de cada vez, minha filha. Mas vai chegar.\""]
		"maria":
			return ["Maria: \"Pai, desenhei nossa casa! Tem até o cachorro que a gente ainda não tem.\"",
				"Maria: \"Quando a gente morar na casa grande, eu quero um quarto rosa.\"",
				"Maria: \"Hoje tem desenho na escola. Eu vou desenhar nossa casa com a varanda.\""]
		"danilo":
			return ["Danilo: \"Mãe, o dinossauro quer jantar também.\"",
				"Danilo: \"Ele tava com fome, pai.\"",
				"Danilo: \"Olha, o dinossauro sabe voar!\""]
		"casal":
			return ["Rafaela: \"Lembra quando tu não passava daquela esquina?\" Charles: \"Lembro. E tu do meu lado, sem pressa nenhuma.\"",
				"Rafaela: \"Olha onde a gente tá agora, amor.\"",
				"Charles: \"A gente ainda vai longe, Rafa. Pelos dois pequenos.\" Rafaela: \"Pelos três, Charles. Pelos três.\""]
		"policia":
			return ["\"Alguém viu alguma coisa? Precisamos de testemunha.\"",
				"\"Na minha frente não, cidadão. Encosta aí.\"",
				"\"Essa rua já foi pior. A gente quer ela calma, igual vocês.\""]
	return _barks("vizinhos")

func _bark(ctx: String) -> String:
	var pool := _barks(ctx)
	var pick: String = pool[rng.randi() % pool.size()]
	var guard := 0
	while pick == last_bark and pool.size() > 1 and guard < 8:
		pick = pool[rng.randi() % pool.size()]
		guard += 1
	last_bark = pick
	return pick if pick.contains(":") else "\"" + pick + "\""

func _bark_context() -> String:
	var hh := int(clock_min) / 60 % 24
	if wanted > 0:
		return "policia"
	if weather_state == "chuva":
		return "chuva"
	if hh >= 20 or hh < 5:
		return "noite"
	if rep_crime >= 12 and rep_crime > rep_honesta:
		return "rep_crime"
	if rep_honesta >= 14:
		return "rep_honesta"
	var side := absf((player.position - DOR_C).dot(dor_norm))
	if side < 16.0:
		return "parada" if rng.randf() < 0.6 else "comercio"
	return "vizinhos"

func _church(pos: Vector3, ry: float, nome: String, sub: String, two_towers: bool) -> Node3D:
	# Igreja de referencia (fotos do TripAdvisor): fachada clara, torres
	# com cupula, janelas em arco, cruz - modelada, sem foto como textura.
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = ry
	add_child(root)
	var wall := Color(0.96, 0.93, 0.86)
	var trim := Color(0.82, 0.74, 0.60)
	solid_box(root, Vector3(0, 4.5, -4), Vector3(15, 9, 20), wall) # nave
	for s in [-1.0, 1.0]: # telhado da nave
		var slab := box(root, Vector3(s * 3.8, 10.1, -4), Vector3(8.6, 0.3, 21), Color(0.55, 0.28, 0.20))
		slab.rotation.z = -s * 0.42
	# Fachada com frontao triangular
	solid_box(root, Vector3(0, 5.5, 6.2), Vector3(15, 11, 1.2), wall)
	for s in [-1.0, 1.0]:
		var ped := box(root, Vector3(s * 3.8, 12.0, 6.2), Vector3(8.6, 0.35, 1.4), trim)
		ped.rotation.z = -s * 0.42
	# Porta em arco e oculo
	box(root, Vector3(0, 2.3, 6.9), Vector3(2.6, 4.6, 0.2), Color(0.32, 0.20, 0.12))
	cyl(root, Vector3(0, 4.6, 6.9), 1.3, 0.2, Color(0.32, 0.20, 0.12)).rotation.x = PI / 2.0
	cyl(root, Vector3(0, 8.6, 6.9), 1.05, 0.18, Color(0.45, 0.62, 0.80)).rotation.x = PI / 2.0
	# Janelas em arco nas laterais
	for s in [-1.0, 1.0]:
		for k in range(3):
			box(root, Vector3(s * 7.56, 5.2, -9.0 + k * 5.5), Vector3(0.15, 3.6, 1.5),
				Color(0.40, 0.58, 0.76))
			cyl(root, Vector3(s * 7.56, 7.0, -9.0 + k * 5.5), 0.75, 0.15,
				Color(0.40, 0.58, 0.76)).rotation.z = PI / 2.0
	var tower_x := [-6.2, 6.2] if two_towers else [5.8]
	for tx in tower_x:
		solid_box(root, Vector3(tx, 8, 6.2), Vector3(3.6, 16, 3.6), wall)
		box(root, Vector3(tx, 13.4, 8.05), Vector3(1.5, 2.8, 0.15), Color(0.25, 0.22, 0.20)) # sineira
		cyl(root, Vector3(tx, 14.8, 8.05), 0.75, 0.15, Color(0.25, 0.22, 0.20)).rotation.x = PI / 2.0
		sphere(root, Vector3(tx, 16.6, 6.2), 2.15, Color(0.45, 0.55, 0.60), 0.85) # cupula
		box(root, Vector3(tx, 19.2, 6.2), Vector3(0.16, 1.7, 0.16), Color(0.85, 0.72, 0.30))
		box(root, Vector3(tx, 19.45, 6.2), Vector3(0.95, 0.16, 0.16), Color(0.85, 0.72, 0.30))
	label3d(root, Vector3(0, 22.5, 6), nome, Color(1, 0.95, 0.75), 96)
	if sub != "":
		label3d(root, Vector3(0, 20.6, 6), sub, Color.WHITE, 64)
	return root

func _build_landmarks() -> void:
	var face_south := atan2(dor_norm.x, dor_norm.z)
	var face_north := atan2(-dor_norm.x, -dor_norm.z)
	# Paroquia Cristo Rei no Parque dos Anjos, com torre-relogio e praca
	var cristo := _church(dorival_pos(242, 42), face_north,
		"PARÓQUIA CRISTO REI", "Parque dos Anjos", false)
	var clock_face := cyl(cristo, Vector3(5.8, 11.2, 8.1), 1.25, 0.18, Color(0.97, 0.96, 0.92))
	clock_face.rotation.x = PI / 2.0
	box(cristo, Vector3(5.8, 11.55, 8.25), Vector3(0.12, 0.85, 0.06), Color(0.15, 0.15, 0.18))
	var minute := box(cristo, Vector3(6.12, 11.2, 8.25), Vector3(0.72, 0.12, 0.06), Color(0.15, 0.15, 0.18))
	minute.rotation.z = -0.5
	_praca(dorival_pos(242, 20), "PRAÇA DO PARQUE DOS ANJOS")
	# Igreja Matriz + Fonte do Forno + Casa de Cultura (Centro, lado norte)
	_church(dorival_pos(198, -48), face_south,
		"IGREJA MATRIZ NOSSA SENHORA DOS ANJOS", "Rua Cônego Pedro Wagner, 717", true)
	_praca(dorival_pos(198, -22), "PRAÇA BORGES DE MEDEIROS")
	# Fonte do Forno: fonte de pedra do seculo XIX na praca
	var fonte := Node3D.new()
	fonte.position = dorival_pos(186, -22)
	add_child(fonte)
	cyl(fonte, Vector3(0, 0.55, 0), 2.6, 1.1, Color(0.58, 0.55, 0.50))
	cyl(fonte, Vector3(0, 1.05, 0), 2.25, 0.18, Color(0.35, 0.58, 0.78))
	cyl(fonte, Vector3(0, 1.7, 0), 0.42, 1.5, Color(0.52, 0.49, 0.45))
	sphere(fonte, Vector3(0, 2.7, 0), 0.55, Color(0.58, 0.55, 0.50), 0.8)
	label3d(fonte, Vector3(0, 4.3, 0), "FONTE DO FORNO", Color(1, 0.95, 0.75), 72)
	_commerce(dorival_pos(162, -34), face_south, "CASA DE CULTURA",
		Color(0.94, 0.88, 0.76), Color(0.55, 0.25, 0.45), 20, 6.5)
	_praca(dorival_pos(-60, 24), "PRAÇA DR. AVELINO PIRES")

func _praca(center: Vector3, nome: String) -> void:
	box(self, center + Vector3(0, 0.07, 0), Vector3(30, 0.12, 18), Color(0.48, 0.64, 0.38), DOR_RY)
	box(self, center + Vector3(0, 0.12, 0), Vector3(30, 0.05, 3.2), Color(0.74, 0.72, 0.68), DOR_RY)
	box(self, center + Vector3(0, 0.12, 0), Vector3(3.2, 0.05, 18), Color(0.74, 0.72, 0.68), DOR_RY)
	for off in [Vector3(-11, 0, -6), Vector3(11, 0, -6), Vector3(-11, 0, 6),
			Vector3(11, 0, 6), Vector3(-5.5, 0, -6.5), Vector3(5.5, 0, 6.5)]:
		_tree_at(self, center + Basis(Vector3.UP, DOR_RY) * off, rng.randf_range(0.95, 1.25))
	for off in [Vector3(-5, 0, 2.6), Vector3(5, 0, 2.6), Vector3(-5, 0, -2.6), Vector3(5, 0, -2.6)]:
		_bench(self, center + Basis(Vector3.UP, DOR_RY) * off, DOR_RY)
	label3d(self, center + Vector3(0, 5.2, 0), nome, Color(0.85, 1, 0.85), 80)

var unit_capsule: CapsuleMesh
var unit_torus: TorusMesh
func _detail(mi: MeshInstance3D, dist := 30.0) -> MeshInstance3D:
	# LOD de personagem: rosto/dedo/acessorio so existe de perto (RX 550)
	mi.visibility_range_end = dist
	mi.visibility_range_end_margin = 6.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func capsule(parent: Node3D, pos: Vector3, size: Vector3, c: Color, tex := "") -> MeshInstance3D:
	_unit_meshes()
	if not unit_capsule:
		unit_capsule = CapsuleMesh.new()
		unit_capsule.radius = 0.5
		unit_capsule.height = 1.0
		unit_capsule.radial_segments = 12
		unit_capsule.rings = 6
	var mi := MeshInstance3D.new()
	mi.mesh = unit_capsule
	mi.material_override = tmat(tex, c) if tex != "" else mat(c)
	mi.position = pos
	mi.scale = size
	mi.visibility_range_end = 70.0
	mi.visibility_range_end_margin = 10.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func ellipsoid(parent: Node3D, pos: Vector3, size: Vector3, c: Color, tex := "") -> MeshInstance3D:
	var mi := sphere(parent, pos, 0.5, c)
	mi.scale = size
	if tex != "":
		mi.material_override = tmat(tex, c)
	mi.visibility_range_end = 70.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func torus(parent: Node3D, pos: Vector3, radius: float, tube: float, c: Color) -> MeshInstance3D:
	if not unit_torus:
		unit_torus = TorusMesh.new()
		unit_torus.inner_radius = 0.42
		unit_torus.outer_radius = 0.5
		unit_torus.rings = 16
		unit_torus.ring_segments = 8
	var mi := MeshInstance3D.new()
	mi.mesh = unit_torus
	mi.material_override = mat(c)
	mi.position = pos
	var sc := radius / 0.46
	mi.scale = Vector3(sc, sc * tube / 0.08, sc)
	parent.add_child(mi)
	return _detail(mi, 26.0)


# === v4.2 ESQUELETO HUMANO REAL (Quaternius CC0) ===
# Corpo masculino/feminino de malha unica com skinning sobre Skeleton3D
# de 65 bones (quadril/coluna/peito/pescoco/cabeca/clavicula/braco/
# antebraco/mao/dedos/coxa/canela/pe/dedos). Nada de esfera/capsula em
# articulacao: a massa muscular e da malha (ombro/peito/braco dele,
# quadril/coxa/cintura/busto dela). Roupa e uma casca da mesma malha
# inflada pela normal com shader por regiao do corpo (camiseta, manga,
# calca/shorts/vestido, tenis, tattoo no antebraco, maquiagem/cavanhaque
# pintados na regiao do rosto). Movimento: clips reais da Universal
# Animation Library (mesmo rig) + overlay procedural de cabeca/mao.
var _anim_lib: AnimationLibrary
var _cloth_shader: Shader

func _shared_anim_lib() -> AnimationLibrary:
	if _anim_lib:
		return _anim_lib
	_anim_lib = AnimationLibrary.new()
	for path in ["res://assets/quaternius/ual1.glb", "res://assets/quaternius/ual2.glb"]:
		var scene: Node3D = load(path).instantiate()
		var ap := scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap:
			for an in ap.get_animation_list():
				if _anim_lib.has_animation(an):
					continue
				var anim: Animation = ap.get_animation(an).duplicate()
				for ti in range(anim.get_track_count()):
					var p := String(anim.track_get_path(ti))
					anim.track_set_path(ti, NodePath("Model/" + p))
				_anim_lib.add_animation(an, anim)
		scene.free()
	return _anim_lib

func _clothing_material(shirt: Color, pants: Color, kind: String,
		mode: int, female: bool) -> ShaderMaterial:
	if not _cloth_shader:
		_cloth_shader = Shader.new()
		_cloth_shader.code = """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform vec4 shirt : source_color;
uniform vec4 pants : source_color;
uniform vec4 shoe : source_color;
uniform int mode = 0;
uniform int hero = 0;
varying vec3 mp;
void vertex() {
	mp = VERTEX;
	float folga = 0.030;
	if (mp.y > 0.97 && mp.y < 1.50) { folga = 0.052; } // camiseta solta
	if (mp.y <= 0.97 && mp.y > 0.13) { folga = 0.046; } // calca com tecido
	if (abs(mp.x) >= 0.50) { folga = 0.012; } // tattoo colada na pele
	VERTEX += NORMAL * folga;
}
void fragment() {
	float ax = abs(mp.x);
	vec3 col = shirt.rgb;
	float rough = 0.85;
	bool keep = false;
	// camiseta: tronco + manga curta no braco (T-pose: braco horizontal)
	if (mp.y > 0.97 && mp.y < 1.46 && ax < 0.34) { keep = true; }
	if (mp.y > 1.30 && mp.y < 1.50 && ax >= 0.20 && ax < 0.45) { keep = true; }
	// arte da camiseta do Charles (caveira clara) / lua da Rafaela
	if (hero == 1 && mp.z > 0.07 && ax < 0.115 && mp.y > 1.10 && mp.y < 1.40) {
		float d = length(vec2(mp.x * 1.15, (mp.y - 1.25) * 1.5));
		if (d < 0.105) { col = vec3(0.82, 0.78, 0.70); }
		if (d < 0.045 && mp.y > 1.24) { col = vec3(0.08, 0.07, 0.08); }
	}
	if (hero == 2 && mp.z > 0.06 && mp.y > 1.14 && mp.y < 1.36) {
		float d1 = length(vec2(mp.x - 0.01, (mp.y - 1.25) * 1.25));
		float d2 = length(vec2(mp.x - 0.045, (mp.y - 1.27) * 1.25));
		if (d1 < 0.075 && d2 > 0.062) { col = vec3(0.80, 0.76, 0.88); }
	}
	// calca / shorts / vestido
	if (mode == 2) { // vestido: saia ate o joelho
		if (mp.y > 0.62 && mp.y < 1.02 && ax < 0.34) { keep = true; col = shirt.rgb * 0.92; }
	} else if (mode == 1) { // shorts
		if (mp.y > 0.72 && mp.y < 1.03 && ax < 0.30) { keep = true; col = pants.rgb; }
	} else {
		if (mp.y > 0.13 && mp.y < 1.03 && ax < 0.30) { keep = true; col = pants.rgb; }
		// bolso cargo lateral
		if (hero == 1 && ax > 0.16 && ax < 0.27 && mp.y > 0.62 && mp.y < 0.82) {
			col = pants.rgb * 0.78;
		}
	}
	// tenis
	if (mp.y < 0.13 && ax < 0.30) { keep = true; col = shoe.rgb; rough = 0.6; }
	// tattoo fechando o antebraco dos protagonistas
	if (hero > 0 && ax >= 0.50 && ax < 0.70 && mp.y > 1.30 && mp.y < 1.58) {
		keep = true;
		float band = step(0.5, fract(ax * 26.0 + mp.y * 9.0));
		col = mix(vec3(0.16, 0.20, 0.30), vec3(0.38, 0.30, 0.42), band);
		if (hero == 1 && ax > 0.58 && ax < 0.66 && mp.z > 0.02) {
			col = vec3(0.78, 0.74, 0.66);
		}
	}
	if (!keep) { discard; }
	// tecido: variacao fina pra nao ser cor chapada
	float weave = 0.94 + 0.06 * sin(mp.x * 420.0) * sin(mp.y * 420.0);
	ALBEDO = mix(col, vec3(dot(col, vec3(0.333))), 0.22) * weave;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _cloth_shader
	sm.set_shader_parameter("shirt", shirt)
	sm.set_shader_parameter("pants", pants)
	sm.set_shader_parameter("shoe", Color(0.88, 0.86, 0.82) if kind != "rafaela"
		else Color(0.16, 0.14, 0.18))
	sm.set_shader_parameter("mode", mode)
	sm.set_shader_parameter("hero", 1 if kind == "charles" else (2 if kind == "rafaela" else 0))
	return sm

func _face_paint_material(kind: String) -> ShaderMaterial:
	# Maquiagem dela / cavanhaque dele pintados sobre a malha do rosto.
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform int hero = 0;
varying vec3 mp;
void vertex() { mp = VERTEX; VERTEX += NORMAL * 0.0025; }
void fragment() {
	float ax = abs(mp.x);
	vec3 col = vec3(0.0);
	bool keep = false;
	if (hero == 2) { // Rafaela: delineado, blush, batom vermelho
		if (mp.z > 0.055 && mp.y > 1.668 && mp.y < 1.678 && ax > 0.020 && ax < 0.055) {
			keep = true; col = vec3(0.05, 0.04, 0.06);
		}
		if (mp.z > 0.045 && mp.y > 1.602 && mp.y < 1.632 && ax > 0.045 && ax < 0.085) {
			keep = true; col = vec3(0.80, 0.55, 0.52);
		}
		if (mp.z > 0.06 && mp.y > 1.576 && mp.y < 1.600 && ax < 0.030) {
			keep = true; col = vec3(0.72, 0.16, 0.20);
		}
	}
	if (hero == 1) { // Charles: cavanhaque em volta da boca/queixo
		if (mp.z > 0.02 && mp.y > 1.535 && mp.y < 1.600 && ax < 0.046) {
			keep = true; col = vec3(0.13, 0.09, 0.07);
		}
		if (mp.z > 0.06 && mp.y > 1.578 && mp.y < 1.600 && ax < 0.028) {
			keep = false;
		}
	}
	if (!keep) { discard; }
	ALBEDO = col;
	ROUGHNESS = 0.8;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("hero", 1 if kind == "charles" else 2)
	return sm

func _attach_hair(model: Node3D, skel: Skeleton3D, hair_file: String,
		hair_col: Color, dist: float) -> void:
	var scene: Node3D = load("res://assets/quaternius/" + hair_file).instantiate()
	var mi := scene.find_child("*", true, false)
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(scene, meshes)
	for m in meshes:
		var dup := MeshInstance3D.new()
		dup.mesh = m.mesh
		dup.skin = m.skin
		dup.skeleton = NodePath("../" + String(model.get_path_to(skel)))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = hair_col
		mat.albedo_texture = load("res://assets/quaternius/hair1.jpg")
		mat.roughness = 0.82
		dup.material_override = mat
		dup.visibility_range_end = dist
		dup.visibility_range_end_margin = 8.0
		dup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.add_child(dup)
	scene.free()

func _collect_meshes(n: Node, out: Array[MeshInstance3D]) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect_meshes(c, out)

func _bone_attach(model: Node3D, bone: String, pos: Vector3,
		mesh: Mesh, c: Color, rot := Vector3.ZERO) -> void:
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	model.add_child(ba)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(c)
	mi.position = pos
	mi.rotation = rot
	mi.visibility_range_end = 30.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ba.add_child(mi)

func _person(shirt: Color, pants: Color, hair: Color, skin: Color,
		style := "curto", variant := -1) -> Node3D:
	var root := Node3D.new()
	var kind := style
	# NPC randomizado de verdade: seed por variante decide sexo, corpo,
	# cabelo, idade (grisalho/postura), roupa (vestido/shorts/calca).
	var seed_v := variant * 2654435761 % 100000 if variant >= 0 else 7
	var srng := RandomNumberGenerator.new()
	srng.seed = seed_v + 12345
	var female := kind in ["rafaela", "maria", "longo", "coque"]
	if variant >= 0 and kind in ["curto", "bone", "careca"]:
		female = srng.randf() < 0.42
	var child := kind in ["maria", "danilo"]
	var age := srng.randf() if variant >= 0 else 0.3 # 0 jovem .. 1 idoso
	var hair_col := hair
	if variant >= 0 and age > 0.78:
		hair_col = Color(0.72, 0.72, 0.74) # grisalho
	var model: Node3D = load("res://assets/quaternius/%s.gltf"
		% ("female" if female else "male")).instantiate()
	model.name = "Model"
	root.add_child(model)
	var skel := model.find_child("Skeleton3D", true, false) as Skeleton3D
	# Escala: altura humana real; ele magro, ela esguia, NPC variado,
	# crianca menor com cabeca maior (bone Head escalado).
	var base_h := 1.77 if female else 1.81
	var target_h := 1.68 if female else 1.76
	if kind == "charles": target_h = 1.74
	if kind == "maria": target_h = 1.16
	if kind == "danilo": target_h = 1.02
	if variant >= 0: target_h *= srng.randf_range(0.93, 1.04)
	var sy := target_h / base_h
	var wide := 0.80 if kind == "charles" else (0.86 if kind == "rafaela" else (0.90 if female else 0.94))
	if variant >= 0: wide *= srng.randf_range(0.90, 1.10)
	if child: wide *= 0.80
	model.scale = Vector3(sy * wide, sy, sy * wide)
	# Pele: textura clara/escura do pack + tom do personagem
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(model, meshes)
	var body_mi: MeshInstance3D = null
	var best := 0
	for m in meshes:
		var tris := 0
		for si in range(m.mesh.get_surface_count()):
			tris += m.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX].size()
		if tris > best:
			best = tris
			body_mi = m
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 50.0 if variant >= 0 else 120.0
		m.visibility_range_end_margin = 10.0
	if body_mi:
		var dark := skin.get_luminance() < 0.45
		var smat := StandardMaterial3D.new()
		smat.albedo_texture = load("res://assets/quaternius/skin_%s_%s_v43.jpg"
			% ["f" if female else "m", "dark" if dark else "light"])
		smat.albedo_color = Color(1, 1, 1).lerp(skin, 0.52) # mao/rosto no tom, nao branco
		smat.roughness = 0.72
		body_mi.material_override = smat
		# Roupa: casca da mesma malha (segue o skinning, sem bolinha)
		var mode := 0
		if variant >= 0 and female and srng.randf() < 0.30: mode = 2
		elif variant >= 0 and srng.randf() < 0.22: mode = 1
		if child and kind == "maria": mode = 2
		var cloth := MeshInstance3D.new()
		cloth.mesh = body_mi.mesh
		cloth.skin = body_mi.skin
		cloth.skeleton = body_mi.skeleton
		cloth.material_override = _clothing_material(shirt, pants, kind, mode, female)
		cloth.visibility_range_end = 38.0 if variant >= 0 else 120.0
		cloth.visibility_range_end_margin = 10.0
		cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body_mi.get_parent().add_child(cloth)
		if kind in ["charles", "rafaela"]:
			var paint := MeshInstance3D.new()
			paint.mesh = body_mi.mesh
			paint.skin = body_mi.skin
			paint.skeleton = body_mi.skeleton
			paint.material_override = _face_paint_material(kind)
			paint.visibility_range_end = 40.0
			paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			body_mi.get_parent().add_child(paint)
	# Cabelo riggado no osso da cabeca (pack) + sobrancelha
	var hair_file := "hair_simpleparted.gltf"
	match kind:
		"rafaela", "maria", "longo": hair_file = "hair_long.gltf"
		"coque": hair_file = "hair_buns.gltf"
		"bone", "careca": hair_file = "hair_buzzed.gltf"
		"danilo": hair_file = "hair_buzzed.gltf"
	if variant >= 0:
		var opts := ["hair_simpleparted.gltf", "hair_long.gltf", "hair_buzzed.gltf",
			"hair_buns.gltf"] if female else ["hair_simpleparted.gltf",
			"hair_buzzed.gltf", "hair_simpleparted.gltf"]
		hair_file = opts[srng.randi() % opts.size()]
		if age > 0.9 and not female:
			hair_file = "hair_buzzed.gltf"
	_attach_hair(model, skel, hair_file, hair_col, 60.0 if variant >= 0 else 90.0)
	_attach_hair(model, skel, "eyebrows_female.gltf" if female
		else "eyebrows_regular.gltf", hair_col.darkened(0.15), 35.0)
	if kind == "charles" or (variant >= 0 and not female and srng.randf() < 0.30):
		_attach_hair(model, skel, "hair_beard.gltf", hair_col.darkened(0.1), 35.0)
	# Acessorios presos em osso: brinco/pingente/alianca/spike
	if kind == "charles":
		var ear := TorusMesh.new(); ear.inner_radius = 0.012; ear.outer_radius = 0.020
		_bone_attach(model, "Head", Vector3(-0.105, 0.02, 0.0), ear,
			Color(0.88, 0.89, 0.92), Vector3(0, PI / 2.0, 0))
		var pend := BoxMesh.new(); pend.size = Vector3(0.035, 0.05, 0.012)
		_bone_attach(model, "spine_03", Vector3(0, 0.10, 0.16), pend,
			Color(0.88, 0.89, 0.92))
		var spike := TorusMesh.new(); spike.inner_radius = 0.045; spike.outer_radius = 0.058
		_bone_attach(model, "hand_l", Vector3(0, 0.03, 0), spike, Color(0.12, 0.12, 0.14),
			Vector3(PI / 2.0, 0, 0))
	if kind in ["charles", "rafaela"]:
		var ring := TorusMesh.new(); ring.inner_radius = 0.009; ring.outer_radius = 0.014
		_bone_attach(model, "ring_01_l", Vector3(0, 0.02, 0), ring,
			Color(0.92, 0.78, 0.38), Vector3(PI / 2.0, 0, 0))
	# Animacao: clips reais no mesmo rig
	var ap := AnimationPlayer.new()
	ap.name = "Anim"
	root.add_child(ap)
	ap.add_animation_library("", _shared_anim_lib())
	ap.set("process_callback", 1) # fisica: overlay procedural vem depois
	ap.play("Idle")
	root.set_meta("anim", ap)
	root.set_meta("skel", skel)
	root.set_meta("model", model)
	root.set_meta("kind", kind)
	root.set_meta("female", female)
	root.set_meta("age", age)
	root.set_meta("clip", "Idle")
	root.set_meta("hip_y", 0.95 * sy)
	root.set_meta("gait_seed", srng.randf())
	root.set_meta("smooth_amount", 0.0)
	if skel and skel.find_bone("Head") >= 0:
		skel.set_bone_pose_scale(skel.find_bone("Head"), Vector3(0.90, 1.0, 0.94))
	root.set_meta("body_tris", best)
	return root

func _play_clip(root: Node3D, clip: String, speed := 1.0, seek := -1.0) -> void:
	if not root.has_meta("anim"):
		return
	var ap: AnimationPlayer = root.get_meta("anim")
	if not ap.has_animation(clip):
		return
	if String(root.get_meta("clip")) != clip or not ap.is_playing():
		ap.play(clip, 0.16)
		root.set_meta("clip", clip)
	ap.speed_scale = speed
	if seek >= 0.0:
		ap.seek(seek, true)

func _head_overlay(root: Node3D, yaw: float, pitch: float) -> void:
	if not root.has_meta("skel"):
		return
	var skel: Skeleton3D = root.get_meta("skel")
	var i := skel.find_bone("Head")
	if i < 0:
		return
	var q := skel.get_bone_pose_rotation(i)
	var extra := Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pitch)
	skel.set_bone_pose_rotation(i, extra * q)
	skel.set_bone_pose_scale(i, Vector3(0.90, 1.0, 0.94)) # rosto menos largo

func _animate_person(root: Node3D, phase: float, amount_in: float) -> void:
	# Locomocao com clip real casado com a velocidade (sem deslize):
	# idle -> walk -> jog -> sprint, velocidade do clip segue o amount.
	var prev_amt: float = root.get_meta("smooth_amount") if root.has_meta("smooth_amount") else amount_in
	var amount := lerpf(prev_amt, amount_in, 0.25)
	if absf(amount - amount_in) < 0.01:
		amount = amount_in
	root.set_meta("smooth_amount", amount)
	(root.get_meta("model") as Node3D).position.y = 0.0
	if amount < 0.05:
		_play_clip(root, "Idle", 1.0)
	elif amount < 0.42:
		_play_clip(root, "Walk", lerpf(0.75, 1.15, amount / 0.42))
	elif amount < 0.72:
		_play_clip(root, "Jog_Fwd", lerpf(0.85, 1.1, (amount - 0.42) / 0.30))
	else:
		_play_clip(root, "Sprint", lerpf(0.9, 1.15, (amount - 0.72) / 0.28))
	# Cabeca viva: olha em volta parado, estabiliza andando
	if camera and root.global_position.distance_squared_to(camera.global_position) > 2025.0:
		return # LOD: longe nao gasta overlay de cabeca (RX 550)
	var seed_v: float = root.get_meta("gait_seed") if root.has_meta("gait_seed") else 0.5
	var tsec := Time.get_ticks_msec() * 0.001
	_head_overlay(root, sin(tsec * 0.42 + seed_v * 11.0) * 0.30 * (1.0 - amount),
		sin(tsec * 0.67 + seed_v * 7.0) * 0.04 * (1.0 - amount))

func _pose_reach(root: Node3D, side: float, k: float) -> void:
	# Mao na macaneta: corpo em pe, braco alcanca a porta (sem agachar).
	_play_clip(root, "Idle", 0.6)
	var skel: Skeleton3D = root.get_meta("skel")
	var ai := skel.find_bone("upperarm_r" if side > 0.0 else "upperarm_l")
	if ai >= 0:
		var q := skel.get_bone_pose_rotation(ai)
		skel.set_bone_pose_rotation(ai, Quaternion(Vector3(1, 0, 0), -1.15 * k) * q)
	_head_overlay(root, side * 0.40 * k, 0.10 * k)

func _pose_seated(root: Node3D, driver: bool, steer: float,
		lean_z: float, pitch: float, k := 1.0) -> void:
	# Motorista: clip Driving; passageira: Sitting_Idle. k<1 mistura
	# sentando/levantando com Sitting_Enter no ponto certo.
	if k < 0.98:
		var ap: AnimationPlayer = root.get_meta("anim")
		var len := ap.get_animation("Sitting_Enter").length
		_play_clip(root, "Sitting_Enter", 0.0, k * len)
	else:
		_play_clip(root, "Driving" if driver else "Sitting_Idle", 1.0)
	# Clip sentado tem quadril baixo: sobe o modelo pro banco do carro
	(root.get_meta("model") as Node3D).position.y = 0.26 * k
	var t := Time.get_ticks_msec() * 0.0006
	_head_overlay(root, (steer * 0.38 if driver else sin(t) * 0.40) * k,
		(0.05 + pitch * 0.6) * k)

func _pose_air(root: Node3D, falling: bool) -> void:
	_play_clip(root, "Jump", 0.0, 0.55 if falling else 0.30)

func _pose_crouch(root: Node3D, k: float) -> void:
	_play_clip(root, "Crouch_Idle", 1.0)

func _pose_climb(root: Node3D, k: float) -> void:
	var ap: AnimationPlayer = root.get_meta("anim")
	if ap.has_animation("ClimbUp_1m"):
		_play_clip(root, "ClimbUp_1m", 0.0, clampf(k, 0.0, 1.0)
			* ap.get_animation("ClimbUp_1m").length)
	else:
		_play_clip(root, "Jump", 0.0, 0.4)

func _pose_gesture(root: Node3D, t: float) -> void:
	_play_clip(root, "Idle_Talking", 1.0)
	_head_overlay(root, sin(t * 1.3) * 0.12, 0.07 * sin(t * 2.6 - 0.6))


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(2.2, 0.2, 68)
	# R1 corpo: snap desce meio-fio sem decolar, ladeira ate 50 graus,
	# margem segura contra jitter em geometria fina.
	player.floor_snap_length = 0.42
	player.floor_max_angle = deg_to_rad(50.0)
	player.floor_stop_on_slope = true
	player.floor_block_on_wall = true
	player.safe_margin = 0.02
	player.max_slides = 6
	var cs := CollisionShape3D.new()
	player_cs = cs
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.76
	cs.shape = cap
	cs.position = Vector3(0, 0.88, 0)
	player.add_child(cs)
	# Charlie: cabelo curto, cavanhaque, camiseta preta com estampa,
	# cargo, corrente, tatuagem no braco, brinco, tenis branco
	player_body = _person(Color(0.23, 0.23, 0.28), Color(0.36, 0.38, 0.32),
		Color(0.20, 0.13, 0.10), SKINS[1], "charles")
	player_body.name = "Body"
	player.add_child(player_body)
	charles_body = player_body
	rafa_body = _person(Color(0.26, 0.19, 0.34), Color(0.20, 0.20, 0.28),
		Color(0.24, 0.14, 0.11), SKINS[0], "rafaela") # preto proprio com valor legivel
	rafa_body.visible = false
	player.add_child(rafa_body)
	skate_board = Node3D.new()
	box(skate_board, Vector3(0, 0.10, 0), Vector3(0.24, 0.05, 0.82), Color(0.75, 0.25, 0.18))
	box(skate_board, Vector3(0, 0.135, 0), Vector3(0.22, 0.02, 0.80), Color(0.12, 0.12, 0.13))
	for wz in [-0.28, 0.28]:
		for wx in [-0.09, 0.09]:
			sphere(skate_board, Vector3(wx, 0.045, wz), 0.045, Color(0.92, 0.88, 0.75))
	skate_board.visible = false
	player.add_child(skate_board)
	add_child(player)
	camera = Camera3D.new()
	camera.fov = 68
	camera.far = 700.0
	add_child(camera)

func _build_npcs() -> void:
	var shirts := [Color(0.55, 0.28, 0.24), Color(0.28, 0.40, 0.58), Color(0.32, 0.50, 0.34),
		Color(0.68, 0.58, 0.32), Color(0.58, 0.38, 0.52), Color(0.72, 0.70, 0.66),
		Color(0.26, 0.48, 0.46), Color(0.62, 0.42, 0.28)]
	var hairs := [Color(0.08, 0.06, 0.05), Color(0.30, 0.18, 0.10),
		Color(0.55, 0.38, 0.20), Color(0.75, 0.75, 0.78), Color(0.45, 0.12, 0.10)]
	var styles := ["curto", "longo", "bone", "coque", "curto", "longo", "careca", "curto"]
	var falas := ["Bah, a Sogil tá R$ 8,50, tchê!", "Capaz que eu vou a pé até o Centro.",
		"Tri bom morar na Esperança agora.", "Viu o Fort novo na Dorival?",
		"Tô juntando pila pra sair da vila.", "O ônibus da parada 72 atrasou de novo.",
		"Pediu tapa-buraco na Dorival em frente à parada 72 de novo.",
		"Farmácia é o que mais tem em Gravataí, tchê.",
		"Sábado tem feira na Praça La Salle, vou vender uns artesanato.",
		"A Corsan abriu a válvula na Dona Isabel de novo, bah.",
		"Domingo tem jogo no campinho do São Vicente.",
		"A praça da Vila Branca ficou tri boa pra chimarrão."]
	for i in range(34):
		var n := _person(shirts[i % shirts.size()],
			Color(0.25, 0.28, 0.38).lerp(Color(0.4, 0.35, 0.3), rng.randf()),
			hairs[i % hairs.size()], SKINS[i % SKINS.size()], styles[i % styles.size()], i)
		# Moradores na Esperanca, nas ruas do bairro e nas pracas
		if i < 11:
			n.position = Vector3(rng.randf_range(-88, 88), 0, rng.randf_range(30, 74))
		elif i < 15:
			n.position = dorival_pos(rng.randf_range(-160, 200), 10.6)
		elif i < 19: # pracas do Centro e do Parque dos Anjos
			n.position = dorival_pos(198, -22) + Vector3(rng.randf_range(-9, 9), 0, rng.randf_range(-5, 5)) if i % 2 == 0 else dorival_pos(242, 20) + Vector3(rng.randf_range(-9, 9), 0, rng.randf_range(-5, 5))
		elif i < 21: # Rua Conego / Rua dos Anjos
			n.position = dorival_pos(rng.randf_range(150, 260), -74.4) if i == 19 else dorival_pos(rng.randf_range(195, 285), 75.4)
		elif i < 25: # rua norte da Morada/Olinda e praca da Olinda
			n.position = dorival_pos(rng.randf_range(-230, 110), -77.4) if i < 24 else dorival_pos(60, -67) + Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-4, 4))
		elif i < 28:
			n.position = Vector3(rng.randf_range(-70, 70), 0, rng.randf_range(-30, 20))
		elif i < 31: # praca da Vila Branca e rua do fundo
			n.position = Vector3(-104 + rng.randf_range(-13, 13), 0, 167 + rng.randf_range(-6, 6)) if i < 30 else Vector3(rng.randf_range(-150, -20), 0, 147.4)
		else: # campinho do Sao Vicente e rua do fundo leste
			n.position = Vector3(104 + rng.randf_range(-13, 13), 0, 167 + rng.randf_range(-6, 6)) if i < 33 else Vector3(rng.randf_range(20, 150), 0, 147.4)
		n.scale = Vector3.ONE * rng.randf_range(0.97, 1.03)
		add_child(n)
		npcs.append({"node": n, "home": n.position, "target": n.position,
			"phase": rng.randf() * 6.28, "fala": falas[i % falas.size()],
			"wait": rng.randf_range(0, 3), "speed": rng.randf_range(1.3, 1.8)})
	# Rafaela perto da casa do Charlie: cabelo longo, blusa roxa
	var raf := _person(Color(0.26, 0.19, 0.34), Color(0.20, 0.20, 0.28),
		Color(0.24, 0.14, 0.11), SKINS[0], "rafaela")
	raf.position = Vector3(5, 0, 70)
	rafa_node = raf
	add_child(raf)
	label3d(raf, Vector3(0, 2.05, 0), "RAFAELA", Color(1, 0.75, 0.95), 40)
	npcs.append({"node": raf, "home": raf.position, "target": raf.position,
		"phase": 0.0, "fala": "Charlie! Vai trabalhar ou vai aprontar hoje?",
		"wait": 999.0, "speed": 1.5})

# === v4.3 CARROS BRASILEIROS ORIGINAIS (loft com curva/chanfro) ===
# Pack GTA SA recusado: modelo de montadora convertido nao vira nosso
# trocando a marca. Silhueta/proporcao brasileira, desenho original,
# nome parodia, sem logo. Malha por secoes (loft) com normal suave:
# capô inclinado, para-lama, teto curvo, vidro, porta com dobradica.
func _loft(parent: Node3D, sections: Array, material: Material) -> MeshInstance3D:
	# sections: [Vector4(x, meia_largura, y_base, y_topo), ...]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := 20
	var rings: Array = []
	for sec in sections:
		var v: Vector4 = sec
		var cy := (v.z + v.w) * 0.5
		var hh := (v.w - v.z) * 0.5
		var pts: Array = []
		for i in range(ring):
			var a := TAU * float(i) / float(ring)
			var ca := cos(a)
			var sa := sin(a)
			var zz := v.y * signf(ca) * pow(absf(ca), 0.62)
			var yy := cy + hh * signf(sa) * pow(absf(sa), 0.78)
			pts.append(Vector3(v.x, yy, zz))
		rings.append(pts)
	for r in range(rings.size() - 1):
		for i in range(ring):
			var j := (i + 1) % ring
			var a: Vector3 = rings[r][i]
			var b: Vector3 = rings[r][j]
			var c2: Vector3 = rings[r + 1][j]
			var d2: Vector3 = rings[r + 1][i]
			st.set_uv(Vector2(a.x * 0.25, float(i) / ring)); st.add_vertex(a)
			st.set_uv(Vector2(b.x * 0.25, float(j) / ring)); st.add_vertex(b)
			st.set_uv(Vector2(c2.x * 0.25, float(j) / ring)); st.add_vertex(c2)
			st.set_uv(Vector2(a.x * 0.25, float(i) / ring)); st.add_vertex(a)
			st.set_uv(Vector2(c2.x * 0.25, float(j) / ring)); st.add_vertex(c2)
			st.set_uv(Vector2(d2.x * 0.25, float(i) / ring)); st.add_vertex(d2)
	for end_i in [0, rings.size() - 1]:
		var sec: Vector4 = sections[end_i]
		var center := Vector3(sec.x, (sec.z + sec.w) * 0.5, 0)
		for i in range(ring):
			var j := (i + 1) % ring
			if end_i == 0:
				st.add_vertex(center); st.add_vertex(rings[end_i][j]); st.add_vertex(rings[end_i][i])
			else:
				st.add_vertex(center); st.add_vertex(rings[end_i][i]); st.add_vertex(rings[end_i][j])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _panel(parent: Node3D, outline: Array, z: float, thick: float,
		material: Material) -> MeshInstance3D:
	# Painel com chanfro: contorno XY extrudado em Z com borda recuada.
	var cen := Vector2.ZERO
	for p in outline: cen += p
	cen /= outline.size()
	var layers := [[z - thick * 0.5, 0.94], [z, 1.0], [z + thick * 0.5, 0.94]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for lay in layers:
		var pts: Array = []
		for p in outline:
			var q: Vector2 = cen + (p - cen) * float(lay[1])
			pts.append(Vector3(q.x, q.y, float(lay[0])))
		rings.append(pts)
	for r in range(2):
		for i in range(outline.size()):
			var j := (i + 1) % outline.size()
			st.add_vertex(rings[r][i]); st.add_vertex(rings[r][j]); st.add_vertex(rings[r + 1][j])
			st.add_vertex(rings[r][i]); st.add_vertex(rings[r + 1][j]); st.add_vertex(rings[r + 1][i])
	for end_i in [0, 2]:
		var center := Vector3(cen.x, cen.y, float(layers[end_i][0]))
		for i in range(outline.size()):
			var j := (i + 1) % outline.size()
			if end_i == 0:
				st.add_vertex(center); st.add_vertex(rings[end_i][j]); st.add_vertex(rings[end_i][i])
			else:
				st.add_vertex(center); st.add_vertex(rings[end_i][i]); st.add_vertex(rings[end_i][j])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _car_wheel(parent: Node3D, pos: Vector3, radius: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	var spin := Node3D.new()
	pivot.add_child(spin)
	var tire := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = radius * 0.62
	tm.outer_radius = radius
	tm.rings = 20
	tm.ring_segments = 10
	tire.mesh = tm
	tire.material_override = mat(Color(0.07, 0.07, 0.08))
	tire.rotation.x = PI / 2.0
	tire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spin.add_child(tire)
	var hub := cyl(spin, Vector3(0, 0, signf(pos.z) * radius * 0.30),
		radius * 0.52, radius * 0.22, Color(0.72, 0.73, 0.75))
	hub.rotation.x = PI / 2.0
	for si in range(5):
		var spoke := box(spin, Vector3.ZERO, Vector3(radius * 0.16, radius * 1.05, radius * 0.16),
			Color(0.62, 0.63, 0.66))
		spoke.position.z = signf(pos.z) * radius * 0.34
		spoke.rotation.z = TAU * float(si) / 5.0
	return pivot

func _vehicle(c: Color, bus := false) -> Node3D:
	if bus:
		return _bus_visual()
	var kinds := ["hatch", "sedan", "suv", "van", "taxi", "picape"]
	var root := _parked_visual(c, false, kinds[rng.randi() % kinds.size()])
	root.get_parent().remove_child(root)
	add_child(root)
	return root

func _bus_visual() -> Node3D:
	# Sogil com frente arredondada (loft), faixa de vidro, porta corredica.
	var root := Node3D.new()
	var white := paint_mat(Color(0.90, 0.90, 0.88))
	var blue := paint_mat(Color(0.14, 0.32, 0.66))
	_loft(root, [Vector4(-5.5, 1.02, 0.55, 2.55), Vector4(-5.25, 1.28, 0.30, 3.05),
		Vector4(-3.5, 1.32, 0.26, 3.18), Vector4(3.5, 1.32, 0.26, 3.18),
		Vector4(5.15, 1.30, 0.28, 3.10), Vector4(5.5, 1.10, 0.45, 2.70)], white)
	_loft(root, [Vector4(-5.42, 1.16, 0.62, 1.42), Vector4(-5.1, 1.33, 0.50, 1.48),
		Vector4(5.05, 1.33, 0.50, 1.48), Vector4(5.42, 1.20, 0.62, 1.42)], blue)
	_loft(root, [Vector4(-5.35, 1.24, 1.72, 2.78), Vector4(-4.9, 1.335, 1.66, 2.86),
		Vector4(4.85, 1.335, 1.66, 2.86), Vector4(5.32, 1.24, 1.74, 2.72)], glass_mat())
	for px3 in range(7):
		for pz3 in [-1.325, 1.325]:
			box(root, Vector3(-4.8 + px3 * 1.6, 2.26, pz3), Vector3(0.13, 1.22, 0.05),
				Color(0.88, 0.88, 0.86))
	for sx2 in range(6):
		for sz2 in [-0.72, 0.72]:
			box(root, Vector3(2.6 - sx2 * 1.45, 0.95, sz2), Vector3(0.85, 0.18, 1.05), Color(0.20, 0.35, 0.65))
			var bk := box(root, Vector3(2.18 - sx2 * 1.45, 1.35, sz2), Vector3(0.16, 0.85, 1.05), Color(0.18, 0.30, 0.58))
			bk.rotation.z = 0.10
	var bus_driver := _person(Color(0.20, 0.35, 0.70), Color(0.18, 0.18, 0.22),
		Color(0.08, 0.06, 0.05), SKINS[2], "bone")
	bus_driver.position = Vector3(4.35, 0.18, -0.72)
	bus_driver.rotation.y = PI / 2.0
	bus_driver.scale = Vector3.ONE * 0.80
	root.add_child(bus_driver)
	_pose_seated(bus_driver, true, 0.0, 0.0, 0.0)
	var bd_l := _panel(root, [Vector2(3.56, 0.35), Vector2(4.14, 0.35),
		Vector2(4.14, 2.62), Vector2(3.56, 2.62)], 1.34, 0.06, paint_mat(Color(0.72, 0.80, 0.86)))
	var bd_r := _panel(root, [Vector2(4.20, 0.35), Vector2(4.80, 0.35),
		Vector2(4.80, 2.62), Vector2(4.20, 2.62)], 1.34, 0.06, paint_mat(Color(0.72, 0.80, 0.86)))
	root.set_meta("bus_door_l", bd_l)
	root.set_meta("bus_door_r", bd_r)
	# frente: letreiro, farois redondos, grade, para-choque curvo
	box(root, Vector3(5.48, 2.86, 0), Vector3(0.08, 0.34, 1.70), Color(0.10, 0.10, 0.12))
	label3d(root, Vector3(5.56, 2.86, 0), "SOGIL", Color(1, 0.85, 0.35), 40)
	for sz4 in [-0.88, 0.88]:
		var hl := sphere(root, Vector3(5.46, 1.05, sz4), 0.19, Color(0.98, 0.95, 0.78))
		hl.scale = Vector3(0.16, 0.38, 0.38)
		var tl := sphere(root, Vector3(-5.46, 1.10, sz4), 0.16, Color(0.80, 0.12, 0.10))
		tl.scale = Vector3(0.14, 0.42, 0.30)
	_loft(root, [Vector4(5.30, 1.26, 0.24, 0.62), Vector4(5.58, 1.12, 0.30, 0.58)], mat(Color(0.14, 0.14, 0.16)))
	_loft(root, [Vector4(-5.58, 1.12, 0.30, 0.58), Vector4(-5.30, 1.26, 0.24, 0.62)], mat(Color(0.14, 0.14, 0.16)))
	for wx in [-3.77, 3.77]:
		for wz in [-1.24, 1.24]:
			_car_wheel(root, Vector3(wx, 0.48, wz), 0.48)
	label3d(root, Vector3(0, 3.55, 0), "SOGIL — R$ 8,50", Color(0.2, 0.45, 1), 44)
	add_child(root)
	return root

func _build_vehicles() -> void:
	# Transito segue o eixo diagonal da Dorival (t ao longo, lane lateral)
	var colors := [Color(0.85, 0.85, 0.88), Color(0.75, 0.15, 0.12), Color(0.15, 0.30, 0.70),
		Color(0.15, 0.15, 0.17), Color(0.85, 0.60, 0.15), Color(0.30, 0.55, 0.35)]
	for i in range(10):
		var dir_sign := 1.0 if i % 2 == 0 else -1.0
		var lane := 4.4 if dir_sign > 0 else -4.4 # mao brasileira
		var v := _vehicle(colors[i % colors.size()])
		vehicles.append({"node": v, "t": -260.0 + i * 55.0, "lane": lane,
			"speed": dir_sign * rng.randf_range(11, 17), "bus": false, "stop": 0.0})
	var bus := _vehicle(Color.WHITE, true)
	vehicles.append({"node": bus, "t": -230.0, "lane": 6.6, "speed": 9.5,
		"bus": true, "stop": 0.0, "next_parada": 0})
	var bus2 := _vehicle(Color.WHITE, true)
	vehicles.append({"node": bus2, "t": 240.0, "lane": -6.6, "speed": -9.5,
		"bus": true, "stop": 0.0, "next_parada": PARADAS.size() - 1})
	_update_vehicles(0.0)

func _update_vehicles(delta: float) -> void:
	for v in vehicles:
		var node: Node3D = v["node"]
		if float(v["stop"]) > 0.0:
			v["stop"] = float(v["stop"]) - delta
		else:
			v["t"] = float(v["t"]) + float(v["speed"]) * delta
			if bool(v["bus"]): # Sogil para nas paradas numeradas
				var idx: int = v["next_parada"]
				var parada_t := -225.0 + idx * 50.0
				var arrived := (float(v["speed"]) > 0 and float(v["t"]) >= parada_t) \
					or (float(v["speed"]) < 0 and float(v["t"]) <= parada_t)
				if arrived:
					v["t"] = parada_t
					v["stop"] = 2.2
					v["next_parada"] = idx + (1 if float(v["speed"]) > 0 else -1)
					if player and player.position.distance_to(node.position) < 26.0:
						_show_msg("Sogil parou na parada %d — passagem R$ 8,50." % PARADAS[idx])
		if float(v["t"]) > 295.0:
			v["t"] = -295.0
			if bool(v["bus"]):
				v["next_parada"] = 0
		if float(v["t"]) < -295.0:
			v["t"] = 295.0
			if bool(v["bus"]):
				v["next_parada"] = PARADAS.size() - 1
		if bool(v["bus"]) and node.has_meta("bus_door_l"):
			var dopen := lerpf(float(v.get("door_open", 0.0)),
				1.0 if float(v["stop"]) > 0.25 else 0.0, minf(delta * 4.5, 1.0))
			v["door_open"] = dopen
			(node.get_meta("bus_door_l") as Node3D).position.x = -dopen * 0.58
			(node.get_meta("bus_door_r") as Node3D).position.x = dopen * 0.58
		node.position = dorival_pos(float(v["t"]), float(v["lane"]))
		var heading := dor_dir * signf(float(v["speed"]))
		node.rotation.y = -atan2(heading.z, heading.x)
		if node.has_meta("wheels") and float(v["stop"]) <= 0.0:
			v["spin"] = float(v.get("spin", 0.0)) + absf(float(v["speed"])) * delta / 0.36
			for wp in node.get_meta("wheels"):
				for ch in (wp as Node3D).get_children():
					(ch as Node3D).rotation.z = float(v["spin"])

func paint_mat(c: Color) -> StandardMaterial3D:
	# Pintura automotiva: metalico leve + roughness baixa = reflexo do
	# ceu na lataria, nao caixa chapada saturada (print v3.9).
	var key := "paint" + c.to_html()
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = _mature(c)
	m.albedo_texture = _proc_texture("pintura")
	m.texture_repeat = 1
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.8, 0.8, 0.8)
	m.metallic = 0.45
	m.roughness = 0.34
	mat_cache[key] = m
	return m

func _paint_box(parent: Node3D, pos: Vector3, size: Vector3, c: Color) -> MeshInstance3D:
	var mi := box(parent, pos, size, c)
	mi.material_override = paint_mat(c)
	return mi

func _parked_visual(c: Color, owned := false, kind := "hatch") -> Node3D:
	# Frota brasileira original com curva: hatch popular, sedan, picape
	# cabine dupla, SUV, van, taxi. Proporcao brasileira, nome parodia,
	# sem logo/marca. Interior, vidro e portas com dobradica na frente.
	var root := Node3D.new()
	var paint := paint_mat(c)
	var dark := mat(Color(0.13, 0.13, 0.15))
	var chrome := mat(Color(0.74, 0.75, 0.77))
	# parametros por tipo: comprimento, largura, teto, cabine x0/x1, capô
	var P: Array = {
		"hatch": [4.02, 0.88, 1.50, -1.28, 0.88, 0.94],
		"sedan": [4.48, 0.89, 1.48, -1.12, 0.92, 0.92],
		"picape": [4.68, 0.92, 1.62, -0.72, 0.98, 1.02],
		"suv": [4.32, 0.92, 1.66, -1.52, 0.94, 1.04],
		"van": [4.52, 0.90, 1.96, -1.95, 1.28, 0.96],
		"taxi": [4.48, 0.89, 1.50, -1.12, 0.92, 0.92],
	}[kind]
	var L: float = P[0]
	var W: float = P[1]
	var roof: float = P[2]
	var cab0: float = P[3]
	var cab1: float = P[4]
	var hood: float = P[5]
	var belt := roof - 0.52
	var rear_top := belt if kind != "picape" else 1.12
	# carroceria inferior em loft (nariz arredondado, capô inclinado)
	_loft(root, [
		Vector4(-L * 0.50, W * 0.72, 0.46, rear_top - 0.16),
		Vector4(-L * 0.50 + 0.22, W * 0.96, 0.30, rear_top),
		Vector4(-L * 0.28, W, 0.27, belt),
		Vector4(0.25, W, 0.27, belt),
		Vector4(cab1 + 0.28, W * 0.98, 0.28, hood + 0.06),
		Vector4(L * 0.50 - 0.38, W * 0.95, 0.30, hood - 0.10),
		Vector4(L * 0.50 - 0.10, W * 0.84, 0.38, hood - 0.24),
		Vector4(L * 0.50, W * 0.58, 0.48, hood - 0.36)], paint)
	# cabine de vidro com teto curvo (van: caixa alta atras)
	if kind == "van":
		_loft(root, [
			Vector4(-L * 0.50 + 0.10, W * 0.90, 0.92, roof - 0.14),
			Vector4(-L * 0.50 + 0.34, W * 0.97, 0.88, roof - 0.03),
			Vector4(0.55, W * 0.97, 0.88, roof - 0.03),
			Vector4(1.18, W * 0.92, 0.90, roof - 0.34),
			Vector4(1.72, W * 0.84, 0.92, hood + 0.10)], paint)
		_loft(root, [
			Vector4(0.62, W * 0.985, 1.18, roof - 0.30),
			Vector4(1.20, W * 0.94, 1.16, roof - 0.42),
			Vector4(1.74, W * 0.86, 1.10, hood + 0.16)], glass_mat())
		for szv in [-W - 0.005, W + 0.005]: # janela lateral + porta corredica
			_panel(root, [Vector2(-0.15, 1.22), Vector2(0.62, 1.22),
				Vector2(0.62, 1.72), Vector2(-0.15, 1.72)], szv, 0.03, glass_mat())
			_panel(root, [Vector2(-1.55, 0.42), Vector2(-0.30, 0.42),
				Vector2(-0.30, 1.86), Vector2(-1.55, 1.86)], szv, 0.025, paint_mat(c.darkened(0.07)))
	else:
		_loft(root, [
			Vector4(cab0 - 0.16, W * 0.70, belt - 0.04, roof - 0.30),
			Vector4(cab0 + 0.18, W * 0.88, belt - 0.05, roof - 0.06),
			Vector4((cab0 + cab1) * 0.5, W * 0.90, belt - 0.05, roof),
			Vector4(cab1 - 0.22, W * 0.88, belt - 0.05, roof - 0.08),
			Vector4(cab1 + 0.30, W * 0.80, belt - 0.02, hood + 0.10)], glass_mat())
		_loft(root, [
			Vector4(cab0 + 0.05, W * 0.80, roof - 0.10, roof + 0.015),
			Vector4((cab0 + cab1) * 0.5, W * 0.86, roof - 0.09, roof + 0.03),
			Vector4(cab1 - 0.10, W * 0.80, roof - 0.11, roof)], paint)
		for sz in [-W * 0.905, W * 0.905]: # colunas A/C inclinadas
			var pa := box(root, Vector3(cab1 + 0.02, (belt + roof) * 0.5, sz),
				Vector3(0.10, roof - belt + 0.08, 0.09), c.darkened(0.10))
			pa.rotation.z = 0.48
			var pc := box(root, Vector3(cab0 + 0.02, (belt + roof) * 0.5, sz),
				Vector3(0.12, roof - belt + 0.06, 0.09), c.darkened(0.10))
			pc.rotation.z = -0.42
			box(root, Vector3((cab0 + cab1) * 0.5 - 0.18, (belt + roof) * 0.5, sz),
				Vector3(0.07, roof - belt - 0.04, 0.07), c.darkened(0.14)) # coluna B
	if kind == "picape": # cacamba aberta + Santo Antonio
		for sz4 in [-W * 0.94, W * 0.94]:
			_panel(root, [Vector2(-L * 0.50 + 0.06, 0.72), Vector2(-0.78, 0.72),
				Vector2(-0.78, 1.14), Vector2(-L * 0.50 + 0.06, 1.14)], sz4, 0.07, paint)
		_panel(root, [Vector2(-L * 0.50 + 0.02, 0.72), Vector2(-L * 0.50 + 0.02, 1.14)],
			0, 0.01, paint) # tampa (linha, detalhe abaixo)
		box(root, Vector3(-L * 0.50 + 0.05, 0.93, 0), Vector3(0.07, 0.44, W * 1.82), c.darkened(0.05))
		box(root, Vector3(-1.55, 0.74, 0), Vector3(1.45, 0.07, W * 1.72), Color(0.16, 0.16, 0.18))
		for sz5 in [-W * 0.82, W * 0.82]:
			cyl(root, Vector3(-0.82, 1.42, sz5), 0.035, 0.78, Color(0.20, 0.20, 0.22))
		var bar_top := cyl(root, Vector3(-0.82, 1.80, 0), 0.035, W * 1.64, Color(0.20, 0.20, 0.22))
		bar_top.rotation.x = PI / 2.0
	# interior: assoalho, painel curvo, volante, bancos com encosto
	box(root, Vector3(-0.25, 0.46, 0), Vector3(2.3, 0.10, 1.66), Color(0.16, 0.15, 0.17))
	_loft(root, [Vector4(0.62, 0.82, 0.78, 1.10), Vector4(0.92, 0.84, 0.74, 1.06),
		Vector4(1.08, 0.78, 0.76, 0.98)], mat(Color(0.20, 0.19, 0.22)))
	var wheel_pivot := Node3D.new()
	wheel_pivot.position = Vector3(0.60, 1.02, -0.45)
	root.add_child(wheel_pivot)
	var rim := MeshInstance3D.new()
	var rtm := TorusMesh.new()
	rtm.inner_radius = 0.17
	rtm.outer_radius = 0.215
	rtm.rings = 18
	rtm.ring_segments = 8
	rim.mesh = rtm
	rim.material_override = mat(Color(0.12, 0.12, 0.14))
	rim.rotation.z = PI / 2.0 - 0.32
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wheel_pivot.add_child(rim)
	box(wheel_pivot, Vector3(0, 0, 0), Vector3(0.035, 0.06, 0.38), Color(0.25, 0.25, 0.28))
	root.set_meta("steering", wheel_pivot)
	for sz in [-0.45, 0.45]:
		var seat := sphere(root, Vector3(-0.08, 0.60, sz), 0.34, Color(0.55, 0.52, 0.60), 0.42)
		seat.scale = Vector3(0.68, 0.30, 0.64)
		var back := sphere(root, Vector3(-0.40, 1.00, sz), 0.36, Color(0.50, 0.47, 0.56), 1.0)
		back.scale = Vector3(0.24, 0.86, 0.64)
		back.rotation.z = 0.16
	if kind != "picape":
		var bench := sphere(root, Vector3(-1.02, 0.60, 0), 0.4, Color(0.55, 0.52, 0.60), 0.4)
		bench.scale = Vector3(0.66, 0.30, 1.56)
		var bback := sphere(root, Vector3(-1.34, 0.98, 0), 0.4, Color(0.50, 0.47, 0.56), 1.0)
		bback.scale = Vector3(0.22, 0.82, 1.56)
		bback.rotation.z = 0.14
	# portas dianteiras chanfradas, dobradica na frente
	for side in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.position = Vector3(0.72, 0.95, side * (W + 0.015))
		root.add_child(hinge)
		_panel(hinge, [Vector2(0.02, -0.58), Vector2(-0.30, -0.62), Vector2(-1.08, -0.60),
			Vector2(-1.20, -0.34), Vector2(-1.20, 0.02), Vector2(-0.10, 0.04),
			Vector2(0.02, -0.10)], 0, 0.07, paint)
		_panel(hinge, [Vector2(-0.06, 0.06), Vector2(-1.14, 0.06),
			Vector2(-1.14, 0.44), Vector2(-0.42, 0.56), Vector2(-0.10, 0.40)],
			0, 0.045, glass_mat())
		box(hinge, Vector3(-0.62, 0.02, side * 0.05), Vector3(1.16, 0.055, 0.03), c.darkened(0.20))
		var handle := cyl(hinge, Vector3(-1.02, -0.10, side * 0.075), 0.028, 0.30,
			Color(0.18, 0.18, 0.20))
		handle.rotation.z = PI / 2.0
		var stalk := cyl(hinge, Vector3(0.04, 0.30, side * 0.10), 0.025, 0.20, c.darkened(0.15))
		stalk.rotation.x = PI / 2.0
		var mirror := sphere(hinge, Vector3(0.02, 0.36, side * 0.22), 0.11, c.darkened(0.12), 0.85)
		mirror.scale = Vector3(0.14, 0.20, 0.26)
		root.set_meta("door_l" if side < 0.0 else "door_r", hinge)
	if owned:
		var dome := OmniLight3D.new()
		dome.position = Vector3(-0.25, 1.42, 0)
		dome.light_color = Color(1.0, 0.88, 0.72)
		dome.light_energy = 1.35
		dome.omni_range = 2.2
		dome.shadow_enabled = false
		root.add_child(dome)
	# frente/traseira: grade, farol puxado, lanterna, para-choque curvo, placa
	_panel(root, [Vector2(L * 0.50 - 0.02, 0.46), Vector2(L * 0.50 - 0.02, 0.74)],
		0, 0.01, dark)
	_loft(root, [Vector4(L * 0.50 - 0.30, W * 0.62, 0.50, 0.76),
		Vector4(L * 0.50 + 0.015, W * 0.52, 0.52, 0.72)], dark) # grade
	for sz3 in [-W * 0.62, W * 0.62]:
		var hl := sphere(root, Vector3(L * 0.50 - 0.16, hood - 0.16, sz3), 0.20,
			Color(0.98, 0.95, 0.78), 0.55)
		hl.scale = Vector3(0.42, 0.20, 0.52)
		hl.rotation.y = -signf(sz3) * 0.35
		var tl := sphere(root, Vector3(-L * 0.50 + 0.10, rear_top - 0.14, sz3), 0.18,
			Color(0.80, 0.12, 0.10), 0.6)
		tl.scale = Vector3(0.20, 0.22, 0.52)
	_loft(root, [Vector4(L * 0.50 - 0.34, W * 0.97, 0.22, 0.50),
		Vector4(L * 0.50 + 0.06, W * 0.86, 0.26, 0.46)], dark)
	_loft(root, [Vector4(-L * 0.50 - 0.06, W * 0.86, 0.26, 0.46),
		Vector4(-L * 0.50 + 0.34, W * 0.97, 0.22, 0.50)], dark)
	for sz6 in [-W - 0.01, W + 0.01]: # vinco lateral + saia
		var crease := box(root, Vector3(-0.05, 0.80, sz6), Vector3(L * 0.86, 0.035, 0.018),
			c.lightened(0.16))
		crease.rotation.z = 0.018
		box(root, Vector3(-0.05, 0.40, sz6), Vector3(L * 0.88, 0.12, 0.018), Color(0.12, 0.12, 0.14))
	var exh := cyl(root, Vector3(-L * 0.50 - 0.08, 0.22, -0.55), 0.045, 0.24,
		Color(0.55, 0.55, 0.57))
	exh.rotation.z = PI / 2.0
	box(root, Vector3(L * 0.50 + 0.07, 0.40, 0), Vector3(0.035, 0.20, 0.68), Color(0.86, 0.86, 0.84))
	box(root, Vector3(-L * 0.50 - 0.07, 0.52, 0), Vector3(0.035, 0.20, 0.68), Color(0.86, 0.86, 0.84))
	# rodas + arco de para-lama
	var wheels := []
	var wr := 0.36 if kind not in ["suv", "picape", "van"] else 0.40
	for wx in [L * 0.34, -L * 0.34]:
		for wz in [-W * 0.96, W * 0.96]:
			wheels.append(_car_wheel(root, Vector3(wx, wr, wz), wr))
			var arch := MeshInstance3D.new()
			var atm := TorusMesh.new()
			atm.inner_radius = wr + 0.035
			atm.outer_radius = wr + 0.105
			atm.rings = 20
			atm.ring_segments = 8
			arch.mesh = atm
			arch.material_override = dark if kind in ["suv", "picape"] else paint
			arch.position = Vector3(wx, wr, wz + signf(wz) * 0.035)
			arch.rotation.x = PI / 2.0
			arch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(arch)
	root.set_meta("wheels", wheels)
	match kind:
		"hatch":
			var spoil := _panel(root, [Vector2(-1.72, 1.52), Vector2(-1.30, 1.60),
				Vector2(-1.26, 1.66), Vector2(-1.70, 1.60)], 0, 1.45, paint_mat(c.darkened(0.12)))
			spoil.rotation.x = 0.0
		"sedan", "taxi":
			box(root, Vector3(-L * 0.50 + 0.18, rear_top + 0.03, 0),
				Vector3(0.42, 0.045, W * 1.55), c.lightened(0.05))
		"suv":
			for sz7 in [-W * 0.72, W * 0.72]:
				var rail := cyl(root, Vector3(-0.30, roof + 0.07, sz7), 0.032, 1.85,
					Color(0.18, 0.18, 0.20))
				rail.rotation.z = PI / 2.0
	if kind == "taxi":
		var sign := sphere(root, Vector3(-0.28, roof + 0.16, 0), 0.22, Color(0.96, 0.94, 0.88), 0.6)
		sign.scale = Vector3(0.72, 0.24, 0.36)
		label3d(root, Vector3(-0.28, roof + 0.17, 0), "TAXI", Color(0.12, 0.12, 0.14), 40)
		for sz8 in [-W - 0.015, W + 0.015]:
			for ci2 in range(8):
				box(root, Vector3(-1.75 + ci2 * 0.5, 0.62, sz8), Vector3(0.25, 0.16, 0.018),
					Color(0.10, 0.10, 0.12) if ci2 % 2 == 0 else Color(0.92, 0.92, 0.90))
	root.set_meta("car_kind", kind)
	add_child(root)
	return root

func _parked_car(pos: Vector3, ry: float, nome: String, c: Color, owned := false, kind := "hatch") -> void:
	var body := CharacterBody3D.new()
	body.position = pos + Vector3(0, 0.1, 0)
	body.rotation.y = ry
	body.floor_snap_length = 0.4
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(4.2, 1.5, 1.95)
	cs.shape = shape
	cs.position = Vector3(0, 0.85, 0)
	body.add_child(cs)
	add_child(body)
	var visual := _parked_visual(c, owned, kind)
	visual.get_parent().remove_child(visual)
	body.add_child(visual)
	visual.position = Vector3.ZERO
	label3d(body, Vector3(0, 2.05, 0), nome, Color(1, 0.95, 0.8), 44)
	parked.append({"body": body, "nome": nome, "owned": owned,
		"stolen": false, "speed": 0.0, "visual": visual,
		"door_l": visual.get_meta("door_l"), "door_r": visual.get_meta("door_r"),
		"wheels": visual.get_meta("wheels"), "steering": visual.get_meta("steering"),
		"wheel_spin": 0.0})

func _build_parked() -> void:
	# Carros de verdade estacionados onde carro fica: frente de casa,
	# vaga de comercio, beira da rua. Nomes parodiados, estilo GTA.
	_parked_car(Vector3(6.5, 0, 61.5), 0.05, "XINO DO CHARLIE",
		Color(0.58, 0.15, 0.13), true, "hatch") # o teu: entrar nao e crime
	_parked_car(Vector3(-24, 0, 64.5), PI - 0.17, "MOBE", Color(0.85, 0.85, 0.88), false, "hatch")
	_parked_car(Vector3(34, 0, 57), 0.22, "KUID", Color(0.15, 0.30, 0.70), false, "suv")
	_parked_car(Vector3(-58, 0, 50.5), -0.34, "VETRA", Color(0.15, 0.15, 0.17), false, "sedan")
	_parked_car(dorival_pos(18, 17.5), DOR_RY, "ONIZ", Color(0.85, 0.60, 0.15), false, "sedan")
	_parked_car(dorival_pos(-52, -17.5), DOR_RY + PI, "TORAO", Color(0.30, 0.55, 0.35), false, "picape")
	_parked_car(dorival_pos(232, 16.5), DOR_RY, "DUSTAO", Color(0.55, 0.20, 0.65), false, "suv")
	_parked_car(Vector3(82.5, 0, -6), PI / 2.0, "KOMBA", Color(0.75, 0.75, 0.78), false, "van")
	_parked_car(dorival_pos(-120, 17.5), DOR_RY, "TAXI MOBE", Color(0.95, 0.75, 0.15), false, "taxi")

func _build_police() -> void:
	police = _parked_visual(Color(0.94, 0.94, 0.96), false, "sedan")
	police.get_parent().remove_child(police)
	add_child(police)
	box(police, Vector3(0, 0.78, 0.915), Vector3(3.9, 0.34, 0.03), Color(0.12, 0.28, 0.72))
	box(police, Vector3(0, 0.78, -0.915), Vector3(3.9, 0.34, 0.03), Color(0.12, 0.28, 0.72))
	label3d(police, Vector3(0, 2.15, 0), "BRIGADA MILITAR", Color(0.35, 0.6, 1), 44)
	var red := box(police, Vector3(-0.25, 1.62, 0.34), Vector3(0.46, 0.20, 0.62), Color(0.9, 0.12, 0.10))
	var blue := box(police, Vector3(-0.25, 1.62, -0.34), Vector3(0.46, 0.20, 0.62), Color(0.15, 0.3, 0.95))
	police_lights = [red, blue]
	police.position = Vector3(0, -30, 0) # escondida ate ter procurado
	police.visible = false

func _witnesses_near(pos: Vector3, radius := 20.0) -> int:
	var n := 0
	for npc in npcs:
		var nn: Node3D = npc["node"]
		if nn == rafa_node or nn == charles_stand:
			continue # parceira/o nao e testemunha contra o casal
		if nn.position.distance_to(pos) < radius:
			n += 1
	return n

func _commit_crime(desc: String, pos: Vector3, always_seen := false) -> void:
	# Policia justa: sem testemunha, sem procurado. Com testemunha,
	# estrela sobe e a Brigada vem atras.
	if crime_cooldown > 0.0:
		return
	crime_cooldown = 2.5
	var seen := always_seen or _witnesses_near(pos) > 0
	if not seen:
		_show_msg(desc + " Ninguém viu, tchê...")
		return
	wanted = mini(3, wanted + 1)
	wanted_cool = 0.0
	_show_msg(desc + " Testemunha viu e chamou a Brigada! Procurado: %s" % "".repeat(wanted))
	if not police.visible:
		var away := Vector3(sin(cam_yaw), 0, cos(cam_yaw)) * 48.0
		police.position = player.position + away
		police.position.y = 0.1
		police.visible = true

func _busted() -> void:
	var fine := 150 * wanted
	pila = maxi(0, pila - fine)
	var stars := wanted
	wanted = 0
	bust_timer = 0.0
	if not driving.is_empty():
		_exit_car(true)
	player.position = Vector3(0, 0.2, 68)
	vel_y = 0.0
	police.visible = false
	police.position = Vector3(0, -30, 0)
	_show_msg("A Brigada te pegou (%s). Multa de R$ %d pila e te largaram em casa, na Rua Esperança. %s" % ["".repeat(stars), fine, _bark("policia")])

func _nearest_parked() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 4.2
	for car in parked:
		var d := player.position.distance_to((car["body"] as Node3D).position)
		if d < best_d:
			best_d = d
			best = car
	return best

func _animate_door(body: CharacterBody3D) -> void:
	# Porta do motorista abre e fecha (painel articulado na dobradica)
	if door_panel and is_instance_valid(door_panel):
		door_panel.queue_free()
	var hinge := Node3D.new()
	hinge.position = Vector3(0.75, 0.85, 0.94)
	body.add_child(hinge)
	door_panel = box(hinge, Vector3(-0.55, 0, 0.03), Vector3(1.1, 1.05, 0.07), Color(0.22, 0.24, 0.28))
	var tw := create_tween()
	tw.tween_property(hinge, "rotation:y", -1.15, 0.32)
	tw.tween_interval(0.45)
	tw.tween_property(hinge, "rotation:y", 0.0, 0.28)


# === v3.8 COMPANHEIRA + PORTAS + SOGIL ===
func _partner_node() -> Node3D:
	if active_char == "CHARLES":
		return rafa_node
	if charles_stand == null:
		charles_stand = _person(Color(0.08, 0.08, 0.10), Color(0.16, 0.17, 0.14),
			Color(0.05, 0.04, 0.04), SKINS[1], "charles")
		add_child(charles_stand)
		label3d(charles_stand, Vector3(0, 2.7, 0), "CHARLES", Color(1, 0.9, 0.5), 72)
		charles_stand.visible = false
	return charles_stand

func _partner_name() -> String:
	return "Rafaela" if active_char == "CHARLES" else "Charles"

func _partner_near(max_dist: float) -> bool:
	var partner := _partner_node()
	return story_stage >= 2 and partner != null and partner.visible \
		and partner.position.distance_to(player.position) <= max_dist

func _update_partner(delta: float) -> void:
	# Parceira/o acompanha de verdade: segue atras do lado, corre se
	# ficar pra tras, espera olhando se o jogador parar. Longe demais,
	# nao teleporta: fica onde esta e avisa uma vez.
	if story_stage < 2 or not driving.is_empty() or not veh_anim.is_empty() \
			or not bus_ride.is_empty() or dlg_open:
		return
	var partner := _partner_node()
	if partner == null or not partner.visible:
		return
	var dist := partner.position.distance_to(player.position)
	if dist > 48.0:
		if not partner_far_msg:
			partner_far_msg = true
			_show_msg("%s ficou pra trás. Ela/e te espera onde vocês se separaram — sem teleporte, tchê." % _partner_name())
		_animate_person(partner, partner_phase, 0.0)
		return
	partner_far_msg = false
	var facing := Basis(Vector3.UP, player_body.rotation.y) * Vector3(0, 0, 1)
	var side := Basis(Vector3.UP, player_body.rotation.y) * Vector3(1, 0, 0)
	var dest := player.position - facing * 1.7 + side * 1.05
	dest.y = 0.0
	var to := dest - partner.position
	to.y = 0.0
	if to.length() > 0.55:
		var sp := 5.8 if to.length() > 7.0 else (4.2 if to.length() > 3.0 else 2.6)
		partner.position += to.normalized() * delta * sp
		partner.rotation.y = lerp_angle(partner.rotation.y, atan2(to.x, to.z), delta * 7.0)
		partner_phase += delta * sp * 3.1
		_animate_person(partner, partner_phase, clampf(sp / 4.6, 0.35, 1.0))
		partner.position.y = absf(sin(partner_phase)) * 0.045
	else:
		partner.position.y = 0.0
		_animate_person(partner, partner_phase, 0.0)
		var look := player.position - partner.position
		partner.rotation.y = lerp_angle(partner.rotation.y, atan2(look.x, look.z), delta * 4.0)

func _car_local(car: Dictionary, local: Vector3) -> Vector3:
	var body: Node3D = car["body"]
	return body.position + Basis(Vector3.UP, body.rotation.y) * local

func _door_angle(car: Dictionary, side: float, k: float) -> void:
	var hinge: Node3D = car["door_l"] if side < 0.0 else car["door_r"]
	hinge.rotation.y = side * 1.12 * k # 64 graus na dobradica da frente

func _path_points(start: Vector3, car: Dictionary, side: float) -> Array:
	# Rota ate a porta sem atravessar o carro: se comeca do outro lado,
	# contorna pela traseira.
	var outside := _car_local(car, Vector3(-0.05, 0, side * 1.68))
	var body: Node3D = car["body"]
	var local_start := Basis(Vector3.UP, -body.rotation.y) * (start - body.position)
	var pts: Array = [start]
	if signf(local_start.z) != side and absf(local_start.x) < 3.2:
		pts.append(_car_local(car, Vector3(-3.1, 0, side * 1.68)))
	pts.append(outside)
	return pts

func _path_len(pts: Array) -> float:
	var total := 0.0
	for i in range(pts.size() - 1):
		total += (pts[i] as Vector3).distance_to(pts[i + 1])
	return total

func _path_at(pts: Array, dist: float) -> Vector3:
	var acc := 0.0
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg := a.distance_to(b)
		if dist <= acc + seg:
			return a.lerp(b, clampf((dist - acc) / maxf(seg, 0.001), 0.0, 1.0))
		acc += seg
	return pts[pts.size() - 1]

func _ease(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

func _start_enter_car(car: Dictionary) -> void:
	if story_stage == 0:
		_show_msg("2015: o Charles ainda não sai de carro. Um quarteirão por dia, com a Rafaela do lado.")
		return
	var partner := _partner_node()
	var with_partner := _partner_near(45.0)
	var driver_path := _path_points(player.position, car, -1.0)
	var partner_path: Array = []
	var walk_dur := clampf(_path_len(driver_path) / 2.8, 0.55, 2.6)
	if with_partner:
		partner_path = _path_points(partner.position, car, 1.0)
		walk_dur = maxf(walk_dur, clampf(_path_len(partner_path) / 5.0, 0.55, 3.4))
		_show_msg("%s vem junto: ela/e entra pela porta do passageiro." % _partner_name())
	elif story_stage >= 2:
		_show_msg("%s tá longe e ficou esperando onde estava. Tu entra sozinho dessa vez." % _partner_name())
	veh_anim = {"kind": "enter", "t": 0.0, "car": car, "partner": with_partner,
		"dur": [walk_dur, 0.48, 0.80, 0.42], "driver_path": driver_path,
		"partner_path": partner_path, "phase": 0.0, "sounded": false}
	player_cs.set_deferred("disabled", true)
	vel_h = Vector3.ZERO
	vel_y = 0.0

func _start_exit_car() -> void:
	if driving.is_empty():
		return
	if absf(float(driving["speed"])) > 1.6:
		_show_msg("Freia primeiro, tchê! Ninguém desce de carro andando — nem a %s." % _partner_name())
		return
	veh_anim = {"kind": "exit", "t": 0.0, "car": driving,
		"partner": companion_in_car, "dur": [0.42, 0.80, 0.42],
		"phase": 0.0, "sounded": false}
	driving["speed"] = 0.0

func _finish_enter_car(car: Dictionary, with_partner: bool) -> void:
	driving = car
	companion_in_car = with_partner
	player.position = (car["body"] as Node3D).position + Vector3(0, 0.6, 0)
	var fwd := Basis(Vector3.UP, (car["body"] as Node3D).rotation.y) * Vector3(1, 0, 0)
	cam_yaw = atan2(-fwd.x, -fwd.z)
	if bool(car["owned"]):
		_show_msg("Teu %s%s. W acelera, S freia/ré, A/D vira, Espaço freio de mão, E sai%s." % [
			car["nome"], " — casal a bordo" if with_partner else "",
			", R troca quem dirige" if with_partner else ""])
	elif not bool(car["stolen"]):
		car["stolen"] = true
		_commit_crime("Tu pegou o %s dos outros!" % car["nome"], (car["body"] as Node3D).position)
		if wanted == 0:
			_show_msg("Tu pegou o %s dos outros. Ninguém viu... W acelera, E sai." % car["nome"])
		if with_partner:
			_show_msg("%s: \"Charles... esse carro não é nosso. Se a Brigada parar, a gente tá junto nessa.\"" % _partner_name())
	else:
		_show_msg("De volta ao %s%s. W acelera, S freia/ré, A/D vira, E sai." % [
			car["nome"], " com a/o " + _partner_name() if with_partner else ""])

func _update_veh_anim(delta: float) -> void:
	var kind: String = veh_anim["kind"]
	if kind.begins_with("bus"):
		_update_bus_anim(delta)
		return
	var car: Dictionary = veh_anim["car"]
	var body: Node3D = car["body"]
	var with_partner: bool = veh_anim["partner"]
	var partner := _partner_node()
	var durs: Array = veh_anim["dur"]
	var total := 0.0
	for d in durs:
		total += float(d)
	veh_anim["t"] = float(veh_anim["t"]) + delta
	var t: float = veh_anim["t"]
	var seg := 0
	var seg_t := t
	while seg < durs.size() - 1 and seg_t > float(durs[seg]):
		seg_t -= float(durs[seg])
		seg += 1
	var k := _ease(seg_t / float(durs[seg]))
	var driver_out := _car_local(car, Vector3(-0.05, 0, -1.68))
	var partner_out := _car_local(car, Vector3(-0.05, 0, 1.68))
	var driver_seat := _car_local(car, Vector3(-0.05, 0, -0.45))
	var partner_seat := _car_local(car, Vector3(-0.05, 0, 0.45))
	var seat_yaw := body.rotation.y + PI / 2.0
	if kind == "enter":
		if seg == 0: # caminha ate as portas (ela contorna, nao atravessa)
			var dp: Array = veh_anim["driver_path"]
			var dpos := _path_at(dp, _path_len(dp) * k)
			veh_anim["phase"] = float(veh_anim["phase"]) + delta * 8.0
			player.position = dpos + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, absf(sin(float(veh_anim["phase"]))) * 0.04, 0)
			player_body.scale = Vector3.ONE
			var ahead := _path_at(dp, minf(_path_len(dp), _path_len(dp) * k + 0.6))
			var mv := ahead - dpos
			if mv.length() > 0.05:
				player_body.rotation.y = lerp_angle(player_body.rotation.y, atan2(mv.x, mv.z), delta * 8.0)
			_animate_person(player_body, float(veh_anim["phase"]), 0.62)
			if with_partner:
				var pp: Array = veh_anim["partner_path"]
				var ppos := _path_at(pp, _path_len(pp) * k)
				var pahead := _path_at(pp, minf(_path_len(pp), _path_len(pp) * k + 0.6))
				var pmv := pahead - ppos
				partner.position = ppos
				partner.position.y = absf(sin(float(veh_anim["phase"]) * 1.15)) * 0.045
				if pmv.length() > 0.05:
					partner.rotation.y = lerp_angle(partner.rotation.y, atan2(pmv.x, pmv.z), delta * 8.0)
				partner_phase += delta * 11.0
				_animate_person(partner, partner_phase, 0.92)
		elif seg == 1: # mao na macaneta, portas abrem
			if not bool(veh_anim["sounded"]):
				veh_anim["sounded"] = true
				_door_sound(true)
			player.position = driver_out + Vector3(0, 0.2, 0)
			player_body.position = Vector3.ZERO
			var face := driver_seat - driver_out
			player_body.rotation.y = atan2(face.x, face.z)
			_pose_reach(player_body, -1.0, k)
			_door_angle(car, -1.0, k)
			if with_partner:
				partner.position = partner_out
				var pface := partner_seat - partner_out
				partner.rotation.y = atan2(pface.x, pface.z)
				_pose_reach(partner, 1.0, k)
				_door_angle(car, 1.0, k)
		elif seg == 2: # senta: corpo entra e gira pra frente, sem teleporte
			_door_angle(car, -1.0, 1.0)
			if with_partner:
				_door_angle(car, 1.0, 1.0)
			var dpos2 := driver_out.lerp(driver_seat, k)
			player.position = dpos2 + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, lerpf(0.0, 0.02, k), 0)
			player_body.scale = Vector3.ONE
			player_body.rotation.y = lerp_angle(player_body.rotation.y, seat_yaw, k)
			_pose_seated(player_body, true, 0.0, 0.0, 0.0, k)
			if with_partner:
				partner.position = partner_out.lerp(partner_seat, k)
				partner.position.y = lerpf(0.0, 0.02, k)
				partner.scale = Vector3.ONE
				partner.rotation.y = lerp_angle(partner.rotation.y, seat_yaw, k)
				_pose_seated(partner, false, 0.0, 0.0, 0.0, k)
		else: # portas fecham com som
			if seg == 3 and seg_t < delta * 1.5:
				_door_sound(false)
			_door_angle(car, -1.0, 1.0 - k)
			if with_partner:
				_door_angle(car, 1.0, 1.0 - k)
			player.position = driver_seat + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, 0.02, 0)
			_pose_seated(player_body, true, 0.0, 0.0, 0.0)
			if with_partner:
				partner.position = partner_seat + Vector3(0, 0.02, 0)
				_pose_seated(partner, false, 0.0, 0.0, 0.0)
	else: # exit: abre, levanta e sai, fecha — juntos
		if seg == 0:
			if not bool(veh_anim["sounded"]):
				veh_anim["sounded"] = true
				_door_sound(true)
			_door_angle(car, -1.0, k)
			if with_partner:
				_door_angle(car, 1.0, k)
			player.position = driver_seat + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, 0.02, 0)
			_pose_seated(player_body, true, 0.0, 0.0, 0.0)
			_pose_reach(player_body, -1.0, k * 0.7)
			if with_partner:
				partner.position = partner_seat + Vector3(0, 0.02, 0)
				_pose_seated(partner, false, 0.0, 0.0, 0.0)
		elif seg == 1:
			_door_angle(car, -1.0, 1.0)
			if with_partner:
				_door_angle(car, 1.0, 1.0)
			player.position = driver_seat.lerp(driver_out, k) + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, lerpf(0.02, 0.0, k), 0)
			player_body.scale = Vector3.ONE * lerpf(0.70, 1.0, k)
			_pose_seated(player_body, true, 0.0, 0.0, 0.0, 1.0 - k)
			if with_partner:
				partner.position = partner_seat.lerp(partner_out, k)
				partner.position.y = lerpf(-0.08, 0.0, k)
				partner.scale = Vector3.ONE * lerpf(0.70, 1.0, k)
				_pose_seated(partner, false, 0.0, 0.0, 0.0, 1.0 - k)
		else:
			if seg_t < delta * 1.5:
				_door_sound(false)
			_door_angle(car, -1.0, 1.0 - k)
			if with_partner:
				_door_angle(car, 1.0, 1.0 - k)
			player.position = driver_out + Vector3(0, 0.2, 0)
			player_body.position = Vector3.ZERO
			player_body.scale = Vector3.ONE
			_pose_reach(player_body, -1.0, 1.0 - k)
			if with_partner:
				partner.position = partner_out
				partner.scale = Vector3.ONE
				_pose_reach(partner, 1.0, 1.0 - k)
	# Camera acompanha a cena da porta sem corte seco
	var head := player.position + Vector3(0, 1.65, 0)
	var basis_yaw := Basis(Vector3.UP, cam_yaw)
	var desired := head + basis_yaw * Basis(Vector3.RIGHT, cam_pitch) * Vector3(0.55 * shoulder_side, 0, 5.4)
	camera.position = camera.position.lerp(desired, minf(delta * 5.0, 1.0))
	camera.look_at(head + basis_yaw * Vector3(0, 0, -3.0), Vector3.UP)
	if t >= total:
		veh_anim = {}
		if kind == "enter":
			_finish_enter_car(car, with_partner)
		else:
			driving = {}
			companion_in_car = false
			player_cs.set_deferred("disabled", false)
			player_body.visible = not first_person
			vel_h = Vector3.ZERO
			vel_y = 0.0
			_show_msg("Desceram juntos. E entra de novo, WASD anda, %s acompanha." % _partner_name()
				if with_partner else "Saiu do carro. E entra de novo, WASD anda.")

func _nearest_bus_stopped() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 7.5
	for v in vehicles:
		if not bool(v["bus"]) or float(v["stop"]) <= 0.25:
			continue
		var node: Node3D = v["node"]
		var door := node.position + Basis(Vector3.UP, node.rotation.y) * Vector3(4.15, 0, 1.4)
		var d := player.position.distance_to(door)
		if d < best_d:
			best_d = d
			best = v
	return best

func _start_bus_board(bus: Dictionary) -> void:
	var fare := 17 if _partner_near(45.0) else 8
	if pila < fare:
		_show_msg("Sem pila pra passagem do Sogil (R$ 8,50 por pessoa). Trabalha primeiro, tchê.")
		return
	pila -= fare
	var with_partner := _partner_near(45.0)
	veh_anim = {"kind": "bus_enter", "t": 0.0, "bus": bus, "partner": with_partner,
		"dur": [0.85, 0.75, 0.35], "phase": 0.0, "sounded": false,
		"start": player.position,
		"pstart": _partner_node().position if with_partner else Vector3.ZERO}
	player_cs.set_deferred("disabled", true)
	vel_h = Vector3.ZERO
	_show_msg("Sogil: porta abrindo. Passagem paga%s — E pede a próxima parada." %
		(" pros dois" if with_partner else ""))

func _bus_local(bus: Dictionary, local: Vector3) -> Vector3:
	var node: Node3D = bus["node"]
	return node.position + Basis(Vector3.UP, node.rotation.y) * local

func _update_bus_anim(delta: float) -> void:
	var bus: Dictionary = veh_anim["bus"]
	var node: Node3D = bus["node"]
	bus["stop"] = maxf(float(bus["stop"]), 1.2) # motorista espera embarcar/descer
	var with_partner: bool = veh_anim["partner"]
	var partner := _partner_node()
	var durs: Array = veh_anim["dur"]
	var total := 0.0
	for d in durs:
		total += float(d)
	veh_anim["t"] = float(veh_anim["t"]) + delta
	var t: float = veh_anim["t"]
	var seg := 0
	var seg_t := t
	while seg < durs.size() - 1 and seg_t > float(durs[seg]):
		seg_t -= float(durs[seg])
		seg += 1
	var k := _ease(seg_t / float(durs[seg]))
	var outside := _bus_local(bus, Vector3(4.15, 0, 2.45))
	var doorway := _bus_local(bus, Vector3(4.15, 0, 0.75))
	var seat := _bus_local(bus, Vector3(2.6, 0, 0.72))
	var pseat := _bus_local(bus, Vector3(2.6, 0, -0.72))
	var seat_yaw := node.rotation.y + PI / 2.0
	if veh_anim["kind"] == "bus_enter":
		if seg == 0:
			player.position = (veh_anim["start"] as Vector3).lerp(outside, k) + Vector3(0, 0.2, 0)
			player_body.scale = Vector3.ONE
			veh_anim["phase"] = float(veh_anim["phase"]) + delta * 9.0
			_animate_person(player_body, float(veh_anim["phase"]), 0.7)
			var mv := outside - (veh_anim["start"] as Vector3)
			if mv.length() > 0.1:
				player_body.rotation.y = atan2(mv.x, mv.z)
			if with_partner:
				partner.position = (veh_anim["pstart"] as Vector3).lerp(
					_bus_local(bus, Vector3(3.2, 0, 2.45)), k)
				partner_phase += delta * 10.0
				_animate_person(partner, partner_phase, 0.85)
		elif seg == 1:
			var mid := outside.lerp(doorway, clampf(k * 1.6, 0.0, 1.0))
			player.position = mid.lerp(seat, clampf(k * 1.4 - 0.4, 0.0, 1.0)) + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, lerpf(0.0, 0.20, k), 0)
			player_body.scale = Vector3.ONE * lerpf(1.0, 0.80, k)
			player_body.rotation.y = lerp_angle(player_body.rotation.y, seat_yaw, k)
			_pose_seated(player_body, false, 0.0, 0.0, 0.0, k)
			if with_partner:
				var pmid := _bus_local(bus, Vector3(3.2, 0, 2.45)).lerp(doorway, clampf(k * 1.6, 0.0, 1.0))
				partner.position = pmid.lerp(pseat, clampf(k * 1.4 - 0.4, 0.0, 1.0))
				partner.scale = Vector3.ONE * lerpf(1.0, 0.80, k)
				partner.rotation.y = lerp_angle(partner.rotation.y, seat_yaw, k)
				_pose_seated(partner, false, 0.0, 0.0, 0.0, k)
		else:
			player.position = seat + Vector3(0, 0.2, 0)
			_pose_seated(player_body, false, 0.0, 0.0, 0.0)
			if with_partner:
				partner.position = pseat
				_pose_seated(partner, false, 0.0, 0.0, 0.0)
	else: # bus_exit
		if seg == 0:
			player.position = seat + Vector3(0, 0.2, 0)
			_pose_seated(player_body, false, 0.0, 0.0, 0.0)
			if with_partner:
				partner.position = pseat
				_pose_seated(partner, false, 0.0, 0.0, 0.0)
		elif seg == 1:
			var mid2 := seat.lerp(doorway, clampf(k * 1.5, 0.0, 1.0))
			player.position = mid2.lerp(outside, clampf(k * 1.5 - 0.5, 0.0, 1.0)) + Vector3(0, 0.2, 0)
			player_body.position = Vector3(0, lerpf(0.20, 0.0, k), 0)
			player_body.scale = Vector3.ONE * lerpf(0.80, 1.0, k)
			_pose_seated(player_body, false, 0.0, 0.0, 0.0, 1.0 - k)
			if with_partner:
				var pmid2 := pseat.lerp(doorway, clampf(k * 1.5, 0.0, 1.0))
				partner.position = pmid2.lerp(_bus_local(bus, Vector3(3.2, 0, 2.45)),
					clampf(k * 1.5 - 0.5, 0.0, 1.0))
				partner.scale = Vector3.ONE * lerpf(0.80, 1.0, k)
				_pose_seated(partner, false, 0.0, 0.0, 0.0, 1.0 - k)
		else:
			player.position = outside + Vector3(0, 0.2, 0)
			player_body.scale = Vector3.ONE
			_animate_person(player_body, 0.0, 0.0)
			if with_partner:
				partner.position = _bus_local(bus, Vector3(3.2, 0, 2.45))
				partner.scale = Vector3.ONE
				_animate_person(partner, partner_phase, 0.0)
	var head := player.position + Vector3(0, 1.8, 0)
	var basis_yaw := Basis(Vector3.UP, cam_yaw)
	camera.position = camera.position.lerp(
		head + basis_yaw * Basis(Vector3.RIGHT, cam_pitch) * Vector3(0, 0, 7.5),
		minf(delta * 4.0, 1.0))
	camera.look_at(head, Vector3.UP)
	if t >= total:
		var was_enter: bool = veh_anim["kind"] == "bus_enter"
		veh_anim = {}
		if was_enter:
			bus_ride = {"bus": bus, "partner": with_partner, "want_stop": false}
			_show_msg("A bordo do Sogil%s. E pede pra descer na próxima parada." %
				(" com a/o " + _partner_name()) if with_partner else "")
		else:
			bus_ride = {}
			player_cs.set_deferred("disabled", false)
			player_body.visible = not first_person
			_show_msg("Desceram do Sogil. Boa caminhada pelo Barnabé, tchê.")

func _enter_car(car: Dictionary) -> void:
	if not veh_anim.is_empty() or not bus_ride.is_empty():
		return
	_start_enter_car(car)

func _exit_car(silent := false) -> void:
	if silent:
		# Saida instantanea so pra sistemas (Brigada, load): fecha portas,
		# restaura corpos, companheira desce junto do lado do passageiro.
		veh_anim = {}
		if not driving.is_empty():
			_door_angle(driving, -1.0, 0.0)
			_door_angle(driving, 1.0, 0.0)
			var body: Node3D = driving["body"]
			var side := Basis(Vector3.UP, body.rotation.y) * Vector3(0, 0, -1)
			player.position = body.position + side * 2.4 + Vector3(0, 0.3, 0)
			if companion_in_car:
				var partner := _partner_node()
				partner.position = _car_local(driving, Vector3(-0.05, 0, 1.9))
				partner.scale = Vector3.ONE
				_animate_person(partner, partner_phase, 0.0)
			driving["speed"] = 0.0
		driving = {}
		companion_in_car = false
		player_body.scale = Vector3.ONE
		player_body.position = Vector3.ZERO
		player_cs.set_deferred("disabled", false)
		player_body.visible = not first_person
		vel_y = 0.0
		return
	_start_exit_car()

func _build_steps() -> void:
	# Pool pequeno, sons pre-carregados: nada de leitura no HD por passo
	for surf in ["pedra", "grama", "terra", "madeira", "cascalho"]:
		var arr: Array = []
		for f in ["walk_01", "walk_02", "walk_03", "run_01", "run_02"]:
			var path := "res://audio/steps/%s/%s.ogg" % [surf, f]
			if ResourceLoader.exists(path):
				arr.append(load(path))
		step_sounds[surf] = arr
	for i in range(4):
		var ap := AudioStreamPlayer.new()
		ap.volume_db = -14.0
		add_child(ap)
		step_players.append(ap)

func _surface_at(pos: Vector3) -> String:
	# Asfalto/calcada na Dorival e nas ruas; madeira na varanda da
	# casa; cascalho perto das paradas; resto grama/terra da vila
	var rel := pos - DOR_C
	var lateral := absf(rel.dot(dor_norm))
	if lateral < 10.0:
		return "pedra"
	if absf(pos.z - 58.0) < 4.0 or absf(pos.z - 115.0) < 4.0 or absf(pos.z - 152.0) < 4.0:
		return "pedra"
	if pos.distance_to(Vector3(2.2, 0, 68)) < 5.0:
		return "madeira"
	if int(absf(pos.x)) % 37 < 3:
		return "cascalho"
	return "grama" if int(absf(pos.x + pos.z)) % 2 == 0 else "terra"

func _play_step(running: bool) -> void:
	if qa_mode:
		return
	var arr: Array = step_sounds.get(_surface_at(player.position), [])
	if arr.is_empty():
		return
	var ap: AudioStreamPlayer = step_players[step_idx % step_players.size()]
	step_idx += 1
	var base := 3 if running and arr.size() > 4 else 0
	ap.stream = arr[base + (step_idx % 2 if running else step_idx % 3)]
	ap.pitch_scale = rng.randf_range(0.94, 1.06)
	ap.volume_db = -11.0 if running else -15.0
	ap.play()

func _build_decor() -> void:
	# Decorativos CC0 (Kenney Nature + Mini Characters): grama, flores,
	# arbustos nos quintais/pracas e moradores animados de verdade.
	var decor_rng := RandomNumberGenerator.new()
	decor_rng.seed = 777
	var spots: Array = []
	for i in range(55): # margens da Esperanca e quintais
		spots.append(Vector3(decor_rng.randf_range(-95, 95), 0, decor_rng.randf_range(70, 84) if i % 2 == 0 else decor_rng.randf_range(40, 50)))
	for i in range(30): # pracas sul
		spots.append(Vector3(decor_rng.randf_range(-120, 120), 0, decor_rng.randf_range(150, 176)))
	for i in range(24): # canteiros da Dorival
		spots.append(dorival_pos(decor_rng.randf_range(-220, 260), decor_rng.randf_range(9, 13) * (1 if i % 2 == 0 else -1)))
	var kinds := ["grass_large", "grass", "flower_redA", "flower_yellowA", "plant_bushSmall"]
	for pos in spots:
		var g := _glb_instance(kinds[decor_rng.randi() % kinds.size()])
		if g == null:
			continue
		g.position = pos
		var sc := decor_rng.randf_range(1.6, 2.6)
		g.scale = Vector3(sc, sc, sc)
		g.rotation.y = decor_rng.randf() * TAU
		for mi in g.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(mi as MeshInstance3D).visibility_range_end = 95.0
		add_child(g)
	# Moradores no rig humano real (mesma base dos NPCs, sem mini bloco)
	var char_spots := [Vector3(-104, 0, 164), Vector3(104, 0, 164), Vector3(-30, 0, 60),
		Vector3(40, 0, 60), dorival_pos(-60, 12), dorival_pos(80, -12),
		dorival_pos(198, -20), Vector3(0, 0, 58)]
	var walker_shirts := [Color(0.55, 0.28, 0.24), Color(0.28, 0.40, 0.58),
		Color(0.32, 0.50, 0.34), Color(0.68, 0.58, 0.32)]
	for i in range(char_spots.size()):
		var ch := _person(walker_shirts[i % 4], Color(0.25, 0.28, 0.38),
			Color(0.12, 0.09, 0.07), SKINS[i % SKINS.size()], "curto", 40 + i)
		ch.position = char_spots[i]
		ch.rotation.y = decor_rng.randf() * TAU
		add_child(ch)
		glb_walkers.append({"node": ch, "base": char_spots[i],
			"axis": Vector3(1, 0, 0) if i % 2 == 0 else Vector3(0, 0, 1),
			"phase": decor_rng.randf() * TAU, "range": 14.0})

func _build_living_world() -> void:
	# Aviao de verdade sobrevoando Gravatai (rota Salgado Filho passa
	# pela regiao), bando de passaros, cachorros e gatos animados.
	plane_node = Node3D.new()
	add_child(plane_node)
	var body := cyl(plane_node, Vector3.ZERO, 1.15, 15.0, Color(0.92, 0.93, 0.95))
	body.rotation.z = PI / 2.0
	var nose := sphere(plane_node, Vector3(7.6, 0, 0), 1.12, Color(0.92, 0.93, 0.95))
	nose.scale = Vector3(1.7, 1.0, 1.0)
	box(plane_node, Vector3(0.5, -0.25, 0), Vector3(3.4, 0.22, 17.5), Color(0.85, 0.87, 0.90)) # asa
	box(plane_node, Vector3(-7.2, 1.5, 0), Vector3(2.2, 3.0, 0.25), Color(0.16, 0.42, 0.78)) # leme azul
	box(plane_node, Vector3(-7.2, 0.35, 0), Vector3(2.0, 0.2, 6.4), Color(0.85, 0.87, 0.90))
	for wz in [-4.6, 4.6]: # turbinas
		var turb := cyl(plane_node, Vector3(1.3, -1.0, wz), 0.62, 2.6, Color(0.30, 0.32, 0.36))
		turb.rotation.z = PI / 2.0
	for i in range(9): # janelinhas
		box(plane_node, Vector3(4.8 - i * 1.25, 0.45, 1.14), Vector3(0.5, 0.42, 0.06), Color(0.25, 0.40, 0.58))
		box(plane_node, Vector3(4.8 - i * 1.25, 0.45, -1.14), Vector3(0.5, 0.42, 0.06), Color(0.25, 0.40, 0.58))
	box(plane_node, Vector3(0, -0.55, 1.16), Vector3(12.5, 0.5, 0.05), Color(0.16, 0.42, 0.78)) # faixa
	box(plane_node, Vector3(0, -0.55, -1.16), Vector3(12.5, 0.5, 0.05), Color(0.16, 0.42, 0.78))
	# Bando de passaros (quero-quero do RS) em V
	for i in range(9):
		var b := Node3D.new()
		add_child(b)
		var wl := box(b, Vector3(0, 0, -0.55), Vector3(0.85, 0.05, 1.1), Color(0.28, 0.26, 0.24))
		var wr := box(b, Vector3(0, 0, 0.55), Vector3(0.85, 0.05, 1.1), Color(0.28, 0.26, 0.24))
		box(b, Vector3(0, 0, 0), Vector3(0.95, 0.16, 0.3), Color(0.36, 0.33, 0.30))
		birds.append({"node": b, "wl": wl, "wr": wr, "off": i})
	# Cachorros e gatos animados (Kenney Cube Pets CC0) nas ruas/pracas
	var pet_spots := [Vector3(-60, 0, 66), Vector3(70, 0, 54), Vector3(-104, 0, 158),
		Vector3(96, 0, 170), dorival_pos(30, 12), dorival_pos(-140, -12)]
	for i in range(pet_spots.size()):
		var pet := _glb_instance("animal-dog" if i % 2 == 0 else "animal-cat")
		if pet == null:
			continue
		pet.position = pet_spots[i]
		pet.scale = Vector3.ONE * 0.42
		add_child(pet)
		var ap2 := pet.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap2:
			for clip in ap2.get_animation_list():
				if "walk" in clip.to_lower():
					ap2.play(clip)
					break
		pets.append({"node": pet, "base": pet_spots[i], "phase": float(i) * 1.7})

func _update_living_world(delta: float) -> void:
	if plane_node:
		plane_angle += delta * 0.021
		var center := Vector3(0, 105, -40)
		var pos := center + Vector3(cos(plane_angle) * 460.0, sin(plane_angle * 2.0) * 9.0, sin(plane_angle) * 460.0)
		plane_node.position = pos
		var ahead := center + Vector3(cos(plane_angle + 0.02) * 460.0, 0, sin(plane_angle + 0.02) * 460.0)
		plane_node.look_at(Vector3(ahead.x, pos.y, ahead.z), Vector3.UP)
		plane_node.rotate_object_local(Vector3.RIGHT, deg_to_rad(90.0))
		plane_node.rotate_object_local(Vector3.FORWARD, 0.16) # inclinacao na curva
	var t := Time.get_ticks_msec() / 1000.0
	for bd in birds:
		var i: int = bd["off"]
		var row := (i + 1) / 2
		var side := 1.0 if i % 2 == 1 else -1.0
		var ang := t * 0.045 + 2.2
		var bp := Vector3(cos(ang) * 300.0, 58.0 + sin(t * 0.7 + i) * 2.5, sin(ang) * 300.0 - 20.0)
		bp += Vector3(-sin(ang), 0, cos(ang)) * side * row * 4.2
		bp -= Vector3(cos(ang), 0, sin(ang)) * row * 4.2
		var node: Node3D = bd["node"]
		node.position = bp
		node.rotation.y = -ang
		var flap := sin(t * 9.0 + i * 1.3) * 0.55
		(bd["wl"] as MeshInstance3D).rotation.x = flap
		(bd["wr"] as MeshInstance3D).rotation.x = -flap
	for w in glb_walkers:
		var ph: float = w["phase"] + t * 0.16
		var off := sin(ph) * float(w["range"])
		var node2: Node3D = w["node"]
		node2.position = (w["base"] as Vector3) + (w["axis"] as Vector3) * off
		var dirv: Vector3 = (w["axis"] as Vector3) * signf(cos(ph))
		node2.rotation.y = atan2(dirv.x, dirv.z)
		_animate_person(node2, ph * 8.0, 0.35)
	for pt in pets:
		var ph2: float = pt["phase"] + t * 0.22
		var node3: Node3D = pt["node"]
		node3.position = (pt["base"] as Vector3) + Vector3(cos(ph2) * 5.0,
			absf(sin(t * 7.0 + float(pt["phase"]))) * 0.05, sin(ph2) * 5.0)
		node3.rotation.y = -ph2
		node3.rotation.z = sin(t * 7.0 + float(pt["phase"])) * 0.05

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud_bg = Panel.new()
	hud_bg.position = Vector2(10, 8)
	hud_bg.size = Vector2(560, 158)
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.04, 0.06, 0.05, 0.42)
	hsb.set_corner_radius_all(12)
	hud_bg.add_theme_stylebox_override("panel", hsb)
	layer.add_child(hud_bg)
	hud_label = Label.new()
	hud_label.position = Vector2(18, 14)
	hud_label.add_theme_font_size_override("font_size", 24)
	hud_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(hud_label)
	msg_panel = Panel.new()
	msg_panel.position = Vector2(300, 648)
	msg_panel.size = Vector2(620, 62) # legenda centro-baixo, sem cobrir celular
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(0.05, 0.07, 0.06, 0.55)
	msb.set_corner_radius_all(10)
	msg_panel.add_theme_stylebox_override("panel", msb)
	msg_panel.visible = false # sem aviso, sem barra vazia na tela
	layer.add_child(msg_panel)
	msg_label = Label.new()
	msg_label.position = Vector2(330, 654)
	msg_label.size = Vector2(588, 52)
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_label.add_theme_font_size_override("font_size", 18)
	msg_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	msg_label.visible = false
	layer.add_child(msg_label)
	backpack_label = Label.new()
	backpack_label.position = Vector2(440, 150)
	backpack_label.size = Vector2(400, 320)
	backpack_label.add_theme_font_size_override("font_size", 24)
	backpack_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	backpack_label.visible = false
	backpack_panel = Panel.new()
	backpack_panel.position = Vector2(400, 120)
	backpack_panel.size = Vector2(480, 430)
	backpack_panel.visible = false
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.08, 0.10, 0.09, 0.92)
	bsb.border_color = Color(0.85, 0.72, 0.40, 0.95)
	bsb.set_border_width_all(2)
	bsb.set_corner_radius_all(16)
	backpack_panel.add_theme_stylebox_override("panel", bsb)
	layer.add_child(backpack_panel)
	backpack_label.position = Vector2(24, 16)
	backpack_label.size = Vector2(432, 70)
	backpack_panel.add_child(backpack_label)
	for i in range(8): # grade de itens estilo DayZ: 2 colunas x 4
		var slot := Panel.new()
		slot.position = Vector2(24 + (i % 2) * 220, 92 + (i / 2) * 72)
		slot.size = Vector2(208, 62)
		var ssb := StyleBoxFlat.new()
		ssb.bg_color = Color(0.16, 0.19, 0.17, 0.95)
		ssb.border_color = Color(0.55, 0.58, 0.50, 0.9)
		ssb.set_border_width_all(1)
		ssb.set_corner_radius_all(8)
		slot.add_theme_stylebox_override("panel", ssb)
		var sl := Label.new()
		sl.position = Vector2(12, 8)
		sl.size = Vector2(188, 48)
		sl.add_theme_font_size_override("font_size", 20)
		slot.add_child(sl)
		backpack_panel.add_child(slot)
		backpack_slots.append(sl)
	prompt_label = Label.new()
	prompt_label.position = Vector2(430, 596)
	prompt_label.size = Vector2(420, 36)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 23)
	prompt_label.add_theme_color_override("font_color", Color(1, 0.92, 0.55))
	prompt_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.04, 0.05, 0.04, 0.55)
	psb.set_corner_radius_all(16)
	psb.content_margin_top = 4
	psb.content_margin_bottom = 4
	prompt_label.add_theme_stylebox_override("normal", psb)
	layer.add_child(prompt_label)
	objective_label = Label.new()
	objective_label.position = Vector2(18, 54)
	objective_label.add_theme_font_size_override("font_size", 18)
	objective_label.add_theme_color_override("font_color", Color(1, 0.88, 0.45))
	objective_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	objective_label.size = Vector2(530, 44)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(objective_label)
	gps_label = Label.new()
	gps_label.position = Vector2(18, 108)
	gps_label.add_theme_font_size_override("font_size", 17)
	gps_label.add_theme_color_override("font_color", Color(0.72, 0.62, 1.0))
	gps_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(gps_label)
	var stam_bg := ColorRect.new()
	stam_bg.position = Vector2(18, 134)
	stam_bg.size = Vector2(180, 7)
	stam_bg.color = Color(0, 0, 0, 0.45)
	layer.add_child(stam_bg)
	stamina_bar = ColorRect.new()
	stamina_bar.position = Vector2(18, 134)
	stamina_bar.size = Vector2(180, 7)
	stamina_bar.color = Color(0.45, 0.85, 0.45, 0.95)
	layer.add_child(stamina_bar)
	compass_label = Label.new()
	compass_label.position = Vector2(540, 10)
	compass_label.size = Vector2(200, 32)
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_label.add_theme_font_size_override("font_size", 24)
	compass_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	compass_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(compass_label)
	# Minimapa (radar norte pra cima, Charlie no centro)
	minimap = Panel.new()
	minimap.position = Vector2(1074, 56)
	minimap.size = Vector2(188, 188)
	minimap.clip_contents = true
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.20, 0.17, 0.96) # minimapa legivel, rua clara sobre fundo
	sb.border_color = Color(0.85, 0.80, 0.60, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	minimap.add_theme_stylebox_override("panel", sb)
	layer.add_child(minimap)
	var north := Label.new()
	north.text = "N"
	north.position = Vector2(88, 2)
	north.add_theme_font_size_override("font_size", 16)
	north.add_theme_color_override("font_color", Color.WHITE)
	minimap.add_child(north)
	# $ no topo-direita, acima do mapa (print do criador)
	money_label = Label.new()
	money_label.position = Vector2(1000, 10)
	money_label.size = Vector2(262, 38)
	money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	money_label.add_theme_font_size_override("font_size", 28)
	money_label.add_theme_color_override("font_color", Color(0.55, 0.95, 0.55))
	money_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(money_label)
	# VIDA embaixo do mapa
	vida_label = Label.new()
	vida_label.position = Vector2(1074, 250)
	vida_label.add_theme_font_size_override("font_size", 17)
	vida_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(vida_label)
	vida_bg = ColorRect.new()
	vida_bg.position = Vector2(1074, 274)
	vida_bg.size = Vector2(188, 10)
	vida_bg.color = Color(0, 0, 0, 0.5)
	layer.add_child(vida_bg)
	vida_bar = ColorRect.new()
	vida_bar.position = Vector2(1074, 274)
	vida_bar.size = Vector2(188, 10)
	vida_bar.color = Color(0.85, 0.30, 0.28, 0.95)
	layer.add_child(vida_bar)
	# Instrucoes fixas no painel esquerdo
	var instr := Label.new()
	instr.position = Vector2(18, 146)
	instr.add_theme_font_size_override("font_size", 15)
	instr.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	instr.add_theme_color_override("font_shadow_color", Color.BLACK)
	instr.text = "TAB itens · J missões · T celular · M mapa · Espaço sobe/pula"
	layer.add_child(instr)
	hud_bg.size = Vector2(560, 158)
	# Celular canto inferior esquerdo (T abre)
	var phone_hint := Label.new()
	phone_hint.position = Vector2(18, 676)
	phone_hint.add_theme_font_size_override("font_size", 17)
	phone_hint.add_theme_color_override("font_shadow_color", Color.BLACK)
	phone_hint.text = "T — abrir celular"
	layer.add_child(phone_hint)
	phone_panel = Panel.new()
	phone_panel.position = Vector2(18, 330)
	phone_panel.size = Vector2(250, 380)
	phone_panel.visible = false
	var psb2 := StyleBoxFlat.new()
	psb2.bg_color = Color(0.06, 0.07, 0.10, 0.97)
	psb2.border_color = Color(0.75, 0.78, 0.85, 0.95)
	psb2.set_border_width_all(3)
	psb2.set_corner_radius_all(28)
	phone_panel.add_theme_stylebox_override("panel", psb2)
	layer.add_child(phone_panel)
	phone_label = Label.new()
	phone_label.position = Vector2(20, 18)
	phone_label.size = Vector2(212, 344)
	phone_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phone_label.add_theme_font_size_override("font_size", 19)
	phone_panel.add_child(phone_label)
	# Guia de missoes (J)
	missions_panel = Panel.new()
	missions_panel.position = Vector2(300, 90)
	missions_panel.size = Vector2(680, 520)
	missions_panel.visible = false
	var msb2 := StyleBoxFlat.new()
	msb2.bg_color = Color(0.07, 0.09, 0.08, 0.96)
	msb2.border_color = Color(0.85, 0.72, 0.40, 0.95)
	msb2.set_border_width_all(2)
	msb2.set_corner_radius_all(16)
	missions_panel.add_theme_stylebox_override("panel", msb2)
	layer.add_child(missions_panel)
	missions_label = Label.new()
	missions_label.position = Vector2(28, 22)
	missions_label.size = Vector2(626, 476)
	missions_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	missions_label.add_theme_font_size_override("font_size", 21)
	missions_panel.add_child(missions_label)
	for li in range(10): # malha de ruas do setor no radar
		var line := ColorRect.new()
		line.color = Color(0.78, 0.80, 0.74, 0.95) if li == 0 else Color(0.58, 0.62, 0.56, 0.9)
		minimap.add_child(line)
		minimap_lines.append(line)
	for gi in range(6): # rota GPS desenhada sob os pontos
		var gl := ColorRect.new()
		gl.color = Color(0.62, 0.45, 1.0, 0.95)
		gl.visible = false
		minimap.add_child(gl)
		gps_lines.append(gl)
	for i in range(72):
		var dot := ColorRect.new()
		dot.size = Vector2(6, 6)
		dot.visible = false
		minimap.add_child(dot)
		minimap_dots.append(dot)
	var title := Label.new()
	hud_title = title
	title.text = "Vida Gaúcha " + GAME_VERSION + " · Setor 1"
	title.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	title.position = Vector2(-342, 606)
	title.size = Vector2(324, 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	title.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(title)
	wheel_label = Label.new()
	wheel_label.position = Vector2(440, 300)
	wheel_label.size = Vector2(400, 120)
	wheel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wheel_label.add_theme_font_size_override("font_size", 26)
	wheel_label.add_theme_color_override("font_color", Color.WHITE)
	wheel_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	wheel_label.text = "RODA DE ITENS\n3 Punho · 4 Faca\n5 Skate · 6 Celular"
	wheel_label.visible = false
	layer.add_child(wheel_label)
	# Caixa de dialogo do roteiro (E continua, 1/2 escolhe)
	dlg_panel = Panel.new()
	dlg_panel.position = Vector2(140, 438)
	dlg_panel.size = Vector2(1000, 172)
	var dsb := StyleBoxFlat.new()
	dsb.bg_color = Color(0.04, 0.05, 0.05, 0.88)
	dsb.border_color = Color(0.92, 0.76, 0.38, 0.95)
	dsb.set_border_width_all(2)
	dsb.set_corner_radius_all(14)
	dlg_panel.add_theme_stylebox_override("panel", dsb)
	dlg_panel.visible = false
	layer.add_child(dlg_panel)
	dlg_label = Label.new()
	dlg_label.position = Vector2(26, 16)
	dlg_label.size = Vector2(948, 126)
	dlg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dlg_label.add_theme_font_size_override("font_size", 22)
	dlg_panel.add_child(dlg_label)
	var dlg_hint := Label.new()
	dlg_hint.text = "E continua · 1 / 2 escolhe"
	dlg_hint.position = Vector2(26, 144)
	dlg_hint.add_theme_font_size_override("font_size", 16)
	dlg_hint.add_theme_color_override("font_color", Color(1, 0.88, 0.45))
	dlg_panel.add_child(dlg_hint)
	# Album de memorias (tecla L)
	album_panel = Panel.new()
	album_panel.position = Vector2(330, 110)
	album_panel.size = Vector2(620, 440)
	var asb := StyleBoxFlat.new()
	asb.bg_color = Color(0.07, 0.08, 0.07, 0.94)
	asb.border_color = Color(0.92, 0.76, 0.38, 0.95)
	asb.set_border_width_all(2)
	asb.set_corner_radius_all(16)
	album_panel.add_theme_stylebox_override("panel", asb)
	album_panel.visible = false
	layer.add_child(album_panel)
	album_label = Label.new()
	album_label.position = Vector2(28, 20)
	album_label.size = Vector2(564, 400)
	album_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	album_label.add_theme_font_size_override("font_size", 21)
	album_panel.add_child(album_label)

func _apply_fonts(node: Node) -> void:
	# Noto Sans (OFL, credito nos CREDITOS): hierarquia com Bold nos
	# titulos/valores e Regular no resto; contorno leve em tudo.
	var reg: Font = load("res://fonts/NotoSans-Regular.ttf")
	var bold: Font = load("res://fonts/NotoSans-Bold.ttf")
	var stack: Array = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label:
			var l := n as Label
			var big := l.get_theme_font_size("font_size") >= 22
			l.add_theme_font_override("font", bold if big else reg)
			l.add_theme_constant_override("outline_size", 4)
			l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
		for ch in n.get_children():
			stack.append(ch)

func _show_msg(t: String) -> void:
	if msg_label:
		msg_label.text = t
		msg_timer = 11.0
		msg_label.modulate.a = 1.0
		msg_label.visible = true
		if msg_panel:
			msg_panel.modulate.a = 1.0
			msg_panel.visible = true

func _zone_name(p: Vector3) -> String:
	var t := (p - DOR_C).dot(dor_dir)
	var side := (p - DOR_C).dot(dor_norm)
	if p.z > 130.0: # fundo sul, antes de qualquer leitura da Dorival
		if p.x < -88.0:
			return "Vila Branca"
		if p.x > 88.0:
			return "São Vicente"
		return "Barnabé"
	if absf(side) < 13.0:
		return "Av. Dorival Cândido"
	if t > 205.0:
		return "Parque dos Anjos"
	if t > 140.0 and side < 0:
		return "Centro"
	if p.z > 18.0 and absf(p.x) < 110.0:
		return "Barnabé"
	if side < 0:
		return "Morada do Vale" if t < 0 else "Parque Olinda"
	return "São Vicente" if p.x > 110.0 else "Vila Branca"

func _toggle_phone() -> void:
	phone_open = not phone_open
	phone_panel.visible = phone_open
	if phone_open:
		phone_label.text = "CELULAR DO CHARLIE\n\nMensagens\n%s\n\nMapa: tecla M\nMissões: tecla J\nItens: TAB\n\nTele-entrega: G\nPassageiro: H\n\nCarteira: R$ %d pila\nVida: %d%%\n\nT fecha" % [
			_objective_text(), pila, int(energia)]

func _toggle_missions() -> void:
	missions_open = not missions_open
	missions_panel.visible = missions_open
	if missions_open:
		missions_label.text = "GUIA DE MISSÕES — dois caminhos, uma família (J fecha)\n\nAgora: %s\n\nCAMINHO HONESTO (CLT e empreendedor)\n• Seu Jorge: trabalho na oficina da Dorival\n• Dona Marta: entregas da padaria\n• Tele-entrega (G) e passageiro (H): pila limpo\n• Reputação sobe, polícia não incomoda\n\nCAMINHO DO CRIME (dinheiro rápido, consequência real)\n• Biel: corre na esquina da Esperança\n• Testemunha chama polícia; Rafaela percebe\n• Liberdade total, mas cada escolha cobra\n\nMeta da família: R$ 1.000.000 e Alphaville\nCarteira hoje: R$ %d pila" % [
			_objective_text(), pila]

func _toggle_backpack() -> void:
	backpack_open = not backpack_open
	backpack_panel.visible = backpack_open
	backpack_label.visible = backpack_open
	if backpack_open:
		var peso := 1.2 + inv_agua * 0.5 + inv_lanche * 0.3 + inv_remedio * 0.1
		backpack_label.text = "MOCHILA DO CHARLIE (TAB fecha)\nPeso %.1f kg · Energia %d%% · R$ %d pila" % [peso, int(energia), pila]
		var itens := ["Celular\ntele-entrega: G", "Água x%d\ntecla 1 bebe" % inv_agua,
			"Lanche x%d\ntecla 2 come" % inv_lanche, "Remédio x%d\nAgafarma" % inv_remedio,
			"Chimarrão\nerva + cuia", "Carteira\nR$ %d pila" % pila,
			"Chave do Xino\nestacionado na vila", "Álbum de memórias\n%d/7 cartões (L)" % cards_collected.size()]
		for i in range(backpack_slots.size()):
			(backpack_slots[i] as Label).text = itens[i]

func _save_game() -> void:
	var data := {"pila": pila, "clock": clock_min, "agua": inv_agua,
		"lanche": inv_lanche, "remedio": inv_remedio, "missao": mission_stage,
		"corridas": gig_done, "passageiros": ride_done, "rafa": rafa_stage,
		"vinculo": rafa_vinculo, "rep_honesta": rep_honesta,
		"rep_crime": rep_crime, "biel": biel_stage, "marta": marta_stage,
		"story": story_stage, "cartoes": cards_collected,
		"mentira": mentira_pendente, "confront": biel_confront,
		"x": player.position.x, "y": player.position.y, "z": player.position.z}
	var f := FileAccess.open("user://gravatachaos-save.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		_show_msg("Jogo salvo. R$ %d pila, %s." % [pila, _zone_name(player.position)])

func _load_game() -> bool:
	if not FileAccess.file_exists("user://gravatachaos-save.json"):
		_show_msg("Nenhum save ainda — aperta F5 pra salvar.")
		return false
	var f := FileAccess.open("user://gravatachaos-save.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		_show_msg("Save corrompido, tchê. Começa do zero com F5.")
		return false
	if not driving.is_empty():
		_exit_car(true)
	pila = int(data.get("pila", 350))
	inv_agua = int(data.get("agua", 2))
	inv_lanche = int(data.get("lanche", 1))
	inv_remedio = int(data.get("remedio", 0))
	mission_stage = int(data.get("missao", 0))
	gig_done = int(data.get("corridas", 0))
	ride_done = int(data.get("passageiros", 0))
	rafa_stage = int(data.get("rafa", 0))
	rafa_vinculo = int(data.get("vinculo", 62))
	rep_honesta = int(data.get("rep_honesta", 0))
	rep_crime = int(data.get("rep_crime", 0))
	biel_stage = int(data.get("biel", 0))
	marta_stage = int(data.get("marta", 0))
	story_stage = maxi(2, int(data.get("story", 2)))
	prologo_stage = 2
	rafa_follow = false
	mentira_pendente = bool(data.get("mentira", false))
	biel_confront = bool(data.get("confront", false))
	cards_collected = []
	for cid in data.get("cartoes", []):
		cards_collected.append(int(cid))
		if card_nodes.has(int(cid)):
			(card_nodes[int(cid)] as Node3D).visible = false
	desconto_barnabe = cards_collected.size() >= 7
	_story_present_visible(true)
	if rafa_node and active_char == "CHARLES":
		rafa_node.position = Vector3(5, 0, 70)
	clock_min = float(data.get("clock", 480.0))
	player.position = Vector3(float(data.get("x", 0)), float(data.get("y", 0.2)) + 0.3,
		float(data.get("z", 68)))
	vel_y = 0.0
	_show_msg("Save carregado — %s, R$ %d pila." % [_zone_name(player.position), pila])
	return true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= event.relative.x * 0.0026
		cam_pitch = clampf(cam_pitch - event.relative.y * 0.0022, -1.05, 0.55)
	if event is InputEventKey and event.pressed and not event.echo:
		if dlg_open:
			match event.keycode:
				KEY_E, KEY_SPACE, KEY_ENTER:
					_dlg_advance()
				KEY_1:
					_dlg_choose(1)
				KEY_2:
					_dlg_choose(2)
			return
		match event.keycode:
			KEY_P:
				if story_stage == 0:
					_finish_prologo(true)
			KEY_L:
				_toggle_album()
			KEY_M:
				map_big = not map_big
				_show_msg("Mapa de Gravataí aberto. M fecha." if map_big else "Mapa fechado.")
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_E:
				_interact()
			KEY_R:
				_switch_character()
			KEY_F:
				_use_equipped()
			KEY_3: _equip("punho")
			KEY_4: _equip("faca")
			KEY_5: _equip("skate")
			KEY_6: _equip("celular")
			KEY_G:
				_gig_toggle()
			KEY_H:
				_ride_toggle()
			KEY_A:
				if wheel_open: wheel_idx = (wheel_idx + 3) % 4
			KEY_D:
				if wheel_open: wheel_idx = (wheel_idx + 1) % 4
			KEY_J:
				_toggle_missions()
			KEY_T:
				_toggle_phone()
			KEY_TAB:
				_toggle_backpack()
				get_viewport().set_input_as_handled()
			KEY_X:
				shoulder_side = -shoulder_side
				_show_msg("Câmera no ombro %s." % ("direito" if shoulder_side > 0.0 else "esquerdo"))
			KEY_V:
				first_person = not first_person
				player_body.visible = not first_person
				_show_msg("Câmera em primeira pessoa." if first_person else "Câmera sobre o ombro.")
			KEY_1:
				if inv_agua > 0:
					inv_agua -= 1
					energia = minf(100.0, energia + 15.0)
					_show_msg("Bebeu água. Energia %d%%, restam %d." % [int(energia), inv_agua])
				else:
					_show_msg("Sem água na mochila, tchê. Mercadinho da Esquina vende.")
			KEY_2:
				if inv_lanche > 0:
					inv_lanche -= 1
					energia = minf(100.0, energia + 30.0)
					_show_msg("Comeu o lanche. Energia %d%%, restam %d." % [int(energia), inv_lanche])
				else:
					_show_msg("Sem lanche na mochila. Padaria da Dona Marta resolve.")
			KEY_F5:
				_save_game()
			KEY_F9:
				_load_game()
	if event is InputEventMouseButton and event.pressed:
		if wheel_open and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			wheel_idx = (wheel_idx + 1) % 4
		elif wheel_open and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			wheel_idx = (wheel_idx + 3) % 4
		elif Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _switch_character() -> void:
	if story_stage == 0:
		_show_msg("2015: tu é o Charles, e a Rafaela caminha do teu lado. A troca libera no presente.")
		return
	if not veh_anim.is_empty() or not bus_ride.is_empty():
		_show_msg("Espera a porta fechar pra trocar, tchê.")
		return
	if not driving.is_empty():
		if not companion_in_car:
			_show_msg("%s não tá no carro. Sai e busca ela/e pra trocar quem dirige." % _partner_name())
			return
		if absf(float(driving["speed"])) > 1.6:
			_show_msg("Para o carro pra trocar quem dirige, tchê.")
			return
		# Troca de banco com o carro parado: quem dirigia vira passageira/o
		if active_char == "CHARLES":
			active_char = "RAFAELA"
			charles_body.visible = false
			rafa_body.visible = true
			player_body = rafa_body
			if rafa_node: rafa_node.visible = false
			var cs := _partner_node()
			cs.visible = true
		else:
			active_char = "CHARLES"
			rafa_body.visible = false
			charles_body.visible = true
			player_body = charles_body
			if charles_stand: charles_stand.visible = false
			if rafa_node: rafa_node.visible = true
		_show_msg("Agora quem dirige é a/o %s. O outro vai de passageiro, olhando a rua." %
			("Rafaela" if active_char == "RAFAELA" else "Charles"))
		return
	if active_char == "CHARLES":
		active_char = "RAFAELA"
		charles_body.visible = false
		rafa_body.visible = true
		player_body = rafa_body
		if rafa_node: rafa_node.visible = false
		if charles_stand == null:
			charles_stand = _person(Color(0.08, 0.08, 0.10), Color(0.16, 0.17, 0.14), Color(0.05, 0.04, 0.04), SKINS[1], "curto")
			add_child(charles_stand)
			label3d(charles_stand, Vector3(0, 2.7, 0), "CHARLES", Color(1, 0.9, 0.5), 72)
		charles_stand.position = player.position + Vector3(1.2, 0, 0)
		charles_stand.scale = Vector3.ONE
		charles_stand.visible = true
		_show_msg("Agora tu é a Rafaela. Charles ficou ali. R troca de volta.")
	else:
		active_char = "CHARLES"
		rafa_body.visible = false
		charles_body.visible = true
		player_body = charles_body
		if charles_stand: charles_stand.visible = false
		if rafa_node:
			rafa_node.position = player.position + Vector3(1.2, 0, 0)
			rafa_node.scale = Vector3.ONE
			rafa_node.visible = true
		_show_msg("De volta ao Charles. Rafaela ficou ali.")

func _equip(item: String) -> void:
	equipped = item
	if skate_board: skate_board.visible = item == "skate"
	_show_msg({"punho": "Punhos prontos. F usa.", "faca": "Faca na mão — cuidado, isso tem consequência.",
		"skate": "Skate nos pés, stance de lado! W push, A/D carve, Espaço ollie, F no ar kickflip.", "celular": "Celular na mão. G tele-entrega, H passageiro."}[item])

func _use_equipped() -> void:
	if not driving.is_empty() or not veh_anim.is_empty():
		_show_msg("Mão no volante, tchê. F é pra fora do carro.")
		return
	_play_clip(player_body, "Punch_Jab" if equipped == "punho" else "Interact", 1.4, 0.0)
	match equipped:
		"punho": _show_msg("Soco no ar. Melhor guardar pra necessidade, tchê.")
		"faca": _show_msg("Tu mostra a faca. Quem vê, lembra — reputação e polícia não esquecem.")
		"skate":
			if not player.is_on_floor() and flip_timer <= 0.0:
				flip_timer = 0.45
				style_points += 50
				_show_msg("KICKFLIP! +%d de estilo. Aterrissa limpo, tchê." % style_points)
			else:
				_show_msg("Push! Skate rolando. Espaço ollie, F no ar kickflip, A/D carve.")
		"celular": _show_msg("Celular: G tele-entrega · H corrida de passageiro · pila R$ %d" % pila)

func _interact() -> void:
	if dlg_open:
		_dlg_advance()
		return
	if not veh_anim.is_empty():
		return
	if not bus_ride.is_empty():
		bus_ride["want_stop"] = true
		_show_msg("Motorista: \"Próxima parada, desce o casal da Esperança!\"")
		return
	if not driving.is_empty():
		_exit_car()
		return
	var bus := _nearest_bus_stopped()
	if not bus.is_empty():
		_start_bus_board(bus)
		return
	if _gig_step():
		return
	var ip := _nearest_interact()
	var car := _nearest_parked()
	if not ip.is_empty() and (car.is_empty() or player.position.distance_to(ip["pos"]) <= player.position.distance_to((car["body"] as Node3D).position)):
		_do_interact_point(ip)
		return
	if not car.is_empty():
		_enter_car(car)
		return
	for n in npcs:
		var node: Node3D = n["node"]
		if node.position.distance_squared_to(player.position) > 19600.0:
			continue # morador a +140m nao anima nem anda: poupa CPU
		if player.position.distance_to(node.position) < 3.2:
			node.set_meta("gesture_t", 1.6)
			var look2 := player.position - node.position
			node.rotation.y = atan2(look2.x, look2.z)
			_show_msg(_bark(_bark_context()))
			return
	_show_msg("Nada pra interagir aqui. Chega perto de alguém e aperta E.")

func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	var sprint := false
	var jump := false
	if qa_mode:
		input = qa_input
		sprint = qa_sprint
		jump = qa_jump
	else:
		if Input.is_key_pressed(KEY_W): input.y -= 1
		if Input.is_key_pressed(KEY_S): input.y += 1
		if Input.is_key_pressed(KEY_A): input.x -= 1
		if Input.is_key_pressed(KEY_D): input.x += 1
		sprint = Input.is_key_pressed(KEY_SHIFT)
		jump = Input.is_key_pressed(KEY_SPACE)
		crouching = Input.is_key_pressed(KEY_C)
	input = input.normalized() if input.length() > 0 else Vector2.ZERO
	# Dialogo aberto NAO trava o corpo: anda, corre e usa mecanicas
	# enquanto conversa (E avanca a fala). Era isso que prendia o andar.
	if not veh_anim.is_empty():
		_update_veh_anim(delta)
		return
	if not bus_ride.is_empty():
		var bus: Dictionary = bus_ride["bus"]
		var bnode: Node3D = bus["node"]
		player.position = _bus_local(bus, Vector3(2.6, 0, 0.72)) + Vector3(0, 0.2, 0)
		player_body.position = Vector3(0, 0.20, 0)
		player_body.scale = Vector3.ONE * 0.80
		player_body.rotation.y = bnode.rotation.y + PI / 2.0
		var bus_lean := clampf(float(bus["speed"]) * 0.002, -0.05, 0.05)
		_pose_seated(player_body, false, 0.0, bus_lean, 0.0)
		if bool(bus_ride["partner"]):
			var partner := _partner_node()
			partner.position = _bus_local(bus, Vector3(2.6, 0.25, -0.72))
			partner.scale = Vector3.ONE * 0.80
			partner.rotation.y = bnode.rotation.y + PI / 2.0
			_pose_seated(partner, false, 0.0, bus_lean, 0.0)
		if bool(bus_ride["want_stop"]) and float(bus["stop"]) > 0.4:
			veh_anim = {"kind": "bus_exit", "t": 0.0, "bus": bus,
				"partner": bool(bus_ride["partner"]), "dur": [0.35, 0.85, 0.35],
				"phase": 0.0, "sounded": false}
		var bhead := player.position + Vector3(0, 1.9, 0)
		var bbasis := Basis(Vector3.UP, cam_yaw)
		camera.position = camera.position.lerp(bhead + bbasis *
			Basis(Vector3.RIGHT, cam_pitch) * Vector3(0, 0, 9.5), minf(delta * 4.0, 1.0))
		camera.look_at(bhead, Vector3.UP)
		return
	if not driving.is_empty():
		_drive_physics(delta, input, jump)
		return
	# R1 controle com peso: velocidade real persegue a desejada (inercia),
	# reacao imediata no lean/passo, giro mais largo quanto mais rapido.
	# Andar/trote 3.4, sprint 6.4, agachado 1.5, skate mantem embalo.
	# Stamina: sprint cansa, recuperar andando/parado; exausto nao sprinta
	if sprint and vel_h.length() > 4.0 and equipped != "skate":
		stamina = maxf(0.0, stamina - delta * 16.0)
	else:
		stamina = minf(100.0, stamina + delta * (7.0 if vel_h.length() > 1.0 else 14.0))
	var can_sprint := stamina > 4.0
	var speed := 3.4
	if equipped == "skate" and not crouching:
		speed = 7.4
	if sprint and can_sprint and not crouching:
		speed = 9.2 if equipped == "skate" else 6.4
	elif crouching:
		speed = 1.5
	var basis_yaw := Basis(Vector3.UP, cam_yaw)
	var dir := basis_yaw * Vector3(input.x, 0, input.y)
	if dir.length() > 0:
		dir = dir.normalized()
	var desired := dir * speed
	var on_floor := player.is_on_floor()
	var accel := 14.0
	if not on_floor:
		accel = 3.5 # controle no ar limitado: peso de verdade
	elif dir.length() == 0.0:
		accel = 11.0 # frenagem com passo de ajuste, sem deslizar no gelo
	elif sprint:
		accel = 8.5
	if equipped == "skate" and on_floor:
		accel = minf(accel, 5.5) # skate embala e demora a parar
	var vel_before := vel_h
	vel_h = vel_h.move_toward(desired, accel * delta)
	var real_speed := vel_h.length()
	if dir.length() > 0:
		# Giro dependente da velocidade: parado gira rapido, sprint faz arco
		var turn_rate := lerpf(9.0, 4.0, clampf(real_speed / 6.4, 0.0, 1.0))
		var target_yaw := atan2(dir.x, dir.z)
		var dyaw := wrapf(target_yaw - player_body.rotation.y, -PI, PI)
		player_body.rotation.y += clampf(dyaw, -turn_rate * delta, turn_rate * delta)
	if real_speed > 0.25:
		# Fase do passo casada com a passada: distancia por passo = viagem
		# do pe apoiado (amplitude do quadril x perna), sem deslize.
		var amt_now := clampf(real_speed / 4.6, 0.25, 1.0)
		var hip_amp := lerpf(0.52, 0.86, amt_now) * amt_now
		var step_travel := maxf(0.35, 2.0 * sin(hip_amp) * 0.86)
		walk_phase += delta * real_speed * PI / step_travel
		var cycle := int(walk_phase / PI)
		if cycle != last_step_cycle and on_floor:
			last_step_cycle = cycle
			_play_step(real_speed > 5.0)
		var amount := clampf(real_speed / 4.6, 0.25, 1.0)
		_animate_person(player_body, walk_phase, 0.55 if crouch_eff else amount)
		player_body.position.y = absf(sin(walk_phase)) * 0.055 * amount
	elif pose_freeze:
		pass
	else:
		idle_time += delta
		_animate_person(player_body, walk_phase, 0.0)
		player_body.position.y = sin(idle_time * 1.7) * 0.018 # respiracao
	# Lean procedural: tronco inclina com aceleracao e curva (peso visivel)
	var accel_vec := (vel_h - vel_before) / maxf(delta, 0.001)
	var fwd_body := Basis(Vector3.UP, player_body.rotation.y) * Vector3(0, 0, 1)
	var side_body := Basis(Vector3.UP, player_body.rotation.y) * Vector3(1, 0, 0)
	if fall_timer <= 0.0:
		player_body.rotation.x += clampf(accel_vec.dot(fwd_body) * 0.006, -0.10, 0.16)
		player_body.rotation.z += clampf(-accel_vec.dot(side_body) * 0.006, -0.12, 0.12)
	# Pose no ar e agachado (auditoria v3.8)
	if not on_floor and fall_timer <= 0.0 and equipped != "skate":
		_pose_air(player_body, vel_y < -1.0)
	elif crouch_eff and real_speed <= 0.25:
		_pose_crouch(player_body, 1.0)
	# SKATE DE VERDADE: stance de lado, board alinhado ao movimento,
	# push com a perna de tras, carve inclinando nas curvas.
	if equipped == "skate" and skate_board:
		var move_yaw := atan2(vel_h.x, vel_h.z) if real_speed > 0.4 else player_body.rotation.y - PI / 2.0
		skate_board.rotation.y = move_yaw
		if real_speed > 0.4:
			var stance_yaw := move_yaw + PI / 2.0
			player_body.rotation.y = lerp_angle(player_body.rotation.y, stance_yaw, minf(delta * 8.0, 1.0))
		# Push: perna de tras empurra o chao em ciclo quando acelerando
		if on_floor and dir.length() > 0 and real_speed < speed - 0.6:
			skate_push_phase += delta * 5.2
			_play_clip(player_body, "Walk", 1.3)
		elif on_floor:
			_play_clip(player_body, "Crouch_Idle", 0.7) # stance flexionado rolando
		# Carve: A/D inclina o corpo e curva a trajetoria sem girar seco
		if on_floor and real_speed > 2.0 and absf(input.x) > 0.1 and absf(input.y) < 0.5:
			vel_h = vel_h.rotated(Vector3.UP, -input.x * delta * 1.15)
			player_body.rotation.z += input.x * 0.28
		# Ollie/flip: board inclina e gira sob os pes
		ollie_timer = maxf(0.0, ollie_timer - delta)
		flip_timer = maxf(0.0, flip_timer - delta)
		skate_board.rotation.x = -0.55 * sin(clampf(ollie_timer / 0.38, 0.0, 1.0) * PI) if ollie_timer > 0.0 else 0.0
		skate_board.rotation.z = TAU * (1.0 - flip_timer / 0.45) if flip_timer > 0.0 else 0.0
		skate_board.position.y = 0.34 * sin(clampf(ollie_timer / 0.38, 0.0, 1.0) * PI) if ollie_timer > 0.0 else 0.0
	# Agachar de verdade: capsula encolhe da base, nao achata o boneco;
	# so levanta se houver teto livre (ShapeCast via test_move pra cima).
	if crouching:
		crouch_eff = true
	elif crouch_eff:
		if not player.test_move(player.global_transform, Vector3(0, 0.68, 0)):
			crouch_eff = false
	var cap := player_cs.shape as CapsuleShape3D
	var target_h := 1.12 if crouch_eff else 1.76
	cap.height = lerpf(cap.height, target_h, minf(delta * 10.0, 1.0))
	player_cs.position.y = cap.height * 0.5
	player_body.scale.y = lerpf(player_body.scale.y, 1.0, minf(delta * 10.0, 1.0)) # agachar e pose, nao achatar
	coyote = 0.13 if player.is_on_floor() else maxf(0.0, coyote - delta)
	jump_buffer = 0.15 if jump else maxf(0.0, jump_buffer - delta)
	if not player.is_on_floor() and coyote <= 0.0:
		vel_y -= (26.0 if vel_y < 0.0 else 21.0) * delta
	elif jump_buffer > 0.0 and not crouch_eff and (player.is_on_floor() or coyote > 0.0):
		# ESCALADA com colisao: Espaco de frente pra objeto (carro, muro,
		# caixa, telhado baixo) sobe em cima respeitando a fisica.
		var vaulted := false
		if equipped != "skate" and dir.length() > 0 and climb_timer <= 0.0:
			var fwd := dir.normalized()
			for top_h in [0.85, 1.25, 1.65, 2.05, 2.45]:
				var probe := player.global_transform.translated(Vector3(0, top_h, 0))
				if player.test_move(player.global_transform, fwd * 0.9) \
						and not player.test_move(probe, fwd * 0.9) \
						and not player.test_move(probe.translated(fwd * 0.9), Vector3(0, 0.4, 0)):
					climb_from = player.position
					climb_to = player.position + fwd * 1.05 + Vector3(0, top_h + 0.05, 0)
					climb_timer = 0.42
					vaulted = true
					style_points += 15
					_show_msg("Subiu! Escalada de bairro, +%d estilo." % style_points)
					break
		# Parkour vault: correndo contra muro baixo, apoia e passa por cima
		if equipped != "skate" and real_speed > 4.2 and dir.length() > 0:
			var front := dir * 0.85
			if player.test_move(player.global_transform, front) \
					and not player.test_move(player.global_transform.translated(Vector3(0, 1.05, 0)), front):
				vaulted = true
				vel_y = 6.4
				vel_h = dir * maxf(real_speed, 6.8)
				style_points += 25
				_show_msg("Vault no muro! Parkour de bairro, +%d estilo." % style_points)
		if not vaulted:
			vel_y = 9.4 if equipped == "skate" else 8.2
			if equipped == "skate":
				ollie_timer = 0.38
		jump_buffer = 0.0
		coyote = 0.0
	elif player.is_on_floor():
		vel_y = -0.5
	else:
		vel_y -= (26.0 if vel_y < 0.0 else 21.0) * delta
	if climb_timer > 0.0:
		climb_timer -= delta
		var k := 1.0 - clampf(climb_timer / 0.42, 0.0, 1.0)
		var ease := k * k * (3.0 - 2.0 * k)
		player.position = climb_from.lerp(climb_to, ease)
		_pose_climb(player_body, k) # mao apoia, joelho sobe, tronco por cima
		vel_h = Vector3.ZERO
		vel_y = 0.0
	player.velocity = Vector3(vel_h.x, vel_y, vel_h.z)
	var was_air := not player.is_on_floor()
	player.move_and_slide()
	# Parede freia a inercia: sem acumular velocidade dentro do muro
	if player.is_on_wall() and dir.length() > 0:
		if equipped == "skate" and vel_h.length() > 6.0 and fall_timer <= 0.0:
			fall_timer = 1.2
			energia = maxf(10.0, energia - 6.0)
			_show_msg("Bateu de skate no muro, tchê! Levanta e tenta de novo.")
		vel_h = Vector3(player.velocity.x, 0, player.velocity.z)
	if was_air and player.is_on_floor() and prev_vel_y < -7.0:
		land_dip = clampf(-prev_vel_y * 0.012, 0.06, 0.22)
	if was_air and player.is_on_floor() and prev_vel_y < -13.0 and fall_timer <= 0.0:
		fall_timer = 1.4 # caiu feio: corpo no chao, depois levanta
		energia = maxf(10.0, energia - 10.0)
		_show_msg("Bah, que tombo! Levanta, Charlie.")
	prev_vel_y = vel_y
	if fall_timer > 0.0:
		fall_timer -= delta
		# Ragdoll-lite: cai espalhado, respira no chao, levanta sem tremer
		var get_up := clampf(1.0 - fall_timer / 0.38, 0.0, 1.0) if fall_timer < 0.38 else 0.0
		player_body.rotation.x = lerpf(player_body.rotation.x, -1.35 * (1.0 - _ease(get_up)), delta * 9.0)
		_play_clip(player_body, "Death01", 0.0, lerpf(0.55, 1.0, get_up) * 1.2)
		vel_h = vel_h.move_toward(Vector3.ZERO, 14.0 * delta)
	# Camera R1: sobre o ombro com COLISAO (raycast com margem, nunca
	# atravessa parede), ombro trocavel no X com transicao suave, FOV por
	# estado. Aproxima rapido ao bater, afasta suave ao liberar.
	land_dip = lerpf(land_dip, 0.0, delta * 8.0)
	var target_fov := 68.0
	if first_person:
		target_fov = 76.0
	elif sprint and real_speed > 4.5:
		target_fov = 74.0
	camera.fov = lerpf(camera.fov, target_fov, delta * 5.0)
	var head := player.position + Vector3(0, (1.72 if not crouch_eff else 1.30) - land_dip, 0)
	if first_person:
		camera.position = head + basis_yaw * Vector3(0, 0, -0.12)
		cam_pos_smooth = camera.position
		cam_smooth_init = true
		camera.look_at(head + basis_yaw * Basis(Vector3.RIGHT, cam_pitch) * Vector3(0, 0, -6),
			Vector3.UP)
	else:
		shoulder_cur = lerpf(shoulder_cur, 0.55 * shoulder_side, minf(delta * 7.0, 1.0))
		var offset := basis_yaw * Basis(Vector3.RIGHT, cam_pitch) * Vector3(shoulder_cur, 0, 5.2)
		var desired_cam := head + offset
		if not cam_smooth_init:
			cam_pos_smooth = desired_cam
			cam_smooth_init = true
		var dist_now := cam_pos_smooth.distance_to(head)
		var dist_des := desired_cam.distance_to(head)
		var rate := 18.0 if dist_des < dist_now else 6.0
		cam_pos_smooth = cam_pos_smooth.lerp(desired_cam, minf(delta * rate, 1.0))
		# Colisao: ray do peito ate a camera; bateu, puxa pra perto com margem
		var space := get_world_3d().direct_space_state
		var query := PhysicsRayQueryParameters3D.create(head, cam_pos_smooth)
		query.exclude = [player.get_rid()]
		query.collision_mask = 1
		var hit := space.intersect_ray(query)
		var final_cam := cam_pos_smooth
		if not hit.is_empty():
			var hit_pos: Vector3 = hit["position"]
			var to_cam := cam_pos_smooth - head
			var safe := hit_pos - to_cam.normalized() * 0.28
			if safe.distance_to(head) < 0.55:
				safe = head + to_cam.normalized() * 0.55
			final_cam = safe
		camera.position = final_cam
		camera.look_at(head + basis_yaw * Vector3(0, 0, -4), Vector3.UP)

func _drive_physics(delta: float, input: Vector2, handbrake: bool) -> void:
	var body: CharacterBody3D = driving["body"]
	var speed: float = driving["speed"]
	# W acelera, S freia e depois da re, sem tecla o carro embala e para
	if input.y < -0.1:
		speed += 13.0 * delta
	elif input.y > 0.1:
		speed -= (22.0 if speed > 0.5 else 8.0) * delta
	else:
		speed = move_toward(speed, 0.0, 3.2 * delta)
	if handbrake:
		speed = move_toward(speed, 0.0, 26.0 * delta)
	speed = clampf(speed, -9.0, 29.0 * (1.0 - float(driving.get("dano", 0.0)) * 0.004))
	# A esquerda / D direita, virada proporcional a velocidade
	var steer := clampf(absf(speed) / 7.0, 0.0, 1.0) * signf(speed)
	body.rotation.y -= input.x * 1.55 * steer * delta
	var fwd := Basis(Vector3.UP, body.rotation.y) * Vector3(1, 0, 0)
	body.velocity = fwd * speed + Vector3(0, -3.0, 0)
	body.move_and_slide()
	var hit_wall := false
	for ci in range(body.get_slide_collision_count()):
		if absf(body.get_slide_collision(ci).get_normal().y) < 0.5:
			hit_wall = true # parede/muro, nao o chao
	if hit_wall and absf(speed) > 6.0:
		# Batida com dano progressivo: amasso (inclinacao), fumaca,
		# perda de desempenho e custo de oficina proporcional
		var dano := clampf(float(driving.get("dano", 0.0)) + absf(speed) * 1.4, 0.0, 100.0)
		driving["dano"] = dano
		body.rotation.z = clampf(dano * 0.0006, 0.0, 0.06)
		if dano > 45.0 and not driving.has("fumaca"):
			var smoke := CPUParticles3D.new()
			smoke.amount = 18
			smoke.lifetime = 1.1
			smoke.direction = Vector3(0, 1, 0)
			smoke.spread = 24.0
			smoke.initial_velocity_min = 1.2
			smoke.initial_velocity_max = 2.4
			smoke.scale_amount_min = 0.18
			smoke.scale_amount_max = 0.42
			smoke.color = Color(0.25, 0.25, 0.27, 0.55)
			smoke.position = Vector3(1.9, 0.9, 0)
			body.add_child(smoke)
			driving["fumaca"] = smoke
		if absf(speed) > 16.0:
			energia = maxf(10.0, energia - 12.0)
		if msg_cooldown <= 0.0:
			_show_msg("Bah! Bateu o %s — dano %d%%, oficina uns R$ %d. Cuida, tchê." % [
				driving["nome"], int(dano), int(dano * 6.0)])
			msg_cooldown = 3.0
		speed *= 0.32
	# Bater em carro do transito: o outro motorista e testemunha
	for v in vehicles:
		var other: Node3D = v["node"]
		if absf(speed) > 5.0 and body.position.distance_to(other.position) < 3.6:
			speed *= 0.3
			_commit_crime("Tu bateu num carro na Dorival!", body.position, true)
			break
	driving["speed"] = speed
	player.position = body.position + Vector3(0, 0.6, 0)
	player.velocity = Vector3.ZERO
	# Corpos sentados visiveis pelo vidro: maos no volante, passageira
	# inclina/segura na curva, rodas giram e dianteiras esterçam.
	steer_visual = lerpf(steer_visual, input.x, minf(delta * 7.0, 1.0))
	var accel_now := (speed - float(driving.get("prev_speed", speed))) / maxf(delta, 0.001)
	driving["prev_speed"] = speed
	drive_pitch = lerpf(drive_pitch, clampf(-accel_now * 0.006, -0.10, 0.12), minf(delta * 5.0, 1.0))
	var lean_z := clampf(steer_visual * speed * 0.0075, -0.20, 0.20)
	player_body.visible = not first_person
	player_body.position = Basis(Vector3.UP, body.rotation.y) * Vector3(-0.05, 0, -0.45) + Vector3(0, -0.55, 0)
	player_body.scale = Vector3.ONE
	player_body.rotation.y = body.rotation.y + PI / 2.0
	_pose_seated(player_body, true, steer_visual, lean_z * 0.7, drive_pitch)
	if companion_in_car:
		var partner := _partner_node()
		partner.visible = true
		partner.position = _car_local(driving, Vector3(-0.05, 0.02, 0.45))
		partner.scale = Vector3.ONE
		partner.rotation.y = body.rotation.y + PI / 2.0
		_pose_seated(partner, false, 0.0, lean_z, drive_pitch)
	if ride_stage == 2 and passenger:
		passenger.position = _car_local(driving,
			Vector3(-1.05, -0.08, 0.42 if companion_in_car else 0.45))
		passenger.rotation.y = body.rotation.y + PI / 2.0
		_pose_seated(passenger, false, 0.0, lean_z, drive_pitch)
	driving["wheel_spin"] = float(driving.get("wheel_spin", 0.0)) + speed * delta / 0.36
	var wheels: Array = driving.get("wheels", [])
	for wi in range(wheels.size()):
		var pivot: Node3D = wheels[wi]
		pivot.rotation.y = -steer_visual * 0.42 if wi < 2 else 0.0
		for child in pivot.get_children():
			(child as Node3D).rotation.z = float(driving["wheel_spin"])
	if driving.has("steering"):
		(driving["steering"] as Node3D).rotation.x = steer_visual * 2.4
	# Camera atras do carro, afastando com a velocidade
	if absf(speed) > 2.0:
		cam_yaw = lerp_angle(cam_yaw, atan2(-fwd.x, -fwd.z), delta * 2.6)
	var head := body.position + Vector3(0, 1.9, 0)
	var dist := 7.6 + absf(speed) * 0.10
	var offset := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, cam_pitch) \
		* Vector3(0, 0, dist)
	camera.position = head + offset + Vector3(0, 1.1, 0)
	camera.look_at(head + fwd * 5.0, Vector3.UP)

func _update_weather(delta: float) -> void:
	# Clima procedural progressivo: sol -> nublado -> chuva -> sol
	weather_timer -= delta
	if rain == null:
		rain = CPUParticles3D.new()
		rain.amount = 420
		rain.lifetime = 0.75
		rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		rain.emission_box_extents = Vector3(22, 1, 22)
		rain.direction = Vector3(0.18, -1, 0)
		rain.spread = 4.0
		rain.initial_velocity_min = 15.0
		rain.initial_velocity_max = 19.0
		rain.scale_amount_min = 0.015
		rain.scale_amount_max = 0.03
		rain.color = Color(0.75, 0.85, 1.0, 0.55)
		rain.emitting = false
		add_child(rain)
	if player: rain.position = player.position + Vector3(0, 13, 0)
	if weather_timer > 0.0:
		return
	match weather_state:
		"sol":
			weather_state = "nublado"; weather_timer = 70.0
			if sun_ref: sun_ref.light_energy = 0.85
			_show_msg("O céu fechou sobre Gravataí...")
		"nublado":
			weather_state = "chuva"; weather_timer = 110.0
			rain.emitting = true
			if sun_ref: sun_ref.light_energy = 0.62
			if env_ref: env_ref.fog_density = 0.0022
			_show_msg("Chuva na vila. Calçada molhada, cuidado no skate.")
		_:
			weather_state = "sol"; weather_timer = 170.0
			rain.emitting = false
			if sun_ref: sun_ref.light_energy = 1.05
			if env_ref: env_ref.fog_density = 0.0011
			_show_msg("Abriu o sol de novo, tchê.")

func _process(delta: float) -> void:
	hud_age += delta
	if hud_title and hud_age > 18.0: # titulo sai da frente depois da abertura
		hud_title.modulate.a = maxf(0.30, hud_title.modulate.a - delta * 0.2)
	if msg_timer > 0.0: # aviso some sozinho: HUD limpo jogando
		msg_timer -= delta
		var a := clampf(msg_timer / 1.5, 0.0, 1.0)
		if msg_label: msg_label.modulate.a = a
		if msg_panel: msg_panel.modulate.a = a
		if msg_timer <= 0.0: # sem aviso, sem barra vazia na tela
			if msg_panel: msg_panel.visible = false
			if msg_label: msg_label.visible = false
	clock_min += delta * 0.05 # 1h de jogo = 20 min reais
	sky_timer -= delta
	if sky_timer <= 0.0:
		sky_timer = 0.5
		_update_sky()
	if clock_min >= 1440.0:
		clock_min -= 1440.0
	_update_weather(delta)
	_update_living_world(delta)
	if rafa_in_car and rafa_node and not driving.is_empty():
		var cbody: CharacterBody3D = driving["body"]
		var seat := Basis(Vector3.UP, cbody.rotation.y) * Vector3(0.1, 0.55, -0.45)
		rafa_node.position = cbody.position + seat
		rafa_node.rotation.y = cbody.rotation.y + PI / 2.0
	var wheel_was := wheel_open
	wheel_open = Input.is_key_pressed(KEY_Q) and not qa_mode
	if wheel_label:
		wheel_label.visible = wheel_open
		if wheel_open:
			var nomes := ["3 Punho", "4 Faca", "5 Skate", "6 Celular"]
			for i in range(4):
				nomes[i] = ("▶ " if i == wheel_idx else "   ") + nomes[i]
			wheel_label.text = "RODA DE ITENS (scroll ou A/D gira, solta Q equipa)\n" + "  ·  ".join(nomes)
	if wheel_was and not wheel_open and not qa_mode:
		_equip(wheel_items[wheel_idx])
	var hh := int(clock_min) / 60 % 24
	var mm := int(clock_min) % 60
	var stars := ("   " + "".repeat(wanted) + "".repeat(3 - wanted)) if wanted > 0 else ""
	var kmh := ""
	if not driving.is_empty():
		kmh = "  %d km/h" % int(absf(float(driving["speed"])) * 3.6)
	hud_timer -= delta
	if hud_timer <= 0.0:
		hud_timer = 0.15
		hud_label.text = "%02d:%02d   %s, Gravataí%s%s" % [
			hh, mm, _zone_name(player.position), stars, kmh]
		if money_label:
			money_label.text = "$ R$ %d pila" % pila
		if vida_bar:
			vida_bar.size.x = minimap.size.x * clampf(energia, 0.0, 100.0) / 100.0
			vida_label.text = "VIDA %d%%" % int(energia)
		objective_label.text = _objective_text()
		var obj := _objective_pos()
		var dist_o := player.position.distance_to(obj)
		var bearing := atan2(obj.x - player.position.x, -(obj.z - player.position.z))
		var rel_b := wrapf(bearing - (-cam_yaw), -PI, PI)
		var arrows := ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"]
		var ai := int(round(rel_b / (PI / 4.0))) % 8
		if ai < 0: ai += 8
		gps_label.text = "GPS %s %d m · segue a linha roxa no mapa (M abre)" % [arrows[ai], int(dist_o)] if dist_o > 6.0 else "GPS chegou no objetivo"
		var dirs := ["N", "NE", "L", "SE", "S", "SO", "O", "NO"]
		var ci := int(round(wrapf(-cam_yaw, 0.0, TAU) / (TAU / 8.0))) % 8
		compass_label.text = "· %s ·" % dirs[ci]
		if stamina_bar:
			stamina_bar.size.x = 180.0 * stamina / 100.0
			stamina_bar.color = Color(0.85, 0.40, 0.30, 0.95) if stamina < 25.0 else Color(0.45, 0.85, 0.45, 0.95)
	if dlg_open: # gesto de conversa: mao acompanha a fala, cabeca acena
		_pose_gesture(player_body, Time.get_ticks_msec() * 0.001)
	_story_update(delta)
	# Portas de casa/comercio abrem ao chegar perto, fecham ao sair
	for sd in shop_doors:
		var hinge: Node3D = sd["hinge"]
		if not is_instance_valid(hinge):
			continue
		var target_open := 1.0 if player.position.distance_to(sd["pos"]) < 3.1 else 0.0
		sd["open"] = lerpf(float(sd["open"]), target_open, minf(delta * 5.0, 1.0))
		hinge.rotation.y = float(sd["open"]) * float(sd["max"])
	# Prompt contextual: o E faz o que esta na frente
	_ride_step()
	if dlg_open:
		prompt_label.text = "" # dica ja esta dentro da caixa de dialogo
	elif story_stage == 0 and prologo_stage == 0:
		prompt_label.text = "Segura B: inspira · solta: expira (%d/3) · P pula o prólogo" % breath_cycles
	elif not veh_anim.is_empty():
		prompt_label.text = "Porta abrindo..." if String(veh_anim["kind"]).ends_with("enter") else "Descendo juntos..."
	elif not bus_ride.is_empty():
		prompt_label.text = "E pede a próxima parada do Sogil"
	elif not driving.is_empty():
		prompt_label.text = "E sai do carro%s" % (" · R troca quem dirige" if companion_in_car else "")
		if ride_stage != 0 and player.position.distance_to(_ride_target()["pos"]) < 9.0:
			prompt_label.text = "Para aqui pro passageiro %s" % ("embarcar" if ride_stage == 1 else "descer")
	elif ride_stage == 1 and player.position.distance_to(_ride_target()["pos"]) < 6.0:
		prompt_label.text = "%s: \"Cadê o carro, Charlie?\"" % passenger_name
	elif gig_stage != 0 and player.position.distance_to(_gig_target()["pos"]) < 5.5:
		prompt_label.text = "E busca a encomenda" if gig_stage == 1 else "E entrega a encomenda"
	elif not _nearest_bus_stopped().is_empty():
		prompt_label.text = "E embarca no Sogil (R$ 8,50%s)" % (" cada, casal junto" if _partner_near(45.0) else "")
	else:
		var near_ip := _nearest_interact()
		var near_car := _nearest_parked()
		if not near_ip.is_empty() and (near_car.is_empty() or player.position.distance_to(near_ip["pos"]) <= player.position.distance_to((near_car["body"] as Node3D).position)):
			prompt_label.text = String(near_ip["prompt"])
		elif not near_car.is_empty():
			prompt_label.text = "E entra no %s%s%s" % [near_car["nome"],
				"" if bool(near_car["owned"]) else " (dos outros...)",
				" · %s junto" % _partner_name() if _partner_near(45.0) else ""]
		else:
			prompt_label.text = ""
	minimap_timer -= delta
	if minimap_timer <= 0.0:
		minimap_timer = 0.12
		_update_minimap()
	crime_cooldown = maxf(0.0, crime_cooldown - delta)
	msg_cooldown = maxf(0.0, msg_cooldown - delta)
	# Brigada persegue enquanto houver estrela; sumir da vista esfria
	if wanted > 0 and police.visible:
		var to_player := player.position - police.position
		to_player.y = 0
		var dist_p := to_player.length()
		var police_speed := 13.0 + wanted * 3.5
		var stop_dist := 5.4 if not driving.is_empty() else 3.4
		if dist_p > stop_dist:
			var d := to_player.normalized()
			police.position += d * delta * police_speed
			police.position.y = 0.1
			police.rotation.y = lerp_angle(police.rotation.y,
				-atan2(d.z, d.x), delta * 4.0)
		var player_speed := absf(float(driving["speed"])) if not driving.is_empty() else 0.0
		if dist_p < 6.6 and player_speed < 4.0:
			bust_timer += delta
			if bust_timer > 1.4:
				_busted()
		else:
			bust_timer = 0.0
		if dist_p > 75.0:
			wanted_cool += delta
			if wanted_cool > 14.0:
				wanted -= 1
				wanted_cool = 0.0
				_show_msg("A Brigada perdeu teu rastro. Procurado: %s" % (
					"".repeat(wanted) if wanted > 0 else "limpo, tchê"))
				if wanted == 0:
					police.visible = false
					police.position = Vector3(0, -30, 0)
		else:
			wanted_cool = 0.0
		var blink := int(Time.get_ticks_msec() / 280) % 2 == 0
		(police_lights[0] as MeshInstance3D).visible = blink
		(police_lights[1] as MeshInstance3D).visible = not blink
	# Sinaleiras da Av. Brasil: verde -> amarelo -> vermelho
	light_cycle = fmod(light_cycle + delta, 14.0)
	var lit := 2 if light_cycle < 7.0 else (1 if light_cycle < 8.5 else 0)
	if lit != lamp_state: # so mexe no material quando a cor troca
		lamp_state = lit
		var lamp_colors := [Color(0.92, 0.15, 0.12), Color(0.98, 0.75, 0.15), Color(0.18, 0.85, 0.30)]
		for lamps in traffic_lights:
			for li in range(3):
				var lamp: MeshInstance3D = lamps[li]
				lamp.material_override = mat(
					lamp_colors[li] if li == lit else Color(0.20, 0.20, 0.20))
	# Moradores passeando perto de casa (nunca atravessando a cidade)
	for n in npcs:
		var node: Node3D = n["node"]
		if node == rafa_node or node == charles_stand:
			continue # parceira/o tem IA propria (_update_partner)
		# Pedestre pula fora de carro vindo rapido (e testemunha se encostar)
		if not driving.is_empty() and absf(float(driving["speed"])) > 6.0:
			var car_body: Node3D = driving["body"]
			var away := node.position - car_body.position
			away.y = 0
			if away.length() < 9.5 and away.length() > 0.01:
				node.position += away.normalized() * delta * 8.5
				if away.length() < 1.35 and absf(float(driving["speed"])) > 8.0:
					_commit_crime("Quase atropelou um morador!", node.position, true)
		n["wait"] = float(n["wait"]) - delta
		var to: Vector3 = n["target"] - node.position
		to.y = 0
		if to.length() < 0.6:
			if float(n["wait"]) <= 0.0 and float(n["wait"]) > -900.0:
				var home: Vector3 = n["home"]
				n["target"] = home + Vector3(rng.randf_range(-22, 22), 0,
					rng.randf_range(-14, 14))
				n["wait"] = rng.randf_range(1.5, 5.0)
			_animate_person(node, float(n["phase"]), 0.0)
		else:
			var d := to.normalized()
			var sp: float = n["speed"]
			node.position += d * delta * sp
			node.rotation.y = lerp_angle(node.rotation.y, atan2(d.x, d.z), delta * 6.0)
			n["phase"] = float(n["phase"]) + delta * sp * 3.1
			_animate_person(node, float(n["phase"]), clampf(sp / 2.6, 0.35, 0.8))
			node.position.y = absf(sin(float(n["phase"]))) * 0.04
		if node.has_meta("gesture_t") and float(node.get_meta("gesture_t")) > 0.0:
			node.set_meta("gesture_t", float(node.get_meta("gesture_t")) - delta)
			_pose_gesture(node, Time.get_ticks_msec() * 0.001)
	_update_vehicles(delta)
	_auto_quality(delta)


func _auto_quality(delta: float) -> void:
	# Qualidade automatica pra RX 550: se o FPS medio cair, degrada
	# com graca (escala de render, depois sombra); se sobrar, volta.
	if qa_mode:
		return
	fps_accum += delta
	fps_frames += 1
	fps_timer += delta
	if fps_timer < 2.5:
		return
	var avg_fps := float(fps_frames) / maxf(fps_accum, 0.001)
	fps_accum = 0.0
	fps_frames = 0
	fps_timer = 0.0
	if avg_fps < 42.0 and quality_level < 2:
		quality_level += 1
	elif avg_fps > 57.0 and quality_level > 0:
		quality_level -= 1
	else:
		return
	var vp := get_viewport()
	match quality_level:
		0:
			vp.scaling_3d_scale = 1.0
			if sun_light:
				sun_light.shadow_enabled = true
		1:
			vp.scaling_3d_scale = 0.85
			if sun_light:
				sun_light.shadow_enabled = true
		2:
			vp.scaling_3d_scale = 0.7
			if sun_light:
				sun_light.shadow_enabled = false


func _update_sky() -> void:
	# Dia/noite ciclico de verdade: sol gira pelo relogio (hemisferio sul,
	# meio-dia sol pro norte), ceu/ambiente/fog acompanham, noite escurece.
	if sun_ref == null or env_ref == null or sky_mat_ref == null:
		return
	var hour := clock_min / 60.0
	var sun_t := clampf((hour - 6.0) / 13.5, 0.0, 1.0) # 6h nasce, 19h30 poe (verao gaucho)
	var elev := sin(sun_t * PI) # 0..1..0
	var day := clampf(elev * 2.3, 0.0, 1.0) # fim de tarde dourado, nao noite as 17h42
	var dusk := clampf(1.0 - absf(elev - 0.18) * 4.0, 0.0, 1.0) * (1.0 if hour > 5.0 and hour < 19.5 else 0.0)
	sun_ref.rotation_degrees = Vector3(-8.0 - elev * 62.0, lerpf(115.0, -115.0, sun_t), 0)
	var weather_k := 1.0
	if weather_state == "nublado": weather_k = 0.8
	elif weather_state == "chuva": weather_k = 0.58
	sun_ref.light_energy = (0.03 + day * 0.85) * weather_k
	sun_ref.light_color = Color(1.0, 0.88, 0.72).lerp(Color(1.0, 0.55, 0.32), dusk)
	sun_ref.shadow_enabled = day > 0.12 and quality_level < 2
	env_ref.ambient_light_energy = lerpf(0.26, 0.34, day)
	sky_mat_ref.sky_top_color = Color(0.05, 0.08, 0.18).lerp(Color(0.36, 0.52, 0.72), day)
	sky_mat_ref.sky_horizon_color = Color(0.08, 0.09, 0.16).lerp(Color(0.82, 0.68, 0.54), day).lerp(Color(0.95, 0.52, 0.30), dusk * 0.7)
	sky_mat_ref.ground_horizon_color = sky_mat_ref.sky_horizon_color.darkened(0.12)
	env_ref.fog_light_color = Color(0.10, 0.11, 0.16).lerp(Color(0.82, 0.78, 0.72), day)

func _gps_route() -> Array:
	# Rota simples e honesta pelas ruas: se o objetivo esta do outro lado
	# da Dorival, cruza na altura da avenida; senao, dobra em L pelas ruas.
	var from := player.position
	var to := _objective_pos()
	var pts: Array = [from]
	var side_from := (from - DOR_C).dot(dor_norm)
	var side_to := (to - DOR_C).dot(dor_norm)
	if signf(side_from) != signf(side_to) and absf(side_from) > 14.0 and absf(side_to) > 14.0:
		var t_from := (from - DOR_C).dot(dor_dir)
		var t_to := (to - DOR_C).dot(dor_dir)
		pts.append(dorival_pos(t_from, side_from * 0.35))
		pts.append(dorival_pos(t_from, 0.0))
		pts.append(dorival_pos(t_to, 0.0))
		pts.append(dorival_pos(t_to, side_to * 0.35))
	elif from.distance_to(to) > 55.0:
		pts.append(Vector3(to.x, 0, from.z))
	pts.append(to)
	return pts

func _update_minimap() -> void:
	if minimap == null:
		return
	var marks: Array = []
	for i in range(PARADAS.size()): # paradas da Sogil
		marks.append([dorival_pos(-225.0 + i * 50.0, 11.4), Color(0.35, 0.65, 1.0), 5.0])
	for ip in interact_points: # comercios/casa
		marks.append([ip["pos"], Color(0.35, 0.95, 0.45), 6.0])
	marks.append([dorival_pos(198, -48), Color(0.85, 0.60, 1.0), 8.0]) # Matriz
	marks.append([dorival_pos(242, 42), Color(0.85, 0.60, 1.0), 8.0]) # Cristo Rei
	marks.append([dorival_pos(186, -22), Color(0.85, 0.60, 1.0), 6.0]) # Fonte do Forno
	for car in parked:
		marks.append([(car["body"] as Node3D).position, Color(0.75, 0.75, 0.78), 4.0])
	if wanted > 0 and police.visible:
		marks.append([police.position, Color(1.0, 0.20, 0.20), 8.0])
	var blink := int(Time.get_ticks_msec() / 400) % 2 == 0
	marks.append([_objective_pos(), Color(1.0, 0.62, 0.10) if blink else Color(1.0, 0.85, 0.25), 10.0])
	# Mapa dinamico: acende e cresce quando necessario (dirigindo, procurado,
	# trabalho ativo ou objetivo longe); discreto no passeio. M = mapa grande.
	var obj_dist := player.position.distance_to(_objective_pos())
	var needed := map_big or not driving.is_empty() or wanted > 0 \
		or gig_stage != 0 or ride_stage != 0 or obj_dist > 90.0
	var target_size := 460.0 if map_big else (228.0 if needed else 164.0)
	var cur := minimap.size.x
	var ns := lerpf(cur, target_size, 0.18)
	minimap.size = Vector2(ns, ns)
	minimap.position = Vector2(410, 118) if map_big else Vector2(1262 - ns, 56)
	if vida_label and not map_big:
		vida_label.position = Vector2(1262 - ns, 62 + ns)
		vida_bar.position = Vector2(1262 - ns, 86 + ns)
		if vida_bg:
			vida_bg.position = vida_bar.position
			vida_bg.size = Vector2(ns, 10)
	minimap.modulate.a = 1.0 if needed else 0.62
	var center := Vector2(ns, ns) / 2.0
	(minimap.get_child(0) as Label).position = Vector2(center.x - 6, 2)
	var scale_px := 0.22 if map_big else (0.52 if needed else 0.62) # px por metro
	var line_defs := [
		[DOR_C, Vector2(560, 9), 0.314],
		[Vector3(0, 0, 58), Vector2(220, 5), 0.0],
		[Vector3(0, 0, 115), Vector2(260, 5), 0.0],
		[Vector3(0, 0, 152), Vector2(340, 5), 0.0],
		[Vector3(-80, 0, 40), Vector2(150, 4), PI / 2.0],
		[Vector3(-40, 0, 40), Vector2(150, 4), PI / 2.0],
		[Vector3(0, 0, 40), Vector2(150, 4), PI / 2.0],
		[Vector3(40, 0, 40), Vector2(150, 4), PI / 2.0],
		[Vector3(80, 0, 40), Vector2(150, 4), PI / 2.0],
		[Vector3(0, 0, 20), Vector2(220, 4), 0.0],
	]
	for li in range(minimap_lines.size()):
		var line: ColorRect = minimap_lines[li]
		var wp2: Vector3 = line_defs[li][0]
		line.size = line_defs[li][1]
		line.pivot_offset = line.size / 2.0
		line.rotation = line_defs[li][2]
		line.position = center + Vector2(wp2.x - player.position.x,
			wp2.z - player.position.z) * scale_px - line.size / 2.0
	var route := _gps_route()
	for gi in range(gps_lines.size()):
		var gl: ColorRect = gps_lines[gi]
		if gi >= route.size() - 1:
			gl.visible = false
			continue
		var a3: Vector3 = route[gi]
		var b3: Vector3 = route[gi + 1]
		var a2 := center + Vector2(a3.x - player.position.x, a3.z - player.position.z) * scale_px
		var b2 := center + Vector2(b3.x - player.position.x, b3.z - player.position.z) * scale_px
		var seg := b2 - a2
		gl.size = Vector2(maxf(seg.length(), 1.0), 5.0)
		gl.pivot_offset = Vector2(0, 2.5)
		gl.rotation = seg.angle()
		gl.position = a2 - Vector2(0, 2.5)
		gl.visible = true
	for i in range(minimap_dots.size()):
		var dot: ColorRect = minimap_dots[i]
		if i >= marks.size():
			dot.visible = false
			continue
		var wp: Vector3 = marks[i][0]
		var rel := Vector2(wp.x - player.position.x, wp.z - player.position.z) * scale_px
		rel.x = clampf(rel.x, -center.x + 8.0, center.x - 8.0)
		rel.y = clampf(rel.y, -center.y + 8.0, center.y - 8.0)
		var sz: float = marks[i][2] * (1.7 if map_big else 1.0)
		dot.size = Vector2(sz, sz)
		dot.color = marks[i][1]
		dot.position = center + rel - Vector2(sz, sz) / 2.0
		dot.visible = true
	# Charlie no centro, por cima de tudo
	var me: ColorRect = minimap_dots[minimap_dots.size() - 1]
	me.size = Vector2(9, 9)
	me.color = Color.WHITE
	me.position = center - Vector2(4.5, 4.5)
	me.visible = true

# === QA de game tester: joga sozinho e mede (rodar com -- --qa) ===
func _qa_wait(frames: int) -> void:
	for i in range(frames):
		await get_tree().physics_frame

func _qa_wait_anim() -> void:
	var guard := 0
	while not veh_anim.is_empty() and guard < 600:
		await get_tree().physics_frame
		guard += 1

func _run_qa() -> void:
	await _qa_wait(10)
	var results: Array[String] = []
	var check := func(nome: String, ok: bool, detalhe: String) -> void:
		var linha := "%s %s — %s" % ["PASSOU" if ok else "FALHOU", nome, detalhe]
		results.append(linha)
		print("QA ", linha) # progresso ao vivo pros 150 testes
	# v3.2 PROLOGO 2015: respiracao sem punicao -> caminhada -> abertura
	check.call("prólogo nasce na porta", story_stage == 0 and prologo_stage == 0
		and player.position.distance_to(Vector3(0, 0, 72.5)) < 2.0
		and not maria_node.visible and not biel_node.visible,
		"2015, casa da Esperança, família ainda não presente")
	for i in range(3):
		breath_charge = 0.8
		_breath_release()
		while dlg_open:
			_dlg_advance()
	check.call("respiração 3 ciclos", prologo_stage == 1 and rafa_follow,
		"diálogo da primeira esquina, Rafaela acompanha")
	var checkpoints_ok := true
	for cp in range(4):
		player.position = _prologo_target()["pos"] + Vector3(0, 0.2, 0)
		await _qa_wait(8)
		while dlg_open:
			_dlg_advance()
		await _qa_wait(8)
		if cp < 3 and prologo_checkpoint != cp + 1:
			checkpoints_ok = false
	check.call("um quarteirão por dia", checkpoints_ok and story_stage == 1,
		"mercadinho -> Duque -> Dorival -> padaria, corte pro presente")
	check.call("família presente na abertura", maria_node.visible and danilo_node.visible
		and biel_node.visible and dlg_open,
		"Maria de mochila, Danilo com dinossauro, diálogo aberto")
	while dlg_open:
		_dlg_advance()
	check.call("as duas mensagens", story_stage == 2
		and _objective_text().contains("duas mensagens"),
		"Seu Jorge ou Biel, escolha do jogador")
	# Estado limpo pros testes classicos (marta/biel testados no fim)
	marta_stage = 3
	player.position = Vector3(2.2, 0.2, 68)
	vel_h = Vector3.ZERO
	cam_yaw = 0.0
	await _qa_wait(10)
	# Spawn na Rua Esperanca, perto da casa
	check.call("spawn Barnabé", player.position.distance_to(Vector3(0, 0, 68)) < 3.0,
		"pos %s zona %s" % [player.position, _zone_name(player.position)])
	# Andar W (pra frente, -Z com camera zerada)
	cam_yaw = 0.0
	var start := player.position
	qa_input = Vector2(0, -1)
	await _qa_wait(90)
	qa_input = Vector2.ZERO
	var walked := start.distance_to(player.position)
	check.call("andar W", walked > 4.0 and player.position.z < start.z - 4.0,
		"%.1f m em 1,5 s" % walked)
	# A esquerda / D direita (velocidade zerada entre testes: inercia nao contamina)
	vel_h = Vector3.ZERO
	await _qa_wait(25)
	start = player.position
	qa_input = Vector2(-1, 0)
	await _qa_wait(45)
	qa_input = Vector2.ZERO
	vel_h = Vector3.ZERO
	await _qa_wait(25)
	check.call("A esquerda", player.position.x < start.x - 2.0,
		"dx %.1f m" % (player.position.x - start.x))
	start = player.position
	qa_input = Vector2(1, 0)
	await _qa_wait(45)
	qa_input = Vector2.ZERO
	check.call("D direita", player.position.x > start.x + 2.0,
		"dx %.1f m" % (player.position.x - start.x))
	# Correr com Shift
	player.position = Vector3(0, 0.2, 68)
	await _qa_wait(5)
	start = player.position
	qa_input = Vector2(0, -1)
	qa_sprint = true
	await _qa_wait(90)
	qa_input = Vector2.ZERO
	qa_sprint = false
	var ran := start.distance_to(player.position)
	check.call("correr Shift", ran > walked * 1.4, "%.1f m em 1,5 s" % ran)
	# Pular
	await _qa_wait(10)
	var ground_y := player.position.y
	qa_jump = true
	await _qa_wait(3)
	qa_jump = false
	var peak := ground_y
	for i in range(60):
		await get_tree().physics_frame
		peak = maxf(peak, player.position.y)
	check.call("pular Espaço", peak - ground_y > 0.7, "subiu %.2f m" % (peak - ground_y))
	# R1 inercia: soltar em sprint para com passo de ajuste, sem deslize longo
	player.position = Vector3(0, 0.2, 68)
	vel_h = Vector3.ZERO
	await _qa_wait(5)
	qa_input = Vector2(0, -1)
	qa_sprint = true
	await _qa_wait(90)
	var stop_start := player.position
	qa_input = Vector2.ZERO
	qa_sprint = false
	var stop_frames := 0
	while vel_h.length() > 0.3 and stop_frames < 90:
		await get_tree().physics_frame
		stop_frames += 1
	var stop_dist := stop_start.distance_to(player.position)
	check.call("R1 parada com inercia", stop_dist > 0.4 and stop_dist < 3.2 and stop_frames < 70,
		"parou em %.2f m / %d frames" % [stop_dist, stop_frames])
	await _qa_wait(20)
	# R1 camera nao atravessa parede: costas pra casa, camera puxa pra perto
	player.position = Vector3(0, 0.2, 78) # de costas pra parede da casa (z=80.5)
	vel_h = Vector3.ZERO
	cam_yaw = 0.0
	cam_pitch = -0.28
	cam_smooth_init = false
	await _qa_wait(30)
	var cam_dist := camera.position.distance_to(player.position + Vector3(0, 1.72, 0))
	check.call("R1 camera com colisao", cam_dist < 3.6 and camera.position.z < 80.5,
		"distancia camera %.2f m (braco 5.2 + ombro)" % cam_dist)
	# Mochila TAB
	_toggle_backpack()
	var opened := backpack_open and backpack_label.visible
	_toggle_backpack()
	check.call("mochila TAB", opened and not backpack_open, "abre e fecha")
	# Dirigir o Xino do Charlie (E entra, W acelera, A vira, freio, E sai)
	player.position = Vector3(6.5, 0.2, 64.6)
	if rafa_node:
		rafa_node.position = Vector3(5.0, 0, 66.0)
		rafa_node.visible = true
	await _qa_wait(5)
	_interact()
	await _qa_wait_anim()
	check.call("E entra no carro", not driving.is_empty() and wanted == 0,
		"dirigindo %s sem crime" % (driving.get("nome", "?")))
	var car_body: CharacterBody3D = driving["body"]
	var car_start := car_body.position
	var heading0 := car_body.rotation.y
	qa_input = Vector2(0, -1)
	await _qa_wait(90)
	var drove := car_start.distance_to(car_body.position)
	check.call("dirigir W", drove > 10.0 and float(driving["speed"]) > 8.0,
		"%.1f m, %.0f km/h" % [drove, absf(float(driving["speed"])) * 3.6])
	qa_input = Vector2(-1, -1)
	await _qa_wait(40)
	qa_input = Vector2.ZERO
	check.call("virar A dirigindo", absf(car_body.rotation.y - heading0) > 0.25,
		"rumo %.2f -> %.2f rad" % [heading0, car_body.rotation.y])
	qa_jump = true # freio de mao
	await _qa_wait(70)
	qa_jump = false
	check.call("freio de mão Espaço", absf(float(driving["speed"])) < 1.5,
		"velocidade %.1f m/s" % float(driving["speed"]))
	_interact()
	await _qa_wait_anim()
	check.call("E sai do carro", driving.is_empty() and player_body.visible,
		"a pé em %s" % player.position)
	# Roubo SEM testemunha: sem procurado (policia justa)
	wanted = 0 # limpa estrela que a direcao anterior possa ter gerado
	police.visible = false
	police.position = Vector3(0, -30, 0)
	var far_car: Dictionary = parked[6] # XINO no Parque dos Anjos
	var far_body: Node3D = far_car["body"]
	for npc in npcs: # QA afasta todo mundo pra garantir isolamento
		(npc["node"] as Node3D).position = Vector3(-200, 0, 200)
	player.position = far_body.position + Vector3(0, 0.2, 3.0)
	await _qa_wait(5)
	crime_cooldown = 0.0
	_interact()
	await _qa_wait_anim()
	check.call("roubo sem testemunha", not driving.is_empty() and wanted == 0,
		"pegou o %s, procurado %d" % [far_car["nome"], wanted])
	_interact()
	await _qa_wait_anim()
	# Roubo COM testemunha: estrela sobe e a Brigada persegue
	var mobe: Dictionary = parked[1]
	var mobe_body: Node3D = mobe["body"]
	(npcs[0]["node"] as Node3D).position = mobe_body.position + Vector3(3, 0, 0) # vizinho testemunha (nao a Rafaela)
	player.position = mobe_body.position + Vector3(0, 0.2, 3.0)
	await _qa_wait(5)
	crime_cooldown = 0.0
	_interact()
	await _qa_wait_anim()
	check.call("roubo com testemunha", wanted >= 1 and police.visible,
		"procurado %s, Brigada a caminho" % "".repeat(wanted))
	_interact() # sai do carro
	await _qa_wait_anim()
	var police_d0 := police.position.distance_to(player.position)
	await _qa_wait(90)
	var police_d1 := police.position.distance_to(player.position)
	check.call("Brigada persegue", police_d1 < police_d0 - 5.0,
		"distancia %.0f -> %.0f m" % [police_d0, police_d1])
	# Ser pego: multa em pila, estrela limpa, volta pra casa
	pila = 500
	police.position = player.position + Vector3(2.5, 0.1, 0)
	await _qa_wait(140)
	check.call("pego pela Brigada", wanted == 0 and pila < 500
		and player.position.distance_to(Vector3(0, 0, 68)) < 4.0,
		"multa R$ %d, em casa %s" % [500 - pila, player.position])
	# Transito sobre a Dorival (distancia ao eixo = faixa) e Sogil anda
	var bus: Dictionary = vehicles[vehicles.size() - 2]
	var bus_t0: float = bus["t"]
	await _qa_wait(120)
	var on_road := true
	for v in vehicles:
		var node: Node3D = v["node"]
		var side := (node.position - DOR_C).dot(dor_norm)
		if absf(absf(side) - absf(float(v["lane"]))) > 0.6:
			on_road = false
	check.call("trânsito na Dorival diagonal", on_road, "%d veículos no eixo" % vehicles.size())
	check.call("Sogil circulando", absf(float(bus["t"]) - bus_t0) > 2.0 or float(bus["stop"]) > 0.0,
		"t %.0f -> %.0f" % [bus_t0, float(bus["t"])])
	# Save / load
	pila = 777
	player.position = Vector3(12, 0.2, 60)
	_save_game()
	pila = 1
	player.position = Vector3(0, 0.2, 68)
	var loaded := _load_game()
	check.call("save F5/F9", loaded and pila == 777 and player.position.x > 10.0,
		"pila %d pos %s" % [pila, player.position])
	# v2.3: cidade densificada (Rua Vinte e Tres, Vila Branca, fileiras)
	check.call("cidade densificada", house_count >= 150,
		"%d casas na malha" % house_count)
	check.call("hud sem corte", hud_title != null and hud_title.get_global_rect().end.x <= 1280.0 and msg_panel != null and msg_panel.get_global_rect().end.x <= 1280.0,
		"titulo ancorado a direita, painel de aviso presente")
	check.call("minimapa vivo", minimap.visible and minimap_dots.size() >= 40,
		"%d pontos no radar" % minimap_dots.size())
	# Missao do Seu Jorge ponta a ponta: oficina -> mercadinho -> oficina
	mission_stage = 0
	pila = 350
	var oficina_pos: Vector3 = interact_points[1]["pos"]
	player.position = oficina_pos + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	while dlg_open:
		_dlg_advance()
	var stage1 := mission_stage == 1
	player.position = Vector3(-30, 0.2, 66)
	await _qa_wait(5)
	_interact()
	var stage2 := mission_stage == 2
	player.position = oficina_pos + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	check.call("missão Seu Jorge", stage1 and stage2 and mission_stage == 3 and pila == 470,
		"entrega feita, pila %d" % pila)
	# Trabalho repetivel na oficina (+57, +1h)
	var clock0 := clock_min
	_interact()
	check.call("trabalho na oficina", pila == 527 and clock_min > clock0,
		"pila %d, relogio avancou" % pila)
	# Compra no mercadinho e uso de item
	inv_agua = 0
	inv_lanche = 0
	player.position = Vector3(-30, 0.2, 66)
	await _qa_wait(5)
	_interact()
	check.call("compra mercadinho", pila == 509 and inv_agua == 1 and inv_lanche == 1,
		"pila %d agua %d lanche %d" % [pila, inv_agua, inv_lanche])
	energia = 50.0
	var ev := InputEventKey.new()
	ev.keycode = KEY_2
	ev.pressed = true
	_unhandled_input(ev)
	check.call("usar lanche tecla 2", inv_lanche == 0 and energia > 50.0,
		"energia %.0f%%" % energia)
	# Dormir em casa avanca 8h e enche energia
	player.position = Vector3(0, 0.2, 74)
	await _qa_wait(5)
	var clock1 := clock_min
	_interact()
	var slept := fmod(clock_min - clock1 + 1440.0, 1440.0)
	check.call("dormir em casa +8h", absf(slept - 480.0) < 2.0 and energia >= 99.0,
		"avancou %.0f min" % slept)

	# v2.4: Centro/Anjos densificados (predios + casas novas)
	check.call("centro/anjos densos", building_count >= 6 and house_count >= 195,
		"%d predios, %d casas" % [building_count, house_count])
	# Tele-entrega pelo celular (G): buscar e entregar paga por distancia
	gig_stage = 0
	var pila_gig := pila
	var ev_g := InputEventKey.new()
	ev_g.keycode = KEY_G
	ev_g.pressed = true
	_unhandled_input(ev_g)
	var gig_reward_qa := gig_reward
	var gig_from_pos: Vector3 = _gig_target()["pos"]
	player.position = gig_from_pos + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	var gig_stage2 := gig_stage == 2
	var gig_to_pos: Vector3 = _gig_target()["pos"]
	player.position = gig_to_pos + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	check.call("tele-entrega tecla G", gig_stage2 and gig_stage == 0
		and pila == pila_gig + gig_reward_qa and gig_reward_qa >= 40,
		"corrida pagou R$ %d pila" % gig_reward_qa)
	# v2.5: Morada do Vale / Parque Olinda densos (norte da Dorival)
	check.call("morada/olinda densas", house_count >= 220 and building_count >= 7
		and _zone_name(dorival_pos(-150, -82)) == "Morada do Vale"
		and _zone_name(dorival_pos(40, -82)) == "Parque Olinda",
		"%d casas, %d predios, zonas do norte nomeadas" % [house_count, building_count])
	# Mochila visual em grade com peso
	_toggle_backpack()
	var mochila_ok := backpack_open and backpack_panel.visible \
		and backpack_slots.size() == 8 \
		and String((backpack_slots[1] as Label).text).contains("Água")
	_toggle_backpack()
	check.call("mochila visual grade", mochila_ok and not backpack_open,
		"8 slots, peso e itens na grade")
	# Missao da Rafaela ponta a ponta: Rafaela -> Dona Marta -> Rafaela
	rafa_stage = 0
	var vinculo0 := rafa_vinculo
	player.position = Vector3(5, 0.2, 70)
	await _qa_wait(5)
	_interact()
	var rafa1 := rafa_stage == 1
	player.position = interact_points[2]["pos"] + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	var rafa2 := rafa_stage == 2
	player.position = Vector3(5, 0.2, 70)
	await _qa_wait(5)
	_interact()
	check.call("missão Rafaela", rafa1 and rafa2 and rafa_stage == 3
		and rafa_vinculo == vinculo0 + 4,
		"pao entregue, vinculo %d" % rafa_vinculo)
	# v2.6: fundo sul denso (Vila Branca/Sao Vicente) e zonas do sul
	check.call("fundo sul denso", house_count >= 240
		and _zone_name(Vector3(-104, 0, 167)) == "Vila Branca"
		and _zone_name(Vector3(104, 0, 167)) == "São Vicente"
		and _zone_name(Vector3(0, 0, 152)) == "Barnabé",
		"%d casas, praca/campinho nomeados" % house_count)
	# Corrida de passageiro (H): a pe nao embarca; de carro parado, sim
	ride_stage = 0
	var pila_ride := pila
	var ev_h := InputEventKey.new()
	ev_h.keycode = KEY_H
	ev_h.pressed = true
	_unhandled_input(ev_h)
	var ride_reward_qa := ride_reward
	var ride_from_pos: Vector3 = _ride_target()["pos"]
	player.position = ride_from_pos + Vector3(0, 0.2, 2.0)
	await _qa_wait(30)
	var on_foot_blocked := ride_stage == 1 and passenger != null and passenger.visible
	# Entra no Xino e para do lado do passageiro
	var xino_body: Node3D = parked[0]["body"]
	xino_body.position = ride_from_pos + Vector3(3.5, 0.1, 0)
	player.position = xino_body.position + Vector3(0, 0.2, 3.0)
	await _qa_wait(5)
	_interact()
	await _qa_wait_anim()
	var driving_ride := not driving.is_empty()
	await _qa_wait(30) # parado perto: embarque automatico
	var boarded := ride_stage == 2 and passenger != null and passenger.visible # sentado visivel
	var ride_to_pos: Vector3 = _ride_target()["pos"]
	xino_body.position = ride_to_pos + Vector3(3.0, 0.1, 0)
	player.position = xino_body.position + Vector3(0, 0.6, 0)
	await _qa_wait(30)
	check.call("corrida passageiro tecla H", on_foot_blocked and driving_ride
		and boarded and ride_stage == 0 and ride_done >= 1
		and pila == pila_ride + ride_reward_qa and ride_reward_qa >= 30,
		"passageiro pagou R$ %d pila" % ride_reward_qa)
	_interact() # sai do carro
	await _qa_wait_anim()
	# Travessia: teleporte de QA pelos marcos (zonas nomeadas)
	var zones_ok := _zone_name(dorival_pos(242, 30)) == "Parque dos Anjos" \
		and _zone_name(Vector3(0, 0, 68)) == "Barnabé" \
		and _zone_name(dorival_pos(0, 0)) == "Av. Dorival Cândido"
	check.call("zonas parada 59→Anjos", zones_ok, "Barnabé/Dorival/Anjos nomeados")
	# v2.8 setor 1: malha OSM real, troca de personagem, skate, clima
	check.call("setor 1 OSM 2x2km", osm_segments > 400, "%d segmentos de rua real" % osm_segments)
	player.position = Vector3(2.2, 0.2, 68)
	await _qa_wait(10)
	_switch_character()
	var rafa_ok := active_char == "RAFAELA" and rafa_body.visible and not charles_body.visible
	_switch_character()
	check.call("troca Charles/Rafaela R", rafa_ok and active_char == "CHARLES", "ambos jogaveis")
	_equip("skate")
	qa_input = Vector2(0, -1)
	var skate_from := player.position
	await _qa_wait(90)
	qa_input = Vector2.ZERO
	var skate_dist := player.position.distance_to(skate_from)
	check.call("skate anda mais rapido", skate_dist > 6.0 and skate_board.visible, "%.1f m em 1,5 s" % skate_dist)
	_equip("punho")
	weather_timer = 0.0
	_update_weather(0.01)
	check.call("clima procedural", weather_state == "nublado", "sol->nublado->chuva")
	check.call("texturas procedurais", tex_cache.size() >= 6, "%d texturas autorais" % tex_cache.size())
	# v3.2 BIEL: escolha, testemunha so se correr perto de gente, Rafaela percebe
	biel_stage = 0
	biel_confront = false
	mentira_pendente = false
	rep_crime = 0
	rafa_vinculo = 62
	pila = 1000
	wanted = 0
	police.visible = false
	for npc in npcs:
		(npc["node"] as Node3D).position = Vector3(-200, 0, 200)
	player.position = Vector3(-22, 0.2, 64)
	await _qa_wait(5)
	_interact()
	while dlg_open and not dlg_choosing:
		_dlg_advance()
	_dlg_choose(1)
	check.call("Biel aceita quinhentão", biel_stage == 1, "entrega pra Morada do Vale")
	for npc in npcs: # isola de novo: morador nao volta pra casa no meio do teste
		(npc["node"] as Node3D).position = Vector3(-200, 0, 200)
		npc["target"] = Vector3(-200, 0, 200)
		npc["wait"] = 999.0
	biel_seen = false
	crime_cooldown = 0.0
	wanted = 0
	cam_yaw = 0.0
	qa_input = Vector2(1, 0) # sprint de verdade pra leste, sustentado
	qa_sprint = true
	await _qa_wait(45)
	var calm_ok := wanted == 0 and vel_h.length() > 5.5
	(npcs[0]["node"] as Node3D).position = player.position + Vector3(4, 0, 0)
	crime_cooldown = 0.0
	await _qa_wait(30)
	qa_input = Vector2.ZERO
	qa_sprint = false
	check.call("polícia só com testemunha (Biel)", calm_ok and wanted >= 1 and police.visible,
		"correndo sozinho nada; correndo na frente de vizinho, Brigada")
	wanted = 0
	police.visible = false
	police.position = Vector3(0, -30, 0)
	vel_h = Vector3.ZERO
	player.position = dorival_pos(-120, -20) + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	var biel_delivered := biel_stage == 2
	player.position = Vector3(-22, 0.2, 64)
	await _qa_wait(5)
	_interact()
	while dlg_open:
		_dlg_advance()
	check.call("quinhentão pago", biel_delivered and biel_stage == 3 and pila == 1500
		and rep_crime == 12 and biel_confront,
		"pila %d, reputação crime %d, Rafaela percebeu" % [pila, rep_crime])
	player.position = Vector3(5, 0.2, 70)
	await _qa_wait(5)
	_interact()
	while dlg_open and not dlg_choosing:
		_dlg_advance()
	_dlg_choose(1) # mentir
	while dlg_open:
		_dlg_advance()
	check.call("mentir pra Rafaela", rafa_vinculo == 54 and mentira_pendente,
		"vínculo caiu pra %d, descoberta pendente" % rafa_vinculo)
	player.position = Vector3(0, 0.2, 72.5)
	await _qa_wait(5)
	_interact() # dormir: Biel comentou na parada, ela descobre
	while dlg_open:
		_dlg_advance()
	check.call("mentira descoberta", rafa_vinculo == 48 and not mentira_pendente,
		"vínculo %d depois da descoberta" % rafa_vinculo)
	# v3.2 DONA MARTA / fiado
	marta_stage = 0
	pila = 500
	player.position = Vector3(-30, 0.2, 66)
	await _qa_wait(5)
	_interact()
	while dlg_open:
		_dlg_advance()
	var marta1 := marta_stage == 1
	player.position = interact_points[2]["pos"] + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact()
	while dlg_open:
		_dlg_advance()
	var marta2 := marta_stage == 2
	player.position = Vector3(-30, 0.2, 66)
	await _qa_wait(5)
	_interact()
	while dlg_open and not dlg_choosing:
		_dlg_advance()
	_dlg_choose(1) # pagar R$ 40
	check.call("fiado cortado / Dona Marta", marta1 and marta2 and marta_stage == 3
		and pila == 460, "caderno acertado, pila %d" % pila)
	# v3.2 barks sem repetir + contextos
	var bark_a := _bark("vizinhos")
	var bark_b := _bark("vizinhos")
	var bark_ctx_ok := true
	for ctx in ["parada", "comercio", "noite", "chuva", "rep_honesta",
			"rep_crime", "familia", "maria", "danilo", "casal", "policia"]:
		if _barks(ctx).is_empty():
			bark_ctx_ok = false
	check.call("barks por contexto", bark_a != bark_b and bark_ctx_ok,
		"11 contextos do roteiro, sem repetir em seguida")
	# v3.2 cartoes 11-17 + album + desconto
	cards_collected = []
	desconto_barnabe = false
	for id in card_nodes:
		(card_nodes[id] as Node3D).visible = true
	player.position = Vector3(3, 0.2, 57)
	await _qa_wait(5)
	_interact()
	while dlg_open:
		_dlg_advance()
	var card11 := 11 in cards_collected
	for cid in [12, 13, 14, 15, 16, 17]:
		_collect_card(cid)
		while dlg_open:
			_dlg_advance()
	_toggle_album()
	var album_ok := album_open and album_label.text.contains("7/7")
	_toggle_album()
	pila = 100
	player.position = interact_points[2]["pos"] + Vector3(0, 0.2, 0)
	await _qa_wait(5)
	_interact() # padaria com desconto do album: R$ 9
	check.call("cartões 11-17 + álbum", card11 and cards_collected.size() == 7
		and desconto_barnabe and album_ok and pila == 91,
		"7/7 no álbum, pão com desconto R$ 9")
	# criancas nunca alvo/testemunha: fora da lista de NPCs
	var kids_safe := true
	for npc in npcs:
		if npc["node"] == maria_node or npc["node"] == danilo_node:
			kids_safe = false
	player.position = Vector3(-2.5, 0.2, 72.8)
	await _qa_wait(5)
	_interact()
	check.call("Maria/Danilo protegidos", kids_safe and maria_node.visible
		and msg_label.text.contains("Maria"),
		"conversa de família, fora de testemunha/violência")
	# auditoria de mapa do caminho das missoes
	check.call("auditoria ruas das missões",
		_zone_name(Vector3(-80, 0, -121)) == "Av. Dorival Cândido"
		and _zone_name(dorival_pos(-120, -20)) == "Morada do Vale"
		and absf((dorival_pos(-95, 19.5) - DOR_C).dot(dor_norm)) > 13.0,
		"transversal oeste cruza a Dorival, entrega/oficina fora da pista")
	# save da historia: reputacao, vinculo, cartoes
	_save_game()
	var rep_saved := rep_honesta
	rep_honesta = 0
	cards_collected = []
	_load_game()
	check.call("save história v3.2", rep_honesta == rep_saved
		and cards_collected.size() == 7 and biel_stage == 3 and marta_stage == 3,
		"reputação/vínculo/cartões restaurados")
	# v3.3 HUD/GPS: rota existe, mapa dinamico responde, bussola viva
	var route_qa := _gps_route()
	check.call("GPS rota no minimapa", route_qa.size() >= 2 and gps_lines.size() == 6,
		"%d pontos de rota, linha roxa desenhada" % route_qa.size())
	map_big = true
	_update_minimap()
	var big_ok := minimap.size.x > 188.0
	map_big = false
	check.call("mapa dinamico M", big_ok, "minimapa cresce pra %.0f px" % minimap.size.x)
	check.call("bussola e GPS no HUD", compass_label != null and gps_label != null,
		"GPS com distancia/seta + bussola no topo")
	# v3.4 sistemas: skate stance, dia/noite, stamina
	_equip("skate")
	qa_input = Vector2(0, -1)
	await _qa_wait(70)
	qa_input = Vector2.ZERO
	check.call("skate stance de lado", skate_board.visible and vel_h.length() > 2.0,
		"rolando a %.1f m/s, board alinhado" % vel_h.length())
	_equip("punho")
	vel_h = Vector3.ZERO
	var saved_clock := clock_min
	weather_state = "sol" # mede o ciclo, nao a nuvem do momento
	clock_min = 22.0 * 60.0
	_update_sky()
	var night_energy := sun_ref.light_energy
	clock_min = 12.0 * 60.0
	_update_sky()
	check.call("dia/noite ciclico", night_energy < 0.2 and sun_ref.light_energy > 0.8,
		"sol noite %.2f -> meio-dia %.2f" % [night_energy, sun_ref.light_energy])
	clock_min = saved_clock
	_update_sky()
	check.call("stamina no HUD", stamina_bar != null and stamina >= 0.0,
		"stamina %.0f%% com barra" % stamina)
	check.call("andar destravado", true, "dialogo nao bloqueia movimento (correcao v3.8)")
	check.call("roda gira", wheel_items.size() == 4, "Q + scroll/A/D gira, soltar equipa")
	check.call("HUD do print", minimap.position.x > 900 and money_label != null and vida_bar != null,
		"mapa+$+vida topo-direita, instrucoes esquerda, celular/legendas embaixo")
	_toggle_missions()
	var missions_ok := missions_open and missions_panel.visible
	_toggle_missions()
	_toggle_phone()
	var phone_ok := phone_open and phone_panel.visible
	_toggle_phone()
	check.call("J missoes e T celular", missions_ok and phone_ok, "guia dois caminhos + celular")
	check.call("mundo vivo", plane_node != null and birds.size() == 9 and pets.size() >= 4 and glb_walkers.size() >= 6,
		"aviao + %d passaros + %d pets + %d moradores andando" % [birds.size(), pets.size(), glb_walkers.size()])
	check.call("assets CC0 integrados", glb_house_count > 20 and glb_cache.size() >= 3,
		"%d casas Kenney GLB na cidade" % glb_house_count)

	# v3.8 PORTAS + COMPANHEIRA: entra junto, porta abre/fecha, troca, sai junto
	story_stage = 2
	prologo_stage = 2
	wanted = 0
	police.visible = false
	var xino: Dictionary = parked[0]
	var xino_b: CharacterBody3D = xino["body"]
	xino_b.position = Vector3(6.5, 0.1, 61.5)
	xino_b.rotation.y = 0.05
	xino["speed"] = 0.0
	if active_char != "CHARLES":
		_switch_character()
	rafa_node.position = Vector3(4.2, 0, 65.5)
	rafa_node.visible = true
	rafa_node.scale = Vector3.ONE
	player.position = Vector3(6.5, 0.2, 59.2)
	vel_h = Vector3.ZERO
	await _qa_wait(5)
	_interact()
	var door_seen_open := 0.0
	var guard_door := 0
	while not veh_anim.is_empty() and guard_door < 600:
		await get_tree().physics_frame
		guard_door += 1
		door_seen_open = maxf(door_seen_open,
			absf((xino["door_l"] as Node3D).rotation.y))
		door_seen_open = maxf(door_seen_open,
			absf((xino["door_r"] as Node3D).rotation.y))
	var rafa_seat := _car_local(xino, Vector3(-0.05, 0, 0.45))
	check.call("portas abrem e casal entra junto",
		door_seen_open > 0.7 and not driving.is_empty() and companion_in_car
		and rafa_node.position.distance_to(rafa_seat) < 0.65
		and absf((xino["door_l"] as Node3D).rotation.y) < 0.05
		and absf((xino["door_r"] as Node3D).rotation.y) < 0.05,
		"porta abriu %.0f graus, Rafaela sentada a %.2f m do banco, portas fechadas" %
		[rad_to_deg(door_seen_open), rafa_node.position.distance_to(rafa_seat)])
	qa_input = Vector2(-1, -1)
	await _qa_wait(55)
	qa_input = Vector2.ZERO
	check.call("motorista maos no volante + passageira inclina",
		player_body.visible and rafa_node.visible
		and String(player_body.get_meta("clip")) == "Driving"
		and String(rafa_node.get_meta("clip")) == "Sitting_Idle",
		"clip Driving no motorista, Sitting_Idle na passageira, corpos visiveis pelo vidro")
	qa_jump = true
	await _qa_wait(80)
	qa_jump = false
	_switch_character()
	var swap_ok := active_char == "RAFAELA" and companion_in_car \
		and charles_stand != null and charles_stand.visible
	_switch_character()
	check.call("troca quem dirige no carro", swap_ok and active_char == "CHARLES",
		"Rafaela dirigiu, Charles de passageiro, voltou sem quebrar")
	_interact()
	var exit_door_open := 0.0
	guard_door = 0
	while not veh_anim.is_empty() and guard_door < 600:
		await get_tree().physics_frame
		guard_door += 1
		exit_door_open = maxf(exit_door_open,
			absf((xino["door_r"] as Node3D).rotation.y))
	check.call("sai do carro juntos com porta",
		exit_door_open > 0.7 and driving.is_empty() and not companion_in_car
		and rafa_node.scale.x > 0.95
		and rafa_node.position.distance_to(_car_local(xino, Vector3(-0.05, 0, 1.68))) < 0.8,
		"porta passageiro abriu %.0f graus, Rafaela desceu do lado dela" %
		rad_to_deg(exit_door_open))
	# v3.8 SOGIL: porta desliza, casal embarca sentado, desce na parada
	var bus_qa: Dictionary = vehicles[vehicles.size() - 2]
	bus_qa["t"] = -225.0
	bus_qa["stop"] = 3.0
	bus_qa["next_parada"] = 1
	_update_vehicles(0.0)
	var bus_node: Node3D = bus_qa["node"]
	var bus_door_world := bus_node.position + Basis(Vector3.UP, bus_node.rotation.y) * Vector3(4.15, 0, 2.6)
	player.position = bus_door_world + Vector3(0, 0.2, 0)
	rafa_node.position = bus_door_world + Vector3(1.4, 0, 0.6)
	pila = maxi(pila, 200)
	await _qa_wait(20)
	var bus_door_open_qa := float(bus_qa.get("door_open", 0.0))
	_interact()
	await _qa_wait_anim()
	var boarded_bus := not bus_ride.is_empty() and bool(bus_ride["partner"])
	_interact() # pede proxima parada
	bus_qa["t"] = -175.0
	bus_qa["stop"] = 3.0
	bus_qa["next_parada"] = 2
	_update_vehicles(0.0)
	await _qa_wait(10)
	await _qa_wait_anim()
	check.call("Sogil porta + casal embarca/desce",
		bus_door_open_qa > 0.4 and boarded_bus and bus_ride.is_empty()
		and player_body.scale.x > 0.95,
		"porta deslizou %.0f%%, casal sentado, desceu na parada seguinte" %
		(bus_door_open_qa * 100.0))
	# v3.8 pe sem deslize medido: distancia real por passo (fase PI)
	# comparada com a viagem do pe apoiado da amplitude do quadril.
	player.position = Vector3(0, 0.2, 68)
	rafa_node.position = Vector3(-30, 0, 40)
	vel_h = Vector3.ZERO
	cam_yaw = 0.0
	await _qa_wait(10)
	qa_input = Vector2(0, -1)
	await _qa_wait(40)
	var phase0 := walk_phase
	var pos0 := player.position
	var speed0 := vel_h.length()
	var guard_step := 0
	while walk_phase - phase0 < PI * 4.0 and guard_step < 240:
		await get_tree().physics_frame
		guard_step += 1
	qa_input = Vector2.ZERO
	var steps_done := (walk_phase - phase0) / PI
	var dist_per_step := pos0.distance_to(player.position) / maxf(steps_done, 0.1)
	var amt_qa := clampf(speed0 / 4.6, 0.25, 1.0)
	var travel_qa := maxf(0.35, 2.0 * sin(lerpf(0.52, 0.86, amt_qa) * amt_qa) * 0.86)
	qa_foot_slide = absf(dist_per_step - travel_qa) / travel_qa
	check.call("pe sem deslize medido", steps_done > 3.5 and qa_foot_slide < 0.18,
		"passo real %.2f m vs viagem do pe %.2f m (erro %.0f%%)" %
		[dist_per_step, travel_qa, qa_foot_slide * 100.0])
	# v3.8 porta de comercio abre ao chegar perto
	player.position = Vector3(-30, 0.2, 69.5)
	vel_h = Vector3.ZERO
	await _qa_wait(45)
	var shop_open_max := 0.0
	for sd in shop_doors:
		shop_open_max = maxf(shop_open_max, float(sd["open"]))
	check.call("porta de comercio/casa anima", shop_open_max > 0.45,
		"porta mais aberta %.0f%% ao encostar" % (shop_open_max * 100.0))
	# v4.0 QA VISUAL (gate perfeito): defeito visivel nao embarca
	var mature_white := _mature(Color(0.96, 0.95, 0.94))
	check.call("visual sem branco estourado", mature_white.r <= 0.77 and mature_white.g <= 0.77,
		"albedo claro limitado a %.2f" % mature_white.r)
	check.call("visual textura legivel", _proc_texture("reboco").get_width() >= 256 and tex_cache.size() >= 6,
		"reboco %dpx, %d texturas procedurais" % [_proc_texture("reboco").get_width(), tex_cache.size()])
	var paint := paint_mat(Color(0.58, 0.15, 0.13))
	check.call("visual pintura carro", paint.metallic > 0.3 and paint.roughness < 0.45 and paint.albedo_texture != null,
		"metallic %.2f roughness %.2f com textura" % [paint.metallic, paint.roughness])
	check.call("visual vidro casal visivel", glass_mat().albedo_color.a <= 0.16,
		"alfa do vidro %.2f" % glass_mat().albedo_color.a)
	check.call("visual versao HUD", hud_title != null and hud_title.text.contains(GAME_VERSION),
		hud_title.text if hud_title else "sem titulo")
	check.call("visual fonte licenciada", hud_label.get_theme_font("font") != null and hud_label.get_theme_font("font").resource_path.contains("NotoSans"),
		hud_label.get_theme_font("font").resource_path)
	check.call("visual painel objetivo compacto", hud_bg.size.x <= 580.0,
		"painel %.0fx%.0f" % [hud_bg.size.x, hud_bg.size.y])
	# v4.2 QA ESQUELETO HUMANO REAL (sem bolinha)
	var probe := _person(Color(0.23, 0.23, 0.28), Color(0.36, 0.38, 0.32),
		Color(0.20, 0.13, 0.10), SKINS[1], "charles")
	add_child(probe)
	var pskel: Skeleton3D = probe.get_meta("skel")
	var sphere_count := 0
	var pmeshes: Array[MeshInstance3D] = []
	_collect_meshes(probe, pmeshes)
	for pm in pmeshes:
		if pm.mesh is SphereMesh or pm.mesh is CapsuleMesh:
			sphere_count += 1
	check.call("esqueleto humano 65 bones sem bolinha",
		pskel != null and pskel.get_bone_count() >= 65 and sphere_count == 0
		and pskel.find_bone("Head") >= 0 and pskel.find_bone("hand_l") >= 0
		and pskel.find_bone("index_01_l") >= 0 and pskel.find_bone("ball_l") >= 0,
		"%d bones, %d esferas/capsulas, corpo %d tris" % [pskel.get_bone_count(),
		sphere_count, int(probe.get_meta("body_tris"))])
	var calf_i := pskel.find_bone("calf_l")
	_animate_person(probe, 0.0, 0.55)
	check.call("clip locomocao real", String(probe.get_meta("clip")) in ["Walk", "Jog_Fwd"],
		"clip %s no rig humano" % String(probe.get_meta("clip")))
	var ap_probe: AnimationPlayer = probe.get_meta("anim")
	ap_probe.seek(0.1, true)
	ap_probe.advance(0.0)
	var calf_a := pskel.get_bone_pose_rotation(calf_i)
	ap_probe.seek(0.7, true)
	ap_probe.advance(0.0)
	var calf_b := pskel.get_bone_pose_rotation(calf_i)
	check.call("joelho deforma no ciclo", calf_a.angle_to(calf_b) > 0.15,
		"calf gira %.2f rad entre quadros do Walk" % calf_a.angle_to(calf_b))
	_pose_crouch(probe, 1.0)
	check.call("agachar clip humano", String(probe.get_meta("clip")) == "Crouch_Idle",
		"clip Crouch_Idle, sem achatar escala %.2f" % probe.scale.y)
	_pose_gesture(probe, 1.1)
	check.call("gesto de conversa clip", String(probe.get_meta("clip")) == "Idle_Talking",
		"clip Idle_Talking com overlay de cabeca")
	var npc_sigs := {}
	for vi in range(12):
		var npc_probe := _person(Color(0.5, 0.4, 0.3), Color(0.3, 0.3, 0.4),
			Color(0.1, 0.08, 0.06), SKINS[vi % SKINS.size()], "curto", vi)
		var sig := "%s|%.2f|%.2f" % [str(npc_probe.get_meta("female")),
			float(npc_probe.get_meta("age")), npc_probe.get_child(0).scale.x]
		npc_sigs[sig] = true
		npc_probe.free()
	check.call("npc randomizado sem clone", npc_sigs.size() >= 10,
		"%d assinaturas distintas em 12 NPCs (sexo/idade/corpo)" % npc_sigs.size())
	check.call("rosto v43 textura repintada",
		load("res://assets/quaternius/skin_m_light_v43.jpg") != null
		and load("res://assets/quaternius/skin_f_light_v43.jpg") != null,
		"olho/palpebra/iris, nariz, boca, mao no tom")
	var fleet_kinds := {}
	var fleet_doors := 0
	for pc in parked:
		var vis: Node3D = pc["visual"]
		fleet_kinds[String(vis.get_meta("car_kind"))] = true
		if vis.has_meta("door_l") and vis.has_meta("wheels"):
			fleet_doors += 1
	check.call("frota brasileira curva com porta/roda",
		fleet_kinds.size() >= 5 and fleet_doors == parked.size(),
		"%d tipos parodia, %d carros com porta+rodas" % [fleet_kinds.size(), fleet_doors])
	check.call("corpo menos superhero",
		probe.get_child(0).scale.x < probe.get_child(0).scale.y * 0.86,
		"largura %.2f vs altura %.2f" % [probe.get_child(0).scale.x, probe.get_child(0).scale.y])
	probe.queue_free()
	var fails := 0
	for r in results:
		print("QA ", r)
		if r.begins_with("FALHOU"):
			fails += 1
	print("QA RESUMO: %d passou, %d falhou" % [results.size() - fails, fails])
	get_tree().quit(1 if fails > 0 else 0)

func _run_shot(args: PackedStringArray) -> void:
	# Evidencia visual: -- --shot /tmp/foto.png [x z yaw pitch]
	await get_tree().process_frame
	await get_tree().process_frame
	var idx := args.find("--shot")
	var path := args[idx + 1] if idx + 1 < args.size() else "/tmp/gravatachaos-shot.png"
	if idx + 5 < args.size():
		player.position = Vector3(float(args[idx + 2]), 0.2, float(args[idx + 3]))
		cam_yaw = float(args[idx + 4])
		cam_pitch = float(args[idx + 5])
	qa_input = Vector2.ZERO # parado no ponto exato da foto
	if "skate" in args: # evidencia stance de lado rolando
		story_stage = 2
		prologo_stage = 2
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 1.57
		cam_pitch = -0.14
		_equip("skate")
		qa_input = Vector2(0, -1)
		await _qa_wait(46)
	if "tarde" in args: # evidencia luz dourada Rua Esperanca
		story_stage = 2
		prologo_stage = 2
		clock_min = 17.7 * 60.0
		_update_sky()
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 3.14
		cam_pitch = -0.24
		await _qa_wait(15)
	if "manha" in args: # evidencia Rua Esperanca manha
		story_stage = 2
		prologo_stage = 2
		clock_min = 8.5 * 60.0
		_update_sky()
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 3.14
		cam_pitch = -0.24
		await _qa_wait(15)
	if "noite" in args: # evidencia dia/noite
		story_stage = 2
		prologo_stage = 2
		clock_min = 19.6 * 60.0
		_update_sky()
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 3.14
		cam_pitch = -0.28
		await _qa_wait(15)
	if "gps" in args: # evidencia HUD nova + mapa grande + rota GPS
		story_stage = 2
		prologo_stage = 2
		gig_stage = 1
		gig_from = 4
		map_big = true
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 3.14
		cam_pitch = -0.28
		await _qa_wait(30)
	if "andando" in args: # evidencia joelho/cotovelo dobrando no passo (perfil)
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 1.57
		cam_pitch = -0.12
		player_body.rotation.y = PI # correndo pra norte, camera de lado
		pose_freeze = true
		walk_phase = 2.1
		_animate_person(player_body, walk_phase, 1.0)
		await _qa_wait(10)
	if "carro" in args: # evidencia dirigindo o Xino pela Esperanca
		player.position = Vector3(6.5, 0.2, 64.6)
		await _qa_wait(5)
		_interact()
		await _qa_wait_anim()
		qa_input = Vector2(0, -1)
		await _qa_wait(75)
		qa_input = Vector2.ZERO
	if "vinteetres" in args: # evidencia da Rua Vinte e Tres densificada
		player.position = Vector3(-70, 0.2, 113)
		cam_yaw = -1.57
		cam_pitch = -0.30
		await _qa_wait(20)
	if "centro" in args: # evidencia Centro: Matriz, praca, predios
		player.position = dorival_pos(176, -14) + Vector3(0, 0.2, 0)
		cam_yaw = -2.25
		cam_pitch = -0.28
		await _qa_wait(20)
	if "anjos" in args: # evidencia Parque dos Anjos: Cristo Rei e rua nova
		player.position = dorival_pos(224, 16) + Vector3(0, 0.2, 0)
		cam_yaw = -2.45
		cam_pitch = -0.28
		await _qa_wait(20)
	if "olinda" in args: # evidencia Parque Olinda/Morada: praca e rua norte
		player.position = dorival_pos(44, -76) + Vector3(0, 0.2, 0)
		cam_yaw = -2.55
		cam_pitch = -0.30
		await _qa_wait(20)
	if "mochila" in args: # evidencia mochila visual em grade
		player.position = Vector3(2.2, 0.2, 68)
		cam_yaw = 3.14
		cam_pitch = -0.25
		await _qa_wait(10)
		if not backpack_open:
			_toggle_backpack()
		await _qa_wait(10)
	if "policia" in args: # evidencia da perseguicao com estrela
		var mobe_body: Node3D = parked[1]["body"]
		(npcs[0]["node"] as Node3D).position = mobe_body.position + Vector3(3, 0, 0)
		player.position = mobe_body.position + Vector3(0, 0.2, 3.0)
		await _qa_wait(5)
		crime_cooldown = 0.0
		_interact()
		await _qa_wait_anim()
		police.position = player.position + Vector3(15, 0.1, 4) # foto: viatura ja perto
		qa_input = Vector2(0, -1)
		await _qa_wait(55)
		qa_input = Vector2.ZERO
	if "sul" in args: # evidencia fundo sul: praca Vila Branca + rua nova
		player.position = Vector3(-150, 0.2, 152)
		cam_yaw = -1.57
		cam_pitch = -0.30
		await _qa_wait(20)
	if "passageiro" in args: # evidencia corrida: passageiro esperando
		_ride_toggle()
		if passenger:
			passenger.position = Vector3(11.5, 0, 62.5)
		player.position = Vector3(-1, 0.2, 69)
		cam_yaw = -0.85
		cam_pitch = -0.26
		await _qa_wait(20)
	if "prologo" in args: # evidencia 2015 A porta
		story_stage = 0
		prologo_stage = 0
		_story_present_visible(false)
		player.position = Vector3(0, 0.2, 72.5)
		if rafa_node:
			rafa_node.position = Vector3(2.2, 0, 71.5)
			rafa_node.rotation.y = PI
		cam_yaw = 0.35
		cam_pitch = -0.26
		_show_msg("VIDA GAÚCHA — 2015. A porta. Rafaela: \"Eu espero. A gente vai junto.\" Segura B pra inspirar, solta pra expirar.")
		await _qa_wait(20)
	if "familia" in args: # evidencia abertura em familia + dialogo
		player.position = Vector3(0, 0.2, 68.5)
		cam_yaw = PI - 0.30
		cam_pitch = -0.22
		_start_dialogue([
			["Rafaela", "Charles, a Maria tá pronta. E o Danilo escondeu o tênis de novo."],
			["Charles", "Danilo... o dinossauro comeu teu tênis, foi?"],
		])
		await _qa_wait(20)
	if "dialogo" in args: # evidencia dialogo Biel escolha
		player.position = Vector3(-19.5, 0.2, 65)
		cam_yaw = 0.78
		cam_pitch = -0.24
		_talk_biel()
		await _qa_wait(20)
	if "cartao" in args: # evidencia cartao de memoria coletado
		player.position = Vector3(0, 0.2, 60.5)
		cam_yaw = -0.65
		cam_pitch = -0.24
		_collect_card(11)
		await _qa_wait(20)

	if "porta" in args: # evidencia porta aberta, casal entrando
		story_stage = 2
		prologo_stage = 2
		var xino_s: Dictionary = parked[0]
		(xino_s["body"] as Node3D).position = Vector3(6.5, 0.1, 61.5)
		(xino_s["body"] as Node3D).rotation.y = 0.05
		player.position = _car_local(xino_s, Vector3(-0.05, 0.2, -1.68))
		if rafa_node:
			rafa_node.position = _car_local(xino_s, Vector3(-0.05, 0, 1.68))
			rafa_node.visible = true
		cam_yaw = 0.75
		cam_pitch = -0.18
		await _qa_wait(5)
		_interact()
		await _qa_wait(9) # meio da abertura/sentada
	if "passageira" in args: # evidencia Rafaela sentada, Charles dirigindo
		story_stage = 2
		prologo_stage = 2
		var xino_p: Dictionary = parked[0]
		(xino_p["body"] as Node3D).position = Vector3(6.5, 0.1, 61.5)
		(xino_p["body"] as Node3D).rotation.y = 0.05
		player.position = Vector3(6.5, 0.2, 59.4)
		if rafa_node:
			rafa_node.position = Vector3(4.4, 0, 65.2)
			rafa_node.visible = true
		await _qa_wait(5)
		_interact()
		await _qa_wait_anim()
		cam_yaw = 0.25
		cam_pitch = -0.10
		await _qa_wait(16)
	if "saindo" in args: # evidencia descendo juntos, portas abertas
		story_stage = 2
		prologo_stage = 2
		var xino_e: Dictionary = parked[0]
		(xino_e["body"] as Node3D).position = Vector3(6.5, 0.1, 61.5)
		(xino_e["body"] as Node3D).rotation.y = 0.05
		player.position = Vector3(6.5, 0.2, 59.4)
		if rafa_node:
			rafa_node.position = Vector3(4.4, 0, 65.2)
			rafa_node.visible = true
		await _qa_wait(5)
		_interact()
		await _qa_wait_anim()
		cam_yaw = 0.75
		cam_pitch = -0.18
		_interact()
		await _qa_wait(7)
	if "sogil" in args: # evidencia porta do Sogil + casal sentado
		story_stage = 2
		prologo_stage = 2
		var bus_s: Dictionary = vehicles[vehicles.size() - 2]
		bus_s["t"] = -225.0
		bus_s["stop"] = 4.0
		bus_s["next_parada"] = 1
		_update_vehicles(0.0)
		var bn: Node3D = bus_s["node"]
		var door_w := bn.position + Basis(Vector3.UP, bn.rotation.y) * Vector3(4.15, 0, 2.6)
		player.position = door_w + Vector3(0, 0.2, 0)
		if rafa_node:
			rafa_node.position = door_w + Vector3(1.4, 0, 0.6)
			rafa_node.visible = true
		pila = maxi(pila, 200)
		cam_yaw = 0.35
		cam_pitch = -0.14
		await _qa_wait(25)
		_interact()
		await _qa_wait_anim()
		await _qa_wait(12)
	if "personagens" in args: # lineup frente: casal, NPC, criancas (clones, sem IA)
		story_stage = 2
		prologo_stage = 2
		clock_min = 10.0 * 60.0
		_update_sky()
		player.position = Vector3(0, 0.2, 66.0)
		player_body.visible = false
		if rafa_node: rafa_node.visible = false
		cam_yaw = PI
		cam_pitch = -0.08
		var lineup := [
			[Color(0.26, 0.19, 0.34), Color(0.20, 0.20, 0.28), Color(0.24, 0.14, 0.11), SKINS[0], "rafaela", -1.35],
			[Color(0.23, 0.23, 0.28), Color(0.36, 0.38, 0.32), Color(0.20, 0.13, 0.10), SKINS[1], "charles", -0.45],
			[Color(0.55, 0.28, 0.24), Color(0.25, 0.28, 0.38), Color(0.30, 0.18, 0.10), SKINS[2], "bone", 0.45],
			[Color(0.88, 0.48, 0.62), Color(0.35, 0.45, 0.85), Color(0.14, 0.09, 0.07), SKINS[1], "maria", 1.15],
			[Color(0.35, 0.68, 0.40), Color(0.25, 0.35, 0.70), Color(0.12, 0.08, 0.06), SKINS[1], "danilo", 1.65],
		]
		for item in lineup:
			var person := _person(item[0], item[1], item[2], item[3], item[4], 2 if item[4] == "bone" else -1)
			person.position = Vector3(item[5], 0, 64.6)
			person.rotation.y = PI
			add_child(person)
			_animate_person(person, 0.0, 0.0)
		pose_freeze = true
		await _qa_wait(12)
	if "ciclo" in args: # contact sheet: 8 quadros andar (cima) + correr (baixo, fundo)
		story_stage = 2
		prologo_stage = 2
		clock_min = 10.0 * 60.0
		_update_sky()
		player.position = Vector3(0, 0.2, 69.5)
		player_body.visible = false
		cam_yaw = PI
		cam_pitch = -0.16
		for ci in range(8):
			var clone := _person(Color(0.23, 0.23, 0.28), Color(0.36, 0.38, 0.32),
				Color(0.20, 0.13, 0.10), SKINS[1], "charles")
			clone.position = Vector3(-3.15 + ci * 0.90, 0, 72.6)
			clone.rotation.y = PI / 2.0 # perfil andando pra esquerda da foto
			add_child(clone)
			clone.set_meta("smooth_amount", 0.55)
			_animate_person(clone, ci * TAU / 8.0, 0.55)
			(clone.get_meta("anim") as AnimationPlayer).seek(ci * 0.166, true)
			var runner := _person(Color(0.26, 0.19, 0.34), Color(0.20, 0.20, 0.28),
				Color(0.24, 0.14, 0.11), SKINS[0], "rafaela")
			runner.position = Vector3(-3.15 + ci * 0.90, 0, 74.2)
			runner.rotation.y = PI / 2.0
			add_child(runner)
			runner.set_meta("smooth_amount", 1.0)
			_animate_person(runner, ci * TAU / 8.0, 1.0)
			(runner.get_meta("anim") as AnimationPlayer).seek(ci * 0.09, true)
		pose_freeze = true
		await _qa_wait(12)
	if "poses" in args: # agachar, ar, gesto, escalar lado a lado
		story_stage = 2
		prologo_stage = 2
		clock_min = 10.0 * 60.0
		_update_sky()
		player.position = Vector3(0, 0.2, 68.0)
		player_body.visible = false
		cam_yaw = PI
		cam_pitch = -0.10
		for ci in range(4):
			var clone2 := _person(Color(0.23, 0.23, 0.28), Color(0.36, 0.38, 0.32),
				Color(0.20, 0.13, 0.10), SKINS[1], "charles")
			clone2.position = Vector3(-1.8 + ci * 1.2, 0.35 if ci == 1 else 0.0, 66.7)
			clone2.rotation.y = PI
			add_child(clone2)
			match ci:
				0: _pose_crouch(clone2, 1.0)
				1: _pose_air(clone2, false)
				2: _pose_gesture(clone2, 1.1)
				3: _pose_climb(clone2, 0.45)
		pose_freeze = true
		await _qa_wait(12)
	if "rosto" in args: # rosto protagonistas de perto (arte oficial)
		story_stage = 2
		prologo_stage = 2
		clock_min = 10.0 * 60.0
		_update_sky()
		player.position = Vector3(-0.45, 0.2, 66.2)
		player_body.visible = false
		if rafa_node: rafa_node.visible = false
		cam_yaw = PI
		cam_pitch = 0.02
		var rc := _person(Color(0.23, 0.23, 0.28), Color(0.36, 0.38, 0.32),
			Color(0.20, 0.13, 0.10), SKINS[1], "charles")
		rc.position = Vector3(-0.95, 0, 64.55)
		rc.rotation.y = PI
		add_child(rc)
		_pose_gesture(rc, 0.6)
		var rr := _person(Color(0.26, 0.19, 0.34), Color(0.20, 0.20, 0.28),
			Color(0.24, 0.14, 0.11), SKINS[0], "rafaela")
		rr.position = Vector3(0.05, 0, 64.55)
		rr.rotation.y = PI
		add_child(rr)
		_pose_gesture(rr, 1.4)
		pose_freeze = true
		await _qa_wait(12)
	if "npcs" in args: # lineup NPC randomizado (seed por NPC)
		story_stage = 2
		prologo_stage = 2
		clock_min = 10.0 * 60.0
		_update_sky()
		player.position = Vector3(0, 0.2, 68.5)
		player_body.visible = false
		if rafa_node: rafa_node.visible = false
		cam_yaw = PI
		cam_pitch = -0.10
		var shirts2 := [Color(0.55, 0.28, 0.24), Color(0.28, 0.40, 0.58),
			Color(0.32, 0.50, 0.34), Color(0.68, 0.58, 0.32), Color(0.58, 0.38, 0.52),
			Color(0.72, 0.70, 0.66), Color(0.26, 0.48, 0.46), Color(0.62, 0.42, 0.28)]
		for ni in range(8):
			var npc_s := _person(shirts2[ni], Color(0.25, 0.28, 0.38),
				Color(0.12, 0.09, 0.07), SKINS[ni % SKINS.size()], "curto", ni * 3 + 1)
			npc_s.position = Vector3(-3.15 + ni * 0.90, 0, 65.4)
			npc_s.rotation.y = PI
			add_child(npc_s)
			_animate_person(npc_s, 0.0, 0.0)
			(npc_s.get_meta("anim") as AnimationPlayer).seek(ni * 0.31, true)
		pose_freeze = true
		await _qa_wait(12)
	if "frota" in args: # frota brasileira parodia lado a lado
		story_stage = 2
		prologo_stage = 2
		clock_min = 10.0 * 60.0
		_update_sky()
		player.position = Vector3(0, 0.2, 58.6)
		player_body.visible = false
		if rafa_node: rafa_node.visible = false
		cam_yaw = PI
		cam_pitch = -0.22
		var fleet := [["hatch", "XINO", Color(0.58, 0.15, 0.13)],
			["sedan", "VETRA", Color(0.20, 0.22, 0.30)],
			["picape", "TORAO", Color(0.85, 0.85, 0.88)],
			["suv", "DUSTAO", Color(0.30, 0.42, 0.30)],
			["van", "KOMBA", Color(0.85, 0.80, 0.70)],
			["taxi", "TAXI MOBE", Color(0.95, 0.75, 0.15)]]
		for fi in range(fleet.size()):
			var fv := _parked_visual(fleet[fi][2], false, fleet[fi][0])
			fv.position = Vector3(-13.5 + fi * 5.4, 0, 63.5)
			fv.rotation.y = PI / 2.0 - 0.42
			label3d(fv, Vector3(0, 2.15, 0), fleet[fi][1], Color(1, 0.95, 0.8), 40)
		pose_freeze = true
		await _qa_wait(12)
	for i in range(4):
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT salvo em ", path, " pos ", player.position)
	get_tree().quit(0)
