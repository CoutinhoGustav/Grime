extends Control
## Tela de Criação de Personagem no Espelho:
## Nome, gênero, tom de pele, retrato expressivo (24 estilos) e roupas reais
## em camadas com prévia animada em 8 quadros e rotação de ângulo.

@onready var nome_input: LineEdit = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/NomeRow/NomeInput
@onready var btn_menino: Button = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/GeneroHBox/BtnMenino
@onready var btn_menina: Button = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/GeneroHBox/BtnMenina
@onready var pele_icon: TextureRect = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/PeleHBox/PeleIcon
@onready var pele_label: Label = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/PeleHBox/PeleNomeLabel
@onready var rosto_label: Label = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/RostoHBox/RostoLabel
@onready var slots_container: VBoxContainer = $Margin/RootVBox/ContentHBox/LeftPanel/VBox/SlotsVBox

@onready var portrait_rect: TextureRect = $Margin/RootVBox/ContentHBox/RightPanel/VBox/PreviewHBox/PortraitFrame/PortraitRect
@onready var walk_sprite: PlayerSprite = $Margin/RootVBox/ContentHBox/RightPanel/VBox/PreviewHBox/MirrorFrame/SpriteAnchor/PlayerSprite
@onready var icon_cabeca: TextureRect = $Margin/RootVBox/ContentHBox/RightPanel/VBox/OutfitIconsHBox/CabecaBox/CabecaIcon
@onready var icon_torso: TextureRect = $Margin/RootVBox/ContentHBox/RightPanel/VBox/OutfitIconsHBox/TorsoBox/TorsoIcon
@onready var icon_calca: TextureRect = $Margin/RootVBox/ContentHBox/RightPanel/VBox/OutfitIconsHBox/CalcaBox/CalcaIcon
@onready var icon_calcado: TextureRect = $Margin/RootVBox/ContentHBox/RightPanel/VBox/OutfitIconsHBox/CalcadoBox/CalcadoIcon
@onready var icon_acessorio: TextureRect = $Margin/RootVBox/ContentHBox/RightPanel/VBox/OutfitIconsHBox/AcessorioBox/AcessorioIcon
@onready var desc_label: Label = $Margin/RootVBox/ContentHBox/RightPanel/VBox/DescPecaLabel
@onready var stats_label: Label = $Margin/RootVBox/ContentHBox/RightPanel/VBox/StatsLabel

const PREVIEW_ANIMS: Array[String] = ["walk_down", "walk_side", "walk_up"]

var _indices_slot: Dictionary = {}
var _slot_labels: Dictionary = {}
var _preview_dir_idx: int = 0


func _ready() -> void:
	nome_input.text = GameState.nome_jogador
	nome_input.text_changed.connect(_on_nome_alterado)
	btn_menino.pressed.connect(_on_genero_selecionado.bind("menino"))
	btn_menina.pressed.connect(_on_genero_selecionado.bind("menina"))

	_construir_seletores_roupa()
	_atualizar_ui()
	walk_sprite.play(PREVIEW_ANIMS[_preview_dir_idx])


func _construir_seletores_roupa() -> void:
	for slot in ClothingDB.SLOTS_ORDEM:
		var pecas := ClothingDB.obter_pecas_por_slot(slot)
		var atual_id: String = GameState.camadas_equipadas.get(slot, "")
		var idx_inicial := 0
		for i in range(pecas.size()):
			if pecas[i]["id"] == atual_id:
				idx_inicial = i
				break
		_indices_slot[slot] = idx_inicial

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var lbl_slot := Label.new()
		lbl_slot.text = ClothingDB.SLOT_LABELS[slot] + ":"
		lbl_slot.custom_minimum_size = Vector2(165, 0)
		lbl_slot.add_theme_font_size_override("font_size", 15)
		row.add_child(lbl_slot)

		var btn_prev := Button.new()
		btn_prev.text = " < "
		btn_prev.add_theme_font_size_override("font_size", 15)
		btn_prev.pressed.connect(_ciclar_peca.bind(slot, -1))
		row.add_child(btn_prev)

		var lbl_nome := Label.new()
		lbl_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_nome.clip_text = true
		lbl_nome.add_theme_font_size_override("font_size", 15)
		row.add_child(lbl_nome)
		_slot_labels[slot] = lbl_nome

		var btn_next := Button.new()
		btn_next.text = " > "
		btn_next.add_theme_font_size_override("font_size", 15)
		btn_next.pressed.connect(_ciclar_peca.bind(slot, 1))
		row.add_child(btn_next)

		slots_container.add_child(row)


