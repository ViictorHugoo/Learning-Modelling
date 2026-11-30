-- TrailBuilder (ferramenta de edição, P-30): monta a trilha física de um diagrama a partir de dados.
-- Coordenadas da trilha: u = distância a partir da entrada (para oeste, -X); v = deslocamento lateral (+Z).
local B = {}

local Y = 0.5
local INK = Color3.fromRGB(55, 65, 75)
local WHITE = Color3.fromRGB(252, 251, 248)
local TEXT = Color3.fromRGB(40, 55, 50)
local WOOD = Color3.fromRGB(196, 164, 124)

local function W(l, u, v, y) return Vector3.new(l.x0 - u, y or Y, l.zc + v) end
local function faceEast(pos) return CFrame.lookAt(pos, pos + Vector3.new(1, 0, 0)) end

local function part(parent, name, size, cf, color, opts)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if opts and opts.shape then p.Shape = opts.shape end
	p.Size = size; p.CFrame = cf; p.Color = color
	if opts then
		if opts.semColisao then p.CanCollide = false; p.CanQuery = false; p.CanTouch = false end
		if opts.transp then p.Transparency = opts.transp end
		if opts.mat then p.Material = opts.mat end
	end
	p.Parent = parent
	return p
end

local function label(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1; t.TextColor3 = TEXT
	t.Font = Enum.Font.GothamMedium; t.TextScaled = true; t.TextWrapped = true
	for k, v in pairs(props) do t[k] = v end
	t.Parent = parent
	return t
end

local function surface(p, pps)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = pps or 60
	sg.LightInfluence = 0
	sg.Parent = p
	return sg
end

local function billboard(parent, pos, texto, opts)
	local a = part(parent, "Rotulo", Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), WHITE, { semColisao = true, transp = 1 })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset((opts and opts.w) or 150, (opts and opts.h) or 28)
	bb.MaxDistance = (opts and opts.dist) or 20
	bb.LightInfluence = 0
	local t = label(bb, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.1, BackgroundColor3 = WHITE,
		Text = texto, Font = (opts and opts.bold) and Enum.Font.GothamBold or Enum.Font.GothamMedium })
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 6)
	bb.Parent = a
	return a
end

-- ===== Nós =====
local NOS = {}

