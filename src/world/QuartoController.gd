extends Node2D
## Mapa compartilhado da casa/quarto.
## Na primeira entrada pós-criação, prepara a cutscene de saída de casa e os R$ 45 iniciais.

@onready var espelho: NPCInteractable = $Interactables/Espelho
@onready var bilhete: NPCInteractable = $Interactables/BilheteGeladeira
@onready var porta_rua: NPCInteractable = $Interactables/PortaRua
@onready var cama: NPCInteractable = $Interactables/Cama


func _ready() -> void:
	espelho.definir_dialogo(_dialogo_espelho)
	bilhete.definir_dialogo(_dialogo_bilhete)
	cama.definir_dialogo(_dialogo_cama)
	porta_rua.interagido.connect(_on_porta_rua)
	DialogueManager.escolha_realizada.connect(_on_escolha_realizada)

	if not GameState.tem_flag("quarto_boas_vindas"):
		GameState.definir_flag("quarto_boas_vindas", true)
		await get_tree().create_timer(0.25).timeout
		await DialogueManager.tocar_sequencia([
			{
				"falante": "PENSAMENTO",
				"cor": Color("#9fd8cb"),
				"texto": "Visual pronto. Tem um bilhete preso na porta/geladeira antes de sair pra rua.",
			}
		])


func _dialogo_espelho() -> Array:
	return [
		{
			"falante": "ESPELHO",
			"cor": Color("#9fd8cb"),
			"texto": "O trincado no vidro ainda corta sua sobrancelha ao meio, mas o caimento da roupa tá honesto. Quer voltar e trocar o visual antes de ir?",
			"opcoes": [
				{
					"id": "trocar_visual",
					"texto": "Trocar visual agora",
					"resposta": [],
				},
				{
					"id": "manter_visual",
					"texto": "Assim já tá ótimo",
					"resposta": [],
				},
			],
		}
	]


func _dialogo_bilhete() -> Array:
	if GameState.tem_flag("pegou_dinheiro_tia"):
		return [
			{
				"falante": "BILHETE DA TIA MARA",
				"cor": Color("#f6bd60"),
				"texto": "\"Não gasta tudo em adesivo e salgado na praça. Juízo!\"",
			}
		]

	return _executar_cutscene_saida_dinheiro()


func _executar_cutscene_saida_dinheiro() -> Array:
	GameState.definir_flag("pegou_dinheiro_tia", true)
	GameState.alterar_dinheiro(45)
	GameState.capitulo = 1
	return DialoguesCap1.get_saida_de_casa()


func _dialogo_cama() -> Array:
	return [
		{
			"falante": "CAMA",
			"cor": Color("#b8c0cc"),
			"texto": "Dormir agora e avançar o tempo? (No momento, o Bairro Vila Nova te espera lá fora!)",
		}
	]


func _on_porta_rua(_jogador: Node) -> void:
	if not GameState.tem_flag("pegou_dinheiro_tia"):
		await DialogueManager.tocar_sequencia(_executar_cutscene_saida_dinheiro())
	GameState.definir_flag("saiu_de_casa_cap1", true)
	SceneTransition.mudar_cena("res://scenes/world/Rua.tscn")


func _on_escolha_realizada(escolha_id: String) -> void:
	if escolha_id == "trocar_visual":
		SceneTransition.mudar_cena("res://scenes/intro/CriacaoPersonagem.tscn")
