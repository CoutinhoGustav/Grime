extends CanvasLayer
## Caixa de diálogo estilo GBA / Mother 3 com retrato opcional, efeito máquina de escrever e escolhas.

signal linha_concluida(escolha_idx: int)

@onready var portrait_box: PanelContainer = $MarginContainer/PanelContainer/InnerMargin/RootHBox/PortraitBox
@onready var portrait_rect: TextureRect = $MarginContainer/PanelContainer/InnerMargin/RootHBox/PortraitBox/PortraitRect
@onready var speaker_label: Label = $MarginContainer/PanelContainer/InnerMargin/RootHBox/VBox/SpeakerLabel
@onready var body_label: RichTextLabel = $MarginContainer/PanelContainer/InnerMargin/RootHBox/VBox/BodyLabel
@onready var choices_box: VBoxContainer = $MarginContainer/PanelContainer/InnerMargin/RootHBox/VBox/ChoicesBox
@onready var hint_label: Label = $MarginContainer/PanelContainer/InnerMargin/RootHBox/VBox/HintLabel

var _digitando: bool = false
var _esperando_confirmacao: bool = false
var _opcoes_atuais: Array = []
var _tempo_char: float = 0.0
const VELOCIDADE_CHAR: float = 0.022


func _ready() -> void:
	layer = 50
	hide_box()


func hide_box() -> void:
	visible = false
	_digitando = false
	_esperando_confirmacao = false
	_limpar_opcoes()


func mostrar_linha(falante: String, texto: String, cor_falante: Color, opcoes: Array = [], retrato_path: String = "") -> void:
	visible = true
	_limpar_opcoes()
	_opcoes_atuais = opcoes

	if retrato_path != "":
		var tex: Texture2D = load(retrato_path)
		if tex != null:
			portrait_rect.texture = tex
			portrait_box.visible = true
		else:
			portrait_box.visible = false
	else:
		portrait_box.visible = false

	if falante.strip_edges() == "":
		speaker_label.visible = false
	else:
		speaker_label.visible = true
		speaker_label.text = falante
		speaker_label.modulate = cor_falante

	body_label.text = texto
	body_label.visible_characters = 0
	hint_label.visible = false
	_digitando = true
	_esperando_confirmacao = false
	_tempo_char = 0.0


func _process(delta: float) -> void:
	if not visible or not _digitando:
		return

	_tempo_char += delta
	while _tempo_char >= VELOCIDADE_CHAR and _digitando:
		_tempo_char -= VELOCIDADE_CHAR
		body_label.visible_characters += 1
		if body_label.visible_characters >= body_label.get_total_character_count():
			_concluir_digitacao()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return

	if event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _digitando:
			body_label.visible_characters = -1
			_concluir_digitacao()
		elif _esperando_confirmacao and _opcoes_atuais.is_empty():
			_esperando_confirmacao = false
			linha_concluida.emit(-1)


func _concluir_digitacao() -> void:
	_digitando = false
	_esperando_confirmacao = true

	if _opcoes_atuais.size() > 0:
		hint_label.visible = false
		_montar_opcoes()
	else:
		hint_label.visible = true


func _limpar_opcoes() -> void:
	for child in choices_box.get_children():
		child.queue_free()
	choices_box.visible = false


func _montar_opcoes() -> void:
	choices_box.visible = true
	var primeiro_btn: Button = null
	for i in range(_opcoes_atuais.size()):
		var opcao: Dictionary = _opcoes_atuais[i]
		var btn := Button.new()
		btn.text = "> " + GameState.formatar_texto(str(opcao.get("texto", "...")))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 16)
		btn.pressed.connect(_ao_escolher.bind(i))
		choices_box.add_child(btn)
		if i == 0:
			primeiro_btn = btn
	if primeiro_btn != null:
		primeiro_btn.grab_focus()


func _ao_escolher(idx: int) -> void:
	_esperando_confirmacao = false
	_limpar_opcoes()
	linha_concluida.emit(idx)
