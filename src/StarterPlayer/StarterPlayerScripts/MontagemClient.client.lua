-- MontagemClient (D07, D09): desenha a montagem individual só para este jogador.
-- Recebe o estado do servidor (MontagemState) e pinta os encaixes, a peça escolhida e o teletransporte do prêmio.
-- Os cliques (peça, encaixe, CONFERIR, LIMPAR) vão direto ao servidor pelos ClickDetectors.
local RS = game:GetService("ReplicatedStorage")

local Remotes = RS:WaitForChild("Remotes")
local MontagemState = Remotes:WaitForChild("MontagemState")
local salas = workspace:WaitForChild("LearningModelingLanguage"):WaitForChild("ChallengeRooms")

local NEUTRO = Color3.fromRGB(246, 236, 200)
local PREENCHIDO = Color3.fromRGB(252, 251, 248)
local CERTO = Color3.fromRGB(190, 225, 190)
local ERRADO = Color3.fromRGB(240, 190, 185)
local TP_FECHADO = Color3.fromRGB(170, 170, 170)
local TP_ABERTO = Color3.fromRGB(90, 170, 105)

-- Teletransporte do prêmio: cinza até a montagem ficar certa (o servidor valida de qualquer forma)
local function pintarTeleporte(m, aberto)
	local tp = m and m:FindFirstChild("TeleportePremio")
	if tp then tp.Color = aberto and TP_ABERTO or TP_FECHADO end
	local r = m and m:FindFirstChild("TeleportePremioRotulo")
	local t = r and r:FindFirstChild("Rotulo") and r.Rotulo:FindFirstChild("Texto")
	if t then t.Text = aberto and "PRÊMIO: chegue perto para ir" or "PRÊMIO: monte o diagrama" end
end

local est -- estado atual (nil fora da montagem)

local function rotulo(p)
	local tela = p:FindFirstChild("Tela")
	return tela and tela:FindFirstChildWhichIsA("TextLabel")
end

local function limparSala(sala)
	local m = sala:FindFirstChild("Montagem")
	if m and m:FindFirstChild("Encaixes") then
		for _, e in ipairs(m.Encaixes:GetChildren()) do
			local t = rotulo(e)
			if t then t.Text = "?" end
			e.Color = NEUTRO
		end
	end
	if m and m:FindFirstChild("Pecas") then
		for _, p in ipairs(m.Pecas:GetChildren()) do
			local h = p:FindFirstChild("Escolhida")
			if h then h:Destroy() end
		end
	end
	pintarTeleporte(m, false)
end

local function desenhar()
	for _, sala in ipairs(salas:GetChildren()) do limparSala(sala) end
	if not est then return end
	local sala = salas:FindFirstChild("Sala_" .. est.sala)
	local m = sala and sala:FindFirstChild("Montagem")
	if not (m and m:FindFirstChild("Encaixes")) then return end
	for _, e in ipairs(m.Encaixes:GetChildren()) do
		local id = e:GetAttribute("Encaixe")
		local peca = est.encaixes[id]
		local t = rotulo(e)
		if t then t.Text = peca and (est.pecas[peca] or peca) or "?" end
		local r = est.resultado and est.resultado[id]
		if r == true then e.Color = CERTO
		elseif r == false then e.Color = ERRADO
		elseif peca then e.Color = PREENCHIDO
		else e.Color = NEUTRO end
	end
	if est.selecionada then
		local p = m.Pecas:FindFirstChild("Peca_" .. est.selecionada)
		if p then
			local h = Instance.new("Highlight")
			h.Name = "Escolhida"
			h.FillTransparency = 1
			h.OutlineColor = Color3.fromRGB(255, 200, 40)
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = p
		end
	end
	pintarTeleporte(m, est.certa == true)
end

MontagemState.OnClientEvent:Connect(function(v)
	est = v
	desenhar()
end)

-- Com StreamingEnabled, a sala pode chegar depois do estado
local pendente = false
salas.DescendantAdded:Connect(function(d)
	if pendente or not (d.Name == "Encaixes" or d.Name == "TeleportePremio") then return end
	pendente = true
	task.defer(function()
		pendente = false
		desenhar()
	end)
end)
