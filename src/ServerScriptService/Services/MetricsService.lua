-- MetricsService (RF08, L31, P-16): registra eventos de interação por sessão.
-- Persistência em DataStore Metrics_v1 (quando o place estiver publicado), com cópia em memória para exportar CSV.
-- O CSV traz o UserId; a correspondência UserId -> código do participante (P01...) fica só com o pesquisador.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local MetricsService = {}
local sessoes, historico = {}, {}
local store
pcall(function() store = DataStoreService:GetDataStore("Metrics_v1") end)

local function detalhe(dados)
	if type(dados) ~= "table" then return "" end
	local partes = {}
	for k, v in pairs(dados) do table.insert(partes, tostring(k) .. "=" .. tostring(v)) end
	table.sort(partes)
	return table.concat(partes, ";")
end

function MetricsService.registrar(player, tipo, chave, dados)
	local s = player and sessoes[player]
	local linha = { t = s and (os.clock() - s.t0) or 0, tipo = tipo, chave = chave or "", detalhe = detalhe(dados) }
	if s then
		table.insert(s.eventos, linha)
	else
		-- eventos sem jogador (ex.: rodada do aquecimento iniciada pelo sistema)
		table.insert(historico, { sessao = "global", usuario = 0, inicio = os.time(), eventos = { linha } })
	end
end

local function salvar(s)
	if not store then return end
	pcall(function()
		store:SetAsync(s.sessao, { usuario = s.usuario, inicio = s.inicio, eventos = s.eventos })
	end)
end

function MetricsService.iniciar()
	local function inicio(player)
		local agora = os.time()
		sessoes[player] = { sessao = "s_" .. player.UserId .. "_" .. agora, usuario = player.UserId, inicio = agora, t0 = os.clock(), eventos = {} }
		MetricsService.registrar(player, "session_start")
	end
	Players.PlayerAdded:Connect(inicio)
	for _, p in ipairs(Players:GetPlayers()) do inicio(p) end
	Players.PlayerRemoving:Connect(function(player)
		local s = sessoes[player]
		if s then
			MetricsService.registrar(player, "session_end")
			salvar(s)
			table.insert(historico, s)
			sessoes[player] = nil
		end
	end)
	game:BindToClose(function()
		for _, s in pairs(sessoes) do salvar(s) end
	end)
end

function MetricsService.csv()
	local linhas = { "sessao,usuario,inicio,t_segundos,tipo,chave,detalhe" }
	local function add(s)
		for _, e in ipairs(s.eventos) do
			table.insert(linhas, string.format("%s,%d,%d,%.2f,%s,%s,\"%s\"", s.sessao, s.usuario, s.inicio, e.t, e.tipo, e.chave, e.detalhe))
		end
	end
	for _, s in ipairs(historico) do add(s) end
	for _, s in pairs(sessoes) do add(s) end
	return table.concat(linhas, "\n")
end

return MetricsService
