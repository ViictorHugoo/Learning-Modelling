-- DesafiosBuilder (ferramenta de edição, D01, D07, P-38): monta a planta das 4 salas de desafio.
-- Corredor no sentido +Z: [Entrada] → [Pergunta 1] → [Pergunta 2] → [Pergunta 3] → [Montagem] → [Prêmio e saída].
-- Da montagem ao prêmio e do prêmio à ala, o jogador vai por teletransporte (validado no servidor).
-- Reaproveita as salas da L09 (piso, parede sul, porta "Voltar", placa) e é idempotente: pode ser rodado de novo.
-- Uso (barra de comandos do Studio): require(game.ServerStorage.Ferramentas.DesafiosBuilder).todas()
local B = {}

-- Salas ampliadas em 18/11/2026 (pedido do autor): 56 de largura, 70 entre centros, perguntas a cada 26 studs
local CX = { Classes = 105, CasosDeUso = 35, Sequencia = -35, Atividades = -105 } -- centro x de cada sala
local Z0 = 319              -- face interna da parede sul (entrada)
local ZQ = { 345, 371, 397 } -- centro das 3 paredes de pergunta
local ZP = 453              -- parede entre a montagem e o prêmio
local ZN = 479              -- face interna da parede norte (fim da sala do prêmio)
local H = 24                -- altura das paredes
local Y0 = 0.4              -- topo do piso
local LARG = 56             -- largura interna
local PORTA = Vector3.new(9, 11, 1)
local XPORTAS = { -18, 0, 18 }

local PAREDE = Color3.fromRGB(245, 242, 236)
local MADEIRA = Color3.fromRGB(196, 164, 124)
local PORTA_COR = Color3.fromRGB(222, 205, 178)
local BRANCO = Color3.fromRGB(252, 251, 248)
local TEXTO = Color3.fromRGB(40, 55, 50)

local function part(parent, name, size, cf, color, opts)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true
	p.Material = (opts and opts.mat) or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size; p.CFrame = cf; p.Color = color
	if opts and opts.semColisao then p.CanCollide = false; p.CanQuery = false; p.CanTouch = false end
	if opts and opts.transp then p.Transparency = opts.transp end
	p.Parent = parent
	return p
end

-- Frente da peça voltada para o sul (-Z): quem vem da entrada lê a face Front
local function paraSul(pos) return CFrame.lookAt(pos, pos + Vector3.new(0, 0, -1)) end

local function texto(p, linhas, pps)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = pps or 40
	sg.LightInfluence = 0
	local n = #linhas
	for i, l in ipairs(linhas) do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.9, 0.8 / n)
		t.Position = UDim2.fromScale(0.05, 0.1 + (i - 1) * 0.8 / n)
		t.Font = l.bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
		t.TextScaled = true; t.TextWrapped = true
		t.TextColor3 = l.cor or TEXTO
		t.Text = l.texto
		t.Parent = sg
	end
	sg.Parent = p
	return sg
end

-- Parede que atravessa a sala, com aberturas centradas nos x informados (relativos ao centro)
local function paredeComVaos(parent, nome, cx, z, vaos, largVao, altVao, cor)
	local m = Instance.new("Model")
	m.Name = nome
	local xs = { -LARG / 2 }
	for _, dx in ipairs(vaos) do
		table.insert(xs, dx - largVao / 2)
		table.insert(xs, dx + largVao / 2)
	end
	table.insert(xs, LARG / 2)
	for i = 1, #xs, 2 do
		local a, b = xs[i], xs[i + 1]
		if b - a > 0.05 then
			part(m, "Trecho", Vector3.new(b - a, altVao, 1), CFrame.new(cx + (a + b) / 2, Y0 + altVao / 2, z), cor or PAREDE)
		end
	end
	part(m, "Topo", Vector3.new(LARG, H - altVao, 1), CFrame.new(cx, Y0 + altVao + (H - altVao) / 2, z), cor or PAREDE)
	for _, dx in ipairs(vaos) do
		part(m, "Batente", Vector3.new(largVao + 0.6, 0.6, 1.2), CFrame.new(cx + dx, Y0 + altVao + 0.3, z), MADEIRA, { mat = Enum.Material.Wood })
	end
	m.Parent = parent
	return m
