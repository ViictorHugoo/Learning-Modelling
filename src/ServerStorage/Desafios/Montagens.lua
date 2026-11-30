-- Montagens dos desafios (D07/D08, P-23, RNF04). Fica em ServerStorage: o gabarito (solucao) nunca vai ao cliente.
-- Quadro em coordenadas (u, v) em studs: u da esquerda para a direita e v de cima para baixo, para quem olha o quadro.
--   caixas: elementos fixos do esqueleto (u, v = canto superior esquerdo; tipo = "classe" (padrão), "caso",
--   "simples" ou "moldura"); linhas: ligações fixas (horizontais ou verticais); rotulos: textos fixos (u, v = centro).
--   encaixes: lugares vazios (?) que o jogador preenche com uma peça (u, v = centro); solucao = id da peça certa.
--   pecas: ficam na mesa; incluem peças que não servem (distratores).
-- Conteúdo tirado das trilhas da biblioteca (loja virtual), sem conceito novo.

return {
	Classes = {
		instrucao = "Escolha uma peça na mesa e toque em um ? do quadro. Depois, toque em CONFERIR.",
		caixas = {
			{ texto = "Cliente", u = 1, v = 2, w = 7, h = 4 },
			{ texto = "Pedido", u = 14, v = 2, w = 7, h = 4 },
			{ texto = "ItemPedido", u = 27, v = 2, w = 8, h = 4 },
			{ texto = "Pagamento", u = 14, v = 9, w = 7, h = 4 },
			{ texto = "PagamentoPix", u = 27, v = 9, w = 8, h = 4 },
		},
		linhas = {
			{ u1 = 8, v1 = 4, u2 = 14, v2 = 4 },
			{ u1 = 21, v1 = 4, u2 = 27, v2 = 4 },
			{ u1 = 21, v1 = 11, u2 = 27, v2 = 11 },
		},
		rotulos = {
			{ texto = "1", u = 9, v = 5.3, w = 1.4, h = 1.2 },
		},
		encaixes = {
			E1 = { u = 11, v = 2.9, w = 5.2, h = 1.3, solucao = "Associacao",
				dica = "Cliente e Pedido: um cliente faz pedidos, mas um não é parte do outro." },
			E2 = { u = 12.5, v = 5.3, w = 2.6, h = 1.2, solucao = "ZeroMuitos",
				dica = "Quantos pedidos um cliente pode ter? Nenhum ou muitos." },
			E3 = { u = 24, v = 2.9, w = 5.2, h = 1.3, solucao = "Composicao",
				dica = "Pedido e ItemPedido: o item não existe sem o pedido." },
			E4 = { u = 24, v = 9.9, w = 5.2, h = 1.3, solucao = "Generalizacao",
				dica = "PagamentoPix é um tipo de Pagamento." },
		},
		pecas = {
			{ id = "Associacao", texto = "Associação" },
			{ id = "Composicao", texto = "Composição" },
			{ id = "Agregacao", texto = "Agregação" },
			{ id = "Generalizacao", texto = "Generalização" },
			{ id = "ZeroMuitos", texto = "0..*" },
			{ id = "UmMuitos", texto = "1..*" },
			{ id = "Um", texto = "1" },
		},
	},
	CasosDeUso = {
		instrucao = "Complete o diagrama da loja: quem usa o sistema e como os casos de uso se ligam.",
		caixas = {
			{ tipo = "moldura", texto = "Loja Web", u = 9.5, v = 2, w = 26, h = 11.6 },
			{ tipo = "caso", texto = "Finalizar compra", u = 12, v = 3.6, w = 8, h = 3 },
			{ tipo = "caso", texto = "Efetuar pagamento", u = 26.5, v = 3.6, w = 8, h = 3 },
			{ tipo = "caso", texto = "Aplicar cupom", u = 26.5, v = 9.5, w = 8, h = 3 },
		},
		linhas = {
			{ u1 = 6.7, v1 = 5.1, u2 = 12, v2 = 5.1 },
			{ u1 = 20, v1 = 5.1, u2 = 26.5, v2 = 5.1 },
			{ u1 = 16, v1 = 6.6, u2 = 16, v2 = 11 },
			{ u1 = 16, v1 = 11, u2 = 26.5, v2 = 11 },
		},
		rotulos = {
			{ texto = "(ator)", u = 4, v = 6.6, w = 3.4, h = 1 },
		},
		encaixes = {
			E1 = { u = 4, v = 5.1, w = 5.4, h = 1.4, solucao = "Cliente",
				dica = "O ator fica fora da fronteira e é quem usa o sistema: um papel, como Cliente." },
			E2 = { u = 23.25, v = 4, w = 6, h = 1.3, solucao = "IncludeDir",
				dica = "Toda compra finalizada passa pelo pagamento: include, saindo de Finalizar compra." },
			E3 = { u = 21.25, v = 9.9, w = 6, h = 1.3, solucao = "ExtendEsq",
				dica = "O cupom é opcional: extend, com a seta saindo de Aplicar cupom para Finalizar compra." },
		},
		pecas = {
			{ id = "Cliente", texto = "Cliente" },
			{ id = "LojaWeb", texto = "Loja Web" },
			{ id = "IncludeDir", texto = "«include» -->" },
			{ id = "IncludeEsq", texto = "<-- «include»" },
			{ id = "ExtendDir", texto = "«extend» -->" },
			{ id = "ExtendEsq", texto = "<-- «extend»" },
		},
	},
	Sequencia = {
		instrucao = "Complete a finalização da compra: as mensagens em ordem, de cima para baixo, e a guarda do alt.",
		caixas = {
			{ tipo = "simples", texto = "ControladorPedido", u = 2.5, v = 1.8, w = 9, h = 2 },
			{ tipo = "simples", texto = "ServicoPagamento", u = 13.5, v = 1.8, w = 9, h = 2 },
			{ tipo = "simples", texto = "BancoDados", u = 25.5, v = 1.8, w = 9, h = 2 },
			{ tipo = "moldura", texto = "alt", u = 4.5, v = 8.6, w = 29, h = 4.4 },
		},
		linhas = {
			{ u1 = 7, v1 = 3.8, u2 = 7, v2 = 13.6 },
			{ u1 = 18, v1 = 3.8, u2 = 18, v2 = 13.6 },
			{ u1 = 30, v1 = 3.8, u2 = 30, v2 = 13.6 },
			{ u1 = 7, v1 = 5.6, u2 = 18, v2 = 5.6 },
			{ u1 = 7, v1 = 7.6, u2 = 18, v2 = 7.6 },
			{ u1 = 7, v1 = 11.8, u2 = 30, v2 = 11.8 },
		},
		rotulos = {
			{ texto = ">", u = 17.5, v = 5.6, w = 1, h = 1 },
			{ texto = "<", u = 7.5, v = 7.6, w = 1, h = 1 },
			{ texto = ">", u = 29.5, v = 11.8, w = 1, h = 1 },
		},
		encaixes = {
			E1 = { u = 12.5, v = 4.8, w = 9.5, h = 1.2, solucao = "Processar",
				dica = "Primeiro o pagamento é processado: o controlador chama o ServicoPagamento." },
			E2 = { u = 12.5, v = 6.8, w = 9.5, h = 1.2, solucao = "Resultado",
				dica = "Depois da chamada vem o retorno: o ServicoPagamento devolve o resultado." },
			E3 = { u = 9.8, v = 10, w = 4.6, h = 1.1, solucao = "Aprovado",
				dica = "O pedido só é registrado se o pagamento for aprovado." },
			E4 = { u = 21, v = 11, w = 9.5, h = 1.2, solucao = "Registrar",
				dica = "Por último, com o pagamento aprovado, o pedido é registrado no BancoDados." },
		},
		pecas = {
			{ id = "Processar", texto = "processarPagamento()" },
			{ id = "Resultado", texto = "resultado" },
			{ id = "Registrar", texto = "registrarPedido()" },
			{ id = "Finalizar", texto = "finalizarPedido()" },
			{ id = "Aprovado", texto = "[aprovado]" },
			{ id = "Recusado", texto = "[recusado]" },
		},
	},
	Atividades = {
		instrucao = "Complete o fluxo da compra: a decisão, o paralelismo e o fim.",
		caixas = {
			{ tipo = "caso", texto = "Adicionar ao carrinho", u = 2.2, v = 6, w = 5.6, h = 3 },
			{ tipo = "caso", texto = "Gerar pedido", u = 12, v = 6, w = 5.4, h = 3 },
			{ tipo = "caso", texto = "Enviar confirmação", u = 21.5, v = 2.3, w = 6, h = 3 },
			{ tipo = "caso", texto = "Atualizar estoque", u = 21.5, v = 9.7, w = 6, h = 3 },
		},
		linhas = {
			{ u1 = 1.6, v1 = 7.5, u2 = 2.2, v2 = 7.5 },
			{ u1 = 7.8, v1 = 7.5, u2 = 8.1, v2 = 7.5 },
			{ u1 = 11.1, v1 = 7.5, u2 = 12, v2 = 7.5 },
			{ u1 = 17.4, v1 = 7.5, u2 = 18.1, v2 = 7.5 },
			{ u1 = 20.7, v1 = 3.8, u2 = 20.7, v2 = 11.2 },
			{ u1 = 20.7, v1 = 3.8, u2 = 21.5, v2 = 3.8 },
			{ u1 = 20.7, v1 = 11.2, u2 = 21.5, v2 = 11.2 },
			{ u1 = 27.5, v1 = 3.8, u2 = 28.3, v2 = 3.8 },
			{ u1 = 27.5, v1 = 11.2, u2 = 28.3, v2 = 11.2 },
			{ u1 = 28.3, v1 = 3.8, u2 = 28.3, v2 = 11.2 },
			{ u1 = 30.9, v1 = 7.5, u2 = 31.7, v2 = 7.5 },
			{ u1 = 9.6, v1 = 8.2, u2 = 9.6, v2 = 10.6 },
		},
		rotulos = {
			{ texto = "Início", u = 1.1, v = 6.4, w = 2.2, h = 0.9 },
			{ texto = "[finalizar]", u = 10.4, v = 6, w = 2.6, h = 0.9 },
			{ texto = "[continuar comprando]", u = 9.6, v = 11.3, w = 6, h = 0.9 },
		},
		encaixes = {
			E1 = { u = 9.6, v = 7.5, w = 3, h = 1.4, solucao = "Decisao",
				dica = "Depois de adicionar ao carrinho, o cliente escolhe um caminho: é uma decisão." },
			E2 = { u = 19.4, v = 7.5, w = 2.6, h = 1.4, solucao = "Fork",
				dica = "Enviar a confirmação e atualizar o estoque acontecem ao mesmo tempo: o fluxo se divide num fork." },
			E3 = { u = 29.6, v = 7.5, w = 2.6, h = 1.4, solucao = "Join",
				dica = "Antes de terminar, o fluxo espera os dois caminhos paralelos: join." },
			E4 = { u = 33.5, v = 7.5, w = 3.6, h = 1.4, solucao = "Final",
				dica = "O fluxo termina no nó final: círculo cheio dentro de um anel." },
		},
		pecas = {
			{ id = "Decisao", texto = "Decisão (losango)" },
			{ id = "Juncao", texto = "Junção (losango)" },
			{ id = "Fork", texto = "Fork (barra)" },
			{ id = "Join", texto = "Join (barra)" },
			{ id = "Inicial", texto = "Nó inicial" },
			{ id = "Final", texto = "Nó final" },
		},
	},
}
