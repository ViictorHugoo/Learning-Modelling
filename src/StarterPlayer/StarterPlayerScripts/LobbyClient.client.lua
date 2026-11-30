-- Cliente do lobby: estado das portas por jogador (L08), avisos e apelido no chat (L07)
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local RoomOrder = require(RS:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("RoomOrder"))
local raiz = workspace:WaitForChild("LearningModelingLanguage")
local portas = raiz:WaitForChild("AlaDesafios"):WaitForChild("Portas")

-- Apelido neutro também no chat
TextChatService.OnIncomingMessage = function(msg)
	if msg.TextSource then
		local p = Players:GetPlayerByUserId(msg.TextSource.UserId)
		local apelido = p and p:GetAttribute("Apelido")
		if apelido then
			local props = Instance.new("TextChatMessageProperties")
			props.PrefixText = apelido .. ":"
			return props
		end
	end
end

-- Aviso (toast)
local gui = Instance.new("ScreenGui")
gui.Name = "Avisos"; gui.ResetOnSpawn = false
local aviso = Instance.new("TextLabel")
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 24)
aviso.Size = UDim2.new(0.9, 0, 0, 52)
local limAviso = Instance.new("UISizeConstraint"); limAviso.MaxSize = Vector2.new(640, 52); limAviso.Parent = aviso
aviso.BackgroundColor3 = Color3.fromRGB(252, 251, 248)
aviso.TextColor3 = Color3.fromRGB(40, 55, 50)
aviso.Font = Enum.Font.GothamBold
aviso.TextScaled = true
aviso.Visible = false
Instance.new("UICorner", aviso).CornerRadius = UDim.new(0, 10)
local pad = Instance.new("UIPadding", aviso)
pad.PaddingLeft = UDim.new(0, 16); pad.PaddingRight = UDim.new(0, 16)
pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8)
aviso.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")

local seq = 0
Remotes.Notify.OnClientEvent:Connect(function(texto)
	seq += 1
	local meu = seq
	aviso.Text = texto
	aviso.Visible = true
	task.delay(3.5, function()
		if seq == meu then aviso.Visible = false end
	end)
end)

-- Estado visual das portas (local a cada jogador)
local ESTILO = {
	disponivel = { texto = "DISPONÍVEL", cor = Color3.fromRGB(56, 128, 76), acao = "Entrar" },
	bloqueada = { texto = "BLOQUEADA", cor = Color3.fromRGB(110, 110, 110), acao = "Ver requisito" },
	concluida = { texto = "CONCLUÍDA", cor = Color3.fromRGB(44, 92, 150), acao = "Entrar de novo" },
}
local coresOriginais = {}

local function placaEstado(folha)
	local sg = folha:FindFirstChild("EstadoLocal")
	if not sg then
		sg = Instance.new("SurfaceGui")
		sg.Name = "EstadoLocal"
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 50
		sg.LightInfluence = 0
		local l = Instance.new("TextLabel")
		l.Name = "Texto"
		l.AnchorPoint = Vector2.new(0.5, 1)
		l.Position = UDim2.fromScale(0.5, 0.92)
		l.Size = UDim2.fromScale(0.9, 0.13)
		l.TextColor3 = Color3.new(1, 1, 1)
		l.Font = Enum.Font.GothamBold
		l.TextScaled = true
		Instance.new("UICorner", l).CornerRadius = UDim.new(0, 8)
		l.Parent = sg
		sg.Parent = folha
	end
	return sg.Texto
end

