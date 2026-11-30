-- Perguntas do totem de aquecimento (L21/L22, RF13b). Sem nota: só mostra quantos escolheram cada opção.
return {
	tempoResposta = 12,
	tempoResultado = 8,
	perguntas = {
		{ texto = "No diagrama de classes, o losango preenchido indica composição.", alternativas = { "Verdadeiro", "Falso" }, correta = 1, explicacao = "Losango preenchido = composição; losango vazio = agregação." },
		{ texto = "Qual multiplicidade significa um ou muitos?", alternativas = { "0..1", "1", "1..*", "0..*" }, correta = 3, explicacao = "1..* = pelo menos um." },
		{ texto = "No caso de uso, o include representa um comportamento opcional.", alternativas = { "Verdadeiro", "Falso" }, correta = 2, explicacao = "Opcional é extend; include sempre acontece." },
		{ texto = "Em qual diagrama aparecem as linhas de vida?", alternativas = { "Classes", "Casos de Uso", "Sequência", "Atividades" }, correta = 3, explicacao = "Linhas de vida são do diagrama de sequência." },
		{ texto = "No diagrama de sequência, o retorno é desenhado com linha tracejada.", alternativas = { "Verdadeiro", "Falso" }, correta = 1, explicacao = "Retorno: linha tracejada com ponta aberta." },
		{ texto = "Qual elemento divide o fluxo em caminhos que acontecem ao mesmo tempo?", alternativas = { "Decisão", "Fork", "Nó final", "Junção" }, correta = 2, explicacao = "O fork cria caminhos paralelos; o join os reúne." },
		{ texto = "Na generalização, o triângulo vazio aponta para a classe mais geral.", alternativas = { "Verdadeiro", "Falso" }, correta = 1, explicacao = "O triângulo fica do lado da superclasse." },
		{ texto = "O símbolo - antes de um atributo indica visibilidade:", alternativas = { "Pública", "Privada", "Protegida", "De pacote" }, correta = 2, explicacao = "+ público, - privado, # protegido, ~ pacote." },
		{ texto = "Um ator precisa ser sempre uma pessoa.", alternativas = { "Verdadeiro", "Falso" }, correta = 2, explicacao = "Ator também pode ser outro sistema ou um dispositivo." },
		{ texto = "Qual diagrama mostra a estrutura estática do sistema?", alternativas = { "Classes", "Sequência", "Atividades", "Casos de Uso" }, correta = 1, explicacao = "O diagrama de classes mostra a estrutura estática." },
	},
}
