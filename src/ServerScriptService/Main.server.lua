-- Inicializa os serviços (Singleton/Service) e liga prompts, remotes e métricas
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

local Services = script.Parent.Services
local MetricsService = require(Services.MetricsService)
local ProgressService = require(Services.ProgressService)
local IdentityService = require(Services.IdentityService)
local RoomService = require(Services.RoomService)
local StudyService = require(Services.StudyService)
local PresenceService = require(Services.PresenceService)
local WarmupService = require(Services.WarmupService)
local AssemblyService = require(Services.AssemblyService)
local QuizService = require(Services.QuizService)
local RewardService = require(Services.RewardService)

local Remotes = game.ReplicatedStorage.Remotes
local raiz = workspace:WaitForChild("LearningModelingLanguage")

MetricsService.iniciar()
StudyService.iniciar()
PresenceService.iniciar(ProgressService)
WarmupService.iniciar()
AssemblyService.iniciar()
QuizService.iniciar()
AssemblyService.iniciarIndividual(QuizService)
RewardService.iniciar(ProgressService, QuizService, AssemblyService)

-- Métricas (RF08): eventos dos serviços
StudyService.Evento:Connect(function(tipo, player, chave, extra) MetricsService.registrar(player, tipo, chave, extra) end)
PresenceService.Evento:Connect(function(_, player, d) MetricsService.registrar(player, "zona", d.para, { de = d.de }) end)
WarmupService.Evento:Connect(function(tipo, player, d) MetricsService.registrar(player, tipo, "aquecimento", d) end)
AssemblyService.Evento:Connect(function(tipo, player, d) MetricsService.registrar(player, tipo, d.sala or "bancada", d) end)
QuizService.Evento:Connect(function(tipo, player, d) MetricsService.registrar(player, tipo, d.sala, d) end)
RewardService.Evento:Connect(function(tipo, player, d) MetricsService.registrar(player, tipo, d.sala, d) end)

local function onPlayerAdded(player)
	IdentityService.registrar(player)
	ProgressService.carregar(player)
	Remotes.ProgressUpdated:FireClient(player, ProgressService.estados(player))
end
Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, p) end
Players.PlayerRemoving:Connect(function(player)
	IdentityService.remover(player)
	ProgressService.remover(player)
end)

Remotes.GetProgress.OnServerInvoke = function(player)
	return ProgressService.estados(player)
end
ProgressService.Changed:Connect(function(player, estados)
	Remotes.ProgressUpdated:FireClient(player, estados)
end)

-- Portas da ala: entrar na sala de desafio (validação no servidor, RNF04)
for _, porta in ipairs(raiz.AlaDesafios.Portas:GetChildren()) do
	local id = porta:GetAttribute("Diagrama")
	porta.Folha.PromptEntrar.Triggered:Connect(function(player)
		local ok, msg = RoomService.entrar(player, id)
		if ok then
			AssemblyService.sairIndividual(player)
			QuizService.comecar(player, id)
		end
		Remotes.Notify:FireClient(player, msg, ok)
		MetricsService.registrar(player, ok and "room_enter" or "room_blocked", id)
	end)
end
-- Salas de desafio: porta "Voltar" na entrada, teletransporte da montagem ao prêmio e do prêmio à ala
local function sairDaSala(player, id, destino)
	QuizService.sair(player)
	AssemblyService.sairIndividual(player)
	MetricsService.registrar(player, "room_exit", id, { destino = destino })
end
local function irPremio(player, id)
	if not AssemblyService.certaIndividual(player, id) then
		Remotes.Notify:FireClient(player, "Monte o diagrama certo para ir ao prêmio.", false)
		return false
	end
	RoomService.irPremio(player, id)
	MetricsService.registrar(player, "prize_enter", id)
	return true
end
local function irProximo(player, id)
	local _, prox = RoomService.proximo(player, id)
	sairDaSala(player, id, prox or "ala")
