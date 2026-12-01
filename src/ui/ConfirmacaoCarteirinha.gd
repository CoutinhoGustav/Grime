extends Control
## Tela de Confirmação estilo Ficha / Carteirinha Estudantil de Vila Nova,
## exibindo retrato selecionado, sprite animado vestido e os 5 ícones do kit.

@onready var portrait_rect: TextureRect = $Center/Card/Margin/VBox/TopHBox/FotoFrame/PortraitRect
@onready var sprite_preview: PlayerSprite = $Center/Card/Margin/VBox/TopHBox/SpriteFrame/SpriteAnchor/PlayerSprite
@onready var nome_label: Label = $Center/Card/Margin/VBox/TopHBox/DadosVBox/NomeLabel
@onready var info_label: Label = $Center/Card/Margin/VBox/TopHBox/DadosVBox/InfoLabel
@onready var icon_cabeca: TextureRect = $Center/Card/Margin/VBox/KitHBox/IconsVBox/IconsRow/CabecaIcon
@onready var icon_torso: TextureRect = $Center/Card/Margin/VBox/KitHBox/IconsVBox/IconsRow/TorsoIcon
@onready var icon_calca: TextureRect = $Center/Card/Margin/VBox/KitHBox/IconsVBox/IconsRow/CalcaIcon
@onready var icon_calcado: TextureRect = $Center/Card/Margin/VBox/KitHBox/IconsVBox/IconsRow2/CalcadoIcon
@onready var icon_acessorio: TextureRect = $Center/Card/Margin/VBox/KitHBox/IconsVBox/IconsRow2/AcessorioIcon
@onready var pecas_label: Label = $Center/Card/Margin/VBox/KitHBox/PecasLabel
@onready var stats_label: Label = $Center/Card/Margin/VBox/StatsLabel


func _ready() -> void:
	_preencher_ficha()
	sprite_preview.play("walk_down")


func _preencher_ficha() -> void:
	var gen_texto := "Estudante (M)" if GameState.genero == "menino" else "Estudante (F)"
	var pele_texto := GameState.PELE_NOMES[GameState.tom_pele]

	portrait_rect.texture = load(GameState.obter_caminho_retrato())
	nome_label.text = GameState.nome_jogador.to_upper()
	info_label.text = "%s  •  Pele: %s\nMatrícula: VN-2026-042\nTurma: 2º B  •  Vila Nova" % [
		gen_texto,
		pele_texto,
	]

	var linhas_pecas: Array[String] = []
	for slot in ClothingDB.SLOTS_ORDEM:
		var peca := ClothingDB.obter_peca(GameState.camadas_equipadas.get(slot, ""))
		linhas_pecas.append("%s: %s" % [ClothingDB.SLOT_LABELS[slot], peca.get("nome", "-")])
	pecas_label.text = "\n".join(linhas_pecas)

	_carregar_icone("cabeca", icon_cabeca)
	_carregar_icone("torso", icon_torso)
	_carregar_icone("calca", icon_calca)
	_carregar_icone("calcado", icon_calcado)
	_carregar_icone("acessorio", icon_acessorio)

	var s := GameState.calcular_atributos()
	stats_label.text = "EST %d  |  MOB %d  |  DIS %d  |  SIN %d  |  LÁB %d" % [
		s["estilo"],
		s["mobilidade"],
		s["discrecao"],
		s["sinergia"],
		s["labia"],
	]


func _carregar_icone(slot: String, target: TextureRect) -> void:
	var peca := ClothingDB.obter_peca(GameState.camadas_equipadas.get(slot, ""))
	var path: String = str(peca.get("icone", ""))
	target.texture = load(path) if path != "" else null


func _on_btn_voltar_pressed() -> void:
	SceneTransition.mudar_cena("res://scenes/intro/CriacaoPersonagem.tscn")


func _on_btn_sair_casa_pressed() -> void:
	GameState.definir_flag("criacao_confirmada", true)
	SceneTransition.mudar_cena("res://scenes/world/Quarto.tscn")