func _ciclar_peca(slot: String, dir: int) -> void:
	var pecas := ClothingDB.obter_pecas_por_slot(slot)
	if pecas.is_empty():
		return
	var idx: int = int(_indices_slot.get(slot, 0))
	idx = posmod(idx + dir, pecas.size())
	_indices_slot[slot] = idx

	var peca: Dictionary = pecas[idx]
	GameState.equipar_peca(slot, peca["id"])
	desc_label.text = "%s: %s" % [peca["nome"], peca["descricao"]]
	_atualizar_ui()


func _on_nome_alterado(novo_nome: String) -> void:
	var limpo := novo_nome.strip_edges()
	GameState.nome_jogador = limpo if limpo != "" else "Juno"


func _on_genero_selecionado(gen: String) -> void:
	GameState.genero = gen
	GameState.visual_alterado.emit()
	_atualizar_ui()
	walk_sprite.play(PREVIEW_ANIMS[_preview_dir_idx])


func _on_btn_pele_prev_pressed() -> void:
	GameState.tom_pele = posmod(GameState.tom_pele - 1, GameState.PELE_CORES.size())
	GameState.visual_alterado.emit()
	_atualizar_ui()


func _on_btn_pele_next_pressed() -> void:
	GameState.tom_pele = posmod(GameState.tom_pele + 1, GameState.PELE_CORES.size())
	GameState.visual_alterado.emit()
	_atualizar_ui()


func _on_btn_rosto_prev_pressed() -> void:
	GameState.retrato_id = posmod(GameState.retrato_id - 1, GameState.TOTAL_RETRATOS)
	GameState.visual_alterado.emit()
	_atualizar_ui()


func _on_btn_rosto_next_pressed() -> void:
	GameState.retrato_id = posmod(GameState.retrato_id + 1, GameState.TOTAL_RETRATOS)
	GameState.visual_alterado.emit()
	_atualizar_ui()


func _on_btn_girar_pressed() -> void:
	_preview_dir_idx = posmod(_preview_dir_idx + 1, PREVIEW_ANIMS.size())
	walk_sprite.play(PREVIEW_ANIMS[_preview_dir_idx])


func _atualizar_ui() -> void:
	btn_menino.disabled = (GameState.genero == "menino")
	btn_menina.disabled = (GameState.genero == "menina")

	pele_label.text = GameState.PELE_NOMES[GameState.tom_pele]
	pele_icon.texture = load(GameState.obter_caminho_pele())
	rosto_label.text = "Visual #%02d" % (GameState.retrato_id + 1)
	portrait_rect.texture = load(GameState.obter_caminho_retrato())

	for slot in ClothingDB.SLOTS_ORDEM:
		var peca_id: String = GameState.camadas_equipadas.get(slot, "")
		var peca := ClothingDB.obter_peca(peca_id)
		if _slot_labels.has(slot):
			_slot_labels[slot].text = peca.get("nome", "---")

	_atualizar_icone_slot("cabeca", icon_cabeca)
	_atualizar_icone_slot("torso", icon_torso)
	_atualizar_icone_slot("calca", icon_calca)
	_atualizar_icone_slot("calcado", icon_calcado)
	_atualizar_icone_slot("acessorio", icon_acessorio)

	var stats := GameState.calcular_atributos()
	stats_label.text = (
		"EST %d  |  MOB %d  |  DIS %d\nSIN %d  |  LÁB %d"
	) % [
		stats["estilo"],
		stats["mobilidade"],
		stats["discrecao"],
		stats["sinergia"],
		stats["labia"],
	]


func _atualizar_icone_slot(slot: String, target: TextureRect) -> void:
	var peca := ClothingDB.obter_peca(GameState.camadas_equipadas.get(slot, ""))
	var caminho: String = str(peca.get("icone", ""))
	target.texture = load(caminho) if caminho != "" else null


func _on_btn_confirmar_pressed() -> void:
	var limpo := nome_input.text.strip_edges()
	if limpo != "":
		GameState.nome_jogador = limpo
	SceneTransition.mudar_cena("res://scenes/intro/ConfirmacaoCarteirinha.tscn")
