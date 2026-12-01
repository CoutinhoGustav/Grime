extends Area2D
class_name NPCInteractable
## Entidade interagível genérica (NPC, objeto ou porta) que decide
## visibilidade e diálogo dinamicamente via GameState (sem duplicar mapas).

signal interagido(quem: Node)

@export var id_evento: String = ""
@export var nome_exibicao: String = "Conversar"
@export var cor_visual: Color = Color("#e07a5f")
@export var periodos_visiveis: Array[int] = [0, 1, 2] # Periodo.MANHA, TARDE, NOITE
@export var flag_requerida: String = ""

var _callback_dialogo: Callable


func _ready() -> void:
	if GameState != null:
		GameState.periodo_alterado.connect(_on_estado_mudou)
		GameState.estado_atualizado.connect(_atualizar_visibilidade)
	_atualizar_visibilidade()


func definir_dialogo(cb: Callable) -> void:
	_callback_dialogo = cb


func interagir(jogador: Node) -> void:
	interagido.emit(jogador)
	if _callback_dialogo.is_valid():
		var linhas: Variant = _callback_dialogo.call()
		if linhas is Array and linhas.size() > 0:
			await DialogueManager.tocar_sequencia(linhas)


func _on_estado_mudou(_novo_periodo: int, _novo_dia: int) -> void:
	_atualizar_visibilidade()


func _atualizar_visibilidade() -> void:
	if GameState == null:
		return
	var visivel := GameState.periodo in periodos_visiveis
	if flag_requerida != "" and not GameState.tem_flag(flag_requerida):
		visivel = false
	visible = visivel
	monitoring = visivel
	monitorable = visivel
