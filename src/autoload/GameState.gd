extends Node
## Estado global centralizado de Grime.
## Evita duplicação de mapas/capítulos controlando visual, retratos, roupas,
## rotas, rotina diária e flags narrativas em um único Autoload.

signal estado_atualizado
signal visual_alterado
signal periodo_alterado(novo_periodo: Periodo, novo_dia: int)
signal afinidade_alterada(rota: Rota, novo_valor: int)
signal dinheiro_alterado(novo_valor: int)
signal energia_alterada(novo_valor: int)

enum Rota {
	NENHUMA,
	ROTA_A, # Kira — Grafite, Zines, Underground (Estilo / Discrição)
	ROTA_B, # Téo — Arte, Beats Lo-Fi, Coletivo (Sinergia / Estilo)
	ROTA_C, # Luana — Corres, Comércio, Mobilização (Mobilidade / Lábia)
}

enum Periodo {
	MANHA,
	TARDE,
	NOITE,
}

const PELE_CORES: Array[Color] = [
	Color("#fde0c8"), # Tom 0
	Color("#f2c199"), # Tom 1
	Color("#b3b574"), # Tom 2 (Oliva / estilo peculiar)
	Color("#ad8352"), # Tom 3
	Color("#8e5b37"), # Tom 4
	Color("#5c3824"), # Tom 5
]

const PELE_NOMES: Array[String] = [
	"Claro",
	"Dourado",
	"Oliva",
	"Amêndoa",
	"Cacau",
	"Ébano",
]

const TOTAL_RETRATOS: int = 24

const RETRATO_CORES_CABELO: Array[Color] = [
	Color("#452928"), Color("#26262e"), Color("#fb7e24"), Color("#f1568f"), Color("#348eca"), Color("#f3d76a"),
	Color("#3e2427"), Color("#5c3a28"), Color("#fb7e24"), Color("#eb6c97"), Color("#4394bf"), Color("#eccd59"),
	Color("#2e448d"), Color("#4a4a62"), Color("#8c5234"), Color("#a22a43"), Color("#6d449c"), Color("#351b1a"),
	Color("#fd8129"), Color("#704228"), Color("#683728"), Color("#712c31"), Color("#6f2d2f"), Color("#eed86b"),
]

# Identidade do protagonista
var nome_jogador: String = "Juno"
var genero: String = "menino" # "menino" ou "menina"
var tom_pele: int = 1
var retrato_id: int = 0 # 0..23 -> res://assets/portraits/rosto_XX.png

# Camadas de streetwear equipadas por slot
var camadas_equipadas: Dictionary = {
	"cabeca": "bone_gasto",
	"torso": "moletom_egg",
	"calca": "cargo_oliva",
	"calcado": "tenis_vermelho_branco",
	"acessorio": "mochila_adesivos",
}

var inventario_pecas: Array[String] = []

# Afinidades & Rota
var afinidade_rota_a: int = 0
var afinidade_rota_b: int = 0
var afinidade_rota_c: int = 0
var rota_ativa: Rota = Rota.NENHUMA

# Progresso e Mundo
var flags_historia: Dictionary = {}
var reputacao_zona: Dictionary = {
	"rua_bairro": 0,
	"escola": 0,
	"avenida_comercial": 0,
	"pico_grafite": 0,
	"estacao": 0,
}

# Rotina & Economia
var periodo: Periodo = Periodo.MANHA
var dia: int = 1
var capitulo: int = 0 # 0 = Introdução, 1 = Capítulo 1
var dinheiro: int = 0
var energia: int = 100
var energia_max: int = 100


func _ready() -> void:
	_garantir_input_map()
	if inventario_pecas.is_empty():
		inventario_pecas.assign(ClothingDB.PECAS.keys())


