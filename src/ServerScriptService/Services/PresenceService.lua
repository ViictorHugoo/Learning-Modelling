-- PresenceService (L25, L26, RF12, RF14): zona atual de cada jogador, presença por diagrama e selos sobre o avatar.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RoomOrder = require(RS.Shared.Config.RoomOrder)

local PresenceService = {}
local evento = Instance.new("BindableEvent")
PresenceService.Evento = evento.Event -- ("zona", player, { de, para })

local CORES = {
	Classes = Color3.fromRGB(190, 215, 240), CasosDeUso = Color3.fromRGB(195, 228, 200),
	Sequencia = Color3.fromRGB(245, 215, 185), Atividades = Color3.fromRGB(245, 232, 170),
}
local OURO, PRATA = Color3.fromRGB(230, 180, 40), Color3.fromRGB(170, 175, 185)
local ZONAS = {
	{ nome = "Chegada", x0 = -30, x1 = 30, z0 = -24, z1 = 24 },
	{ nome = "Praca", x0 = -40, x1 = 40, z0 = 24, z1 = 114 },
	{ nome = "Biblioteca", x0 = -210, x1 = -40, z0 = 4, z1 = 144 },
	{ nome = "Corredor", x0 = -7, x1 = 7, z0 = 114, z1 = 174 },
	{ nome = "AlaDesafios", x0 = -40, x1 = 40, z0 = 174, z1 = 214 },
}
local trilhas, salas = {}, {}
local ProgressService
local atual = {}

local function dentro(pos, cf, size)
	local p = cf:PointToObjectSpace(pos)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Z) <= size.Z / 2
end

function PresenceService.localizar(pos)
	for _, s in ipairs(salas) do
		if dentro(pos, s.cf, s.size) then return "Desafio_" .. s.id, s.id, "desafio" end
	end
	if pos.Y > 9 and pos.X >= -210 and pos.X <= -60 and pos.Z >= 4 and pos.Z <= 144 then return "Mirante" end -- B10
	for _, t in ipairs(trilhas) do
		if dentro(pos, t.cf, t.size) then return "Trilha_" .. t.id, t.id, "estudo" end
	end
	for _, z in ipairs(ZONAS) do
		if pos.X >= z.x0 and pos.X <= z.x1 and pos.Z >= z.z0 and pos.Z <= z.z1 then return z.nome end
	end
	return "Fora"
end

local function billboard(player)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if not head then return end
	local bb = head:FindFirstChild("Presenca")
	if bb then return bb end
	bb = Instance.new("BillboardGui")
	bb.Name = "Presenca"; bb.Size = UDim2.fromOffset(190, 52); bb.StudsOffset = Vector3.new(0, 3.6, 0)
	bb.MaxDistance = 60; bb.LightInfluence = 0
	local pill = Instance.new("TextLabel"); pill.Name = "Diagrama"
	pill.Size = UDim2.new(1, 0, 0.5, -2); pill.BackgroundColor3 = Color3.new(1, 1, 1)
	pill.TextColor3 = Color3.fromRGB(40, 55, 50); pill.Font = Enum.Font.GothamBold; pill.TextScaled = true
	pill.Visible = false; pill.Parent = bb
	Instance.new("UICorner", pill).CornerRadius = UDim.new(0.5, 0)
	local pad = Instance.new("UIPadding", pill); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.PaddingTop = UDim.new(0, 3); pad.PaddingBottom = UDim.new(0, 3)
	local selos = Instance.new("Frame"); selos.Name = "Selos"; selos.BackgroundTransparency = 1
	selos.Position = UDim2.new(0, 0, 0.5, 2); selos.Size = UDim2.new(1, 0, 0.5, -2); selos.Parent = bb
	local lay = Instance.new("UIListLayout"); lay.FillDirection = Enum.FillDirection.Horizontal
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center; lay.Padding = UDim.new(0, 6); lay.Parent = selos
	bb.Parent = head
	return bb
end

local function nomeDiagrama(id) return RoomOrder.nomes[id] or id end

local function atualizar(player)
	local bb = billboard(player)
	if not bb then return end
	local a = atual[player] or {}
	local pill = bb.Diagrama
	if a.diagrama then
		pill.Visible = true
		pill.BackgroundColor3 = CORES[a.diagrama] or Color3.new(1, 1, 1)
		pill.Text = (a.modo == "desafio" and "Desafio: " or "Estudando: ") .. nomeDiagrama(a.diagrama)
	else
		pill.Visible = false
	end
	for _, c in ipairs(bb.Selos:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	local dados = ProgressService and ProgressService.dados(player)
	if dados then
		for i, id in ipairs(RoomOrder.ordem) do
			local d = dados.desafios[id]
			if d and d.estado == "concluido" then
				local chip = Instance.new("TextLabel")
				chip.Size = UDim2.fromOffset(22, 22); chip.BackgroundColor3 = CORES[id]
				chip.Text = tostring(i); chip.Font = Enum.Font.GothamBold; chip.TextScaled = true
				chip.TextColor3 = Color3.fromRGB(40, 55, 50)
				Instance.new("UICorner", chip).CornerRadius = UDim.new(1, 0)
				local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = (d.premio == "ouro") and OURO or PRATA; st.Parent = chip
				chip.Parent = bb.Selos
			end
		end
	end
end

function PresenceService.iniciar(progressService)
	ProgressService = progressService
	local raiz = workspace:WaitForChild("LearningModelingLanguage")
	for _, t in ipairs(raiz.Biblioteca.Trilhas:GetChildren()) do
		local f = t:FindFirstChild("Faixa")
		if f then table.insert(trilhas, { id = t:GetAttribute("Diagrama"), cf = f.CFrame, size = f.Size }) end
	end
	for _, s in ipairs(raiz.ChallengeRooms:GetChildren()) do
		table.insert(salas, { id = s:GetAttribute("Diagrama"), cf = s.Piso.CFrame, size = s.Piso.Size })
	end
	local function onPlayer(player)
		player.CharacterAdded:Connect(function() task.wait(0.5); atualizar(player) end)
		if player.Character then atualizar(player) end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
	Players.PlayerRemoving:Connect(function(p) atual[p] = nil end)
	ProgressService.Changed:Connect(function(player) atualizar(player) end)
	task.spawn(function()
		while true do
			task.wait(1)
			for _, p in ipairs(Players:GetPlayers()) do
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					local zona, diagrama, modo = PresenceService.localizar(hrp.Position)
					local a = atual[p]
					if not a or a.zona ~= zona then
						evento:Fire("zona", p, { de = a and a.zona or "inicio", para = zona })
						atual[p] = { zona = zona, diagrama = diagrama, modo = modo }
						p:SetAttribute("Zona", zona)
						p:SetAttribute("DiagramaAtual", diagrama)
						atualizar(p)
					end
				end
			end
		end
	end)
end

return PresenceService
