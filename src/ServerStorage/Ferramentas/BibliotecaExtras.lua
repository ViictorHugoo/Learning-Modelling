-- BibliotecaExtras (ferramenta de edição): Fases 2 e 3 da biblioteca (biblioteca_partes.md, B10–B16;
-- B06, B08 e B09 foram retiradas a pedido do autor).
-- Uso no modo de edição: require(game.ServerStorage.Ferramentas.BibliotecaExtras).tudo()
-- Cada função apaga o que ela mesma criou antes de construir, então pode ser rodada de novo.
local X = {}

local Y = 0.4    -- topo do piso da biblioteca
local ALTURA = 28 -- pé-direito da biblioteca (era 22; subido a pedido do autor)
local X0 = -88   -- u = 0 na entrada das trilhas; a trilha segue para oeste (u = X0 - x; v = z - zc)
local INK = Color3.fromRGB(55, 65, 75)
local WHITE = Color3.fromRGB(252, 251, 248)
local TEXT = Color3.fromRGB(40, 55, 50)
local WOOD = Color3.fromRGB(196, 164, 124)
local VERDE = Color3.fromRGB(56, 128, 76)
local VERMELHO = Color3.fromRGB(190, 84, 72)
local LARANJA = Color3.fromRGB(220, 130, 50)
local AZUL = Color3.fromRGB(60, 110, 180)
local LESTE, OESTE, SUL = Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, -1)

X.TRILHAS = {
	{ id = "Classes", n = 1, zc = 119, nome = "Diagrama de Classes" },
	{ id = "CasosDeUso", n = 2, zc = 89, nome = "Diagrama de Casos de Uso" },
	{ id = "Sequencia", n = 3, zc = 59, nome = "Diagrama de Sequência" },
	{ id = "Atividades", n = 4, zc = 29, nome = "Diagrama de Atividades" },
}

-- ===== Utilitários =====
local function W(zc, u, v, y) return Vector3.new(X0 - u, y or Y, zc + v) end
local function face(pos, dir) return CFrame.lookAt(pos, pos + dir) end

local function part(parent, name, size, cf, color, opts)
	local p = Instance.new((opts and opts.cls) or "Part")
	p.Name = name; p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if opts and opts.shape then p.Shape = opts.shape end
	p.Size = size; p.CFrame = cf; p.Color = color
	if opts then
		if opts.mat then p.Material = opts.mat end
		if opts.transp then p.Transparency = opts.transp end
		if opts.deco then p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false end
		if opts.semSombra then p.CastShadow = false end
	end
	p.Parent = parent
	return p
end
local function madeira(parent, name, size, cf) return part(parent, name, size, cf, WOOD, { mat = Enum.Material.Wood }) end

local function surface(p, pps)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Tela"; sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = pps or 50; sg.LightInfluence = 0
	sg.Parent = p
	return sg
end
local function frame(parent, props)
	local f = Instance.new("Frame"); f.BorderSizePixel = 0
	for k, v in pairs(props) do f[k] = v end
	f.Parent = parent
	return f
