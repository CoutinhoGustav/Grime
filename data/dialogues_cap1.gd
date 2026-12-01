class_name DialoguesCap1
## Banco de dados narrativo do Prólogo (Introdução) e Capítulo 1 de Grime.
## Mantém todas as ramificações em dados/condições sem duplicar mapas.

static func get_intro_despertar() -> Array:
	return [
		{
			"falante": "",
			"texto": "[i]Tss-tss-tss... clack-clack-clack... TSSSSSH.[/i]",
		},
		{
			"falante": "",
			"texto": "Em algum lugar abaixo da sua janela, alguém está brigando com o concreto armado usando uma lata de spray semi-entupida.",
		},
		{
			"falante": "",
			"texto": "Logo depois vem a sinfonia oficial das 06:42 da manhã: o freio pneumático do ônibus 407, uma moto sem escapamento e o alarme do seu celular — que não toca música, só vibra contra o copo de vidro na mesa.",
		},
		{
			"falante": "PENSAMENTO",
			"cor": Color("#9fd8cb"),
			"texto": "Cinco minutos extras de sono. Ou o portão da escola fecha na sua cara e você passa a primeira aula ouvindo sermão no corredor.",
		},
		{
			"falante": "",
			"texto": "O colchão range como uma porta de filme de terror barato. Você levanta antes que o dia decida passar por cima.",
		},
	]


static func get_intro_espelho() -> Array:
	return [
		{
			"falante": "",
			"texto": "No canto do guarda-roupa, um espelho retangular com um trincado diagonal no canto superior esquerdo — lembrança de uma bola de futebol mal calculada em 2023.",
		},
		{
			"falante": "",
			"texto": "Tem uma pilha de roupas no encosto da cadeira: peças de brechó, um corta-vento achado no fundo do baú e seu tênis de todo dia.",
		},
		{
			"falante": "PENSAMENTO",
			"cor": Color("#9fd8cb"),
			"texto": "Ok. Quem exatamente vai encarar a rua hoje?",
		},
	]


static func get_saida_de_casa() -> Array:
	return [
		{
			"falante": "",
			"texto": "De pé diante da porta da sala. Sua mochila pesa o suficiente pra lembrar que existe prova de matemática esta semana, mas leve o bastante pra caber um corre de tarde.",
		},
		{
			"falante": "",
			"texto": "Preso na geladeira por um ímã de gás de cozinha em formato de botijão, há um bilhete escrito na pressa com caneta azul falhando:",
		},
		{
			"falante": "BILHETE DA TIA MARA",
			"cor": Color("#f6bd60"),
			"texto": "\"{nome}, saí mais cedo pro turno do hospital. Tem R$ 45 no pote do café pro seu lanche e passagem da semana — NÃO gasta tudo em adesivo e salgado na praça.\"",
		},
		{
			"falante": "BILHETE DA TIA MARA",
			"cor": Color("#f6bd60"),
			"texto": "\"PS: O síndico disse que passaram o rolo num muro lá da esquina. Se tiver fila na padaria, vai direto pra escola. Te amo, juízo.\"",
		},
		{
			"falante": "",
			"texto": "Você dobra os R$ 45 contados no bolso — cheirando vagamente a café moído — e gira a maçaneta.",
		},
		{
			"falante": "PENSAMENTO",
			"cor": Color("#9fd8cb"),
			"texto": "R$ 45 no bolso, um bairro inteiro tentando não virar condomínio e uma aula de história às sete. Bora.",
		},
	]


static func get_cap1_chegada_rua() -> Array:
	return [
		{
			"falante": "",
			"texto": "[b]CAPÍTULO 1 — Tinta Fresca, Boleto Velho[/b]",
		},
		{
			"falante": "",
			"texto": "O ar da manhã tem gosto de pão francês queimado e asfalto molhado de mangueira.",
		},
		{
			"falante": "",
			"texto": "Mas a esquina antes da escola está estranhamente silenciosa. O muro antigo — aquele com o dragão verde desbotado que todo mundo usava de ponto de encontro — sumiu.",
		},
		{
			"falante": "",
			"texto": "No lugar dele: três metros de tapume bege-hospitalar e uma placa brilhante onde se lê [b]CONSTRUTORA HORIZONTE — BREVE: STUDIO VILA NOVA (24m²)[/b].",
		},
	]


