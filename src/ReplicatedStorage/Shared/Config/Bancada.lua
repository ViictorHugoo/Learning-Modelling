-- Bancada de montagem (L23/L24, RF13c): peças e encaixes. Livre, sem nota; várias pessoas mexem ao mesmo tempo.
return {
	pecas = {
		Associacao = "Associação",
		Composicao = "Composição",
		Agregacao = "Agregação",
		Generalizacao = "Generalização",
	},
	encaixes = {
		E1 = { de = "Cliente", para = "Pedido", solucao = "Associacao", dica = "Um cliente faz pedidos; um não é parte do outro." },
		E2 = { de = "Pedido", para = "ItemPedido", solucao = "Composicao", dica = "Os itens não existem sem o pedido." },
		E3 = { de = "PagamentoPix", para = "Pagamento", solucao = "Generalizacao", dica = "PagamentoPix é um tipo de Pagamento." },
	},
}
