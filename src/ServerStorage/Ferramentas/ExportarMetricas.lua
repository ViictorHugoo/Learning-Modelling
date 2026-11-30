-- ExportarMetricas (D13, ferramenta do pesquisador): lê as sessões que os servidores publicados gravaram no
-- DataStore Metrics_v1 e gera os CSV para a análise (Cap. 6). Não altera o jogo nem precisa publicar de novo.
--
-- Uso: abrir o place publicado no Studio, ligar Configurações do jogo > Segurança > "Enable Studio Access to API
-- Services" e rodar na barra de comandos (View > Command Bar), no modo de edição:
--
--   require(game.ServerStorage.Ferramentas.ExportarMetricas:Clone()).exportar({ desde = "2026-11-25", ate = "2026-12-02", excluir = { 123456 } })
--
--   desde / ate   datas no horário de Brasília (AAAA-MM-DD), inclusivas; omitir = sem limite
--   excluir       UserIds que não entram (ex.: a conta do pesquisador e contas de teste)
--
-- Resultado em ServerStorage.MetricasExportadas (abrir cada um, Ctrl+A, Ctrl+C e colar num arquivo .csv):
--   Eventos_csv     um evento por linha (sessao, usuario, inicio, data_hora, t_segundos, tipo, chave, detalhe)
--   Resumo_csv      uma linha por sessão (tempo total e ativo, trilhas, painéis lidos, desafios, prêmios, acertos...)
--   Perguntas_csv   acerto na primeira tentativa por pergunta (comparação com o grupo PDF, T-17)
--   Mapa_usuarios   UserId -> código (U01...). IDENTIFICA PESSOAS: fica só com o pesquisador, fora do repositório.
local DataStoreService = game:GetService("DataStoreService")

local M = {}
local FUSO = -3 * 3600 -- horário de Brasília

local function esperar(tipo)
	while DataStoreService:GetRequestBudgetForRequestType(tipo) < 1 do task.wait(1) end
end

local function tentar(fn)
	for i = 1, 5 do
		local ok, res = pcall(fn)
		if ok then return res end
		if tostring(res):find("Studio access to APIs is not allowed") then
			error("[ExportarMetricas] Ligue Configurações do jogo > Segurança > \"Enable Studio Access to API Services\" e rode de novo.")
		end
		warn("[ExportarMetricas] tentativa " .. i .. " falhou: " .. tostring(res))
		task.wait(2 * i)
	end
	error("[ExportarMetricas] DataStore indisponível. O place está publicado e o acesso às APIs está ligado?")
end

local function dataParaUnix(s, fimDoDia)
	if not s then return nil end
	local a, m, d = s:match("^(%d+)-(%d+)-(%d+)$")
	assert(a, "data no formato AAAA-MM-DD: " .. tostring(s))
	local t = DateTime.fromUniversalTime(tonumber(a), tonumber(m), tonumber(d), 0, 0, 0).UnixTimestamp - FUSO
	return fimDoDia and (t + 86400) or t
end

local function dataHora(unix)
	return DateTime.fromUnixTimestamp(unix + FUSO):FormatUniversalTime("YYYY-MM-DD HH:mm", "pt-br")
end

local function campos(detalhe)
	local d = {}
	for par in tostring(detalhe or ""):gmatch("[^;]+") do
		local k, v = par:match("^([^=]+)=(.*)$")
		if k then d[k] = v end
	end
	return d
end

local function aspas(s)
	return '"' .. tostring(s):gsub('"', '""') .. '"'
end

local function contar(t) local n = 0; for _ in pairs(t) do n += 1 end; return n end

