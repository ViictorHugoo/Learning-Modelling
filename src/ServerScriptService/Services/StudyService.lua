-- StudyService (B04/B05/B13, P-34): os painéis da biblioteca são só de leitura (sem prompt).
-- Mede o tempo de leitura por proximidade: quando o jogador sai do raio de um painel, registra quanto tempo ficou.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local StudyService = {}
local RAIO = 10          -- studs (distância horizontal até a base do painel)
local MINIMO = 2         -- segundos; passagens rápidas não contam como leitura
local MIRANTE = 9        -- acima desta altura o jogador está no mirante (B10), não diante do painel

local evento = Instance.new("BindableEvent")
StudyService.Evento = evento.Event -- ("checkpoint_read", player, chave, { segundos })

local paineis = {}   -- { chave, pos }
local perto = {}     -- [player] = { chave, desde }
local lido           -- RemoteEvent PainelLido (B13): avisa o cliente para marcar o painel

local function maisProximo(pos)
	local melhor, dist = nil, RAIO
	for _, p in ipairs(paineis) do
		local d = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(p.pos.X, 0, p.pos.Z)).Magnitude
		if d <= dist then melhor, dist = p, d end
	end
	return melhor
end

local function encerrar(player)
	local a = perto[player]
	if not a then return end
	local dur = os.clock() - a.desde
	if dur >= MINIMO then
		evento:Fire("checkpoint_read", player, a.chave, { segundos = math.floor(dur * 10 + 0.5) / 10 })
		if lido then lido:FireClient(player, a.chave) end
	end
	perto[player] = nil
end

function StudyService.iniciar()
	lido = RS:WaitForChild("Remotes"):WaitForChild("PainelLido")
	local trilhas = workspace:WaitForChild("LearningModelingLanguage"):WaitForChild("Biblioteca"):WaitForChild("Trilhas")
	for _, trilha in ipairs(trilhas:GetChildren()) do
		local pasta = trilha:FindFirstChild("Checkpoints")
		if pasta then
			for _, cp in ipairs(pasta:GetChildren()) do
				table.insert(paineis, { chave = cp:GetAttribute("Diagrama") .. "/" .. cp:GetAttribute("CheckpointId"), pos = cp.Base.Position })
			end
		end
	end
	Players.PlayerRemoving:Connect(encerrar)
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, p in ipairs(Players:GetPlayers()) do
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				local alvo = hrp and hrp.Position.Y < MIRANTE and maisProximo(hrp.Position) or nil
				local a = perto[p]
				if not alvo then
					if a then encerrar(p) end
				elseif not a or a.chave ~= alvo.chave then
					if a then encerrar(p) end
					perto[p] = { chave = alvo.chave, desde = os.clock() }
				end
			end
		end
	end)
end

-- Apoio a testes
function StudyService.perto(player)
	return perto[player] and perto[player].chave
end
function StudyService.total()
	return #paineis
end

return StudyService