end
for _, sala in ipairs(raiz.ChallengeRooms:GetChildren()) do
	local id = sala:GetAttribute("Diagrama")
	sala.PortaVolta.PromptVoltar.Triggered:Connect(function(player)
		RoomService.voltar(player, id)
		sairDaSala(player, id, "voltar")
	end)
	local tp = sala:FindFirstChild("Montagem") and sala.Montagem:FindFirstChild("TeleportePremio")
	if tp then tp.Prompt.Triggered:Connect(function(player) irPremio(player, id) end) end
	local tpx = sala:FindFirstChild("Premio") and sala.Premio:FindFirstChild("TeleporteProximo")
	if tpx then tpx.Prompt.Triggered:Connect(function(player) irProximo(player, id) end) end
end

-- Apoio a testes no Studio: /concluir (conclui o desafio disponível), /zerar e /metricas
if RunService:IsStudio() then
	local RoomOrder = require(game.ReplicatedStorage.Shared.Config.RoomOrder)
	local function concluirAtual(player)
		local estados = ProgressService.estados(player)
		for _, id in ipairs(RoomOrder.ordem) do
			if estados[id] == "disponivel" then
				ProgressService.concluir(player, id, { teste = true, premio = "ouro" })
				return id
			end
		end
	end
	local function comando(alias, fn)
		local c = Instance.new("TextChatCommand")
		c.Name = "Debug_" .. alias; c.PrimaryAlias = "/" .. alias
		c.Parent = TextChatService
		c.Triggered:Connect(function(source)
			local p = Players:GetPlayerByUserId(source.UserId)
			if p then fn(p) end
		end)
	end
	comando("concluir", concluirAtual)
	comando("zerar", function(p) ProgressService.zerar(p) end)
	comando("metricas", function() print(MetricsService.csv()) end)

	-- Gancho para testes automatizados (somente Studio)
	local hook = Instance.new("BindableFunction")
	hook.Name = "DebugHook"
	hook.OnInvoke = function(acao, player, arg)
		if acao == "estados" then return ProgressService.estados(player)
		elseif acao == "concluir" then return concluirAtual(player)
		elseif acao == "zerar" then ProgressService.zerar(player) return true
		elseif acao == "entrar" then
			local ok, msg = RoomService.entrar(player, arg)
			if ok then AssemblyService.sairIndividual(player); QuizService.comecar(player, arg) end
			return ok, msg
		elseif acao == "voltar" then
			QuizService.sair(player); AssemblyService.sairIndividual(player)
			return RoomService.voltar(player, arg)
		elseif acao == "quiz" then return QuizService.estado(player)
		elseif acao == "premio" then return irPremio(player, arg)
		elseif acao == "proximo" then irProximo(player, arg) return player:GetAttribute("LocalAtual")
		elseif acao == "responder" then return QuizService.responder(player, arg.indice, arg.slot)
		elseif acao == "leitura" then return StudyService.perto(player), StudyService.total()
		elseif acao == "aquecer" then return WarmupService.rodada(player)
		elseif acao == "bancada" then
			if arg.acao == "selecionar" then AssemblyService.selecionar(player, arg.peca)
			elseif arg.acao == "encaixar" then AssemblyService.encaixar(player, arg.encaixe)
			elseif arg.acao == "conferir" then return AssemblyService.conferir(player)
			elseif arg.acao == "limpar" then AssemblyService.limpar(player) end
			return AssemblyService.estado()
		elseif acao == "montagem" then
			local sala = arg.sala
			if arg.acao == "selecionar" then AssemblyService.selecionarIndividual(player, sala, arg.peca)
			elseif arg.acao == "encaixar" then AssemblyService.encaixarIndividual(player, sala, arg.encaixe)
			elseif arg.acao == "conferir" then return AssemblyService.conferirIndividual(player, sala)
			elseif arg.acao == "limpar" then AssemblyService.limparIndividual(player, sala)
			elseif arg.acao == "semErro" then return AssemblyService.semErroIndividual(player, sala), QuizService.semErro(player, sala), QuizService.completo(player, sala) end
			return AssemblyService.estadoIndividual(player)
		elseif acao == "metricas" then return MetricsService.csv()
		end
	end
	hook.Parent = game.ServerStorage
end
