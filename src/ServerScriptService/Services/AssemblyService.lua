-- AssemblyService (L24, D07, RF13c, P-30): sistema de encaixe em dois modos.
-- Bancada (praça, compartilhado): várias pessoas escolhem peças e encaixam ao mesmo tempo; o último encaixe vale.
-- Individual (salas de desafio): uma montagem por jogador, ver a seção "Modo individual" no fim do arquivo.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local cfg = require(RS.Shared.Config.Bancada)
local Remotes = RS:WaitForChild("Remotes")

local AssemblyService = {}
local evento = Instance.new("BindableEvent")
AssemblyService.Evento = evento.Event -- ("bench_action", player, { acao, ... })

local NEUTRO, CERTO, ERRADO = Color3.fromRGB(246, 236, 200), Color3.fromRGB(190, 225, 190), Color3.fromRGB(240, 190, 185)
local bancada
local estado = {}   -- [encaixeId] = pecaId
local selecao = {}  -- [player] = pecaId

local function render(id)
	local e = bancada.Encaixes[id]
	local p = estado[id]
	e.Tela.Texto.Text = p and cfg.pecas[p] or "?"
	e.Color = NEUTRO
end

function AssemblyService.selecionar(player, peca)
	selecao[player] = peca
	Remotes.Notify:FireClient(player, "Peça escolhida: " .. cfg.pecas[peca] .. ". Agora toque em um encaixe com ?.", true)
	evento:Fire("bench_action", player, { acao = "selecionar", peca = peca })
end

function AssemblyService.encaixar(player, id)
	local peca = selecao[player]
	if not peca then
		Remotes.Notify:FireClient(player, "Escolha primeiro uma peça na mesa.", false)
		return false
	end
	estado[id] = peca
	render(id)
	evento:Fire("bench_action", player, { acao = "encaixar", encaixe = id, peca = peca })
	return true
end

function AssemblyService.conferir(player)
	local certos, total, dica = 0, 0, nil
	for id, e in pairs(cfg.encaixes) do
		total += 1
		local parte = bancada.Encaixes[id]
		if estado[id] == e.solucao then
			certos += 1; parte.Color = CERTO
		else
			parte.Color = ERRADO
			dica = dica or e.dica
		end
	end
	local msg = certos .. " de " .. total .. " encaixes corretos."
	if dica then msg ..= " Dica: " .. dica end
	for _, p in ipairs(Players:GetPlayers()) do
		local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if p == player or (hrp and (hrp.Position - bancada.Quadro.Position).Magnitude < 25) then
			Remotes.Notify:FireClient(p, msg, certos == total)
		end
	end
	evento:Fire("bench_action", player, { acao = "conferir", certos = certos, total = total })
	return certos, total
end

function AssemblyService.limpar(player)
	for id in pairs(cfg.encaixes) do estado[id] = nil; render(id) end
	evento:Fire("bench_action", player, { acao = "limpar" })
end

function AssemblyService.iniciar()
	bancada = workspace:WaitForChild("LearningModelingLanguage"):WaitForChild("Praca"):WaitForChild("BancadaMontagem")
	for _, p in ipairs(bancada.Pecas:GetChildren()) do
		local peca = p:GetAttribute("Peca")
		p.ClickDetector.MouseClick:Connect(function(player) AssemblyService.selecionar(player, peca) end)
	end
	for _, e in ipairs(bancada.Encaixes:GetChildren()) do
		local id = e:GetAttribute("Encaixe")
		render(id)
		e.ClickDetector.MouseClick:Connect(function(player) AssemblyService.encaixar(player, id) end)
	end
	bancada.BotaoConferir.ClickDetector.MouseClick:Connect(function(player) AssemblyService.conferir(player) end)
	bancada.BotaoLimpar.ClickDetector.MouseClick:Connect(function(player) AssemblyService.limpar(player) end)
	Players.PlayerRemoving:Connect(function(p) selecao[p] = nil end)
end

function AssemblyService.estado()
	local r = {}
	for id in pairs(cfg.encaixes) do r[id] = estado[id] or "?" end
	return r
end

-- ===== Modo individual (D07, D09, P-23, P-30): uma montagem por jogador na sala de desafio =====
-- O servidor guarda o estado de cada jogador e manda só para ele (MontagemState); o cliente desenha os encaixes.
-- Só monta quem está na sala e já respondeu às 3 perguntas (QuizService.completo). O gabarito fica no servidor.
local Montagens = require(game.ServerStorage.Desafios.Montagens)
local individual = {} -- [player] = { sala, encaixes = {[id]=peca}, sel, resultado, erros, conferencias, certa }
local quiz -- QuizService (injetado em iniciarIndividual para evitar dependência circular)
local MontagemState

local function textos(sala)
	local t = {}
	for _, pc in ipairs(Montagens[sala].pecas) do t[pc.id] = pc.texto end
	return t
end

local function enviarIndividual(player)
	local m = individual[player]
	MontagemState:FireClient(player, m and {
		sala = m.sala, pecas = textos(m.sala), encaixes = m.encaixes, selecionada = m.sel,
		resultado = m.resultado, certa = m.certa,
	} or nil)
end

local function naSala(player, sala)
	return player:GetAttribute("LocalAtual") == "Desafio_" .. sala
end

