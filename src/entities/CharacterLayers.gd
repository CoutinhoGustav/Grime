@tool
extends Node2D
class_name CharacterLayers
## Renderiza o protagonista em camadas (pele, gênero/silhueta, roupa de cabeça,
## torso, calça, calçado e acessório) em pixel art procedural 16x24.
## Pode ser substituído depois por SpriteFrames/Sprite2D do itch.io mantendo a mesma API.

@export var escala_pixel: float = 1.0:
	set(v):
		escala_pixel = v
		queue_redraw()

@export var direcao: Vector2 = Vector2.DOWN:
	set(v):
		direcao = v
		queue_redraw()

var passo_anim: float = 0.0
var andando: bool = false


func _ready() -> void:
	if not Engine.is_editor_hint() and GameState != null:
		GameState.visual_alterado.connect(queue_redraw)


func atualizar_movimento(vel: Vector2, delta: float) -> void:
	if vel.length() > 8.0:
		andando = true
		direcao = vel.normalized()
		passo_anim += delta * 10.0
	else:
		andando = false
		passo_anim = 0.0
	queue_redraw()


func _draw() -> void:
	var s := escala_pixel
	var cor_pele := Color("#c68642")
	var genero := "menino"
	var camadas := {
		"cabeca": "bone_gasto",
		"torso": "moletom_cinza",
		"calca": "cargo_bege",
		"calcado": "tenis_lona",
		"acessorio": "mochila_adesivos",
	}

	if not Engine.is_editor_hint() and GameState != null:
		cor_pele = GameState.obter_cor_pele()
		genero = GameState.genero
		camadas = GameState.camadas_equipadas

	var cor_cabeca := _cor_peca(camadas.get("cabeca", ""), Color("#2b3a4a"))
	var cor_torso := _cor_peca(camadas.get("torso", ""), Color("#5c636e"))
	var cor_calca := _cor_peca(camadas.get("calca", ""), Color("#9c8a6b"))
	var cor_calcado := _cor_peca(camadas.get("calcado", ""), Color("#d7d9ce"))
	var cor_aces := _cor_peca(camadas.get("acessorio", ""), Color("#3a4f41"))

	var bob := 0.0
	var pe_esq := 0.0
	var pe_dir := 0.0
	if andando:
		bob = -abs(sin(passo_anim)) * 1.2
		pe_esq = sin(passo_anim) * 1.5
		pe_dir = -sin(passo_anim) * 1.5

	# Sombra no chão
	draw_rect(Rect2(Vector2(-6, -2) * s, Vector2(12, 3) * s), Color(0, 0, 0, 0.35))

	# Acessório traseiro (mochila)
	if camadas.get("acessorio", "") == "mochila_adesivos":
		var offset_x := -7.0 if direcao.x >= 0 else 3.0
		draw_rect(Rect2(Vector2(offset_x, -16 + bob) * s, Vector2(4, 7) * s), cor_aces)

	# Pernas / Calça
	draw_rect(Rect2(Vector2(-4, -8 + bob) * s, Vector2(3.5, 5) * s), cor_calca)
	draw_rect(Rect2(Vector2(0.5, -8 + bob) * s, Vector2(3.5, 5) * s), cor_calca)

	# Calçados
	draw_rect(Rect2(Vector2(-4, -3 + pe_esq * 0.5) * s, Vector2(3.5, 2.5) * s), cor_calcado)
	draw_rect(Rect2(Vector2(0.5, -3 + pe_dir * 0.5) * s, Vector2(3.5, 2.5) * s), cor_calcado)

	# Torso (silhueta sutilmente ajustada entre menino/menina)
	var largura_torso := 10.0 if genero == "menino" else 9.0
	var x_torso := -largura_torso * 0.5
	draw_rect(Rect2(Vector2(x_torso, -15 + bob) * s, Vector2(largura_torso, 7) * s), cor_torso)

	# Braços (tom de pele + manga)
	draw_rect(Rect2(Vector2(x_torso - 2, -14 + bob) * s, Vector2(2, 3) * s), cor_torso.darkened(0.12))
	draw_rect(Rect2(Vector2(x_torso + largura_torso, -14 + bob) * s, Vector2(2, 3) * s), cor_torso.darkened(0.12))
	draw_rect(Rect2(Vector2(x_torso - 2, -11 + bob) * s, Vector2(2, 2.5) * s), cor_pele)
	draw_rect(Rect2(Vector2(x_torso + largura_torso, -11 + bob) * s, Vector2(2, 2.5) * s), cor_pele)

	# Acessório frontal (shoulder bag ou fone)
	if camadas.get("acessorio", "") == "pochete_cruzada":
		draw_rect(Rect2(Vector2(-3, -13 + bob) * s, Vector2(6, 2) * s), cor_aces)
	elif camadas.get("acessorio", "") == "fones_descascados":
		draw_rect(Rect2(Vector2(-5, -16 + bob) * s, Vector2(10, 2) * s), cor_aces)

	# Cabeça (tom de pele)
	draw_rect(Rect2(Vector2(-4.5, -22 + bob) * s, Vector2(9, 7) * s), cor_pele)

	# Olhos (se não estiver de costas)
	if direcao.y >= -0.4:
		var eye_shift := clampf(direcao.x, -1.0, 1.0) * 1.2
		draw_rect(Rect2(Vector2(-2.5 + eye_shift, -19 + bob) * s, Vector2(1.4, 1.8) * s), Color("#1b1b1e"))
		draw_rect(Rect2(Vector2(1.2 + eye_shift, -19 + bob) * s, Vector2(1.4, 1.8) * s), Color("#1b1b1e"))

	# Cabelo / Chapéu
	var cabeca_id: String = camadas.get("cabeca", "")
	if cabeca_id == "cabelo_solto":
		draw_rect(Rect2(Vector2(-5, -24 + bob) * s, Vector2(10, 3) * s), cor_cabeca)
		if genero == "menina":
			draw_rect(Rect2(Vector2(-5.5, -22 + bob) * s, Vector2(1.5, 6) * s), cor_cabeca)
			draw_rect(Rect2(Vector2(4, -22 + bob) * s, Vector2(1.5, 6) * s), cor_cabeca)
	elif cabeca_id == "gorro_beanie":
		draw_rect(Rect2(Vector2(-5, -24.5 + bob) * s, Vector2(10, 4) * s), cor_cabeca)
		draw_rect(Rect2(Vector2(-5, -21.5 + bob) * s, Vector2(10, 1.2) * s), cor_cabeca.darkened(0.2))
	else:
		# Boné aba torta
		draw_rect(Rect2(Vector2(-5, -23.5 + bob) * s, Vector2(10, 3) * s), cor_cabeca)
		draw_rect(Rect2(Vector2(-3, -21.5 + bob) * s, Vector2(9, 1.3) * s), cor_cabeca.lightened(0.15))


func _cor_peca(peca_id: String, fallback: Color) -> Color:
	if Engine.is_editor_hint() or ClothingDB == null:
		return fallback
	var peca := ClothingDB.obter_peca(peca_id)
	return peca.get("cor", fallback)