end

-- Montagem individual (D07): quadro com o esqueleto do diagrama, encaixes (?), mesa com as peças e botões.
-- O que cada jogador encaixou é desenhado só no cliente dele (MontagemClient); aqui fica o que é igual para todos.
local ESC = 1.25               -- escala do quadro sobre as coordenadas de Montagens (feitas para 36 x 14)
local QW, QH = 36 * ESC, 14 * ESC -- tamanho do quadro
local ZQUADRO = ZP - 8         -- quadro, de frente para o sul
local ZMESA = ZP - 21          -- mesa das peças
local LMESA = 42               -- comprimento da mesa
local LINHA = Color3.fromRGB(55, 65, 75)
local ENCAIXE = Color3.fromRGB(246, 236, 200)

local function clicavel(p)
	local cd = Instance.new("ClickDetector")
	cd.MaxActivationDistance = 40
	cd.Parent = p
	return cd
end

local function caixaGui(sg, u, v, w, h, pps, borda)
	local f = Instance.new("Frame")
	f.Position = UDim2.fromOffset(u * pps, v * pps)
	f.Size = UDim2.fromOffset(w * pps, h * pps)
	f.BackgroundColor3 = BRANCO
	f.BackgroundTransparency = borda and 0 or 1
	if borda then
		local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = LINHA; st.Parent = f
	end
	f.Parent = sg
	return f
end