-- Garante o estado do jogador na sala; recusa se ainda faltam perguntas
local function obter(player, sala)
	if not (Montagens[sala] and naSala(player, sala)) then return nil end
	if not quiz.completo(player, sala) then
		Remotes.Notify:FireClient(player, "Responda às 3 perguntas antes de montar o diagrama.", false)
		return nil
	end
	local m = individual[player]
	if not (m and m.sala == sala) then
		m = { sala = sala, encaixes = {}, erros = 0, conferencias = 0 }
		individual[player] = m
	end
	return m
end

function AssemblyService.selecionarIndividual(player, sala, peca)
	local m = obter(player, sala)
	if not m or m.certa then return false end
	m.sel = peca
	enviarIndividual(player)
	evento:Fire("assembly_action", player, { sala = sala, acao = "selecionar", peca = peca })
	return true
end

function AssemblyService.encaixarIndividual(player, sala, id)
	local m = obter(player, sala)
	if not m or m.certa then return false end
	if not m.sel then
		Remotes.Notify:FireClient(player, "Escolha primeiro uma peça na mesa.", false)
		return false
	end
	m.encaixes[id] = m.sel
	if m.resultado then m.resultado[id] = nil end
	enviarIndividual(player)
	evento:Fire("assembly_action", player, { sala = sala, acao = "encaixar", encaixe = id, peca = m.sel })
	return true
end

-- Retorna certos, total, faltando (D09: erros contados só sobre encaixes preenchidos)
function AssemblyService.conferirIndividual(player, sala)
	local m = obter(player, sala)
	if not m or m.certa then return nil end
	local enc = Montagens[sala].encaixes
	local certos, total, faltando, errados, dica = 0, 0, 0, 0, nil
	m.resultado = {}
	for id, e in pairs(enc) do
		total += 1
		local p = m.encaixes[id]
		if p == nil then
			faltando += 1
		elseif p == e.solucao then
			certos += 1; m.resultado[id] = true
		else
			errados += 1; m.resultado[id] = false
			dica = dica or e.dica
		end
	end
	m.conferencias += 1
	m.erros += errados
	local msg
	if faltando > 0 and errados == 0 then
		msg = ("Faltam %d encaixes. Preencha todos os ? antes de conferir."):format(faltando)
	elseif errados > 0 then
		msg = ("%d de %d encaixes corretos. Dica: %s"):format(certos, total, dica)
	else
		m.certa = true
		msg = "Montagem correta!"
	end
	Remotes.Notify:FireClient(player, msg, m.certa == true)
	enviarIndividual(player)
	evento:Fire("assembly_check", player, { sala = sala, certos = certos, total = total, errados = errados,
		faltando = faltando, conferencia = m.conferencias })
	if m.certa then evento:Fire("assembly_done", player, { sala = sala, erros = m.erros }) end
	return certos, total, faltando
end

function AssemblyService.limparIndividual(player, sala)
	local m = obter(player, sala)
	if not m or m.certa then return false end
	m.encaixes, m.resultado, m.sel = {}, nil, nil
	enviarIndividual(player)
	evento:Fire("assembly_action", player, { sala = sala, acao = "limpar" })
	return true
end

-- Montagem sem erro em nenhuma conferência (regra do ouro, P-39)
function AssemblyService.semErroIndividual(player, sala)
	local m = individual[player]
	return m ~= nil and m.sala == sala and m.certa == true and m.erros == 0
end

function AssemblyService.certaIndividual(player, sala)
	local m = individual[player]
	return m ~= nil and m.sala == sala and m.certa == true
end

-- Saída da sala: descarta a montagem (recomeça na próxima entrada, como as perguntas)
function AssemblyService.sairIndividual(player)
	if individual[player] then
		individual[player] = nil
		if player.Parent then enviarIndividual(player) end
	end
end

function AssemblyService.estadoIndividual(player)
	local m = individual[player]
	if not m then return nil end
	return { sala = m.sala, encaixes = m.encaixes, sel = m.sel, erros = m.erros, certa = m.certa == true }
end

function AssemblyService.iniciarIndividual(QuizService)
	quiz = QuizService
	MontagemState = Remotes:FindFirstChild("MontagemState")
	if not MontagemState then
		MontagemState = Instance.new("RemoteEvent")
		MontagemState.Name = "MontagemState"
		MontagemState.Parent = Remotes
	end
	for _, sala in ipairs(workspace.LearningModelingLanguage.ChallengeRooms:GetChildren()) do
		local id = sala:GetAttribute("Diagrama")
		local m = sala:FindFirstChild("Montagem")
		if m and m:FindFirstChild("Pecas") then
			for _, p in ipairs(m.Pecas:GetChildren()) do
				local peca = p:GetAttribute("Peca")
				p.ClickDetector.MouseClick:Connect(function(player) AssemblyService.selecionarIndividual(player, id, peca) end)
			end
			for _, e in ipairs(m.Encaixes:GetChildren()) do
				local enc = e:GetAttribute("Encaixe")
				e.ClickDetector.MouseClick:Connect(function(player) AssemblyService.encaixarIndividual(player, id, enc) end)
			end
			m.BotaoConferir.ClickDetector.MouseClick:Connect(function(player) AssemblyService.conferirIndividual(player, id) end)
			m.BotaoLimpar.ClickDetector.MouseClick:Connect(function(player) AssemblyService.limparIndividual(player, id) end)
		end
	end
	Players.PlayerRemoving:Connect(function(p) individual[p] = nil end)
end

return AssemblyService