local function lerSessoes(store)
	local chaves = {}
	esperar(Enum.DataStoreRequestType.ListAsync)
	local paginas = tentar(function() return store:ListKeysAsync("s_", 100) end)
	while true do
		for _, k in ipairs(paginas:GetCurrentPage()) do table.insert(chaves, k.KeyName) end
		if paginas.IsFinished then break end
		esperar(Enum.DataStoreRequestType.ListAsync)
		tentar(function() paginas:AdvanceToNextPageAsync() end)
	end
	local sessoes = {}
	for i, chave in ipairs(chaves) do
		esperar(Enum.DataStoreRequestType.GetAsync)
		local v = tentar(function() return store:GetAsync(chave) end)
		if type(v) == "table" and type(v.eventos) == "table" then
			v.chave = chave
			table.insert(sessoes, v)
		end
		if i % 20 == 0 then print(("[ExportarMetricas] %d/%d sessões lidas"):format(i, #chaves)) end
	end
	return sessoes, #chaves
end

local function resumir(s)
	local r = { trilhas = {}, paineis = {}, leitura = 0, biblioteca = false, mirante = false, concluidos = 0,
		premios = {}, respostas = 0, acertos1 = 0, primeiras = 0, errosPortas = 0, montagens = 0, errosMontagem = 0 }
	local fim, ativo = 0, 0
	-- mirante só conta com 3 s ou mais (um pulo passa da altura do mirante por cerca de 1 s)
	local zonaAtual, desde = nil, 0
	local function fecharZona(t)
		if zonaAtual == "Mirante" and t - desde >= 3 then r.mirante = true end
	end
	for _, e in ipairs(s.eventos) do
		local t = tonumber(e.t) or 0
		fim = math.max(fim, t)
		if e.tipo ~= "session_end" then ativo = math.max(ativo, t) end
		local d = campos(e.detalhe)
		if e.tipo == "zona" then
			fecharZona(t)
			zonaAtual, desde = e.chave, t
			if e.chave == "Biblioteca" then r.biblioteca = true end
			local tr = tostring(e.chave):match("^Trilha_(.+)$")
			if tr then r.trilhas[tr] = true; r.biblioteca = true end
		elseif e.tipo == "checkpoint_read" then
			r.paineis[e.chave] = true
			r.leitura += tonumber(d.segundos) or 0
		elseif e.tipo == "answer_submit" then
			r.respostas += 1
			if d.correta ~= "true" then r.errosPortas += 1 end
			if d.tentativa == "1" then
				r.primeiras += 1
				if d.correta == "true" then r.acertos1 += 1 end
			end
		elseif e.tipo == "assembly_done" then
			r.montagens += 1
			r.errosMontagem += tonumber(d.erros) or 0
		elseif e.tipo == "challenge_complete" then
			r.concluidos += 1
			table.insert(r.premios, tostring(d.sala or e.chave) .. ":" .. tostring(d.premio))
		end
	end
	fecharZona(fim)
	r.duracao, r.ativo = fim, ativo
	return r
end

function M.exportar(opcoes)
	opcoes = opcoes or {}
	local desde, ate = dataParaUnix(opcoes.desde, false), dataParaUnix(opcoes.ate, true)
	local excluir = {}
	for _, id in ipairs(opcoes.excluir or {}) do excluir[tonumber(id)] = true end

	-- opcoes.sessoes (só para teste): sessões no formato do DataStore, no lugar de ler o DataStore
	local todas, nChaves = opcoes.sessoes, opcoes.sessoes and #opcoes.sessoes
	if not todas then todas, nChaves = lerSessoes(DataStoreService:GetDataStore("Metrics_v1")) end

	local sessoes = {}
	for _, s in ipairs(todas) do
		local ini = tonumber(s.inicio) or 0
		if not excluir[tonumber(s.usuario)] and (not desde or ini >= desde) and (not ate or ini < ate) then
			table.insert(sessoes, s)
		end
	end
	table.sort(sessoes, function(a, b) return (tonumber(a.inicio) or 0) < (tonumber(b.inicio) or 0) end)

	-- códigos anônimos, na ordem da primeira sessão de cada pessoa
	local codigo, mapa, nUsu = {}, { "usuario_roblox,codigo" }, 0
	for _, s in ipairs(sessoes) do
		local u = tonumber(s.usuario)
		if not codigo[u] then
			nUsu += 1
			codigo[u] = ("U%02d"):format(nUsu)
			table.insert(mapa, ("%d,%s"):format(u, codigo[u]))
		end
	end

	local eventos = { "sessao,usuario,inicio,data_hora,t_segundos,tipo,chave,detalhe" }
	local resumo = { "sessao,usuario,data_hora,duracao_min,ativo_min,visitou_biblioteca,trilhas_visitadas,paineis_lidos,leitura_min,"
		.. "subiu_mirante,respostas_portas,acertos_1a_tentativa,perguntas_1a_tentativa,erros_portas,montagens_concluidas,"
		.. "erros_montagem,desafios_concluidos,premios" }
	local porPergunta = {}
	for i, s in ipairs(sessoes) do
		local id, u, ini = ("S%03d"):format(i), codigo[tonumber(s.usuario)], tonumber(s.inicio) or 0
		local dh = dataHora(ini)
		for _, e in ipairs(s.eventos) do
			table.insert(eventos, ("%s,%s,%d,%s,%.2f,%s,%s,%s"):format(id, u, ini, dh, tonumber(e.t) or 0,
				tostring(e.tipo), aspas(e.chave or ""), aspas(e.detalhe or "")))
			if e.tipo == "answer_submit" then
				local d = campos(e.detalhe)
				if d.tentativa == "1" and d.pergunta then
					local p = porPergunta[d.pergunta] or { sala = d.sala or e.chave, n = 0, certas = 0 }
					p.n += 1
					if d.correta == "true" then p.certas += 1 end
					porPergunta[d.pergunta] = p
				end
			end
		end
		local r = resumir(s)
		local trilhas = {}
		for tr in pairs(r.trilhas) do table.insert(trilhas, tr) end
		table.sort(trilhas)
		table.insert(resumo, ("%s,%s,%s,%.1f,%.1f,%s,%s,%d,%.1f,%s,%d,%d,%d,%d,%d,%d,%d,%s"):format(id, u, dh, r.duracao / 60, r.ativo / 60,
			r.biblioteca and "sim" or "nao", aspas(table.concat(trilhas, "|")), contar(r.paineis), r.leitura / 60,
			r.mirante and "sim" or "nao", r.respostas, r.acertos1, r.primeiras, r.errosPortas, r.montagens,
			r.errosMontagem, r.concluidos, aspas(table.concat(r.premios, "|"))))
	end

	local perguntas = { "pergunta,sala,respostas_1a_tentativa,acertos_1a_tentativa,taxa_acerto_1a" }
	local ids = {}
	for q in pairs(porPergunta) do table.insert(ids, q) end
	table.sort(ids)
	for _, q in ipairs(ids) do
		local p = porPergunta[q]
		table.insert(perguntas, ("%s,%s,%d,%d,%.2f"):format(q, tostring(p.sala), p.n, p.certas, p.n > 0 and p.certas / p.n or 0))
	end

	local pasta = game.ServerStorage:FindFirstChild("MetricasExportadas")
	if pasta then pasta:Destroy() end
	pasta = Instance.new("Folder"); pasta.Name = "MetricasExportadas"
	for nome, linhas in pairs({ Eventos_csv = eventos, Resumo_csv = resumo, Perguntas_csv = perguntas, Mapa_usuarios = mapa }) do
		local m = Instance.new("ModuleScript")
		m.Name = nome
		m.Source = table.concat(linhas, "\n")
		m.Parent = pasta
	end
	pasta.Parent = game.ServerStorage

	local msg = ("[ExportarMetricas] %d chaves no DataStore, %d sessões no filtro, %d pessoas, %d eventos, %d perguntas. "
		.. "Resultado em ServerStorage.MetricasExportadas. Não versionar o Mapa_usuarios."):format(
		nChaves, #sessoes, nUsu, #eventos - 1, #perguntas - 1)
	print(msg)
	return msg
end

return M
