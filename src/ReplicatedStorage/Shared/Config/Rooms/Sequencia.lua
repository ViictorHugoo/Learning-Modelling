-- Conteúdo da trilha de Diagrama de Sequência (RF03, RF04). Exemplo: finalização de compra (Cap. 2).
return {
	id = "Sequencia",
	nome = "Diagrama de Sequência",
	trilha = {
		checkpoints = {
			{ id = "SQ1", titulo = "O que é o diagrama de sequência", paginas = {
				"Mostra como objetos trocam mensagens ao longo do tempo para realizar um cenário. Aqui o cenário é finalizar uma compra na loja virtual.",
				"No papel, o diagrama é lido de cima para baixo. Nesta trilha, o tempo corre na direção em que você anda: cada passo adiante é um momento depois.",
			} },
			{ id = "SQ2", titulo = "Participantes e linhas de vida", paginas = {
				"Cada participante (Cliente, InterfaceWeb, ControladorPedido, ServicoPagamento, BancoDados) tem uma caixa no início e uma linha de vida tracejada que segue no tempo.",
				"A ativação, uma faixa mais larga sobre a linha de vida, mostra o período em que o participante está executando alguma coisa. Veja as ativações da InterfaceWeb, do ControladorPedido, do ServicoPagamento e do BancoDados.",
			} },
			{ id = "SQ3", titulo = "Mensagens síncronas e assíncronas", paginas = {
				"Mensagem síncrona: seta contínua com ponta cheia; quem envia espera a resposta. Exemplo: a InterfaceWeb chama finalizarPedido() no ControladorPedido.",
				"Mensagem assíncrona: linha contínua com ponta aberta; quem envia não espera a resposta e continua o que estava fazendo. Não confunda com o retorno, que é tracejado.",
			} },
			{ id = "SQ4", titulo = "Mensagem de retorno", paginas = {
				"O retorno é uma seta tracejada que volta ao chamador com o resultado. O ServicoPagamento devolve o resultado do pagamento ao ControladorPedido.",
			} },
			{ id = "SQ5", titulo = "Fragmento alt (e opt, loop)", paginas = {
				"Um fragmento combinado é um retângulo que agrupa mensagens. O alt tem caminhos alternativos com condições (guardas) entre colchetes: [aprovado] e [recusado].",
				"Só um dos caminhos acontece. Aprovado: registrar o pedido e exibir a confirmação. Recusado: exibir a falha, sem registrar o pedido.",
				"Outros fragmentos: opt (acontece só se a condição for verdadeira) e loop (repete enquanto a condição valer).",
			} },
			{ id = "SQ_ERRO", tipo = "erro", titulo = "Erro comum: mensagem fora de ordem", paginas = {
				"ERRO: desenhar registrarPedido() antes de processarPagamento(), como se o pedido fosse registrado antes de o pagamento ser aprovado.",
				"CORREÇÃO: a posição no eixo vertical é o tempo. Primeiro o pagamento é processado e o resultado volta; só então, dentro de [aprovado], o pedido é registrado.",
			} },
		},
	},
}
