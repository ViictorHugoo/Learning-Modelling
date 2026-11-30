-- QuizClient (D04, D05, P-38): desenha as paredes de pergunta só para este jogador e responde ao atravessar.
-- Estrutura esperada (criada pelo DesafiosBuilder): ChallengeRooms.Sala_<id>.Perguntas.Parede_<i>.{Painel, Porta_1..3}
-- Tudo aqui é local: textos, porta aberta, porta vermelha. Para os outros jogadores a porta continua parede.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local QuizState = Remotes:WaitForChild("QuizState")
local QuizAnswer = Remotes:WaitForChild("QuizAnswer")
local salas = workspace:WaitForChild("LearningModelingLanguage"):WaitForChild("ChallengeRooms")

local TEXTO = Color3.fromRGB(40, 55, 50)
local VERMELHO = Color3.fromRGB(205, 70, 60)
local VERDE = Color3.fromRGB(90, 170, 105)
local BRANCO = Color3.fromRGB(255, 255, 255)

local vis -- visão atual enviada pelo servidor (nil fora das salas)
local ocupado = false
local original = {} -- [porta] = { cor, transp }
local tentadasLocal = {} -- [indice] = { [slot] = true }

-- Cartão de retorno (ERRADO + explicação)
local gui = Instance.new("ScreenGui")
gui.Name = "QuizRetorno"; gui.ResetOnSpawn = false
local cartao = Instance.new("Frame")
cartao.AnchorPoint = Vector2.new(0.5, 1)
cartao.Position = UDim2.new(0.5, 0, 1, -24)
cartao.Size = UDim2.new(0.92, 0, 0, 150)
cartao.BackgroundColor3 = Color3.fromRGB(252, 251, 248)
cartao.Visible = false
Instance.new("UICorner", cartao).CornerRadius = UDim.new(0, 12)
local lim = Instance.new("UISizeConstraint"); lim.MaxSize = Vector2.new(620, 150); lim.Parent = cartao
local borda = Instance.new("UIStroke"); borda.Color = VERMELHO; borda.Thickness = 3; borda.Parent = cartao
local titulo = Instance.new("TextLabel")
titulo.BackgroundTransparency = 1
titulo.Position = UDim2.fromOffset(16, 8); titulo.Size = UDim2.new(1, -32, 0, 34)
titulo.Font = Enum.Font.GothamBold; titulo.TextScaled = true; titulo.TextColor3 = VERMELHO
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Text = "ERRADO"
titulo.Parent = cartao
local corpo = Instance.new("TextLabel")
corpo.BackgroundTransparency = 1
corpo.Position = UDim2.fromOffset(16, 46); corpo.Size = UDim2.new(1, -32, 1, -56)
corpo.Font = Enum.Font.GothamMedium; corpo.TextScaled = true; corpo.TextWrapped = true; corpo.TextColor3 = TEXTO
corpo.TextXAlignment = Enum.TextXAlignment.Left; corpo.TextYAlignment = Enum.TextYAlignment.Top
local limTexto = Instance.new("UITextSizeConstraint"); limTexto.MaxTextSize = 24; limTexto.Parent = corpo
corpo.Parent = cartao
cartao.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")

local seqCartao = 0
local function mostrarCartao(texto)
	seqCartao += 1
	local meu = seqCartao
	corpo.Text = texto or ""
	cartao.Visible = true
	task.delay(8, function()
		if seqCartao == meu then cartao.Visible = false end
	end)
end

-- Texto local numa face da peça
local function escrever(peca, texto, opts)
	local sg = peca:FindFirstChild("QuizLocal")
	if not sg then
		sg = Instance.new("SurfaceGui")
		sg.Name = "QuizLocal"
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.LightInfluence = 0
		local l = Instance.new("TextLabel")
		l.Name = "Texto"
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(0.5, 0.5); l.Size = UDim2.fromScale(0.88, 0.8)
		l.Font = Enum.Font.GothamBold; l.TextScaled = true; l.TextWrapped = true
		l.Parent = sg
		sg.Parent = peca
	end
	sg.Texto.Text = texto or ""
	sg.Texto.TextColor3 = (opts and opts.cor) or TEXTO
	sg.Enabled = texto ~= nil
end

local function guardar(porta)
	if not original[porta] then original[porta] = { cor = porta.Color, transp = porta.Transparency } end
end

local function restaurar(porta)
	local o = original[porta]
	if o then porta.Color = o.cor; porta.Transparency = o.transp end
	porta.CanCollide = true
