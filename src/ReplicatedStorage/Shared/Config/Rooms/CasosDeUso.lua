-- Conteúdo da trilha de Diagrama de Casos de Uso (RF03, RF04). Exemplo: loja virtual (Cap. 2).
return {
	id = "CasosDeUso",
	nome = "Diagrama de Casos de Uso",
	trilha = {
		checkpoints = {
			{ id = "CU1", titulo = "O que é o diagrama de casos de uso", paginas = {
				"Mostra o que o sistema oferece do ponto de vista de quem o usa. Não mostra como ele funciona por dentro: só quem usa (atores) e para quê (casos de uso).",
				"Esta trilha é a loja virtual vista pelo Cliente e pelo Administrador. O retângulo no chão é a fronteira do sistema.",
			} },
			{ id = "CU2", titulo = "Ator", paginas = {
				"Ator é um papel externo que interage com o sistema: uma pessoa, outro sistema ou um dispositivo. É desenhado como um boneco, fora da fronteira.",
				"Um ator é um papel, não uma pessoa específica: a mesma pessoa pode ser Cliente em um momento e Administrador em outro.",
			} },
			{ id = "CU3", titulo = "Fronteira e caso de uso", paginas = {
				"A fronteira (retângulo) delimita o sistema. Dentro dela ficam os casos de uso, desenhados como elipses.",
				"Cada caso de uso é um objetivo do ator, escrito com verbo no infinitivo: Pesquisar produto, Finalizar compra.",
			} },
			{ id = "CU4", titulo = "Associação", paginas = {
				"A linha contínua entre ator e caso de uso indica que o ator participa daquele caso de uso. O Cliente se associa a Pesquisar produto, Visualizar produto, Adicionar ao carrinho e Finalizar compra.",
			} },
			{ id = "CU5", titulo = "Inclusão: include", paginas = {
				"Inclusão: o caso de uso base sempre executa o incluído. Finalizar compra inclui Efetuar pagamento: não existe compra finalizada sem pagamento.",
				"Notação: seta tracejada saindo do caso base e apontando para o incluído, com o rótulo include entre sinais de « ».",
			} },
			{ id = "CU6", titulo = "Extensão: extend", paginas = {
				"Extensão: comportamento opcional, que só acontece sob uma condição. Aplicar cupom de desconto estende Finalizar compra apenas quando o cliente tem um cupom válido.",
				"Notação: seta tracejada saindo do caso que estende e apontando para o caso base, com o rótulo extend. A seta vai no sentido oposto ao do include.",
			} },
			{ id = "CU7", titulo = "Administrador e generalização", paginas = {
				"O Administrador é outro ator, associado a Gerenciar produtos: cadastrar, alterar ou remover itens do catálogo.",
				"Generalização: um ator ou caso de uso específico herda do geral, com triângulo vazio apontando para o geral. Exemplo: Cliente Premium é um tipo de Cliente e herda todas as suas associações.",
			} },
			{ id = "CU_ERRO", tipo = "erro", titulo = "Erro comum: include e extend trocados", paginas = {
				"ERRO: ligar Aplicar cupom de desconto com include saindo de Finalizar compra, como se toda compra usasse cupom.",
				"CORREÇÃO: o cupom é opcional, então é extend, com a seta saindo de Aplicar cupom e apontando para Finalizar compra. Use include só para o que sempre acontece.",
			} },
		},
	},
}