static func get_npc_gancho_muro() -> Array:
	return [
		{
			"falante": "DONA MARTA (QUITANDA)",
			"cor": Color("#f4a261"),
			"texto": "Acredita nisso, {nome}? Dormi com o bairro tendo cor, acordei dentro de uma caixa de papelão bege.",
		},
		{
			"falante": "FISCAL DO TAPUME",
			"cor": Color("#b8c0cc"),
			"texto": "Ordem municipal, minha senhora. Revitalização urbana. Tira essa bagunça visual, valoriza o metro quadrado.",
		},
		{
			"falante": "DONA MARTA (QUITANDA)",
			"cor": Color("#f4a261"),
			"texto": "Valoriza pra quem, moço? Meu aluguel já subiu trezentos reais só com esse cartaz aí!",
		},
		{
			"falante": "PENSAMENTO",
			"cor": Color("#9fd8cb"),
			"texto": "Três pessoas que você conhece de vista estão paradas por perto olhando o mesmo desastre. Dá pra falar com elas antes do sinal bater.",
		},
	]


static func get_dialogo_kira_cap1() -> Array:
	var stats := GameState.calcular_atributos()
	var linhas: Array = []

	if not GameState.tem_flag("kira_conhecida_cap1"):
		linhas.append({
			"falante": "KIRA",
			"cor": Color("#ff5964"),
			"texto": "Bege corporativo. É a cor oficial de quando alguém quer fingir que ninguém mora aqui.",
		})
		if int(stats.get("estilo", 0)) >= 5 or int(stats.get("discrecao", 0)) >= 5:
			linhas.append({
				"falante": "KIRA",
				"cor": Color("#ff5964"),
				"texto": "Hmm... pelo menos você não saiu de casa parecendo um manequim de shopping, {nome}. Curti a composição.",
			})
		else:
			linhas.append({
				"falante": "KIRA",
				"cor": Color("#ff5964"),
				"texto": "E aí, {nome}. Sobrevivendo ao visual padrão de terça-feira?",
			})

		linhas.append({
			"falante": "KIRA",
			"cor": Color("#ff5964"),
			"texto": "Tô fechando a edição nova do zine. Se esse tapume continuar limpo até a noite, eu mesma perco o respeito pelo bairro. Vai fazer alguma coisa ou só ir pra aula?",
			"opcoes": [
				{
					"id": "kira_atitude",
					"texto": "\"Esse bege tá pedindo um trampo bem grande por cima.\"",
					"rota": GameState.Rota.ROTA_A,
					"afinidade": 2,
					"flag": "kira_conhecida_cap1",
					"reputacao_zona": "pico_grafite",
					"reputacao_valor": 2,
					"resposta": [
						{
							"falante": "KIRA",
							"cor": Color("#ff5964"),
							"texto": "Gostei da resposta curta. Cola no Pico de Grafite de tarde ou na Estação mais pra noite. Leva algo discreto — e não me dedura pro inspetor.",
						}
					],
				},
				{
					"id": "kira_cautela",
					"texto": "\"Só toma cuidado, tem fiscal olhando a esquina.\"",
					"rota": GameState.Rota.ROTA_A,
					"afinidade": 1,
					"flag": "kira_conhecida_cap1",
					"resposta": [
						{
							"falante": "KIRA",
							"cor": Color("#ff5964"),
							"texto": "Valeu pelo toque, {parceiro}. Se quiser entender o rolê antes de pintar, passa no Pico de Grafite mais tarde.",
						}
					],
				},
			],
		})
	else:
		linhas.append({
			"falante": "KIRA",
			"cor": Color("#ff5964"),
			"texto": "Não esquece: Pico de Grafite de tarde, Estação de noite. Se o mundo ficar bege, a gente responde em camada.",
		})

	return linhas