func _garantir_input_map() -> void:
	var mapa := {
		"mover_esquerda": [KEY_A, KEY_LEFT],
		"mover_direita": [KEY_D, KEY_RIGHT],
		"mover_cima": [KEY_W, KEY_UP],
		"mover_baixo": [KEY_S, KEY_DOWN],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"correr": [KEY_SHIFT],
	}
	for acao in mapa.keys():
		if not InputMap.has_action(acao):
			InputMap.add_action(acao)
		for keycode in mapa[acao]:
			var ev := InputEventKey.new()
			ev.physical_keycode = keycode
			if not InputMap.action_has_event(acao, ev):
				InputMap.action_add_event(acao, ev)


func resetar_novo_jogo() -> void:
	nome_jogador = "Juno"
	genero = "menino"
	tom_pele = 1
	retrato_id = 0
	camadas_equipadas = {
		"cabeca": "bone_gasto",
		"torso": "moletom_egg",
		"calca": "cargo_oliva",
		"calcado": "tenis_vermelho_branco",
		"acessorio": "mochila_adesivos",
	}
	inventario_pecas.assign(ClothingDB.PECAS.keys())
	afinidade_rota_a = 0
	afinidade_rota_b = 0
	afinidade_rota_c = 0
	rota_ativa = Rota.NENHUMA
	flags_historia.clear()
	reputacao_zona = {
		"rua_bairro": 0,
		"escola": 0,
		"avenida_comercial": 0,
		"pico_grafite": 0,
		"estacao": 0,
	}
	periodo = Periodo.MANHA
	dia = 1
	capitulo = 0
	dinheiro = 0
	energia = 100
	estado_atualizado.emit()
	visual_alterado.emit()


func equipar_peca(slot: String, peca_id: String) -> void:
	if not camadas_equipadas.has(slot):
		return
	if not ClothingDB.peca_existe(peca_id):
		return
	camadas_equipadas[slot] = peca_id
	visual_alterado.emit()
	estado_atualizado.emit()


func obter_caminho_retrato() -> String:
	var idx := clampi(retrato_id, 0, TOTAL_RETRATOS - 1)
	return "res://assets/portraits/rosto_%02d.png" % idx


func obter_caminho_pele() -> String:
	var idx := clampi(tom_pele, 0, PELE_CORES.size() - 1)
	return "res://assets/portraits/pele_%d.png" % idx


func obter_caminho_spritesheet() -> String:
	if genero == "menina":
		return "res://assets/sprites/player_menina.png"
	return "res://assets/sprites/player_menino.png"


func calcular_atributos() -> Dictionary:
	var stats := {
		"estilo": 2,
		"mobilidade": 2,
		"discrecao": 2,
		"sinergia": 1,
		"labia": 2,
	}
	var contagem_cores := {}
	var contagem_tribos := {}

	for slot in camadas_equipadas.keys():
		var peca_id: String = camadas_equipadas[slot]
		var peca: Dictionary = ClothingDB.obter_peca(peca_id)
		if peca.is_empty():
			continue

		var mods: Dictionary = peca.get("stats", {})
		for chave in mods.keys():
			if stats.has(chave):
				stats[chave] += int(mods[chave])

		var cor_tag: String = peca.get("cor_tag", "neutro")
		contagem_cores[cor_tag] = int(contagem_cores.get(cor_tag, 0)) + 1

		var tribo: String = peca.get("tribo", "rua")
		contagem_tribos[tribo] = int(contagem_tribos.get(tribo, 0)) + 1

	var bonus_sinergia := 0
	for cor_tag in contagem_cores.keys():
		var qtd: int = contagem_cores[cor_tag]
		if qtd >= 2:
			bonus_sinergia += (qtd - 1)
	for tribo in contagem_tribos.keys():
		var qtd_tribo: int = contagem_tribos[tribo]
		if qtd_tribo >= 3:
			bonus_sinergia += 2

	stats["sinergia"] += bonus_sinergia
	return stats


