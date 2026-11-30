-- Conteúdo da trilha de Diagrama de Atividades (RF03, RF04). Exemplo: fluxo de compra (Cap. 2).
return {
	id = "Atividades",
	nome = "Diagrama de Atividades",
	trilha = {
		checkpoints = {
			{ id = "AT1", titulo = "O que é o diagrama de atividades", paginas = {
				"Representa um fluxo de trabalho: as ações, a ordem entre elas, as decisões e os caminhos paralelos. Aqui o fluxo é a compra na loja virtual.",
				"Siga o caminho no chão: você está andando pelo próprio fluxo, do início ao fim.",
			} },
			{ id = "AT2", titulo = "Nó inicial e ações", paginas = {
				"O nó inicial (círculo preenchido) marca onde o fluxo começa. Cada ação é um retângulo de cantos arredondados com um verbo: Pesquisar produto, Selecionar produto.",
				"As setas, chamadas fluxos de controle, ligam as ações na ordem em que elas acontecem.",
			} },
			{ id = "AT3", titulo = "Decisão e junção", paginas = {
				"O losango de decisão divide o fluxo em caminhos com guardas entre colchetes: [continuar comprando] volta para a pesquisa; [finalizar] segue para a autenticação.",
				"Quando caminhos alternativos se reencontram, usa-se um losango de junção (merge). Veja os losangos antes de Pesquisar produto e de Informar entrega e pagamento: cada um recebe dois caminhos, mas só um deles é percorrido de cada vez.",
			} },
			{ id = "AT4", titulo = "Pagamento aprovado ou recusado", paginas = {
				"Segunda decisão: [recusado] informa a falha e volta para a escolha da forma de pagamento; [aprovado] segue para gerar o pedido.",
			} },
			{ id = "AT5", titulo = "Fork e join (paralelismo)", paginas = {
				"A barra de bifurcação (fork) divide o fluxo em caminhos que acontecem ao mesmo tempo: enviar a confirmação e atualizar o estoque.",
				"A barra de união (join) espera todos os caminhos paralelos terminarem antes de seguir. Diferente da decisão, aqui todos os caminhos acontecem.",
			} },
			{ id = "AT6", titulo = "Nó final e raias", paginas = {
				"O nó final (círculo preenchido dentro de um anel) encerra o fluxo.",
				"Raias (partições) dividem o diagrama em faixas por responsável, por exemplo Cliente e Sistema, mostrando quem executa cada ação. Esta trilha não usa raias, para o caminho ficar mais fácil de seguir.",
			} },
			{ id = "AT_ERRO", tipo = "erro", titulo = "Erro comum: decisão no lugar de fork", paginas = {
				"ERRO: usar um losango de decisão para enviar a confirmação e atualizar o estoque, como se só uma das duas ações acontecesse.",
				"CORREÇÃO: as duas ações acontecem sempre e em paralelo, então o certo é uma barra de fork, seguida de uma barra de join antes do nó final.",
			} },
		},
	},
}
