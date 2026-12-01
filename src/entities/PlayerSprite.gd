extends Node2D
class_name PlayerSprite
## Renderizador modular em camadas de 9 quadros por direção (1 idle + 8 walk frames).
## Sincroniza base/pele, pernas (bermuda), tênis, calça/bermuda, camisa/moletom,
## cabelo, chapéu/gorro e acessório com shader que preserva contornos escuros.

const CELL_SIZE := Vector2i(64, 80)
const WALK_COLS: int = 8
const WALK_FPS: float = 12.0
const TINT_SHADER: Shader = preload("res://assets/shaders/pixel_tint.gdshader")

var _layers: Dictionary = {}
var _materials: Dictionary = {}
var _frames_cache: Dictionary = {}

var _anim_atual: String = "idle_down"
var _dir_tag: String = "down"
var _flip_h: bool = false
var _ultima_dir: Vector2 = Vector2.DOWN
var _genero_carregado: String = ""
var _acessorio_modelo: String = "mochila"


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_criar_camadas()
	if GameState != null:
		GameState.visual_alterado.connect(atualizar_visual)
	atualizar_visual()
	play("idle_down")


func _criar_camadas() -> void:
	var ordem := [
		["base", 1],
		["legs_bare", 2],
		["calcado", 3],
		["calca", 4],
		["torso", 5],
		["hair", 6],
		["headwear", 7],
		["acessorio", 8],
	]
	for item in ordem:
		var nome: String = item[0]
		var z: int = item[1]
		var spr := AnimatedSprite2D.new()
		spr.name = nome.capitalize()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.offset = Vector2(0, -38)
		spr.scale = Vector2(0.5, 0.5)
		spr.z_index = z

		var mat := ShaderMaterial.new()
		mat.shader = TINT_SHADER
		spr.material = mat

		add_child(spr)
		_layers[nome] = spr
		_materials[nome] = mat


func _obter_frames(caminho_sheet: String) -> SpriteFrames:
	if _frames_cache.has(caminho_sheet):
		return _frames_cache[caminho_sheet]

	var tex: Texture2D = load(caminho_sheet)
	if tex == null:
		return null

	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")

	var direcoes := ["down", "up", "side"]
	for row_idx in range(direcoes.size()):
		var dir_nome: String = direcoes[row_idx]

		# Coluna 0: Idle parado
		var idle_anim := "idle_" + dir_nome
		sf.add_animation(idle_anim)
		sf.set_animation_loop(idle_anim, false)
		var idle_atlas := AtlasTexture.new()
		idle_atlas.atlas = tex
		idle_atlas.region = Rect2(0, row_idx * CELL_SIZE.y, CELL_SIZE.x, CELL_SIZE.y)
		sf.add_frame(idle_anim, idle_atlas)

		# Colunas 1..8: Ciclo fluido de 8 quadros
		var walk_anim := "walk_" + dir_nome
		sf.add_animation(walk_anim)
		sf.set_animation_loop(walk_anim, true)
		sf.set_animation_speed(walk_anim, WALK_FPS)
		for col_idx in range(1, 1 + WALK_COLS):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(
				col_idx * CELL_SIZE.x,
				row_idx * CELL_SIZE.y,
				CELL_SIZE.x,
				CELL_SIZE.y
			)
			sf.add_frame(walk_anim, atlas)

	_frames_cache[caminho_sheet] = sf
	return sf


