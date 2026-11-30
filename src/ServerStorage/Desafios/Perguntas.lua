-- Banco de perguntas dos desafios (D02, P-38, RNF04). Fica em ServerStorage: o cliente nunca recebe este módulo.
-- O QuizService envia ao cliente só o enunciado e os textos das portas, já embaralhados por jogador.
-- Em cada pergunta, a resposta 1 é a certa; as demais trazem a explicação mostrada ao errar.
-- desenho = true: resposta em desenho na porta (D06); até lá, a porta mostra a descrição em texto.

return {
	Classes = {
		{
			id = "CL-1",
			enunciado = "Na classe Cliente aparece \"- nome: String\". O que o sinal \"-\" indica?",
			respostas = {
				{ texto = "Atributo privado" },
				{ texto = "Atributo público", explicacao = "O público é marcado com +. O - quer dizer privado: só a própria classe acessa. Reveja o Ponto 2." },
				{ texto = "Uma operação", explicacao = "Operações ficam no compartimento de baixo e têm parênteses, como comprar(). Reveja o Ponto 2." },
			},
		},
		{
			id = "CL-2",
			enunciado = "Na associação \"Cliente faz Pedido\", aparece 0..* junto de Pedido. O que isso quer dizer?",
			respostas = {
				{ texto = "Um cliente pode ter nenhum ou muitos pedidos" },
				{ texto = "Um cliente tem exatamente um pedido", explicacao = "Exatamente um seria 1. 0..* vai de zero a muitos. Reveja o Ponto 3." },
				{ texto = "Um cliente tem pelo menos um pedido", explicacao = "Pelo menos um seria 1..*. Com 0..*, o cliente pode não ter nenhum. Reveja o Ponto 3." },
			},
		},
		{
			id = "CL-3",
			desenho = true,
			enunciado = "Um Pedido é composto por ItensPedido: se o pedido for removido, os itens também são. Qual desenho está certo?",
			respostas = {
				{ texto = "Pedido ◆—— ItemPedido\n(losango cheio junto de Pedido)" },
				{ texto = "Pedido ——◆ ItemPedido\n(losango cheio junto de ItemPedido)", explicacao = "O losango fica do lado do todo. Quem contém quem? O pedido contém os itens. Reveja o erro comum da trilha." },
				{ texto = "Pedido ◇—— ItemPedido\n(losango vazio junto de Pedido)", explicacao = "Losango vazio é agregação: a parte existe sozinha. Aqui o item não existe sem o pedido. Reveja o Ponto 4." },
			},
		},
	},
	CasosDeUso = {
		{
			id = "CU-1",
			enunciado = "No diagrama da loja virtual, qual destes é um ator?",
			respostas = {
				{ texto = "Administrador" },
				{ texto = "Finalizar compra", explicacao = "É um caso de uso: um objetivo do ator, escrito com verbo. Reveja o Ponto 3." },
				{ texto = "Sistema: Loja Web", explicacao = "É a fronteira do sistema (o retângulo). O ator fica fora dela. Reveja o Ponto 3." },
			},
		},
		{
			id = "CU-2",
			enunciado = "Toda compra finalizada passa pelo pagamento. Como ligar Finalizar compra e Efetuar pagamento?",
			respostas = {
				{ texto = "«include», seta de Finalizar compra para Efetuar pagamento" },
				{ texto = "«extend», seta de Efetuar pagamento para Finalizar compra", explicacao = "Extend é para o que acontece só às vezes. O pagamento acontece sempre, então é include. Reveja o Ponto 5." },
				{ texto = "«include», seta de Efetuar pagamento para Finalizar compra", explicacao = "No include, a seta sai do caso base (Finalizar compra) e aponta para o incluído. Reveja o Ponto 5." },
			},
		},
		{
			id = "CU-3",
			desenho = true,
			enunciado = "O cupom de desconto só é usado quando o cliente tem um cupom válido. Qual desenho está certo?",
			respostas = {
				{ texto = "Aplicar cupom - - «extend» - -> Finalizar compra" },
				{ texto = "Finalizar compra - - «include» - -> Aplicar cupom", explicacao = "Com include, toda compra usaria cupom. O cupom é opcional: é extend. Reveja o erro comum da trilha." },
				{ texto = "Finalizar compra - - «extend» - -> Aplicar cupom", explicacao = "No extend, a seta sai do caso que estende (Aplicar cupom) e aponta para o caso base. Reveja o Ponto 6." },
			},
		},
	},
	Sequencia = {
		{
			id = "SQ-1",
			desenho = true,
			enunciado = "O ServicoPagamento devolve o resultado ao ControladorPedido. Qual seta representa esse retorno?",
			respostas = {
				{ texto = "Seta tracejada com ponta aberta" },
				{ texto = "Seta contínua com ponta cheia", explicacao = "Essa é a mensagem síncrona: quem envia espera a resposta. O retorno é tracejado. Reveja o Ponto 4." },
				{ texto = "Seta contínua com ponta aberta", explicacao = "Essa é a mensagem assíncrona. O retorno é tracejado. Reveja o Ponto 3." },
			},
		},
		{
			id = "SQ-2",
			enunciado = "No fragmento alt com as guardas [aprovado] e [recusado], o que acontece?",
			respostas = {
				{ texto = "Só um dos caminhos, conforme a condição" },
				{ texto = "Os dois caminhos, ao mesmo tempo", explicacao = "No alt os caminhos são alternativos: só um acontece. Reveja o Ponto 5." },
				{ texto = "O caminho se repete enquanto valer a condição", explicacao = "Repetir é o fragmento loop. O alt escolhe um caminho. Reveja o Ponto 5." },
			},
		},
		{
			id = "SQ-3",
			enunciado = "Na finalização da compra, em que ordem acontecem estas mensagens?",
			respostas = {
				{ texto = "processarPagamento() → resultado → registrarPedido()" },
				{ texto = "registrarPedido() → processarPagamento() → resultado", explicacao = "O pedido só é registrado depois de o pagamento ser aprovado. Reveja o erro comum da trilha." },
				{ texto = "resultado → processarPagamento() → registrarPedido()", explicacao = "O retorno vem depois da chamada: primeiro processarPagamento(), depois o resultado. Reveja o Ponto 4." },
			},
		},
	},
	Atividades = {
		{
			id = "AT-1",
			enunciado = "Como começa e como termina um diagrama de atividades?",
			respostas = {
				{ texto = "Começa num círculo cheio e termina num círculo cheio dentro de um anel" },
				{ texto = "Começa e termina num losango", explicacao = "O losango é decisão ou junção, no meio do fluxo. Reveja os Pontos 2 e 6." },
				{ texto = "Começa num retângulo arredondado e termina numa barra", explicacao = "Retângulo arredondado é ação; barra é fork ou join. Reveja os Pontos 2 e 6." },
			},
		},
		{
			id = "AT-2",
			enunciado = "Depois de Adicionar ao carrinho, o cliente pode [continuar comprando] ou [finalizar]. Como isso é representado?",
			respostas = {
				{ texto = "Losango de decisão com guardas" },
				{ texto = "Barra de fork", explicacao = "No fork todos os caminhos acontecem. Aqui o cliente escolhe um. Reveja o Ponto 3." },
				{ texto = "Nó final", explicacao = "O nó final encerra o fluxo. Aqui o fluxo continua por um dos caminhos. Reveja o Ponto 3." },
			},
		},
		{
			id = "AT-3",
			desenho = true,
			enunciado = "Depois de gerar o pedido, a confirmação é enviada e o estoque é atualizado, sempre e ao mesmo tempo. Qual desenho está certo?",
			respostas = {
				{ texto = "Barra de fork → as duas ações → barra de join" },
				{ texto = "Losango de decisão → as duas ações → losango de junção", explicacao = "Com decisão, só uma das ações aconteceria. As duas acontecem sempre. Reveja o erro comum da trilha." },
				{ texto = "As duas ações em sequência, uma depois da outra", explicacao = "Em sequência, uma espera a outra. Para mostrar que acontecem ao mesmo tempo, use fork e join. Reveja o Ponto 5." },
			},
		},
	},
}
