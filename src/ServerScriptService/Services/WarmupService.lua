-- WarmupService (L22, RF13b): rodadas do totem de aquecimento. Resposta pela posição; ninguém é pontuado.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local cfg = require(RS.Shared.Config.Warmup)

local WarmupService = {}
local evento = Instance.new("BindableEvent")
WarmupService.Evento = evento.Event -- ("warmup_round", nil, { pergunta, participantes, contagem })

local totem, tela, areas, prompt
local emRodada = false
local ordem, pos = {}, 0
local LETRAS = { "A", "B", "C", "D" }
local VERDE = Color3.fromRGB(56, 128, 76)

local function embaralhar()
	ordem = {}
	for i = 1, #cfg.perguntas do ordem[i] = i end
	for i = #ordem, 2, -1 do local j = math.random(i); ordem[i], ordem[j] = ordem[j], ordem[i] end
	pos = 0
end

local function ocioso()
	tela.Pergunta.Text = "Toque no botão ao lado para começar uma rodada. Responda ficando em cima da área com a letra escolhida."
	for _, l in ipairs(LETRAS) do
		local f = tela["Alt" .. l]
		f.Texto.Text = l; f.BackgroundTransparency = 0
		local st = f:FindFirstChildOfClass("UIStroke"); if st then st:Destroy() end
	end
	tela.Status.Text = "Aguardando início"
end

local function contar()
	local contagem, total = { A = 0, B = 0, C = 0, D = 0 }, 0
	for _, p in ipairs(Players:GetPlayers()) do
		local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			for _, a in ipairs(areas:GetChildren()) do
				local rel = a.CFrame:PointToObjectSpace(hrp.Position)
				if math.abs(rel.X) <= a.Size.X / 2 and math.abs(rel.Z) <= a.Size.Z / 2 and math.abs(rel.Y) < 6 then
					local l = a:GetAttribute("Letra")
					contagem[l] += 1; total += 1
				end
			end
		end
	end
	return contagem, total
end

function WarmupService.rodada(quem)
	if emRodada then return false end
	emRodada = true
	prompt.Enabled = false
	pos += 1
	if pos > #ordem then embaralhar(); pos = 1 end
	local idx = ordem[pos]
	local q = cfg.perguntas[idx]
	tela.Pergunta.Text = q.texto
	for i, l in ipairs(LETRAS) do
		local f = tela["Alt" .. l]
		if q.alternativas[i] then
			f.Texto.Text = l .. ": " .. q.alternativas[i]; f.BackgroundTransparency = 0
		else
			f.Texto.Text = l .. ": —"; f.BackgroundTransparency = 0.7
		end
	end
	for t = cfg.tempoResposta, 1, -1 do
		tela.Status.Text = "Fique na área da sua resposta: " .. t .. " s"
		task.wait(1)
	end
	local contagem, total = contar()
	for i, l in ipairs(LETRAS) do
		local f = tela["Alt" .. l]
		if q.alternativas[i] then
			f.Texto.Text = l .. ": " .. q.alternativas[i] .. "\n(" .. contagem[l] .. (contagem[l] == 1 and " pessoa)" or " pessoas)")
			if i == q.correta then
				local st = Instance.new("UIStroke"); st.Color = VERDE; st.Thickness = 8; st.Parent = f
			end
		end
	end
	tela.Status.Text = "Resposta: " .. LETRAS[q.correta] .. ". " .. q.explicacao
	evento:Fire("warmup_round", quem, { pergunta = idx, participantes = total, A = contagem.A, B = contagem.B, C = contagem.C, D = contagem.D })
	task.wait(cfg.tempoResultado)
	ocioso()
	prompt.Enabled = true
	emRodada = false
	return true
end

function WarmupService.iniciar()
	totem = workspace:WaitForChild("LearningModelingLanguage"):WaitForChild("Praca"):WaitForChild("TotemAquecimento")
	tela = totem.Telao.Tela:FindFirstChildOfClass("Frame")
	areas = totem.Areas
	prompt = totem.Botao.PromptIniciar
	embaralhar()
	ocioso()
	prompt.Triggered:Connect(function(player)
		task.spawn(WarmupService.rodada, player)
	end)
end

return WarmupService