local function aplicar(estados)
	if type(estados) ~= "table" then return end
	for _, porta in ipairs(portas:GetChildren()) do
		local id = porta:GetAttribute("Diagrama")
		local estado = estados[id]
		local folha = porta:FindFirstChild("Folha")
		if estado and folha then
			local e = ESTILO[estado]
			coresOriginais[folha] = coresOriginais[folha] or folha.Color
			local base = coresOriginais[folha]
			folha.Color = estado == "bloqueada" and base:Lerp(Color3.fromRGB(150, 150, 150), 0.65) or base
			local t = placaEstado(folha)
			t.Text = e.texto
			t.BackgroundColor3 = e.cor
			local pp = folha:FindFirstChild("PromptEntrar")
			if pp then pp.ActionText = e.acao end
			porta:SetAttribute("EstadoLocal", estado)
		end
	end
end

Remotes.ProgressUpdated.OnClientEvent:Connect(aplicar)
aplicar(Remotes.GetProgress:InvokeServer())

-- Tutorial da chegada (L20): 3 passos, pode ser pulado; aparece uma vez por sessão
local PASSOS = {
	{ "Bem-vindo(a)!", "Ande com W A S D ou as setas. No celular, use o joystick na tela." },
	{ "Interagir", "Chegue perto de uma porta ou totem e pressione E (no celular, toque no botão que aparece). Os painéis da biblioteca se leem só de chegar perto." },
	{ "Por onde começar", "Estude na Biblioteca, a oeste da praça. Depois faça os desafios na Ala dos Desafios, ao norte, na ordem 1 a 4." },
}
local tut = Instance.new("Frame")
tut.Name = "Tutorial"
tut.AnchorPoint = Vector2.new(0.5, 0.5)
tut.Position = UDim2.fromScale(0.5, 0.45)
tut.Size = UDim2.new(0.9, 0, 0, 230)
tut.BackgroundColor3 = Color3.fromRGB(252, 251, 248)
Instance.new("UICorner", tut).CornerRadius = UDim.new(0, 14)
local limTut = Instance.new("UISizeConstraint"); limTut.MaxSize = Vector2.new(520, 230); limTut.Parent = tut
local tTitulo = Instance.new("TextLabel")
tTitulo.Position = UDim2.new(0, 20, 0, 16); tTitulo.Size = UDim2.new(1, -40, 0, 36)
tTitulo.BackgroundTransparency = 1; tTitulo.Font = Enum.Font.GothamBold; tTitulo.TextScaled = true
tTitulo.TextColor3 = Color3.fromRGB(40, 55, 50); tTitulo.Parent = tut
local tTexto = tTitulo:Clone()
tTexto.Position = UDim2.new(0, 20, 0, 60); tTexto.Size = UDim2.new(1, -40, 0, 90)
tTexto.Font = Enum.Font.GothamMedium; tTexto.TextWrapped = true; tTexto.Parent = tut
local limTexto = Instance.new("UITextSizeConstraint"); limTexto.MaxTextSize = 24; limTexto.Parent = tTexto
local function botaoTut(texto, x, cor)
	local b = Instance.new("TextButton")
	b.Position = UDim2.new(x, 0, 1, -62); b.Size = UDim2.new(0.42, 0, 0, 46)
	b.BackgroundColor3 = cor; b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold; b.TextScaled = true; b.Text = texto
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local p = Instance.new("UIPadding", b); p.PaddingTop = UDim.new(0, 9); p.PaddingBottom = UDim.new(0, 9)
	b.Parent = tut
	return b
end
local bPular = botaoTut("Pular", 0.05, Color3.fromRGB(110, 110, 110))
local bProx = botaoTut("Próximo", 0.53, Color3.fromRGB(56, 128, 76))
local passo = 1
local function mostrarPasso()
	tTitulo.Text = PASSOS[passo][1] .. "  (" .. passo .. "/" .. #PASSOS .. ")"
	tTexto.Text = PASSOS[passo][2]
	bProx.Text = passo < #PASSOS and "Próximo" or "Começar"
end
bProx.Activated:Connect(function()
	if passo < #PASSOS then passo += 1; mostrarPasso() else tut.Visible = false end
end)
bPular.Activated:Connect(function() tut.Visible = false end)
mostrarPasso()
tut.Parent = gui