function NOS.classe(m, l, n)
	local w, h, th = 4.6, 5.6, 0.5
	local pos = W(l, n.u, n.v, Y + 1.0 + h / 2)
	part(m, "Base", Vector3.new(w + 0.4, 0.6, th + 0.8), CFrame.new(W(l, n.u, n.v, Y + 0.3)), WOOD, { mat = Enum.Material.Wood })
	part(m, "Suporte", Vector3.new(0.5, 0.5, 0.5), CFrame.new(W(l, n.u, n.v, Y + 0.85)), WOOD, { mat = Enum.Material.Wood })
	local p = part(m, "Classe", Vector3.new(w, h, th), faceEast(pos), WHITE)
	local sg = surface(p, 60)
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = WHITE; fr.Parent = sg
	local st = Instance.new("UIStroke"); st.Color = l.cor:Lerp(INK, 0.35); st.Thickness = 8; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = fr
	label(fr, { Position = UDim2.fromScale(0.05, 0.02), Size = UDim2.fromScale(0.9, 0.17), Text = n.nome, Font = Enum.Font.GothamBold })
	local function linha(y) local d = Instance.new("Frame"); d.Position = UDim2.fromScale(0, y); d.Size = UDim2.new(1, 0, 0, 5); d.BackgroundColor3 = l.cor:Lerp(INK, 0.35); d.BorderSizePixel = 0; d.Parent = fr end
	linha(0.21); linha(0.6)
	label(fr, { Position = UDim2.fromScale(0.06, 0.24), Size = UDim2.fromScale(0.9, 0.33), Text = table.concat(n.atributos or {}, "\n"), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
	label(fr, { Position = UDim2.fromScale(0.06, 0.63), Size = UDim2.fromScale(0.9, 0.33), Text = table.concat(n.operacoes or {}, "\n"), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
	return th / 2, w / 2
end

function NOS.ator(m, l, n)
	part(m, "Cabeca", Vector3.new(1.4, 1.4, 1.4), CFrame.new(W(l, n.u, n.v, Y + 5.6)), INK, { shape = Enum.PartType.Ball })
	part(m, "Tronco", Vector3.new(0.45, 2.2, 0.45), CFrame.new(W(l, n.u, n.v, Y + 3.8)), INK)
	part(m, "Bracos", Vector3.new(0.4, 0.4, 2.4), CFrame.new(W(l, n.u, n.v, Y + 4.2)), INK)
	part(m, "PernaA", Vector3.new(0.4, 2.7, 0.4), CFrame.new(W(l, n.u, n.v - 0.45, Y + 1.4)) * CFrame.Angles(math.rad(-12), 0, 0), INK)
	part(m, "PernaB", Vector3.new(0.4, 2.7, 0.4), CFrame.new(W(l, n.u, n.v + 0.45, Y + 1.4)) * CFrame.Angles(math.rad(12), 0, 0), INK)
	billboard(m, W(l, n.u, n.v, Y + 7.2), n.nome, { bold = true, w = 130, h = 30, dist = 28 })
	return 0.7, 1.3
end

function NOS.caso(m, l, n)
	local w, h, th = 4.4, 2.6, 0.5
	local p = part(m, "Caso", Vector3.new(w, h, th), faceEast(W(l, n.u, n.v, Y + 3.2)), l.cor:Lerp(WHITE, 0.55))
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Parent = p
	label(surface(p, 60), { Position = UDim2.fromScale(0.14, 0.18), Size = UDim2.fromScale(0.72, 0.64), Text = n.nome, Font = Enum.Font.GothamBold })
	part(m, "Suporte", Vector3.new(0.35, 2.0, 0.35), CFrame.new(W(l, n.u, n.v, Y + 1.0)), WOOD, { mat = Enum.Material.Wood })
	return th / 2, w / 2
end

function NOS.participante(m, l, n)
	local w, h, th = 2.7, 1.6, 0.4
	local p = part(m, "Participante", Vector3.new(w, h, th), faceEast(W(l, n.u, n.v, Y + 3.6)), WHITE)
	local sg = surface(p, 70)
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = WHITE; fr.Parent = sg
	local st = Instance.new("UIStroke"); st.Color = l.cor:Lerp(INK, 0.35); st.Thickness = 6; st.Parent = fr
	label(fr, { Position = UDim2.fromScale(0.05, 0.1), Size = UDim2.fromScale(0.9, 0.8), Text = n.nome, Font = Enum.Font.GothamBold })
	part(m, "Suporte", Vector3.new(0.3, 2.8, 0.3), CFrame.new(W(l, n.u, n.v, Y + 1.4)), WOOD, { mat = Enum.Material.Wood })
	return th / 2, w / 2
end

function NOS.acao(m, l, n)
	local w, h, th = 4.4, 2.2, 0.3
	local p = part(m, "Acao", Vector3.new(w, h, th), faceEast(W(l, n.u, n.v, Y + 2.9)), WHITE, { transp = 1 })
	local sg = surface(p, 60)
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = WHITE; fr.Parent = sg
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0.35, 0)
	local st = Instance.new("UIStroke"); st.Color = l.cor:Lerp(INK, 0.35); st.Thickness = 7; st.Parent = fr
	label(fr, { Position = UDim2.fromScale(0.1, 0.12), Size = UDim2.fromScale(0.8, 0.76), Text = n.nome, Font = Enum.Font.GothamBold })
	part(m, "Suporte", Vector3.new(0.3, 1.8, 0.3), CFrame.new(W(l, n.u, n.v, Y + 0.9)), WOOD, { mat = Enum.Material.Wood })
	return th / 2, w / 2
end

function NOS.decisao(m, l, n)
	part(m, "Losango", Vector3.new(2.2, 2.2, 0.35), faceEast(W(l, n.u, n.v, Y + 2.6)) * CFrame.Angles(0, 0, math.rad(45)), l.cor:Lerp(WHITE, 0.4))
	part(m, "Suporte", Vector3.new(0.3, 1.1, 0.3), CFrame.new(W(l, n.u, n.v, Y + 0.55)), WOOD, { mat = Enum.Material.Wood })
	return 0.25, 1.6
end

function NOS.inicio(m, l, n)
	part(m, "NoInicial", Vector3.new(1.4, 1.4, 1.4), CFrame.new(W(l, n.u, n.v, Y + 1.6)), INK, { shape = Enum.PartType.Ball })
	part(m, "Suporte", Vector3.new(0.3, 0.9, 0.3), CFrame.new(W(l, n.u, n.v, Y + 0.45)), WOOD)
	return 0.7, 0.7
end

function NOS.fim(m, l, n)
	part(m, "NoFinal", Vector3.new(1.0, 1.0, 1.0), CFrame.new(W(l, n.u, n.v, Y + 1.6)), INK, { shape = Enum.PartType.Ball })
	part(m, "Anel", Vector3.new(1.9, 1.9, 1.9), CFrame.new(W(l, n.u, n.v, Y + 1.6)), WHITE, { shape = Enum.PartType.Ball, transp = 0.55 })
	part(m, "Suporte", Vector3.new(0.3, 0.7, 0.3), CFrame.new(W(l, n.u, n.v, Y + 0.35)), WOOD)
	return 0.95, 0.95
end

function NOS.barra(m, l, n)
	local len = n.comprimento or 8
	part(m, "Barra", Vector3.new(len, 0.6, 0.45), faceEast(W(l, n.u, n.v, Y + 1.4)), INK)
	part(m, "SuporteA", Vector3.new(0.3, 1.1, 0.3), CFrame.new(W(l, n.u, n.v - len / 2 + 0.5, Y + 0.55)), WOOD)
	part(m, "SuporteB", Vector3.new(0.3, 1.1, 0.3), CFrame.new(W(l, n.u, n.v + len / 2 - 0.5, Y + 0.55)), WOOD)
	return 0.25, len / 2
end

function NOS.ponto(m, l, n)
	return 0.05, 0.05
end

-- ===== Arestas (desenhadas no piso) =====
local function seg(parent, a, b, largura, cor)
	local d = b - a
	local L = d.Magnitude
	if L < 0.05 then return end
	part(parent, "Linha", Vector3.new(largura, 0.06, L), CFrame.lookAt((a + b) / 2, b), cor, { semColisao = true })
end

local function linha(parent, a, b, tracejada, largura, cor)
	largura = largura or 0.3; cor = cor or INK
	if not tracejada then return seg(parent, a, b, largura, cor) end
	local d = b - a; local L = d.Magnitude; local u = d.Unit
	local t = 0
	while t < L do
		local t2 = math.min(t + 0.9, L)
		seg(parent, a + u * t, a + u * t2, largura, cor)
		t = t2 + 0.6
	end
end

local function rot(v, ang)
	local c, s = math.cos(ang), math.sin(ang)
	return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
end

local function ponta(parent, tip, dir, tipo)
	local back = -dir
	local a1 = tip + rot(back, math.rad(28)) * 1.1
	local a2 = tip + rot(back, math.rad(-28)) * 1.1
	if tipo == "aberta" then
		seg(parent, tip, a1, 0.3, INK); seg(parent, tip, a2, 0.3, INK)
	elseif tipo == "cheia" then
		seg(parent, tip, a1, 0.42, INK); seg(parent, tip, a2, 0.42, INK)
		seg(parent, tip + back * 0.2, tip + back * 0.85, 0.75, INK)
	elseif tipo == "triangulo" then
		seg(parent, tip, a1, 0.3, INK); seg(parent, tip, a2, 0.3, INK); seg(parent, a1, a2, 0.3, INK)
	end
end

local function losango(parent, pos, dir, cheio)
	local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, math.rad(45), 0)
	if cheio then
		part(parent, "Losango", Vector3.new(0.85, 0.07, 0.85), cf, INK, { semColisao = true })
	else
		part(parent, "LosangoBorda", Vector3.new(0.95, 0.06, 0.95), cf, INK, { semColisao = true })
		part(parent, "Losango", Vector3.new(0.7, 0.08, 0.7), cf, WHITE, { semColisao = true })
	end
end

local ESTILO = {
	associacao = { tr = false }, generalizacao = { tr = false, fim = "triangulo" },
	composicao = { tr = false, inicio = "cheio" }, agregacao = { tr = false, inicio = "vazio" },
	dependencia = { tr = true, fim = "aberta" }, include = { tr = true, fim = "aberta" },
	extend = { tr = true, fim = "aberta" }, mensagem = { tr = false, fim = "cheia" },
	retorno = { tr = true, fim = "aberta" }, fluxo = { tr = false, fim = "aberta" },
}

local function borda(no, de)
	local c = Vector3.new(no.pos.X, 0, no.pos.Z)
	local d = c - Vector3.new(de.X, 0, de.Z)
	if d.Magnitude < 0.01 then return no.pos end
	local un = d.Unit
	-- meia-extensão no mundo: hu ao longo de X, hv ao longo de Z
	local sx = math.abs(un.X) > 1e-4 and no.hu / math.abs(un.X) or math.huge
	local sz = math.abs(un.Z) > 1e-4 and no.hv / math.abs(un.Z) or math.huge
	local s = math.min(sx, sz) + 0.15
	return Vector3.new(c.X - un.X * s, Y + 0.06, c.Z - un.Z * s)
end

-- ===== Construção =====
function B.construir(trilha, l, dados, cfg)
	for _, nome in ipairs({ "Diagrama", "Checkpoints" }) do
		local o = trilha:FindFirstChild(nome); if o then o:Destroy() end
	end
	local diag = Instance.new("Model"); diag.Name = "Diagrama"
	local nos = {}
	for _, n in ipairs(dados.nos or {}) do
		local m = Instance.new("Model"); m.Name = n.id
		m:SetAttribute("Tipo", n.tipo); m:SetAttribute("Nome", n.nome or n.id)
		local hu, hv = NOS[n.tipo](m, l, n)
		m.Parent = diag
		nos[n.id] = { pos = W(l, n.u, n.v), hu = hu, hv = hv }
	end
	local arestas = Instance.new("Folder"); arestas.Name = "Arestas"; arestas.Parent = diag
	for i, e in ipairs(dados.arestas or {}) do
		local f = Instance.new("Folder"); f.Name = string.format("%02d_%s", i, e.tipo); f.Parent = arestas
		local est = ESTILO[e.tipo]
		local A, Bn = nos[e.de], nos[e.para]
		local pts = {}
		local meio = {}
		for _, p in ipairs(e.via or {}) do table.insert(meio, W(l, p[1], p[2], Y + 0.06)) end
		local primeiroAlvo = meio[1] or Bn.pos
		table.insert(pts, borda(A, primeiroAlvo))
		for _, p in ipairs(meio) do table.insert(pts, p) end
		table.insert(pts, borda(Bn, pts[#pts]))
		for k = 1, #pts - 1 do linha(f, pts[k], pts[k + 1], est.tr) end
		local dirFim = (pts[#pts] - pts[#pts - 1]).Unit
		local dirIni = (pts[2] - pts[1]).Unit
		if est.fim then ponta(f, pts[#pts], dirFim, est.fim) end
		if est.inicio then losango(f, pts[1] + dirIni * 0.55, dirIni, est.inicio == "cheio") end
		if e.rotulo then
			local p = e.rotuloEm and W(l, e.rotuloEm[1], e.rotuloEm[2], Y + 1.2) or ((pts[1] + pts[#pts]) / 2 + Vector3.new(0, 1.2, 0))
			billboard(f, p, e.rotulo, { w = 170, dist = 20 })
		end
		local lado = Vector3.new(-dirIni.Z, 0, dirIni.X) * 0.9
		if e.multDe then billboard(f, pts[1] + dirIni * 1.6 + lado + Vector3.new(0, 0.9, 0), e.multDe, { w = 60, h = 24, dist = 16 }) end
		local ladoF = Vector3.new(-dirFim.Z, 0, dirFim.X) * 0.9
		if e.multPara then billboard(f, pts[#pts] - dirFim * 1.6 + ladoF + Vector3.new(0, 0.9, 0), e.multPara, { w = 60, h = 24, dist = 16 }) end
	end
	local deco = Instance.new("Folder"); deco.Name = "Decoracao"; deco.Parent = diag
	for _, d in ipairs(dados.linhas or {}) do
		linha(deco, W(l, d.de[1], d.de[2], Y + 0.06), W(l, d.para[1], d.para[2], Y + 0.06), d.tracejada, d.largura, d.cor)
	end
	for _, fx in ipairs(dados.faixas or {}) do
		local a, b = W(l, fx.de[1], fx.de[2], Y + 0.015), W(l, fx.para[1], fx.para[2], Y + 0.015)
		part(deco, "Ativacao", Vector3.new(fx.largura or 0.9, 0.03, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), fx.cor or Color3.fromRGB(196, 205, 216), { semColisao = true })
	end
	for _, r in ipairs(dados.retangulos or {}) do
		local u0, u1, v0, v1 = r.u0, r.u1, r.v0, r.v1
		local c = { {u0, v0}, {u1, v0}, {u1, v1}, {u0, v1} }
		for k = 1, 4 do
			local a, b = c[k], c[k % 4 + 1]
			linha(deco, W(l, a[1], a[2], Y + 0.06), W(l, b[1], b[2], Y + 0.06), r.tracejada, 0.35, r.cor)
		end
		if r.rotulo then billboard(deco, W(l, r.rotuloEm[1], r.rotuloEm[2], Y + 1.4), r.rotulo, { bold = true, w = 190, h = 30, dist = 60 }) end
	end
	for _, t in ipairs(dados.textos or {}) do
		billboard(deco, W(l, t.u, t.v, Y + (t.y or 1.2)), t.texto, { w = t.w or 150, bold = t.bold })
	end
	diag.Parent = trilha

	-- Checkpoints: painéis só de leitura (P-34), com todo o conteúdo visível
	local cps = Instance.new("Folder"); cps.Name = "Checkpoints"
	local conteudo = {}
	for i, c in ipairs(cfg.trilha.checkpoints) do conteudo[c.id] = { ordem = i, dados = c } end
	for _, c in ipairs(dados.checkpoints) do
		local info = conteudo[c.id]
		local erro = info.dados.tipo == "erro"
		local m = Instance.new("Model"); m.Name = "Checkpoint_" .. c.id
		m:SetAttribute("Diagrama", cfg.id); m:SetAttribute("CheckpointId", c.id)
		m:SetAttribute("Ordem", info.ordem); m:SetAttribute("Tipo", erro and "erro" or "conteudo")
		part(m, "Base", Vector3.new(2.4, 0.4, 2.4), CFrame.new(W(l, c.u, c.v, Y + 0.2)), WOOD, { mat = Enum.Material.Wood })
		part(m, "Poste", Vector3.new(0.5, 2.2, 0.5), CFrame.new(W(l, c.u, c.v, Y + 1.4)), WOOD, { mat = Enum.Material.Wood })
		local painel = part(m, "Painel", Vector3.new(6.4, 6.8, 0.25), faceEast(W(l, c.u, c.v, Y + 2.5 + 3.4)), WHITE)
		local sg = surface(painel, 45); sg.Name = "Tela"
		local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = WHITE; fr.Parent = sg
		local corTopo = erro and Color3.fromRGB(236, 170, 160) or l.cor
		local topo = Instance.new("Frame"); topo.Name = "Topo"; topo.Size = UDim2.fromScale(1, 0.14); topo.BackgroundColor3 = corTopo; topo.BorderSizePixel = 0; topo.Parent = fr
		label(topo, { Name = "Titulo", Position = UDim2.fromScale(0.04, 0.08), Size = UDim2.fromScale(0.92, 0.84),
			Text = (erro and "ERRO COMUM" or ("PONTO " .. info.ordem)) .. ": " .. info.dados.titulo:gsub("^Erro comum: ", ""), Font = Enum.Font.GothamBold })
		local corpo = label(fr, { Name = "Corpo", Position = UDim2.fromScale(0.05, 0.17), Size = UDim2.fromScale(0.9, 0.8),
			Text = table.concat(info.dados.paginas, "\n\n"), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
		local lim = Instance.new("UITextSizeConstraint"); lim.MaxTextSize = 24; lim.Parent = corpo
		m.Parent = cps
	end
	cps.Parent = trilha
	return #dados.checkpoints
end

return B
