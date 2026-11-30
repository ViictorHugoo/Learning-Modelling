-- ProgressService (P-16): progresso por jogador; DataStore Progress_v1 com fallback em memória
local DataStoreService = game:GetService("DataStoreService")
local RoomOrder = require(game.ReplicatedStorage.Shared.Config.RoomOrder)

local ProgressService = {}
ProgressService.persistente = false

local changed = Instance.new("BindableEvent")
ProgressService.Changed = changed.Event -- (player, estados)

local cache = {}
local store
do
	local ok = pcall(function()
		store = DataStoreService:GetDataStore("Progress_v1")
	end)
	if not ok then store = nil end
end

local function vazio()
	return { versao = 1, desafios = {} }
end

-- Estados a partir dos dados: concluida / disponivel / bloqueada
function ProgressService.calcularEstados(dados)
	local estados = {}
	local liberado = true
	for _, id in ipairs(RoomOrder.ordem) do
		local d = dados.desafios[id]
		if d and d.estado == "concluido" then
			estados[id] = "concluida"
		elseif liberado then
			estados[id] = "disponivel"
			liberado = false
		else
			estados[id] = "bloqueada"
		end
	end
	return estados
end

local function chave(player)
	return "u_" .. player.UserId
end

function ProgressService.carregar(player)
	local dados
	if store then
		local ok, res = pcall(function()
			return store:GetAsync(chave(player))
		end)
		if ok then
			ProgressService.persistente = true
			dados = res
		else
			warn("[ProgressService] DataStore indisponível, usando memória: " .. tostring(res))
		end
	end
	cache[player] = dados or vazio()
	return cache[player]
end

function ProgressService.salvar(player)
	local dados = cache[player]
	if not (dados and store and ProgressService.persistente) then return end
	pcall(function()
		store:SetAsync(chave(player), dados)
	end)
end

function ProgressService.estados(player)
	local dados = cache[player] or ProgressService.carregar(player)
	return ProgressService.calcularEstados(dados)
end

-- Conclui o desafio informado, se ele estiver disponível
function ProgressService.concluir(player, id, extra)
	local estados = ProgressService.estados(player)
	if estados[id] ~= "disponivel" then
		return false
	end
	local dados = cache[player]
	dados.desafios[id] = { estado = "concluido", concluidoEm = os.time() }
	if extra then
		for k, v in pairs(extra) do dados.desafios[id][k] = v end
	end
	ProgressService.salvar(player)
	changed:Fire(player, ProgressService.estados(player))
	return true
end

function ProgressService.dados(player)
	return cache[player] or ProgressService.carregar(player)
end

function ProgressService.zerar(player)
	cache[player] = vazio()
	ProgressService.salvar(player)
	changed:Fire(player, ProgressService.estados(player))
end

function ProgressService.remover(player)
	ProgressService.salvar(player)
	cache[player] = nil
end

return ProgressService
