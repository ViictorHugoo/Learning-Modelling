-- IdentityService (L07, RF12, RNF05): apelido neutro "Estudante N" acima do avatar
local Players = game:GetService("Players")

local IdentityService = {}
local usados = {}

local function proximoNumero()
	local n = 1
	while usados[n] do n += 1 end
	return n
end

local function aplicarNoPersonagem(player, character)
	local hum = character:WaitForChild("Humanoid", 10)
	if hum then
		hum.DisplayName = player:GetAttribute("Apelido") or "Estudante"
	end
end

function IdentityService.registrar(player)
	if player:GetAttribute("Apelido") then return end
	local n = proximoNumero()
	usados[n] = player
	player:SetAttribute("NumeroApelido", n)
	player:SetAttribute("Apelido", "Estudante " .. n)
	player.CharacterAdded:Connect(function(c) aplicarNoPersonagem(player, c) end)
	if player.Character then aplicarNoPersonagem(player, player.Character) end
end

function IdentityService.remover(player)
	local n = player:GetAttribute("NumeroApelido")
	if n and usados[n] == player then usados[n] = nil end
end

return IdentityService