end

local function abrir(porta)
	guardar(porta)
	porta.CanCollide = false
	porta.Transparency = 0.75
	porta.Color = VERDE
end

local function marcarErrada(porta)
	guardar(porta)
	porta.Color = VERMELHO
	porta.CanCollide = true
end

local function paredesDa(sala)
	local p = sala:FindFirstChild("Perguntas")
	return p and p:GetChildren() or {}
end

-- Volta todas as salas ao estado neutro (sem textos, portas fechadas)
local function limparTudo()
	for _, sala in ipairs(salas:GetChildren()) do
		for _, parede in ipairs(paredesDa(sala)) do
			local painel = parede:FindFirstChild("Painel")
			if painel then escrever(painel, nil) end
			for s = 1, 3 do
				local porta = parede:FindFirstChild("Porta_" .. s)
				if porta then restaurar(porta); escrever(porta, nil) end
			end
		end
	end
end

local function desenhar()
	limparTudo()
	if not vis then return end
	local sala = salas:FindFirstChild("Sala_" .. vis.sala)
	local perguntas = sala and sala:FindFirstChild("Perguntas")
	if not perguntas then return end
	for i, q in ipairs(vis.perguntas) do
		local parede = perguntas:FindFirstChild("Parede_" .. i)
		if parede then
			escrever(parede.Painel, ("Pergunta %d de %d\n%s"):format(i, vis.total, q.enunciado))
			local tentadas = tentadasLocal[i] or {}
			for _, s in ipairs(q.tentadas) do tentadas[s] = true end
			tentadasLocal[i] = tentadas
			for s, texto in ipairs(q.portas) do
				local porta = parede:FindFirstChild("Porta_" .. s)
				if porta then
					if i < vis.atual then
						-- pergunta já respondida: só a porta certa está aberta; não sabemos qual era, então abre a passagem toda
						escrever(porta, texto)
						abrir(porta)
					elseif tentadas[s] then
						escrever(porta, "ERRADO\n" .. texto, { cor = BRANCO })
						marcarErrada(porta)
					else
						escrever(porta, texto)
					end
				end
			end
		end
	end
end

local function tentar(i, s, porta)
	if ocupado or not vis or i ~= vis.atual then return end
	if tentadasLocal[i] and tentadasLocal[i][s] then return end
	ocupado = true
	local ok, r = pcall(function() return QuizAnswer:InvokeServer(i, s) end)
	ocupado = false
	if not ok or type(r) ~= "table" or r.erro then return end
	if r.correta then
		abrir(porta)
		cartao.Visible = false
		vis.atual = i + 1
	else
		tentadasLocal[i] = tentadasLocal[i] or {}
		tentadasLocal[i][s] = true
		escrever(porta, "ERRADO\n" .. (vis.perguntas[i].portas[s] or ""), { cor = BRANCO })
		marcarErrada(porta)
		mostrarCartao(r.explicacao)
	end
end

-- Atravessar = responder: o toque do próprio personagem na porta envia a tentativa
local ligadas = {}
local function ligar(porta, i, s)
	if ligadas[porta] then return end
	ligadas[porta] = true
	porta.Touched:Connect(function(hit)
		local char = player.Character
		if char and hit:IsDescendantOf(char) and vis and porta:IsDescendantOf(salas:FindFirstChild("Sala_" .. vis.sala) or game) then
			tentar(i, s, porta)
		end
	end)
end

local function ligarTudo()
	for _, sala in ipairs(salas:GetChildren()) do
		for _, parede in ipairs(paredesDa(sala)) do
			local i = tonumber(parede.Name:match("Parede_(%d+)"))
			if i then
				for s = 1, 3 do
					local porta = parede:FindFirstChild("Porta_" .. s)
					if porta then ligar(porta, i, s) end
				end
			end
		end
	end
end

QuizState.OnClientEvent:Connect(function(v)
	vis = v
	tentadasLocal = {}
	cartao.Visible = false
	ligarTudo()
	desenhar()
end)

ligarTudo()

-- Com StreamingEnabled, partes da sala podem chegar depois do estado: redesenha quando chegarem
local pendente = false
salas.DescendantAdded:Connect(function(d)
	if pendente or not (d.Name:match("^Porta_%d$") or d.Name == "Painel") then return end
	pendente = true
	task.defer(function()
		pendente = false
		ligarTudo()
		desenhar()
	end)
end)
