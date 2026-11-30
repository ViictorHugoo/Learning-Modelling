-- Conteúdo da trilha de Diagrama de Classes (RF03, RF04). Exemplo: loja virtual (Cap. 2).
return {
	id = "Classes",
	nome = "Diagrama de Classes",
	trilha = {
		checkpoints = {
			{ id = "CL1", titulo = "O que é o diagrama de classes", paginas = {
				"O diagrama de classes mostra a estrutura estática de um sistema: as classes, o que cada uma guarda (atributos), o que cada uma faz (operações) e como elas se relacionam.",
				"Nesta trilha você caminha por um diagrama de uma loja virtual. Cada bloco é uma classe; as linhas no chão são os relacionamentos. Siga os painéis na ordem.",
			} },
			{ id = "CL2", titulo = "Classe: nome, atributos e operações", paginas = {
				"Uma classe tem três compartimentos: o nome no topo, os atributos no meio e as operações embaixo. Veja o bloco Cliente: atributos nome e email; operações cadastrar() e comprar().",
				"Visibilidade antes de cada membro: + público (qualquer classe acessa), - privado (só a própria classe), # protegido (a classe e suas subclasses), ~ pacote (classes do mesmo pacote).",
			} },
			{ id = "CL3", titulo = "Associação e multiplicidade", paginas = {
				"A associação é uma linha contínua entre duas classes. Ela pode ter um nome, como compra, e indica que objetos de uma classe se relacionam com objetos da outra.",
				"A multiplicidade fica na ponta da linha e diz quantos objetos participam: 1 (exatamente um), 0..1 (zero ou um), * ou 0..* (zero ou muitos), 1..* (um ou muitos).",
				"Leia no chão: um Cliente compra 0..* Produtos, e um Produto é comprado por 0..1 Cliente (modelo simplificado). Um Cliente faz 0..* Pedidos, e cada Pedido é de 1 Cliente.",
			} },
			{ id = "CL4", titulo = "Composição e agregação", paginas = {
				"Composição (losango preenchido) é uma relação todo-parte forte: a parte não existe sem o todo. Um Pedido é composto por ItensPedido; se o pedido for removido, seus itens também são.",
				"Agregação (losango vazio) é uma relação todo-parte fraca: a parte existe sozinha. Um Carrinho agrega Produtos, mas os produtos continuam no catálogo sem o carrinho. O losango fica sempre do lado do todo.",
			} },
			{ id = "CL5", titulo = "Generalização (herança)", paginas = {
				"A generalização liga uma classe específica a uma mais geral, com um triângulo vazio apontando para a geral. PagamentoCartao e PagamentoPix são tipos de Pagamento e herdam seus atributos e operações.",
				"Outros relacionamentos: dependência (linha tracejada com seta aberta), quando uma classe usa outra de forma temporária; realização (linha tracejada com triângulo vazio), quando uma classe implementa uma interface.",
			} },
			{ id = "CL_ERRO", tipo = "erro", titulo = "Erro comum: losango do lado errado", paginas = {
				"ERRO: desenhar o losango da composição junto de ItemPedido, como se o item fosse o todo e o pedido fosse a parte.",
				"CORREÇÃO: o losango fica do lado do todo, junto de Pedido. Pergunte-se: quem contém quem? O pedido contém os itens, então o losango vai no Pedido.",
			} },
		},
	},
}