func adicionar_afinidade(rota: Rota, pontos: int) -> void:
	match rota:
		Rota.ROTA_A:
			afinidade_rota_a = max(0, afinidade_rota_a + pontos)
			afinidade_alterada.emit(rota, afinidade_rota_a)
		Rota.ROTA_B:
			afinidade_rota_b = max(0, afinidade_rota_b + pontos)
			afinidade_alterada.emit(rota, afinidade_rota_b)
		Rota.ROTA_C:
			afinidade_rota_c = max(0, afinidade_rota_c + pontos)
			afinidade_alterada.emit(rota, afinidade_rota_c)

	_reavaliar_rota_ativa()
	estado_atualizado.emit()


func _reavaliar_rota_ativa() -> void:
	var limiar := 3
	if afinidade_rota_a >= limiar and afinidade_rota_a > afinidade_rota_b and afinidade_rota_a > afinidade_rota_c:
		rota_ativa = Rota.ROTA_A
	elif afinidade_rota_b >= limiar and afinidade_rota_b > afinidade_rota_a and afinidade_rota_b > afinidade_rota_c:
		rota_ativa = Rota.ROTA_B
	elif afinidade_rota_c >= limiar and afinidade_rota_c > afinidade_rota_a and afinidade_rota_c > afinidade_rota_b:
		rota_ativa = Rota.ROTA_C


func definir_flag(chave: String, valor: Variant = true) -> void:
	flags_historia[chave] = valor
	estado_atualizado.emit()


func tem_flag(chave: String) -> bool:
	return bool(flags_historia.get(chave, false))


func alterar_reputacao(zona: String, delta: int) -> void:
	var atual: int = int(reputacao_zona.get(zona, 0))
	reputacao_zona[zona] = clampi(atual + delta, -100, 100)
	estado_atualizado.emit()


func avancar_periodo() -> void:
	match periodo:
		Periodo.MANHA:
			periodo = Periodo.TARDE
		Periodo.TARDE:
			periodo = Periodo.NOITE
		Periodo.NOITE:
			periodo = Periodo.MANHA
			dia += 1
			energia = energia_max
			energia_alterada.emit(energia)
	periodo_alterado.emit(periodo, dia)
	estado_atualizado.emit()


func gastar_energia(custo: int) -> bool:
	if energia < custo:
		return false
	energia = max(0, energia - custo)
	energia_alterada.emit(energia)
	estado_atualizado.emit()
	return true


func alterar_dinheiro(delta: int) -> bool:
	if dinheiro + delta < 0:
		return false
	dinheiro += delta
	dinheiro_alterado.emit(dinheiro)
	estado_atualizado.emit()
	return true


func obter_nome_periodo() -> String:
	match periodo:
		Periodo.MANHA:
			return "MANHÃ"
		Periodo.TARDE:
			return "TARDE"
		Periodo.NOITE:
			return "NOITE"
	return "MANHÃ"


func obter_cor_pele() -> Color:
	var idx: int = clampi(tom_pele, 0, PELE_CORES.size() - 1)
	return PELE_CORES[idx]


func obter_cor_cabelo() -> Color:
	var idx: int = clampi(retrato_id, 0, RETRATO_CORES_CABELO.size() - 1)
	return RETRATO_CORES_CABELO[idx]


func obter_pronomes() -> Dictionary:
	if genero == "menina":
		return {
			"artigo": "a",
			"artigo_cap": "A",
			"pronome": "ela",
			"garoto": "garota",
			"aluno": "aluna",
			"parceiro": "parceira",
			"pronto": "pronta",
			"cansado": "cansada",
		}
	return {
		"artigo": "o",
		"artigo_cap": "O",
		"pronome": "ele",
		"garoto": "garoto",
		"aluno": "aluno",
		"parceiro": "parceiro",
		"pronto": "pronto",
		"cansado": "cansado",
	}


func formatar_texto(texto: String) -> String:
	var p := obter_pronomes()
	var resultado := texto.replace("{nome}", nome_jogador)
	for chave in p.keys():
		resultado = resultado.replace("{" + chave + "}", p[chave])
	return resultado
