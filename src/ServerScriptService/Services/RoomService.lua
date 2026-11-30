-- RoomService (L08/L09, D01, RF02, RF07): entrada nas salas de desafio, teletransporte ao prêmio e retorno à ala
local RoomOrder = require(game.ReplicatedStorage.Shared.Config.RoomOrder)
local ProgressService = require(script.Parent.ProgressService)

local RoomService = {}
local raiz = workspace:WaitForChild("LearningModelingLanguage")

local function teleportar(player, cf)
	local char = player.Character
	if not char then return false end
	pcall(function() player:RequestStreamAroundAsync(cf.Position) end)
	char:PivotTo(cf + Vector3.new(0, 3, 0))
	return true
end

local function anterior(id)
	for i, v in ipairs(RoomOrder.ordem) do
		if v == id then return RoomOrder.ordem[i - 1] end
	end
end

-- Retorna ok, mensagem
function RoomService.entrar(player, id)
	local estado = ProgressService.estados(player)[id]
	if estado == nil then return false, "Desafio desconhecido." end
	if estado == "bloqueada" then
		local ant = anterior(id)
		return false, "Conclua o desafio de " .. RoomOrder.nomes[ant] .. " primeiro."
	end
	local sala = raiz.ChallengeRooms:FindFirstChild("Sala_" .. id)
	if not sala then return false, "Sala indisponível." end
	teleportar(player, sala.Entrada.CFrame)
	player:SetAttribute("LocalAtual", "Desafio_" .. id)
	return true, "Desafio de " .. RoomOrder.nomes[id] .. (estado == "concluida" and " (já concluído)" or "")
end

function RoomService.voltar(player, id)
	local porta = raiz.AlaDesafios.Portas:FindFirstChild("Porta_" .. id)
	if not porta then return false end
	teleportar(player, porta.Retorno.CFrame)
	player:SetAttribute("LocalAtual", "AlaDesafios")
	return true
end

-- Teletransporte da montagem para a sala do prêmio (quem chama valida a montagem certa)
function RoomService.irPremio(player, id)
	local sala = raiz.ChallengeRooms:FindFirstChild("Sala_" .. id)
	local chegada = sala and sala:FindFirstChild("Premio") and sala.Premio:FindFirstChild("Chegada")
	if not chegada then return false end
	return teleportar(player, chegada.CFrame)
end

-- Saída pela sala do prêmio: vai à ala, diante da porta do próximo desafio (ou da própria, se for o último)
function RoomService.proximo(player, id)
	local prox
	for i, v in ipairs(RoomOrder.ordem) do
		if v == id then prox = RoomOrder.ordem[i + 1] end
	end
	local porta = raiz.AlaDesafios.Portas:FindFirstChild("Porta_" .. (prox or id))
	if not porta then return false end
	teleportar(player, porta.Retorno.CFrame)
	player:SetAttribute("LocalAtual", "AlaDesafios")
	return true, prox
end

return RoomService
