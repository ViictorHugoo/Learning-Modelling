-- QuizService (D03, P-38, P-39, RNF04): perguntas por portas nas salas de desafio.
-- Estado por jogador: pergunta atual, portas já tentadas, tentativas e acerto de primeira.
-- A ordem das respostas nas portas é sorteada para cada jogador; o gabarito fica só no servidor.
-- O cliente recebe enunciados e textos por porta (QuizState) e responde pela posição da porta (QuizAnswer).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Perguntas = require(game.ServerStorage.Desafios.Perguntas)

local QuizService = {}
local evento = Instance.new("BindableEvent")
QuizService.Evento = evento.Event -- ("answer_submit", player, { sala, pergunta, tentativa, correta })

local estado = {} -- [player] = { sala, atual, perguntas = { { ordem, tentadas, tentativas, primeira } } }
local rng = Random.new()
local Remotes

local function remote(classe, nome)
	local r = Remotes:FindFirstChild(nome)
	if not r then
		r = Instance.new(classe)
		r.Name = nome
		r.Parent = Remotes
	end
	return r
end

-- Permutação de 1..n (Fisher-Yates)
local function embaralhar(n)
	local t = {}
	for i = 1, n do t[i] = i end
	for i = n, 2, -1 do
		local j = rng:NextInteger(1, i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

-- O que o cliente pode ver: enunciado e texto de cada porta, na ordem sorteada para este jogador
local function visao(player)
	local e = estado[player]
	if not e then return nil end
	local lista = {}
	for i, q in ipairs(Perguntas[e.sala]) do
		local portas = {}
		for slot, idx in ipairs(e.perguntas[i].ordem) do portas[slot] = q.respostas[idx].texto end
		local tentadas = {}
		for slot in pairs(e.perguntas[i].tentadas) do table.insert(tentadas, slot) end
		lista[i] = { id = q.id, enunciado = q.enunciado, desenho = q.desenho == true, portas = portas, tentadas = tentadas }
	end
	return { sala = e.sala, atual = e.atual, total = #lista, perguntas = lista }
end

local function enviar(player)
	remote("RemoteEvent", "QuizState"):FireClient(player, visao(player))
end

-- Entrada na sala: recomeça da pergunta 1 com novo sorteio
function QuizService.comecar(player, sala)
	local banco = Perguntas[sala]
	if not banco then return false end
	local qs = {}
	for i, q in ipairs(banco) do
		qs[i] = { ordem = embaralhar(#q.respostas), tentadas = {}, tentativas = 0, primeira = nil }
	end
	estado[player] = { sala = sala, atual = 1, perguntas = qs }
	enviar(player)
	return true
end

-- Saída da sala (ou do jogo): descarta o estado; na próxima entrada recomeça da pergunta 1
function QuizService.sair(player)
	if estado[player] then
		estado[player] = nil
		if player.Parent then enviar(player) end
	end
end

-- Retorna { correta, explicacao?, concluiu?, repetida? }
function QuizService.responder(player, indice, slot)
	local e = estado[player]
	if not e then return { erro = "fora" } end
	if type(indice) ~= "number" or type(slot) ~= "number" then return { erro = "invalido" } end
	if indice ~= e.atual then return { erro = "fora_de_ordem", atual = e.atual } end
	local q = Perguntas[e.sala][indice]
	local st = e.perguntas[indice]
	local idx = st.ordem[slot]
	if not idx then return { erro = "invalido" } end
	local resposta = q.respostas[idx]
	if st.tentadas[slot] then
		return { correta = false, repetida = true, explicacao = resposta.explicacao }
	end

	st.tentativas += 1
	local correta = idx == 1
	if st.primeira == nil then st.primeira = correta end
	evento:Fire("answer_submit", player, { sala = e.sala, pergunta = q.id, tentativa = st.tentativas, correta = correta })

	if not correta then
		st.tentadas[slot] = true
		return { correta = false, explicacao = resposta.explicacao }
	end
	e.atual = indice + 1
	local concluiu = e.atual > #Perguntas[e.sala]
	if concluiu then
		Remotes.Notify:FireClient(player, "Perguntas concluídas! Siga para a sala de montagem.", true)
	end
	return { correta = true, concluiu = concluiu }
end

-- As 3 perguntas respondidas na sala informada (libera a montagem)
function QuizService.completo(player, sala)
	local e = estado[player]
	return e ~= nil and e.sala == sala and e.atual > #Perguntas[sala]
end

-- Todas as perguntas certas na primeira tentativa (regra do ouro, P-39)
function QuizService.semErro(player, sala)
	local e = estado[player]
	if not (e and e.sala == sala) then return false end
	for _, st in ipairs(e.perguntas) do
		if st.primeira ~= true then return false end
	end
	return true
end

function QuizService.estado(player)
	return visao(player)
end

function QuizService.iniciar()
	Remotes = RS:WaitForChild("Remotes")
	remote("RemoteEvent", "QuizState")
	remote("RemoteFunction", "QuizAnswer").OnServerInvoke = function(player, indice, slot)
		return QuizService.responder(player, indice, slot)
	end
	Players.PlayerRemoving:Connect(function(p) estado[p] = nil end)
end

return QuizService
