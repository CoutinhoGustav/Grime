extends Node2D
## Sequência de abertura de Grime:
## 1) Tela escura com sons da rua/spray e despertar
## 2) Aproximação do espelho trincado -> abre Criação de Personagem.

@onready var fundo: ColorRect = $CanvasLayer/Fundo
@onready var hora_label: Label = $CanvasLayer/HoraLabel
@onready var quarto_preview: Node2D = $QuartoPreview


func _ready() -> void:
	GameState.resetar_novo_jogo()
	quarto_preview.modulate.a = 0.0
	hora_label.text = "06:42  •  VILA NOVA"

	await get_tree().create_timer(0.5).timeout
	await DialogueManager.tocar_sequencia(DialoguesCap1.get_intro_despertar())

	# Clareia suavemente revelando o quarto e o espelho
	var tween := create_tween()
	tween.parallel().tween_property(fundo, "color:a", 0.15, 0.9)
	tween.parallel().tween_property(quarto_preview, "modulate:a", 1.0, 0.9)
	tween.parallel().tween_property(hora_label, "modulate:a", 0.0, 0.6)
	await tween.finished

	await DialogueManager.tocar_sequencia(DialoguesCap1.get_intro_espelho())
	SceneTransition.mudar_cena("res://scenes/intro/CriacaoPersonagem.tscn")