function B.construirMontagem(sala, cfg)
	local cx = sala.Piso.Position.X
	local corDiagrama = sala.Piso.Color
	local pasta = sala.Montagem
	local yTopo = Y0 + 1.5 + QH
	local function mundo(u, v, z) return Vector3.new(cx + QW / 2 - u * ESC, yTopo - v * ESC, z) end

	-- Quadro com caixas, linhas e rótulos fixos (SurfaceGui em PixelsPerStud = 40: 1 unidade = pps pixels)
	local quadro = part(pasta, "Quadro", Vector3.new(QW, QH, 0.3), paraSul(Vector3.new(cx, Y0 + 1.5 + QH / 2, ZQUADRO)), BRANCO)
	local pps = 40 * ESC -- 1 unidade de Montagens = ESC studs; as contas abaixo ficam nas unidades de Montagens
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 40
	sg.LightInfluence = 0
	sg.Parent = quadro
	local inst = Instance.new("TextLabel")
	inst.BackgroundTransparency = 1
	inst.Position = UDim2.fromOffset(0.5 * pps, 0.2 * pps); inst.Size = UDim2.fromOffset(35 * pps, 1.2 * pps)
	inst.Font = Enum.Font.GothamMedium; inst.TextScaled = true; inst.TextColor3 = TEXTO
	inst.Text = cfg.instrucao or ""
	inst.Parent = sg
	for _, l in ipairs(cfg.linhas or {}) do
		local u, v = math.min(l.u1, l.u2), math.min(l.v1, l.v2)
		local w, h = math.abs(l.u2 - l.u1), math.abs(l.v2 - l.v1)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0; f.BackgroundColor3 = LINHA
		f.Position = UDim2.fromOffset(u * pps - 2, v * pps - 2)
		f.Size = UDim2.fromOffset(math.max(w * pps, 0) + 4, math.max(h * pps, 0) + 4)
		f.ZIndex = 1
		f.Parent = sg
	end
	-- Caixas: "classe" (nome + divisória, padrão), "caso" (cantos redondos), "simples" (retângulo com texto) e
	-- "moldura" (sem fundo, título no canto: fronteira do sistema, fragmento alt)
	for _, c in ipairs(cfg.caixas or {}) do
		local tipo = c.tipo or "classe"
		local f = caixaGui(sg, c.u, c.v, c.w, c.h, pps, true)
		f.ZIndex = tipo == "moldura" and 1 or 2
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1; t.ZIndex = f.ZIndex
		t.Font = Enum.Font.GothamBold; t.TextScaled = true; t.TextWrapped = true; t.TextColor3 = TEXTO; t.Text = c.texto
		if tipo == "classe" then
			t.Size = UDim2.fromScale(1, 0.4); t.Position = UDim2.fromScale(0, 0.05)
			local div = Instance.new("Frame")
			div.BorderSizePixel = 0; div.BackgroundColor3 = LINHA; div.ZIndex = 2
			div.Position = UDim2.fromScale(0, 0.5); div.Size = UDim2.new(1, 0, 0, 2)
			div.Parent = f
		elseif tipo == "moldura" then
			f.BackgroundTransparency = 1
			t.Size = UDim2.fromOffset(8 * pps, 1.1 * pps); t.Position = UDim2.fromOffset(0.3 * pps, 0.15 * pps)
			t.TextXAlignment = Enum.TextXAlignment.Left
		else
			if tipo == "caso" then Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0) end
			t.Size = UDim2.fromScale(0.88, 0.7); t.Position = UDim2.fromScale(0.06, 0.15)
		end
		t.Parent = f
	end
	for _, r in ipairs(cfg.rotulos or {}) do
		local f = caixaGui(sg, r.u - r.w / 2, r.v - r.h / 2, r.w, r.h, pps, false)
		f.ZIndex = 3
		local t = Instance.new("TextLabel")
		t.ZIndex = 3
		t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.GothamBold; t.TextScaled = true; t.TextColor3 = TEXTO; t.Text = r.texto
		t.Parent = f
	end

	-- Encaixes (?) à frente do quadro
	local encaixes = Instance.new("Folder"); encaixes.Name = "Encaixes"; encaixes.Parent = pasta
	for id, e in pairs(cfg.encaixes) do
		local p = part(encaixes, id, Vector3.new(e.w * ESC, e.h * ESC, 0.3), paraSul(mundo(e.u, e.v, ZQUADRO - 0.35)), ENCAIXE)
		p:SetAttribute("Encaixe", id)
		texto(p, { { texto = "?", bold = true } }, 60).Name = "Tela"
		clicavel(p)
	end

	-- Mesa com as peças
	part(pasta, "Mesa", Vector3.new(LMESA, 0.5, 3.6), CFrame.new(cx, Y0 + 3, ZMESA), MADEIRA, { mat = Enum.Material.Wood })
	for _, dx in ipairs({ -(LMESA / 2 - 1.5), LMESA / 2 - 1.5 }) do
		part(pasta, "PeMesa", Vector3.new(0.6, 2.75, 0.6), CFrame.new(cx + dx, Y0 + 1.375, ZMESA), MADEIRA, { mat = Enum.Material.Wood })
	end
	local pecas = Instance.new("Folder"); pecas.Name = "Pecas"; pecas.Parent = pasta
	local n = #cfg.pecas
	local passo = math.min(6, (LMESA - 4) / n)
	for i, pc in ipairs(cfg.pecas) do
		local dx = (n + 1) / 2 - i -- da esquerda para a direita de quem está ao sul
		local p = part(pecas, "Peca_" .. pc.id, Vector3.new(passo - 0.5, 1.4, 1.8),
			paraSul(Vector3.new(cx + dx * passo, Y0 + 3.25 + 0.7, ZMESA - 0.6)), corDiagrama)
		p:SetAttribute("Peca", pc.id)
		texto(p, { { texto = pc.texto, bold = true } }, 50)
		clicavel(p)
	end

	-- Botões
	local function botao(nome, rotulo, dx, cor)
		part(pasta, nome .. "Base", Vector3.new(2.6, 3.25, 1.8), CFrame.new(cx + dx, Y0 + 1.625, ZMESA), MADEIRA, { mat = Enum.Material.Wood })
		local b = part(pasta, nome, Vector3.new(2.6, 1, 1.8), paraSul(Vector3.new(cx + dx, Y0 + 3.75, ZMESA)), cor)
		texto(b, { { texto = rotulo, bold = true, cor = Color3.new(1, 1, 1) } }, 50)
		clicavel(b)
	end
	botao("BotaoConferir", "CONFERIR", -(LMESA / 2 + 1.6), Color3.fromRGB(56, 128, 76))
	botao("BotaoLimpar", "LIMPAR", LMESA / 2 + 1.6, Color3.fromRGB(120, 120, 120))
end