end
local function label(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1; t.TextColor3 = TEXT
	t.Font = Enum.Font.GothamMedium; t.TextScaled = true; t.TextWrapped = true
	for k, v in pairs(props) do t[k] = v end
	t.Parent = parent
	return t
end
local function limite(t, max) local c = Instance.new("UITextSizeConstraint"); c.MaxTextSize = max; c.Parent = t; return t end
local function contorno(f, cor, esp, nome)
	local s = Instance.new("UIStroke"); s.Color = cor; s.Thickness = esp
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Name = nome or "Borda"; s.Parent = f
	return s
end
local function cantos(f, r) local c = Instance.new("UICorner"); c.CornerRadius = r; c.Parent = f end
local function novo(parent, classe, nome)
	local o = parent:FindFirstChild(nome); if o then o:Destroy() end
	o = Instance.new(classe); o.Name = nome; o.Parent = parent
	return o
end
local function extras(tr)
	local f = tr:FindFirstChild("Extras")
	if not f then f = Instance.new("Folder"); f.Name = "Extras"; f.Parent = tr end
	return f
end
local function conteudo(id)
	return require(game.ReplicatedStorage.Shared.Config.Rooms[id]:Clone())
end

-- ===== B12 (S8) e B13 (S5): placa de entrada com objetivo, tempo e contador de painéis lidos =====
X.OBJETIVOS = {
	Classes = "ler classes com atributos e operações e reconhecer associação, multiplicidade, composição, agregação e generalização.",
	CasosDeUso = "identificar atores, casos de uso e a fronteira do sistema, e distinguir include de extend.",
	Sequencia = "ler participantes, linhas de vida e mensagens na ordem do tempo, com retorno e fragmento alt.",
	Atividades = "seguir um fluxo com ações, decisões e junções, e representar paralelismo com fork e join.",
}

function X.placas(bib)
	for _, t in ipairs(X.TRILHAS) do
		local tr = bib.Trilhas["Trilha_" .. t.id]
		local m = novo(extras(tr), "Model", "PlacaEntrada")
		local cps = conteudo(t.id).trilha.checkpoints
		local palavras = 0
		for _, c in ipairs(cps) do for _, pg in ipairs(c.paginas) do for _ in pg:gmatch("%S+") do palavras += 1 end end end
		local minutos = math.max(3, math.floor(palavras / 150 + #cps * 0.3 + 0.5)) -- leitura a ~150 palavras/min + deslocamento
		m:SetAttribute("Diagrama", t.id); m:SetAttribute("Total", #cps); m:SetAttribute("Minutos", minutos)
		madeira(m, "Poste", Vector3.new(0.4, 2.2, 0.4), CFrame.new(W(t.zc, -2.6, -10.1, Y + 1.1)))
		local p = part(m, "Placa", Vector3.new(3.8, 4.6, 0.25), face(W(t.zc, -2.6, -10.1, Y + 2.2 + 2.3), LESTE), WHITE)
		local fr = frame(surface(p, 60), { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE })
		local topo = frame(fr, { Size = UDim2.fromScale(1, 0.17), BackgroundColor3 = tr.Faixa.Color })
		label(topo, { Position = UDim2.fromScale(0.04, 0.1), Size = UDim2.fromScale(0.92, 0.8), Text = "Trilha " .. t.n .. ": " .. t.nome, Font = Enum.Font.GothamBold })
		limite(label(fr, { Position = UDim2.fromScale(0.06, 0.2), Size = UDim2.fromScale(0.88, 0.44),
			Text = "Ao final, você saberá " .. X.OBJETIVOS[t.id], TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }), 30)
		limite(label(fr, { Position = UDim2.fromScale(0.06, 0.66), Size = UDim2.fromScale(0.88, 0.1),
			Text = "Tempo estimado: cerca de " .. minutos .. " min  |  " .. #cps .. " painéis", Font = Enum.Font.GothamBold }), 26)
		local cont = label(fr, { Name = "Contador", Position = UDim2.fromScale(0.06, 0.8), Size = UDim2.fromScale(0.88, 0.14),
			BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(236, 233, 226), Text = "Painéis lidos: 0 de " .. #cps, Font = Enum.Font.GothamBold })
		cantos(cont, UDim.new(0, 10)); limite(cont, 30)
		local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8); pad.Parent = cont
	end
end

-- ===== B14 (S4): painel-resumo no fim da trilha + caminho até o desafio =====
X.RESUMOS = {
	Classes = {
		"Classe: retângulo com nome, atributos e operações.",
		"Visibilidade: + público, - privado, # protegido, ~ pacote.",
		"Associação: linha contínua, com nome e multiplicidade (1, 0..1, *, 1..*).",
		"Composição: losango cheio do lado do todo; a parte não existe sem ele.",
		"Agregação: losango vazio do lado do todo; a parte existe sozinha.",
		"Generalização: triângulo vazio apontando para a classe geral.",
		"Dependência: linha tracejada com seta aberta.",
	},
	CasosDeUso = {
		"Ator: boneco, fora da fronteira do sistema.",
		"Caso de uso: elipse com verbo no infinitivo, dentro da fronteira.",
		"Fronteira: retângulo com o nome do sistema.",
		"Associação: linha contínua entre ator e caso de uso.",
		"«include»: tracejada do caso base para o incluído; sempre acontece.",
		"«extend»: tracejada do caso opcional para o base; só às vezes.",
		"Generalização: triângulo vazio apontando para o ator ou caso geral.",
	},
	Sequencia = {
		"Participante: caixa no topo, com linha de vida tracejada.",
		"O tempo corre de cima para baixo (aqui, no sentido em que você anda).",
		"Ativação: faixa sobre a linha de vida enquanto o participante executa.",
		"Mensagem síncrona: linha contínua com ponta cheia.",
		"Mensagem assíncrona: linha contínua com ponta aberta.",
		"Retorno: linha tracejada com ponta aberta.",
		"Fragmentos: alt (alternativas com guardas [ ]), opt (opcional), loop (repetição).",
	},
	Atividades = {
		"Nó inicial: círculo cheio. Nó final: círculo cheio dentro de um anel.",
		"Ação: retângulo de cantos arredondados, com verbo.",
		"Fluxo de controle: seta que liga as ações na ordem.",
		"Decisão: losango com guardas [ ] nas saídas; só um caminho segue.",
		"Junção (merge): losango que reúne caminhos alternativos.",
		"Fork e join: barras que abrem e fecham ações em paralelo.",
		"Raias: faixas que mostram quem executa cada ação.",
	},
}

function X.resumos(bib)
	for _, t in ipairs(X.TRILHAS) do
		local tr = bib.Trilhas["Trilha_" .. t.id]
		local m = novo(extras(tr), "Model", "Resumo")
		local U, BASE, PW, PH = 115.5, 1.8, 11, 8.4
		madeira(m, "PosteA", Vector3.new(0.5, BASE + PH, 0.5), CFrame.new(W(t.zc, U, -5.8, Y + (BASE + PH) / 2)))
		madeira(m, "PosteB", Vector3.new(0.5, BASE + PH, 0.5), CFrame.new(W(t.zc, U, 5.8, Y + (BASE + PH) / 2)))
		local p = part(m, "Painel", Vector3.new(PW, PH, 0.3), face(W(t.zc, U, 0, Y + BASE + PH / 2), LESTE), WHITE)
		local fr = frame(surface(p, 45), { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE })
		local topo = frame(fr, { Size = UDim2.fromScale(1, 0.12), BackgroundColor3 = tr.Faixa.Color })
		label(topo, { Position = UDim2.fromScale(0.03, 0.1), Size = UDim2.fromScale(0.94, 0.8), Text = "RESUMO DA NOTAÇÃO: " .. t.nome, Font = Enum.Font.GothamBold })
		local linhas = {}
		for _, l in ipairs(X.RESUMOS[t.id]) do table.insert(linhas, "-  " .. l) end
		limite(label(fr, { Position = UDim2.fromScale(0.04, 0.15), Size = UDim2.fromScale(0.92, 0.62), Text = table.concat(linhas, "\n"),
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }), 28)
		local rodape = frame(fr, { Position = UDim2.fromScale(0, 0.8), Size = UDim2.fromScale(1, 0.2), BackgroundColor3 = VERDE })
		limite(label(rodape, { Position = UDim2.fromScale(0.03, 0.08), Size = UDim2.fromScale(0.94, 0.84), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
			Text = "PRÓXIMO PASSO: Desafio " .. t.n .. " (" .. t.nome .. "), na Ala dos Desafios. Saia pela porta da biblioteca, atravesse a praça e siga o corredor ao norte." }), 28)
	end
end

-- ===== B15 (S6): erro comum em miniatura 3D (errado × certo) =====
-- Cada maquete é um pedestal com um quadro; os elementos ficam em relevo na frente do quadro.
-- Coordenadas da maquete: b = lateral (para o norte, à esquerda de quem olha para oeste), h = altura sobre o pedestal.
local function maquete(parent, nome, xc, zc, certo, texto, cor)
	local m = Instance.new("Model"); m.Name = nome; m.Parent = parent
	local YT = Y + 2.4
	madeira(m, "Pedestal", Vector3.new(2.2, 2.4, 4.8), CFrame.new(xc, Y + 1.2, zc))
	local q = part(m, "Quadro", Vector3.new(4.8, 3.6, 0.2), face(Vector3.new(xc - 0.6, YT + 1.8, zc), LESTE), cor:Lerp(WHITE, 0.75))
	local fr = frame(surface(q, 60), { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	local faixa = frame(fr, { Size = UDim2.fromScale(1, 0.24), BackgroundColor3 = certo and VERDE or VERMELHO })
	limite(label(faixa, { Position = UDim2.fromScale(0.04, 0.08), Size = UDim2.fromScale(0.92, 0.84), TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, Text = texto }), 30)
	local function P(b, h) return Vector3.new(xc - 0.4, YT + h, zc + b) end
	local k = {}
	function k.caixa(nome, b, h, w, hh, opts)
		opts = opts or {}
		local p = part(m, "Bloco", Vector3.new(w, hh, 0.2), face(P(b, h), LESTE), opts.cor or WHITE)
		if opts.elipse then local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Parent = p end
		local f = frame(surface(p, 120), { Size = UDim2.fromScale(1, 1), BackgroundTransparency = opts.elipse and 1 or 0, BackgroundColor3 = opts.cor or WHITE })
		if not opts.elipse then contorno(f, opts.borda or INK, 4) end
		if opts.redondo then cantos(f, UDim.new(0.4, 0)) end
		label(f, { Position = UDim2.fromScale(opts.elipse and 0.14 or 0.05, 0.1), Size = UDim2.fromScale(opts.elipse and 0.72 or 0.9, 0.8), Text = nome, Font = Enum.Font.GothamBold })
		return p
	end
	function k.linha(b1, h1, b2, h2, opts)
		opts = opts or {}
		local A, B = P(b1, h1) + Vector3.new(0.05, 0, 0), P(b2, h2) + Vector3.new(0.05, 0, 0)
		local d = B - A; local L = d.Magnitude; local u = d.Unit
		local esp = opts.esp or 0.07
		local function seg(a, c) part(m, "Traco", Vector3.new(esp, esp, (c - a).Magnitude), CFrame.lookAt((a + c) / 2, c), opts.cor or INK, { deco = true }) end
		if opts.tracejada then
			local t = 0
			while t < L do local t2 = math.min(t + 0.22, L); seg(A + u * t, A + u * t2); t = t2 + 0.14 end
		else
			seg(A, B)
		end
		if opts.seta then
			local eixo = Vector3.new(1, 0, 0)
			for _, ang in ipairs({ 152, -152 }) do
				local r = CFrame.fromAxisAngle(eixo, math.rad(ang)):VectorToWorldSpace(u)
				seg(B, B + r * (opts.seta == "cheia" and 0.3 or 0.32))
			end
			if opts.seta == "cheia" then seg(B - u * 0.05, B - u * 0.22) end
		end
	end
	function k.losango(b, h, tam, cheio)
		if not cheio then part(m, "LosangoBorda", Vector3.new(tam + 0.1, tam + 0.1, 0.08), face(P(b, h) + Vector3.new(-0.02, 0, 0), LESTE) * CFrame.Angles(0, 0, math.rad(45)), INK, { deco = true }) end
		part(m, "Losango", Vector3.new(tam, tam, 0.1), face(P(b, h) + Vector3.new(0.03, 0, 0), LESTE) * CFrame.Angles(0, 0, math.rad(45)), cheio and INK or cor:Lerp(WHITE, 0.3), { deco = true })
	end
	function k.barra(b, h, len)
		part(m, "Barra", Vector3.new(len, 0.13, 0.15), face(P(b, h), LESTE), INK, { deco = true })
	end
	return m, k
end

X.MAQUETES = {
	Classes = {
		errado = "ERRADO: losango junto da parte (ItemPedido)",
		certo = "CERTO: losango junto do todo (Pedido)",
		montar = function(k, certo)
			k.caixa("Pedido", 1.4, 1.2, 1.4, 0.9)
			k.caixa("ItemPedido", -1.4, 1.2, 1.4, 0.9)
			k.linha(0.7, 1.2, -0.7, 1.2)
			k.losango(certo and 0.5 or -0.5, 1.2, 0.26, true)
		end,
	},
	CasosDeUso = {
		errado = "ERRADO: cupom com include (toda compra usaria cupom)",
		certo = "CERTO: cupom com extend, seta para Finalizar compra",
		montar = function(k, certo, cor)
			local c = cor:Lerp(WHITE, 0.5)
			k.caixa("Finalizar compra", 1.2, 1.75, 2.0, 0.85, { elipse = true, cor = c })
			k.caixa("Aplicar cupom", -1.2, 0.65, 2.0, 0.85, { elipse = true, cor = c })
			if certo then k.linha(-0.45, 1.05, 0.45, 1.4, { tracejada = true, seta = "aberta" })
			else k.linha(0.45, 1.4, -0.45, 1.05, { tracejada = true, seta = "aberta" }) end
			k.caixa(certo and "«extend»" or "«include»", 1.15, 0.65, 1.4, 0.32, { borda = WHITE })
		end,
	},
	Sequencia = {
		errado = "ERRADO: registrarPedido() (azul) antes do pagamento (laranja)",
		certo = "CERTO: primeiro processarPagamento() (laranja), depois registrarPedido() (azul)",
		montar = function(k, certo)
			k.caixa("Controlador", 1.5, 2.25, 1.25, 0.42)
			k.caixa("Pagamento", 0, 2.25, 1.25, 0.42, { borda = LARANJA })
			k.caixa("BD", -1.5, 2.25, 1.25, 0.42, { borda = AZUL })
			for _, b in ipairs({ 1.5, 0, -1.5 }) do k.linha(b, 2.0, b, 0.15, { tracejada = true, esp = 0.05 }) end
			local primeiro, segundo = { 0, LARANJA }, { -1.5, AZUL }
			if not certo then primeiro, segundo = segundo, primeiro end
			k.linha(1.5, 1.5, primeiro[1] + 0.05, 1.5, { seta = "cheia", cor = primeiro[2], esp = 0.09 })
			k.linha(1.5, 0.75, segundo[1] + 0.05, 0.75, { seta = "cheia", cor = segundo[2], esp = 0.09 })
		end,
	},
	Atividades = {
		errado = "ERRADO: decisão, como se só uma das ações acontecesse",
		certo = "CERTO: fork e join, as duas ações acontecem em paralelo",
		montar = function(k, certo)
			k.caixa("Enviar confirmação", 1.25, 1.2, 1.9, 0.55, { redondo = true })
			k.caixa("Atualizar estoque", -1.25, 1.2, 1.9, 0.55, { redondo = true })
			if certo then
				k.barra(0, 2.15, 3.2); k.barra(0, 0.4, 3.2)
				for _, b in ipairs({ 1.25, -1.25 }) do k.linha(b, 2.08, b, 1.5); k.linha(b, 0.92, b, 0.47) end
			else
				k.losango(0, 2.15, 0.4, false); k.losango(0, 0.4, 0.4, false)
				for _, b in ipairs({ 1.25, -1.25 }) do k.linha(b * 0.2, 1.98, b, 1.5); k.linha(b, 0.92, b * 0.2, 0.55) end
			end
		end,
	},
}

function X.miniaturas(bib)
	for _, t in ipairs(X.TRILHAS) do
		local tr = bib.Trilhas["Trilha_" .. t.id]
		local pasta = novo(extras(tr), "Folder", "ErroMiniatura")
		local erro
		for _, cp in ipairs(tr.Checkpoints:GetChildren()) do if cp:GetAttribute("Tipo") == "erro" then erro = cp end end
		local pos = erro.Base.Position
		local ve = pos.Z - t.zc
		local vErrado, vCerto = 8, -8
		if math.abs(ve) > 1 then vErrado, vCerto = ve + 14.9, ve + 7.9 end
		local d, cor = X.MAQUETES[t.id], tr.Faixa.Color
		local _, k1 = maquete(pasta, "Errado", pos.X, t.zc + vErrado, false, d.errado, cor); d.montar(k1, false, cor)
		local _, k2 = maquete(pasta, "Certo", pos.X, t.zc + vCerto, true, d.certo, cor); d.montar(k2, true, cor)
	end
end

-- ===== B16 (S9): glossário na parede leste (lado sul da porta) =====
X.GLOSSARIO = {
	{ "Classe", "Molde de objetos: nome, atributos e operações.", "Classes" },
	{ "Atributo", "Dado que a classe guarda (ex.: nome, email).", "Classes" },
	{ "Operação", "Algo que a classe faz (ex.: comprar()).", "Classes" },
	{ "Associação", "Linha contínua: objetos que se relacionam.", "Classes" },
	{ "Multiplicidade", "Quantos participam: 1, 0..1, *, 1..*.", "Classes" },
	{ "Composição", "Losango cheio no todo: a parte não existe sem ele.", "Classes" },
	{ "Agregação", "Losango vazio no todo: a parte existe sozinha.", "Classes" },
	{ "Generalização", "Triângulo vazio no geral: herança.", "Classes" },
	{ "Ator", "Quem usa o sistema; fica fora da fronteira.", "CasosDeUso" },
	{ "Caso de uso", "Elipse: um objetivo do ator, com verbo.", "CasosDeUso" },
	{ "«include»", "O caso base sempre executa o incluído.", "CasosDeUso" },
	{ "«extend»", "Comportamento opcional que estende o caso base.", "CasosDeUso" },
	{ "Linha de vida", "Tracejado que acompanha o participante no tempo.", "Sequencia" },
	{ "Mensagem", "Seta entre participantes; ponta cheia = síncrona.", "Sequencia" },
	{ "Retorno", "Seta tracejada que volta com o resultado.", "Sequencia" },
	{ "Fragmento alt", "Retângulo com caminhos alternativos e guardas [ ].", "Sequencia" },
	{ "Ação", "Retângulo arredondado: um passo do fluxo.", "Atividades" },
	{ "Decisão", "Losango: só um caminho segue, conforme a guarda.", "Atividades" },
	{ "Fork e join", "Barras que abrem e fecham fluxos paralelos.", "Atividades" },
	{ "Nó inicial e final", "Círculo cheio inicia; círculo com anel encerra.", "Atividades" },
}

function X.glossario(bib)
	local g = novo(bib, "Model", "Glossario")
	local cores = {}
	for _, tr in ipairs(bib.Trilhas:GetChildren()) do cores[tr:GetAttribute("Diagrama")] = tr.Faixa.Color end
	local XP = -61.25 -- face interna da parede leste
	local titulo = part(g, "Titulo", Vector3.new(51, 1.8, 0.2), face(Vector3.new(XP, Y + 10.6, 37.6), OESTE), WHITE)
	label(frame(surface(titulo, 40), { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(236, 233, 226) }),
		{ Position = UDim2.fromScale(0.02, 0.1), Size = UDim2.fromScale(0.96, 0.8), Text = "GLOSSÁRIO DA UML  |  chegue perto de um termo para destacá-lo", Font = Enum.Font.GothamBold })
	local cartoes = Instance.new("Folder"); cartoes.Name = "Cartoes"; cartoes.Parent = g
	for i, item in ipairs(X.GLOSSARIO) do
		local col, lin = (i - 1) % 10, math.floor((i - 1) / 10)
		local z = 14.2 + col * 5.2 -- quem olha para a parede (leste) tem o sul à esquerda
		local yc = lin == 0 and Y + 6.9 or Y + 3.1
		local p = part(cartoes, "Cartao_" .. i, Vector3.new(4.8, 3.4, 0.2), face(Vector3.new(XP, yc, z), OESTE), WHITE)
		p:SetAttribute("Termo", item[1])
		local fr = frame(surface(p, 50), { Name = "Fundo", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE })
		contorno(fr, cores[item[3]]:Lerp(INK, 0.3), 4)
		frame(fr, { Size = UDim2.fromScale(1, 0.08), BackgroundColor3 = cores[item[3]] })
		label(fr, { Position = UDim2.fromScale(0.05, 0.12), Size = UDim2.fromScale(0.9, 0.3), Text = item[1], Font = Enum.Font.GothamBold })
		limite(label(fr, { Position = UDim2.fromScale(0.06, 0.46), Size = UDim2.fromScale(0.88, 0.48), Text = item[2] }), 26)
	end
end

-- ===== B10 (S3): mirante (passarela elevada logo depois da entrada das trilhas, cruzando as 4) =====
function X.mirante(bib)
	local m = novo(bib, "Model", "Mirante")
	local XC, LARG, DECK = -94, 5, 12       -- passarela x -96,5..-91,5; piso a 12 studs do chão
	local Z0, Z1 = 9, 139.5
	local topo = Y + DECK
	madeira(m, "Piso", Vector3.new(LARG, 0.6, Z1 - Z0), CFrame.new(XC, topo - 0.3, (Z0 + Z1) / 2))
	for _, z in ipairs({ 11, 44, 74, 104, 137 }) do
		madeira(m, "Coluna", Vector3.new(1, DECK - 0.6, 1), CFrame.new(XC, Y + (DECK - 0.6) / 2, z))
	end
	-- guarda-corpos (vidro + corrimão); abertura no lado leste para a escada (z 134..139)
	local function guarda(x, z0, z1)
		local len = z1 - z0
		part(m, "Vidro", Vector3.new(0.15, 2.8, len), CFrame.new(x, topo + 1.4, (z0 + z1) / 2), Color3.fromRGB(200, 225, 235), { mat = Enum.Material.Glass, transp = 0.6, semSombra = true })
		madeira(m, "Corrimao", Vector3.new(0.35, 0.3, len), CFrame.new(x, topo + 2.95, (z0 + z1) / 2))
	end
	guarda(XC - LARG / 2 + 0.1, Z0, Z1)
	guarda(XC + LARG / 2 - 0.1, Z0, 134)
	part(m, "VidroSul", Vector3.new(LARG, 2.8, 0.15), CFrame.new(XC, topo + 1.4, Z0 + 0.1), Color3.fromRGB(200, 225, 235), { mat = Enum.Material.Glass, transp = 0.6, semSombra = true })
	part(m, "VidroNorte", Vector3.new(LARG, 2.8, 0.15), CFrame.new(XC, topo + 1.4, Z1 - 0.1), Color3.fromRGB(200, 225, 235), { mat = Enum.Material.Glass, transp = 0.6, semSombra = true })
	-- escada junto da parede norte: sobe de leste (x -65) para oeste até a passarela (x -91,5)
	local esc = Instance.new("Model"); esc.Name = "Escada"; esc.Parent = m
	local N, XA, XB, ZE0, ZE1 = 15, -65, XC + LARG / 2, 134, 139
	local passo = (XA - XB) / N
	for i = 1, N do
		local h = DECK * i / N
		madeira(esc, "Degrau", Vector3.new(passo, h, ZE1 - ZE0), CFrame.new(XA - (i - 0.5) * passo, Y + h / 2, (ZE0 + ZE1) / 2))
	end
	for _, zr in ipairs({ ZE0 + 0.1, ZE1 - 0.1 }) do
		local a, b = Vector3.new(XA, Y + DECK / N + 3, zr), Vector3.new(XB, topo + 3, zr)
		local abaixo = Vector3.new(0, 1.45, 0)
		madeira(esc, "Corrimao", Vector3.new(0.3, 0.3, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b))
		part(esc, "VidroEscada", Vector3.new(0.15, 2.8, (b - a).Magnitude), CFrame.lookAt((a + b) / 2 - abaixo, b - abaixo),
			Color3.fromRGB(200, 225, 235), { mat = Enum.Material.Glass, transp = 0.6, semSombra = true })
	end
	-- placa na parede norte, vista do saguão
	local pl = part(m, "Placa", Vector3.new(9, 2, 0.2), face(Vector3.new(-68, Y + 10, 143.0 - 0.1), SUL), WHITE)
	label(frame(surface(pl, 40), { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE }),
		{ Position = UDim2.fromScale(0.03, 0.1), Size = UDim2.fromScale(0.94, 0.8), Text = "MIRANTE: suba a escada para ver as 4 trilhas de cima", Font = Enum.Font.GothamBold })
end

-- ===== B11 (S7): ambiente de biblioteca =====
function X.alturaParedes(bib)
	for _, p in ipairs(bib.Paredes:GetChildren()) do
		if p.Name == "ParedeLesteTopo" then -- parede acima da porta (a porta vai até 11 studs)
			p.Size = Vector3.new(p.Size.X, ALTURA - 11, p.Size.Z)
			p.Position = Vector3.new(p.Position.X, Y + 11 + (ALTURA - 11) / 2, p.Position.Z)
		else
			p.Size = Vector3.new(p.Size.X, ALTURA, p.Size.Z)
			p.Position = Vector3.new(p.Position.X, Y + ALTURA / 2, p.Position.Z)
		end
	end
end

local LIVROS = {
	Color3.fromRGB(176, 74, 64), Color3.fromRGB(70, 110, 150), Color3.fromRGB(92, 140, 96), Color3.fromRGB(200, 160, 80),
	Color3.fromRGB(120, 90, 140), Color3.fromRGB(222, 212, 190), Color3.fromRGB(150, 100, 70), Color3.fromRGB(64, 84, 96),
}

local function fileira(parent, rnd, x0, x1, zFace, sentido, yBase, alturaMax, aoLongoZ)
	-- livros de pé numa prateleira; aoLongoZ = prateleira corre no eixo Z (estante oeste)
	local t = x0
	while t < x1 - 0.5 do
		local w = rnd:NextNumber(0.5, 1.3)
		local h = rnd:NextNumber(alturaMax * 0.7, alturaMax)
		local cor = LIVROS[rnd:NextInteger(1, #LIVROS)]
		local centro = t + w / 2
		if aoLongoZ then
			part(parent, "Livros", Vector3.new(0.35, h, w), CFrame.new(zFace + sentido * 0.12, yBase + h / 2, centro), cor, { deco = true })
		else
			part(parent, "Livros", Vector3.new(w, h, 0.35), CFrame.new(centro, yBase + h / 2, zFace + sentido * 0.12), cor, { deco = true })
		end
		t += w + rnd:NextNumber(0, 0.12)
	end
end

function X.ambiente(bib, root)
	local amb = novo(bib, "Model", "Ambiente")
	local rnd = Random.new(42)
	-- estantes com livros: divisórias (as duas faces) e estante oeste (face leste)
	local livros = Instance.new("Folder"); livros.Name = "Livros"; livros.Parent = amb
	for _, d in ipairs(bib.Estantes:GetChildren()) do
		local lote = Instance.new("Folder"); lote.Name = d.Name
		if d.Name:match("^Divisoria") then
			local x0, x1 = d.Position.X - d.Size.X / 2 + 1, d.Position.X + d.Size.X / 2 - 1
			for _, s in ipairs({ -1, 1 }) do
				local zFace = d.Position.Z + s * d.Size.Z / 2
				for i, yb in ipairs({ Y + 0.2, Y + 2.5, Y + 4.8 }) do
					madeira(lote, "Prateleira", Vector3.new(x1 - x0, 0.15, 0.45), CFrame.new((x0 + x1) / 2, yb - 0.08, zFace + s * 0.2))
					fileira(lote, rnd, x0, x1, zFace, s, yb, 1.9, false)
				end
			end
		else -- EstanteOeste: prateleiras ao longo de Z, livros na face leste
			local z0, z1 = d.Position.Z - d.Size.Z / 2 + 1, d.Position.Z + d.Size.Z / 2 - 1
			local xFace = d.Position.X + d.Size.X / 2
			for _, yb in ipairs({ Y + 0.2, Y + 2.4, Y + 4.6, Y + 6.8 }) do
				madeira(lote, "Prateleira", Vector3.new(0.45, 0.15, z1 - z0), CFrame.new(xFace + 0.2, yb - 0.08, (z0 + z1) / 2))
				fileira(lote, rnd, z0, z1, xFace, 1, yb, 1.9, true)
			end
		end
		lote.Parent = livros
		task.wait()
	end
	-- teto com claraboias sobre as trilhas (o vidro não faz sombra)
	local teto = Instance.new("Folder"); teto.Name = "Teto"; teto.Parent = amb
	X.alturaParedes(bib)
	local XA, XB, ZA, ZB, YT = -210, -60, 4, 144, Y + ALTURA + 0.2
	local CL0, CL1 = -100, -190
	local faixas = {}
	for _, t in ipairs(X.TRILHAS) do table.insert(faixas, { t.zc - 5, t.zc + 5 }) end
	table.sort(faixas, function(a, b) return a[1] < b[1] end)
	local corTeto = Color3.fromRGB(246, 243, 236)
	local z = ZA
	for _, f in ipairs(faixas) do
		part(teto, "Forro", Vector3.new(XB - XA, 0.4, f[1] - z), CFrame.new((XA + XB) / 2, YT, (z + f[1]) / 2), corTeto)
		part(teto, "Forro", Vector3.new(XB - CL0, 0.4, 10), CFrame.new((XB + CL0) / 2, YT, f[1] + 5), corTeto)
		part(teto, "Forro", Vector3.new(CL1 - XA, 0.4, 10), CFrame.new((CL1 + XA) / 2, YT, f[1] + 5), corTeto)
		part(teto, "Claraboia", Vector3.new(CL0 - CL1, 0.3, 10), CFrame.new((CL0 + CL1) / 2, YT, f[1] + 5), Color3.fromRGB(215, 235, 245), { mat = Enum.Material.Glass, transp = 0.55, semSombra = true })
		z = f[2]
	end
	part(teto, "Forro", Vector3.new(XB - XA, 0.4, ZB - z), CFrame.new((XA + XB) / 2, YT, (z + ZB) / 2), corTeto)
	for x = -75, -195, -15 do
		madeira(teto, "Viga", Vector3.new(0.8, 0.8, ZB - ZA), CFrame.new(x, YT - 0.6, (ZA + ZB) / 2))
	end
	-- luminárias pendentes: 3 por trilha + 4 no saguão
	local lum = Instance.new("Folder"); lum.Name = "Luminarias"; lum.Parent = amb
	local pontos = {}
	for _, t in ipairs(X.TRILHAS) do for _, x in ipairs({ -115, -145, -175 }) do table.insert(pontos, Vector3.new(x, 0, t.zc)) end end
	for _, zz in ipairs({ 20, 50, 98, 128 }) do table.insert(pontos, Vector3.new(-74, 0, zz)) end
	for _, p in ipairs(pontos) do
		local yb = Y + 17
		part(lum, "Cabo", Vector3.new(0.12, YT - yb, 0.12), CFrame.new(p.X, (YT + yb) / 2, p.Z), INK, { deco = true })
		part(lum, "Cupula", Vector3.new(2.4, 0.7, 2.4), CFrame.new(p.X, yb, p.Z), Color3.fromRGB(70, 90, 80), { deco = true })
		local l = part(lum, "Lampada", Vector3.new(1, 1, 1), CFrame.new(p.X, yb - 0.55, p.Z), Color3.fromRGB(255, 240, 210), { deco = true, mat = Enum.Material.Neon, shape = Enum.PartType.Ball })
		local luz = Instance.new("PointLight"); luz.Range = 20; luz.Brightness = 1.2; luz.Color = Color3.fromRGB(255, 236, 205); luz.Parent = l
	end
	-- mesas de leitura no saguão (com assentos)
	local mesas = Instance.new("Folder"); mesas.Name = "MesasLeitura"; mesas.Parent = amb
	for _, c in ipairs({ Vector3.new(-74, 0, 22), Vector3.new(-74, 0, 121) }) do
		local m = Instance.new("Model"); m.Name = "Mesa"; m.Parent = mesas
		madeira(m, "Tampo", Vector3.new(3.6, 0.3, 7.5), CFrame.new(c.X, Y + 2.75, c.Z))
		for _, s in ipairs({ { -1.5, -3.4 }, { -1.5, 3.4 }, { 1.5, -3.4 }, { 1.5, 3.4 } }) do
			madeira(m, "Perna", Vector3.new(0.3, 2.6, 0.3), CFrame.new(c.X + s[1], Y + 1.3, c.Z + s[2]))
		end
		for _, lado in ipairs({ -1, 1 }) do
			for _, dz in ipairs({ -1.8, 1.8 }) do
				local pos = Vector3.new(c.X + lado * 2.9, Y + 1.4, c.Z + dz)
				part(m, "Assento", Vector3.new(2, 0.5, 2), face(pos, Vector3.new(-lado, 0, 0)), Color3.fromRGB(150, 110, 80), { cls = "Seat", mat = Enum.Material.Wood })
				madeira(m, "Encosto", Vector3.new(2, 2, 0.3), face(pos + Vector3.new(lado * 0.9, 1.1, 0), Vector3.new(-lado, 0, 0)))
				madeira(m, "PernaCadeira", Vector3.new(1.4, 1.15, 1.4), CFrame.new(pos.X, Y + 0.58, pos.Z))
			end
		end
	end
	-- vasos fora do caminho da escada e do glossário
	local vasos = root.Ambientacao.Biblioteca:GetChildren()
	local destinos = { Vector3.new(-84, 0, 9), Vector3.new(-63, 0, 127), Vector3.new(-84, 0, 44), Vector3.new(-63, 0, 98) }
	for i, v in ipairs(vasos) do
		if destinos[i] and v:IsA("Model") then
			local cf = v:GetPivot()
			v:PivotTo(CFrame.new(destinos[i].X, cf.Position.Y, destinos[i].Z))
		end
	end
end

function X.tudo()
	local root = workspace.LearningModelingLanguage
	local bib = root.Biblioteca
	X.placas(bib)
	X.resumos(bib)
	X.miniaturas(bib)
	X.glossario(bib)
	X.mirante(bib)
	X.ambiente(bib, root)
	return true
end

return X