static func get_dialogo_teo_cap1() -> Array:
	var stats := GameState.calcular_atributos()
	var linhas: Array = []

	if not GameState.tem_flag("teo_conhecido_cap1"):
		linhas.append({
			"falante": "TÉO",
			"cor": Color("#70d6ff"),
			"texto": "Ei, {nome}! Tava testando um sample de chuva no ônibus agora mesmo — e aí dei de cara com esse paredão sem alma.",
		})
		if int(stats.get("sinergia", 0)) >= 3:
			linhas.append({
				"falante": "TÉO",
				"cor": Color("#70d6ff"),
				"texto": "Caramba, você combinou as cores hoje, hein! Essa paleta tá com cara de capa de mixtape.",
			})

		linhas.append({
			"falante": "TÉO",
			"cor": Color("#70d6ff"),
			"texto": "Eu desenhei uns adesivos no caderno ontem pra colar no muro antigo... agora já era. Quer ir andando junto pra escola? Tô tentando montar uma marca autoral com uns trampos nossos.",
			"opcoes": [
				{
					"id": "teo_coletivo",
					"texto": "\"Bora. A gente cria algo nosso antes que apaguem o resto.\"",
					"rota": GameState.Rota.ROTA_B,
					"afinidade": 2,
					"flag": "teo_conhecido_cap1",
					"reputacao_zona": "escola",
					"reputacao_valor": 2,
					"resposta": [
						{
							"falante": "TÉO",
							"cor": Color("#70d6ff"),
							"texto": "É isso! Me encontra na Escola ou na Praça do Bairro depois do almoço. Quero te mostrar uns rascunhos de estampa!",
						}
					],
				},
				{
					"id": "teo_escola",
					"texto": "\"Só se você me emprestar a cola de matemática no recreio.\"",
					"rota": GameState.Rota.ROTA_B,
					"afinidade": 1,
					"flag": "teo_conhecido_cap1",
					"resposta": [
						{
							"falante": "TÉO",
							"cor": Color("#70d6ff"),
							"texto": "Fechado! A minha cola tem desenhos de tênis no verso, mas funciona. Te vejo na Escola!",
						}
					],
				},
			],
		})
	else:
		linhas.append({
			"falante": "TÉO",
			"cor": Color("#70d6ff"),
			"texto": "O sinal já vai tocar! Depois da aula eu fico na Praça do Bairro testando beats e ideias de estampa.",
		})

	return linhas


static func get_dialogo_luana_cap1() -> Array:
	var stats := GameState.calcular_atributos()
	var linhas: Array = []

	if not GameState.tem_flag("luana_conhecida_cap1"):
		linhas.append({
			"falante": "LUANA",
			"cor": Color("#ffd166"),
			"texto": "Bom dia, {nome}! Cuidado com o fiscal ali, o ego dele ocupa metade da calçada.",
		})
		if int(stats.get("mobilidade", 0)) >= 5 or int(stats.get("labia", 0)) >= 4:
			linhas.append({
				"falante": "LUANA",
				"cor": Color("#ffd166"),
				"texto": "Você tá com cara de quem aguenta um corre rápido hoje. Tô precisando de gente ágil e firmeza.",
			})

		linhas.append({
			"falante": "LUANA",
			"cor": Color("#ffd166"),
			"texto": "O pessoal da Avenida Comercial tá surtando com essa construtora pressionando pra comprar os pontos. De tarde preciso entregar encomenda e juntar os lojistas. Se precisar de grana, cola comigo.",
			"opcoes": [
				{
					"id": "luana_corre",
					"texto": "\"Tô dentro. Me chama na Avenida de tarde que eu ajudo no corre.\"",
					"rota": GameState.Rota.ROTA_C,
					"afinidade": 2,
					"flag": "luana_conhecida_cap1",
					"reputacao_zona": "avenida_comercial",
					"reputacao_valor": 2,
					"resposta": [
						{
							"falante": "LUANA",
							"cor": Color("#ffd166"),
							"texto": "Assim que se fala! Paga certinho, sobra troco pro rolê e a gente ainda segura as pontas com os comerciantes.",
						}
					],
				},
				{
					"id": "luana_depois",
					"texto": "\"Primeiro vou sobreviver à escola, depois vejo o trabalho.\"",
					"rota": GameState.Rota.ROTA_C,
					"afinidade": 1,
					"flag": "luana_conhecida_cap1",
					"resposta": [
						{
							"falante": "LUANA",
							"cor": Color("#ffd166"),
							"texto": "Justo, {aluno} exemplar. Se mudar de ideia, passo a tarde e a noite ali na Avenida Comercial.",
						}
					],
				},
			],
		})
	else:
		linhas.append({
			"falante": "LUANA",
			"cor": Color("#ffd166"),
			"texto": "Avenida Comercial, período da Tarde ou Noite. Entrega no prazo = grana no bolso e respeito na rua.",
		})

	return linhas
