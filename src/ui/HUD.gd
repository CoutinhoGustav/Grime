extends CanvasLayer
## HUD urbano compacto com dia, período, grana, energia e status de rota.

@onready var tempo_label: Label = $TopBar/Margin/HBox/TempoLabel
@onready var grana_label: Label = $TopBar/Margin/HBox/GranaLabel
@onready var energia_label: Label = $TopBar/Margin/HBox/EnergiaLabel
@onready var rota_label: Label = $TopBar/Margin/HBox/RotaLabel


func _ready() -> void:
	if GameState != null:
		GameState.estado_atualizado.connect(_atualizar)
	_atualizar()


func _atualizar() -> void:
	tempo_label.text = "DIA %d • %s" % [GameState.dia, GameState.obter_nome_periodo()]
	grana_label.text = "R$ %d" % GameState.dinheiro
	energia_label.text = "EN %d/%d" % [GameState.energia, GameState.energia_max]

	match GameState.rota_ativa:
		GameState.Rota.ROTA_A:
			rota_label.text = "ROTA: KIRA (Grafite)"
		GameState.Rota.ROTA_B:
			rota_label.text = "ROTA: TÉO (Coletivo)"
		GameState.Rota.ROTA_C:
			rota_label.text = "ROTA: LUANA (Corre)"
		_:
			rota_label.text = "CAP. %d" % max(1, GameState.capitulo)