-- Teletransporte: plataforma redonda com ProximityPrompt (a validação fica no servidor, Main/RoomService)
local function teleporte(parent, nome, pos, acao, objeto, rotuloTexto, cor)
	local base = part(parent, nome, Vector3.new(0.4, 7, 7), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), cor,
		{ mat = Enum.Material.Neon })
	base.Shape = Enum.PartType.Cylinder
	base.CanCollide = false
	local pp = Instance.new("ProximityPrompt")
	pp.Name = "Prompt"
	pp.ActionText = acao; pp.ObjectText = objeto
	pp.MaxActivationDistance = 10; pp.RequiresLineOfSight = false
	pp.Parent = base
	local a = part(parent, nome .. "Rotulo", Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos + Vector3.new(0, 6, 0)), BRANCO,
		{ semColisao = true, transp = 1 })
	local bb = Instance.new("BillboardGui")
	bb.Name = "Rotulo"
	bb.Size = UDim2.fromOffset(220, 44); bb.MaxDistance = 60; bb.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Name = "Texto"
	t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = BRANCO; t.BackgroundTransparency = 0.1
	t.Font = Enum.Font.GothamBold; t.TextScaled = true; t.TextColor3 = TEXTO; t.Text = rotuloTexto
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 8)
	t.Parent = bb
	bb.Parent = a
	return base
end

