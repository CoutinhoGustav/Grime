extends Node
## Controla filas de diálogo, escolhas narrativas e efeitos no GameState.
## Permite que um mesmo mapa ramifique falas e rotas sem duplicar cenas.

signal dialogo_iniciado
signal dialogo_finalizado
signal escolha_realizada(escolha_id: String)

const DIALOGUE_BOX_SCENE: PackedScene = preload("res://scenes/ui/DialogueBox.tscn")

var _box: Node = null
var ativo: bool = false


func _ready() -> void:
	_garantir_box()


func _garantir_box() -> void:
	if is_instance_valid(_box):
		return
	_box = DIALOGUE_BOX_SCENE.instantiate()
	add_child(_box)
	_box.hide_box()


func tocar_sequencia(linhas: Array) -> void:
	_garantir_box()
	ativo = true
	dialogo_iniciado.emit()

	for item in linhas:
		if item is Dictionary:
			if not _cumpre_condicao(item):
				continue

			var texto_bruto: String = item.get("texto", "")
			var falante: String = item.get("falante", "")
			var cor_falante: Color = item.get("cor", Color("#f4f1ea"))
			var opcoes: Array = item.get("opcoes", [])
			var retrato: String = _resolver_retrato(item, falante)

			if item.has("evento") and item["evento"] is Callable:
				item["evento"].call()

			if texto_bruto != "":
				var texto_final: String = GameState.formatar_texto(texto_bruto)
				_box.mostrar_linha(falante, texto_final, cor_falante, opcoes, retrato)
				var escolha_idx: int = await _box.linha_concluida
				if opcoes.size() > 0 and escolha_idx >= 0 and escolha_idx < opcoes.size():
					await _processar_escolha(opcoes[escolha_idx])

	_box.hide_box()
	ativo = false
	dialogo_finalizado.emit()


func _cumpre_condicao(item: Dictionary) -> bool:
	if item.has("flag_requerida") and not GameState.tem_flag(str(item["flag_requerida"])):
		return false
	if item.has("flag_ausente") and GameState.tem_flag(str(item["flag_ausente"])):
		return false
	if item.has("periodo") and GameState.periodo != int(item["periodo"]):
		return false
	if item.has("rota") and GameState.rota_ativa != int(item["rota"]):
		return false
	return true


func _processar_escolha(opcao: Dictionary) -> void:
	if opcao.has("rota") and opcao.has("afinidade"):
		GameState.adicionar_afinidade(int(opcao["rota"]), int(opcao["afinidade"]))
	if opcao.has("flag"):
		GameState.definir_flag(str(opcao["flag"]), opcao.get("flag_valor", true))
	if opcao.has("dinheiro"):
		GameState.alterar_dinheiro(int(opcao["dinheiro"]))
	if opcao.has("reputacao_zona") and opcao.has("reputacao_valor"):
		GameState.alterar_reputacao(str(opcao["reputacao_zona"]), int(opcao["reputacao_valor"]))
	if opcao.has("id"):
		escolha_realizada.emit(str(opcao["id"]))
	if opcao.has("resposta") and opcao["resposta"] is Array:
		# Sub-sequência imediata mantendo a mesma caixa
		for sub in opcao["resposta"]:
			if sub is Dictionary and _cumpre_condicao(sub):
				var texto_sub: String = GameState.formatar_texto(sub.get("texto", ""))
				_box.mostrar_linha(
					sub.get("falante", ""),
					texto_sub,
					sub.get("cor", Color("#f4f1ea")),
					sub.get("opcoes", []),
					_resolver_retrato(sub, sub.get("falante", ""))
				)
				await _box.linha_concluida


func _resolver_retrato(item: Dictionary, falante: String) -> String:
	var r: String = str(item.get("retrato", ""))
	if r == "jogador":
		return GameState.obter_caminho_retrato()
	if r != "":
		return r
	if falante == "PENSAMENTO" and GameState.tem_flag("criacao_confirmada"):
		return GameState.obter_caminho_retrato()
	return ""
