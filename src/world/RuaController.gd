extends Node2D
## Rua Principal da Vila Nova — primeira cena jogável do Capítulo 1.
## Reaproveitada em todos os períodos (MANHÃ/TARDE/NOITE) alterando iluminação,
## NPCs visíveis e falas via GameState e DialoguesCap1.

@onready var tapume_npc: NPCInteractable = $Interactables/TapumeMuro
@onready var kira_npc: NPCInteractable = $Interactables/Kira
@onready var teo_npc: NPCInteractable = $Interactables/Teo
@onready var luana_npc: NPCInteractable = $Interactables/Luana
@onready var porta_casa: NPCInteractable = $Interactables/PortaCasa
@onready var saida_bairro: NPCInteractable = $Interactables/SaidaBairro
@onready var filtro_periodo: CanvasModulate = $FiltroPeriodo


func _ready() -> void:
	tapume_npc.definir_dialogo(DialoguesCap1.get_npc_gancho_muro)
	kira_npc.definir_dialogo(DialoguesCap1.get_dialogo_kira_cap1)
	teo_npc.definir_dialogo(DialoguesCap1.get_dialogo_teo_cap1)
	luana_npc.definir_dialogo(DialoguesCap1.get_dialogo_luana_cap1)

	porta_casa.interagido.connect(func(_j): SceneTransition.mudar_cena("res://scenes/world/Quarto.tscn"))
	saida_bairro.definir_dialogo(_dialogo_saida_bairro)
	DialogueManager.escolha_realizada.connect(_on_escolha_realizada)

	GameState.periodo_alterado.connect(func(_p, _d): _atualizar_iluminacao())
	_atualizar_iluminacao()

	if not GameState.tem_flag("cap1_chegada_rua"):
		GameState.definir_flag("cap1_chegada_rua", true)
		GameState.capitulo = 1
		await get_tree().create_timer(0.3).timeout
		await DialogueManager.tocar_sequencia(DialoguesCap1.get_cap1_chegada_rua())


func _atualizar_iluminacao() -> void:
	match GameState.periodo:
		GameState.Periodo.MANHA:
			filtro_periodo.color = Color(1.0, 0.98, 0.94, 1.0)
		GameState.Periodo.TARDE:
			filtro_periodo.color = Color(1.0, 0.87, 0.74, 1.0)
		GameState.Periodo.NOITE:
			filtro_periodo.color = Color(0.55, 0.60, 0.82, 1.0)


func _dialogo_saida_bairro() -> Array:
	var faltando: Array[String] = []
	if not GameState.tem_flag("kira_conhecida_cap1"):
		faltando.append("Kira (perto do tapume)")
	if not GameState.tem_flag("teo_conhecido_cap1"):
		faltando.append("Téo (ponto de ônibus)")
	if not GameState.tem_flag("luana_conhecida_cap1"):
		faltando.append("Luana (entrada da Avenida)")

	if faltando.size() > 0:
		return [
			{
				"falante": "PENSAMENTO",
				"cor": Color("#9fd8cb"),
				"texto": "O caminho pra Escola e pra Avenida tá logo ali, mas antes vale trocar ideia com quem tá na rua: " + ", ".join(faltando) + ".",
			}
		]

	return [
		{
			"falante": "CAPÍTULO 1 — RUMO AO BAIRRO",
			"cor": Color("#f6bd60"),
			"texto": "Você já sentiu o clima de Vila Nova. Kira no Pico/Estação, Téo na Escola/Praça, Luana na Avenida Comercial. Deseja avançar o período para explorar a TARDE?",
			"opcoes": [
				{
					"id": "avancar_tarde",
					"texto": "Seguir o dia (Avançar período)",
					"resposta": [
						{
							"falante": "NARRADOR",
							"texto": "O relógio do bairro gira... Novos encontros e bicos se abrem conforme a luz muda.",
						}
					],
				},
				{
					"id": "ficar_rua",
					"texto": "Continuar andando por aqui",
					"resposta": [],
				},
			],
		}
	]


func _on_escolha_realizada(escolha_id: String) -> void:
	if escolha_id == "avancar_tarde":
		GameState.avancar_periodo()
