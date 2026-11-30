-- BibliotecaClient (B13, B16): efeitos locais da biblioteca, vistos só pelo próprio jogador.
--  B13 painéis lidos (selo no painel e contador na placa de entrada)
--  B16 termos do glossário acendem ao chegar perto
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local bib = workspace:WaitForChild("LearningModelingLanguage"):WaitForChild("Biblioteca")
local trilhas = bib:WaitForChild("Trilhas")

local RAIO_TERMO = 5
local DESTAQUE = Color3.fromRGB(240, 150, 30)
local VERDE = Color3.fromRGB(56, 128, 76)

local function plano(a, b) return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude end

-- ===== B13: painéis lidos =====
local lidos = {}       -- [chave] = true
local function marcarLidos()
	local porTrilha = {}
	for chave in pairs(lidos) do
		local diagrama = chave:match("^([^/]+)/")
		porTrilha[diagrama] = (porTrilha[diagrama] or 0) + 1
	end
	for _, tr in ipairs(trilhas:GetChildren()) do
		local id = tr:GetAttribute("Diagrama")
		local cps = tr:FindFirstChild("Checkpoints")
		if cps then
			for _, cp in ipairs(cps:GetChildren()) do
				local chave = id .. "/" .. tostring(cp:GetAttribute("CheckpointId"))
				local tela = cp:FindFirstChild("Painel") and cp.Painel:FindFirstChild("Tela")
				local fr = tela and tela:FindFirstChildWhichIsA("Frame")
				if lidos[chave] and fr and not fr:FindFirstChild("SeloLido") then
					local selo = Instance.new("TextLabel")
					selo.Name = "SeloLido"; selo.AnchorPoint = Vector2.new(1, 0)
					selo.Position = UDim2.fromScale(0.97, 0.155); selo.Size = UDim2.fromScale(0.22, 0.065)
					selo.BackgroundColor3 = VERDE; selo.TextColor3 = Color3.new(1, 1, 1)
					selo.Font = Enum.Font.GothamBold; selo.TextScaled = true; selo.Text = "LIDO"; selo.ZIndex = 5
					local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.4, 0); c.Parent = selo
					selo.Parent = fr
				end
			end
		end
		local ex = tr:FindFirstChild("Extras")
		local placa = ex and ex:FindFirstChild("PlacaEntrada")
		local cont = placa and placa:FindFirstChild("Contador", true)
		if cont then
			local total = placa:GetAttribute("Total") or 0
			local n = porTrilha[id] or 0
			cont.Text = (n >= total and total > 0) and ("Trilha lida: " .. n .. " de " .. total .. " painéis") or ("Painéis lidos: " .. n .. " de " .. total)
			cont.BackgroundColor3 = (n >= total and total > 0) and Color3.fromRGB(205, 232, 205) or Color3.fromRGB(236, 233, 226)
		end
	end
end

Remotes:WaitForChild("PainelLido").OnClientEvent:Connect(function(chave)
	lidos[chave] = true
	marcarLidos()
end)

-- ===== B16: glossário =====
local cartoes = {}   -- [part] = { fundo, borda, cor, esp, aceso }
local function glossario(pos)
	local g = bib:FindFirstChild("Glossario")
	local pasta = g and g:FindFirstChild("Cartoes")
	if not pasta then return end
	for _, p in ipairs(pasta:GetChildren()) do
		local info = cartoes[p]
		if not info then
			local fundo = p:FindFirstChild("Fundo", true)
			local borda = fundo and fundo:FindFirstChild("Borda")
			if borda then
				info = { fundo = fundo, borda = borda, cor = borda.Color, esp = borda.Thickness, aceso = false }
				cartoes[p] = info
			end
		end
		if info then
			local perto = plano(pos, p.Position) <= RAIO_TERMO
			if perto ~= info.aceso then
				info.aceso = perto
				info.fundo.BackgroundColor3 = perto and Color3.fromRGB(255, 243, 205) or Color3.fromRGB(252, 251, 248)
				info.borda.Color = perto and DESTAQUE or info.cor
				info.borda.Thickness = perto and 10 or info.esp
			end
		end
	end
end

-- ===== Laço =====
local tick = 0
while true do
	task.wait(0.2)
	tick += 1
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		glossario(hrp.Position)
		if tick % 10 == 0 and next(lidos) then marcarLidos() end -- reaplica após streaming
	end
end