func atualizar_visual() -> void:
	if GameState == null or ClothingDB == null:
		return

	var gen := GameState.genero
	var gen_prefix := "menina" if gen == "menina" else "menino"
	var cor_pele := GameState.obter_cor_pele()
	var cor_cabelo := GameState.obter_cor_cabelo()

	var cabeca := ClothingDB.obter_peca(GameState.camadas_equipadas.get("cabeca", "bone_gasto"))
	var torso := ClothingDB.obter_peca(GameState.camadas_equipadas.get("torso", "moletom_egg"))
	var calca := ClothingDB.obter_peca(GameState.camadas_equipadas.get("calca", "cargo_oliva"))
	var calcado := ClothingDB.obter_peca(GameState.camadas_equipadas.get("calcado", "tenis_vermelho_branco"))
	var acessorio := ClothingDB.obter_peca(GameState.camadas_equipadas.get("acessorio", "mochila_adesivos"))

	# Base e cabelo por gênero
	_configurar_camada("base", "res://assets/sprites/%s_base.png" % gen_prefix, cor_pele, Color.WHITE, true)
	_configurar_camada("hair", "res://assets/sprites/%s_hair.png" % gen_prefix, cor_cabelo, Color.WHITE, true)

	# Pernas à mostra só quando usa bermuda
	var usa_bermuda: bool = (str(calca.get("modelo", "cargo")) == "bermuda")
	_configurar_camada("legs_bare", "res://assets/sprites/%s_legs_bare.png" % gen_prefix, cor_pele, Color.WHITE, usa_bermuda)

	# Calçado
	_configurar_camada(
		"calcado",
		"res://assets/sprites/calcado_tenis.png",
		calcado.get("cor", Color("#c92a2a")),
		calcado.get("accent_cor", Color.WHITE),
		true
	)

	# Calça ou Bermuda
	var modelo_calca: String = str(calca.get("modelo", "cargo"))
	var sheet_calca := "res://assets/sprites/calca_bermuda.png" if modelo_calca == "bermuda" else "res://assets/sprites/calca_cargo.png"
	_configurar_camada(
		"calca",
		sheet_calca,
		calca.get("cor", Color("#5a6b42")),
		calca.get("accent_cor", calca.get("cor", Color("#5a6b42"))),
		true
	)

	# Camiseta ou Moletom
	var modelo_torso: String = str(torso.get("modelo", "moletom"))
	var sheet_torso := "res://assets/sprites/torso_camiseta.png" if modelo_torso == "camiseta" else "res://assets/sprites/torso_moletom.png"
	_configurar_camada(
		"torso",
		sheet_torso,
		torso.get("cor", Color("#1d444d")),
		torso.get("accent_cor", Color.WHITE),
		true
	)

	# Cabeça (boné / gorro / natural)
	var modelo_cabeca: String = str(cabeca.get("modelo", "natural"))
	if modelo_cabeca == "cap":
		_configurar_camada("headwear", "res://assets/sprites/headwear_cap.png", cabeca.get("cor", Color("#2b3a4a")), cabeca.get("accent_cor", Color("#5c80a8")), true)
	elif modelo_cabeca == "beanie":
		_configurar_camada("headwear", "res://assets/sprites/headwear_beanie.png", cabeca.get("cor", Color("#d99b26")), cabeca.get("accent_cor", Color("#b87e18")), true)
	else:
		(_layers["headwear"] as AnimatedSprite2D).visible = false

	# Acessório
	_acessorio_modelo = str(acessorio.get("modelo", "mochila"))
	var sheet_aces := "res://assets/sprites/acessorio_%s.png" % _acessorio_modelo
	_configurar_camada(
		"acessorio",
		sheet_aces,
		acessorio.get("cor", Color("#3a4f41")),
		acessorio.get("accent_cor", Color.WHITE),
		true
	)

	_genero_carregado = gen
	_atualizar_z_acessorio()
	play(_anim_atual)


func _configurar_camada(nome: String, sheet_path: String, cor: Color, accent: Color, visivel: bool) -> void:
	var spr: AnimatedSprite2D = _layers[nome]
	spr.visible = visivel
	if not visivel:
		return
	var sf := _obter_frames(sheet_path)
	if sf != null and spr.sprite_frames != sf:
		spr.sprite_frames = sf
	var mat: ShaderMaterial = _materials[nome]
	mat.set_shader_parameter("tint_color", cor)
	mat.set_shader_parameter("accent_color", accent)


func play(anim_name: String) -> void:
	_anim_atual = anim_name
	if anim_name.ends_with("down"):
		_dir_tag = "down"
	elif anim_name.ends_with("up"):
		_dir_tag = "up"
	elif anim_name.ends_with("side"):
		_dir_tag = "side"

	_atualizar_z_acessorio()
	for spr in _layers.values():
		var anim_spr := spr as AnimatedSprite2D
		if anim_spr.visible and anim_spr.sprite_frames != null and anim_spr.sprite_frames.has_animation(anim_name):
			anim_spr.flip_h = _flip_h
			if anim_spr.animation != anim_name or not anim_spr.is_playing():
				anim_spr.play(anim_name)
			anim_spr.frame = 0 if anim_name.begins_with("idle") else anim_spr.frame


func _atualizar_z_acessorio() -> void:
	if not _layers.has("acessorio"):
		return
	var spr: AnimatedSprite2D = _layers["acessorio"]
	if _acessorio_modelo == "mochila":
		spr.z_index = 8 if _dir_tag == "up" else -1
	else:
		spr.z_index = 8


func atualizar_movimento(vel: Vector2, speed_ratio: float = 1.0, _delta: float = 0.0) -> void:
	var andando := vel.length() > 8.0
	if andando:
		_ultima_dir = vel.normalized()

	var novo_flip := false
	if absf(_ultima_dir.x) > absf(_ultima_dir.y) * 1.1:
		_dir_tag = "side"
		novo_flip = _ultima_dir.x < 0.0
	elif _ultima_dir.y < 0.0:
		_dir_tag = "up"
		novo_flip = false
	else:
		_dir_tag = "down"
		novo_flip = false

	_flip_h = novo_flip
	var anim := ("walk_" if andando else "idle_") + _dir_tag
	var escala_vel := clampf(speed_ratio, 0.75, 1.65) if andando else 1.0

	_atualizar_z_acessorio()
	for spr in _layers.values():
		var anim_spr := spr as AnimatedSprite2D
		if not anim_spr.visible or anim_spr.sprite_frames == null:
			continue
		anim_spr.flip_h = _flip_h
		anim_spr.speed_scale = escala_vel
		if anim_spr.animation != anim or (andando and not anim_spr.is_playing()):
			anim_spr.play(anim)
	_anim_atual = anim
