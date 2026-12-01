extends CharacterBody2D
class_name Player
## Protagonista jogável com movimentação fluida em 8 direções (curva exponencial),
## corrida leve com Shift, cadência de 8 quadros sincronizada à velocidade e interação frontal.

@export var velocidade_base: float = 96.0
@export var multiplicador_corrida: float = 1.42
@export var suavidade_aceleracao: float = 18.0
@export var suavidade_frenagem: float = 22.0

@onready var sprite: PlayerSprite = $PlayerSprite
@onready var ray_interacao: RayCast2D = $RayInteracao
@onready var prompt_label: Label = $PromptLabel

var _ultima_direcao: Vector2 = Vector2.DOWN
var _pode_mover: bool = true


func _ready() -> void:
	prompt_label.visible = false
	if DialogueManager != null:
		DialogueManager.dialogo_iniciado.connect(func(): _pode_mover = false)
		DialogueManager.dialogo_finalizado.connect(func(): _pode_mover = true)


func _physics_process(delta: float) -> void:
	if not _pode_mover or (DialogueManager != null and DialogueManager.ativo):
		velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-suavidade_frenagem * delta))
		if velocity.length() < 2.0:
			velocity = Vector2.ZERO
		move_and_slide()
		sprite.atualizar_movimento(Vector2.ZERO, 1.0, delta)
		prompt_label.visible = false
		return

	var input_vec := Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo")
	var mobilidade: int = int(GameState.calcular_atributos().get("mobilidade", 2))
	var correndo := Input.is_action_pressed("correr")
	var vel_caminhada := velocidade_base + float(mobilidade) * 3.5
	var vel_max := vel_caminhada * (multiplicador_corrida if correndo else 1.0)

	if input_vec.length() > 0.01:
		var dir_norm := input_vec.normalized()
		var alvo := dir_norm * vel_max
		velocity = velocity.lerp(alvo, 1.0 - exp(-suavidade_aceleracao * delta))
		_ultima_direcao = dir_norm
		ray_interacao.target_position = _ultima_direcao * 24.0
	else:
		velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-suavidade_frenagem * delta))
		if velocity.length() < 3.0:
			velocity = Vector2.ZERO

	move_and_slide()

	var ratio := velocity.length() / maxf(1.0, velocidade_base)
	sprite.atualizar_movimento(velocity, ratio, delta)
	_atualizar_prompt_interacao()


func _unhandled_input(event: InputEvent) -> void:
	if not _pode_mover or (DialogueManager != null and DialogueManager.ativo):
		return
	if event.is_action_pressed("interagir"):
		var alvo := _obter_interagivel_foco()
		if alvo != null and alvo.has_method("interagir"):
			get_viewport().set_input_as_handled()
			alvo.interagir(self)


func _obter_interagivel_foco() -> Node:
	if ray_interacao.is_colliding():
		var col := ray_interacao.get_collider()
		if col != null and col.has_method("interagir"):
			return col
		if col != null and col.get_parent() != null and col.get_parent().has_method("interagir"):
			return col.get_parent()
	return null


func _atualizar_prompt_interacao() -> void:
	var alvo := _obter_interagivel_foco()
	if alvo != null:
		prompt_label.visible = true
		var titulo: String = alvo.get("nome_exibicao") if alvo.get("nome_exibicao") != null else "Interagir"
		prompt_label.text = "[E] " + str(titulo)
	else:
		prompt_label.visible = false
