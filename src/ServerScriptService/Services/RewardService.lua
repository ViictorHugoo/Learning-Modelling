-- RewardService (D10, P-24, P-39): prêmio do desafio ao concluir a montagem.
-- Ouro = as 3 perguntas certas na primeira tentativa e a montagem sem erro; prata = concluiu com algum erro.
-- Grava o prêmio no progresso (selo sobre o avatar, PresenceService) e libera o próximo desafio.
local RoomOrder = require(game.ReplicatedStorage.Shared.Config.RoomOrder)

local RewardService = {}
local evento = Instance.new("BindableEvent")
RewardService.Evento = evento.Event -- ("challenge_complete", player, { sala, premio, primeira })

local Progress, Quiz, Assembly, Remotes

-- Chamado quando a montagem fica certa; retorna o prêmio ("ouro" ou "prata")
function RewardService.conceder(player, sala)
	local premio = (Quiz.semErro(player, sala) and Assembly.semErroIndividual(player, sala)) and "ouro" or "prata"
	-- Só a primeira conclusão conta; refazer um desafio concluído não muda o selo
	local primeira = Progress.concluir(player, sala, { premio = premio })
	local nome = RoomOrder.nomes[sala]
	local msg
	if primeira then
		msg = ("Desafio de %s concluído! Selo de %s. Use o teletransporte para buscar o prêmio."):format(nome, premio)
	else
		msg = ("Montagem correta! Você já tinha concluído o desafio de %s."):format(nome)
	end
	Remotes.Notify:FireClient(player, msg, true)
	evento:Fire("challenge_complete", player, { sala = sala, premio = premio, primeira = primeira })
	return premio
end

function RewardService.iniciar(progressService, quizService, assemblyService)
	Progress, Quiz, Assembly = progressService, quizService, assemblyService
	Remotes = game.ReplicatedStorage:WaitForChild("Remotes")
	Assembly.Evento:Connect(function(tipo, player, d)
		if tipo == "assembly_done" then RewardService.conceder(player, d.sala) end
	end)
end

return RewardService
