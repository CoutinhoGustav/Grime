extends CanvasLayer
## Transição global de tela (fade) entre introdução, criação e mapas do bairro.

var _rect: ColorRect
var _em_transicao: bool = false


func _ready() -> void:
	layer = 100
	_rect = ColorRect.new()
	_rect.color = Color(0.05, 0.05, 0.07, 0.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_rect)


func mudar_cena(caminho: String, duracao: float = 0.35) -> void:
	if _em_transicao:
		return
	_em_transicao = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var tween := create_tween()
	tween.tween_property(_rect, "color:a", 1.0, duracao)
	await tween.finished

	get_tree().change_scene_to_file(caminho)

	var tween_in := create_tween()
	tween_in.tween_property(_rect, "color:a", 0.0, duracao)
	await tween_in.finished

	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_em_transicao = false