function B.construir(sala)
	local cx = CX[sala:GetAttribute("Diagrama")] or sala.Piso.Position.X
	local corDiagrama = sala.Piso.Color
	local zc = (Z0 + ZN) / 2
	local comp = ZN - Z0

	-- Limpa o que esta ferramenta criou antes
	for _, n in ipairs({ "Perguntas", "Montagem", "Premio", "ParedeNorte", "PortaSaida", "BatenteSaida" }) do
		local x = sala:FindFirstChild(n)
		if x then x:Destroy() end
	end

	-- Casca: piso, paredes laterais e sul na nova altura, parede norte no fim
	sala.Piso.Size = Vector3.new(LARG, 0.4, comp)
	sala.Piso.CFrame = CFrame.new(cx, 0.2, zc)
	sala.ParedeLeste.Size = Vector3.new(1, H, comp + 2)
	sala.ParedeLeste.CFrame = CFrame.new(cx + LARG / 2 + 0.5, Y0 + H / 2, zc)
	sala.ParedeOeste.Size = Vector3.new(1, H, comp + 2)
	sala.ParedeOeste.CFrame = CFrame.new(cx - LARG / 2 - 0.5, Y0 + H / 2, zc)
	sala.ParedeSul.Size = Vector3.new(LARG, H, 1)
	sala.ParedeSul.CFrame = CFrame.new(cx, Y0 + H / 2, Z0 + 0.5)
	-- Entrada (ponto de chegada) e porta "Voltar" acompanham o novo centro
	for _, n in ipairs({ "Entrada", "PortaVolta", "BatenteTopo" }) do
		local p = sala[n]
		p.CFrame = p.CFrame - Vector3.new(p.Position.X - cx, 0, 0)
	end
	part(sala, "ParedeNorte", Vector3.new(LARG, H, 1), CFrame.new(cx, Y0 + H / 2, ZN + 0.5), PAREDE)

	-- Placa do desafio: na parede leste da entrada, voltada para dentro
	local placa = sala.Placa
	placa.Size = Vector3.new(16, 5, 0.3)
	local pPlaca = Vector3.new(cx + LARG / 2 - 0.2, 8, (Z0 + ZQ[1]) / 2 + 2)
	placa.CFrame = CFrame.lookAt(pPlaca, pPlaca + Vector3.new(-1, 0, 0))
	local labels = placa:FindFirstChildWhichIsA("SurfaceGui")
	if labels then
		for _, t in ipairs(labels:GetChildren()) do
			if t:IsA("TextLabel") and t.Text:find("constru") then t.Text = "3 perguntas e a montagem do diagrama" end
		end
	end

	-- Paredes de pergunta: painel em cima e 3 portas iguais embaixo (textos desenhados pelo cliente)
	local perguntas = Instance.new("Folder")
	perguntas.Name = "Perguntas"
	for i, z in ipairs(ZQ) do
		local parede = paredeComVaos(perguntas, "Parede_" .. i, cx, z, XPORTAS, PORTA.X, PORTA.Y)
		part(parede, "Painel", Vector3.new(LARG - 4, H - PORTA.Y - 2.4, 0.3),
			paraSul(Vector3.new(cx, Y0 + PORTA.Y + 1.2 + (H - PORTA.Y - 2.4) / 2, z - 0.66)), BRANCO)
		local faixa = part(parede, "Faixa", Vector3.new(LARG - 3, 0.5, 0.3),
			paraSul(Vector3.new(cx, Y0 + H - 0.7, z - 0.66)), corDiagrama)
		faixa.CanCollide = false
		for s, dx in ipairs(XPORTAS) do
			local porta = part(parede, "Porta_" .. s, PORTA - Vector3.new(0.1, 0.1, 0.4),
				paraSul(Vector3.new(cx + dx, Y0 + PORTA.Y / 2, z)), PORTA_COR)
			porta:SetAttribute("Pergunta", i)
			porta:SetAttribute("Slot", s)
		end
	end
	perguntas.Parent = sala

	-- Sala de montagem (conteúdo na D07/D08)
	local montagem = Instance.new("Folder")
	montagem.Name = "Montagem"
	part(montagem, "Centro", Vector3.new(1, 1, 1), CFrame.new(cx, Y0 + 0.5, (ZQ[3] + ZP) / 2), BRANCO, { semColisao = true, transp = 1 })
	-- placa acima do quadro da montagem, voltada para quem chega da pergunta 3
	local pm = part(montagem, "Placa", Vector3.new(16, 2.6, 0.3), paraSul(Vector3.new(cx, Y0 + 1.5 + QH + 2, ZQUADRO)), BRANCO)
	texto(pm, { { texto = "MONTAGEM DO DIAGRAMA", bold = true } })
	montagem.Parent = sala
	local cfgMontagem = require(game.ServerStorage.Desafios.Montagens)[sala:GetAttribute("Diagrama")]
	if cfgMontagem then B.construirMontagem(sala, cfgMontagem) end
	-- Teletransporte para o prêmio, num canto da sala de montagem (só para quem montou certo)
	teleporte(montagem, "TeleportePremio", Vector3.new(cx - LARG / 2 + 6, Y0 + 0.2, ZMESA - 8),
		"Ir para o prêmio", "Sala do prêmio", "PRÊMIO: monte o diagrama", Color3.fromRGB(170, 170, 170))

	-- Sala do prêmio: parede inteira; chega-se pelo teletransporte da montagem
	local premio = Instance.new("Folder")
	premio.Name = "Premio"
	part(premio, "ParedePremio", Vector3.new(LARG, H, 1), CFrame.new(cx, Y0 + H / 2, ZP), PAREDE)
	-- chegada do teletransporte, de frente para o pedestal
	part(premio, "Chegada", Vector3.new(4, 1, 4), CFrame.lookAt(Vector3.new(cx, Y0 + 0.5, ZP + 5), Vector3.new(cx, Y0 + 0.5, ZP + 10)),
		BRANCO, { semColisao = true, transp = 1 })
	part(premio, "Centro", Vector3.new(1, 1, 1), CFrame.new(cx, Y0 + 0.5, (ZP + ZN) / 2), BRANCO, { semColisao = true, transp = 1 })
	part(premio, "Pedestal", Vector3.new(4, 3, 4), CFrame.new(cx, Y0 + 1.5, (ZP + ZN) / 2), MADEIRA, { mat = Enum.Material.Wood })
	-- teletransporte de saída: leva à ala, diante da porta do próximo desafio
	teleporte(premio, "TeleporteProximo", Vector3.new(cx, Y0 + 0.2, ZN - 6),
		"Ir para a ala", "Próximo desafio", "PRÓXIMO DESAFIO", Color3.fromRGB(90, 170, 105))
	premio.Parent = sala

	-- A sala inteira chega junta ao cliente (StreamingEnabled)
	sala.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return sala
end

function B.todas()
	for _, sala in ipairs(workspace.LearningModelingLanguage.ChallengeRooms:GetChildren()) do
		B.construir(sala)
		task.wait()
	end
end

return B
