-- Corre Maluco Osasco — Sistema Multiplayer de Corridas / Táxi + Combos (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: TaxiServer)
-- Loop completo estilo Crazy Taxi pronto para multiplayer:
-- cada jogador recebe missões e marcadores privados (sem poluir a tela dos outros jogadores),
-- sistema de Combo (até x5 com +60% de bônus), gorjeta por rapidez, estrelas e leaderstats.

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "TaxiOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local taxiFolder = Instance.new("Folder")
taxiFolder.Name = FOLDER_NAME
taxiFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoTaxiEvent")
if oldEvent then
	oldEvent:Destroy()
end
local taxiEvent = Instance.new("RemoteEvent")
taxiEvent.Name = "CorreMalucoTaxiEvent"
taxiEvent.Parent = ReplicatedStorage

local LOCATIONS = {
	{ name = "Km 18 (Av. dos Autonomistas)", pos = Vector3.new(-720, 1.0, 66) },
	{ name = "Estação Cmte. Sampaio (Km 18)", pos = Vector3.new(-760, 1.0, -258) },
	{ name = "Quitaúna (Autonomistas Oeste)", pos = Vector3.new(-980, 1.0, 14) },
	{ name = "Jardim das Flores", pos = Vector3.new(-440, 1.0, 14) },
	{ name = "Parque de Osasco / Borboletário", pos = Vector3.new(-340, 1.0, 276) },
	{ name = "Prefeitura de Osasco (Bela Vista)", pos = Vector3.new(-60, 1.0, 66) },
	{ name = "Av. Santo Antônio (Bela Vista)", pos = Vector3.new(-160, 1.0, 244) },
	{ name = "Centro — Av. Primitiva Vianco", pos = Vector3.new(115, 1.0, 14) },
	{ name = "Calçadão de Osasco (Rua Antônio Agu)", pos = Vector3.new(355, 1.0, 66) },
	{ name = "Estação Osasco (Linhas 8 & 9)", pos = Vector3.new(340, 1.0, -258) },
	{ name = "Rodoviária de Osasco", pos = Vector3.new(545, 1.0, -258) },
	{ name = "Shopping de Osasco (Vila Yara)", pos = Vector3.new(770, 1.0, 66) },
	{ name = "Estação Presidente Altino", pos = Vector3.new(920, 1.0, -258) },
	{ name = "Vila Yara Sul", pos = Vector3.new(960, 1.0, 244) },
}

local PASSENGER_NAMES = {
	"Dona Cida", "Seu Zé do Dogão", "Juninho do Km 18", "Tia Neide", "Carlão da Linha 8",
	"Bia do Calçadão", "Professor Beto", "Léo da Autonomistas", "Vó Maricota", "Paulinho do Açaí",
}

local PICKUP_QUOTES = {
	"Corre motorista, o Dogão vai esfriar!",
	"Tô atrasado pro trem da Linha 8, pisa fundo!",
	"Passa pela Autonomistas que lá rende!",
	"Bora pro destino, a promoção acaba já!",
	"Se chegar voando, tem gorjeta caprichada!",
	"Minha sogra tá esperando, não me abandona!",
	"Pode fazer drift na curva que eu seguro o boné!",
	"O pombo quase levou meu lanche, acelera!",
}

local GREAT_QUOTES = {
	"5 ESTRELAS! Piloto oficial de Osasco!",
	"Cheguei antes do meu próprio pensamento!",
	"Aí sim! Merece até um Dogão completo!",
	"Que drift foi esse?! Virei fã!",
}

local GOOD_QUOTES = {
	"Boa corrida! Cheguei inteiro e feliz!",
	"Valeu parceiro, corrida nota 10!",
	"Opa, deu tempo certinho! Obrigado!",
}

local SHIRT_COLORS = {
	Color3.fromRGB(230, 75, 65), Color3.fromRGB(55, 145, 225), Color3.fromRGB(65, 185, 95),
	Color3.fromRGB(165, 85, 215), Color3.fromRGB(240, 145, 45), Color3.fromRGB(235, 95, 155),
}

local PICKUP_RADIUS = 22
local DROPOFF_RADIUS = 24

local playerStates = {}

local function pickLocation(excludeIdx, minDistFromPos)
	local candidates = {}
	for i, loc in ipairs(LOCATIONS) do
		if i ~= excludeIdx then
			if not minDistFromPos or (loc.pos - minDistFromPos).Magnitude >= 420 then
				table.insert(candidates, i)
			end
		end
	end
	if #candidates == 0 then
		return (excludeIdx % #LOCATIONS) + 1
	end
	return candidates[math.random(1, #candidates)]
end

local function updateComboStat(player, comboVal)
	local ls = player:FindFirstChild("leaderstats")
	local c = ls and ls:FindFirstChild("Combo")
	if c then
		c.Value = comboVal
	end
end

local function startPickup(player, forceFirstKm18)
	local state = playerStates[player]
	if not state then
		return
	end

	local idx = forceFirstKm18 and 1 or pickLocation(state.lastIdx, nil)
	local loc = LOCATIONS[idx]
	local passengerName = PASSENGER_NAMES[math.random(1, #PASSENGER_NAMES)]
	local shirtColor = SHIRT_COLORS[math.random(1, #SHIRT_COLORS)]

	state.mode = "pickup"
	state.pickupIdx = idx
	state.lastIdx = idx
	state.targetPos = loc.pos
	state.targetName = loc.name
	state.passengerName = passengerName
	state.timeLimit = 0
	state.timeLeft = 0

	taxiEvent:FireClient(player, {
		kind = "State",
		mode = "pickup",
		targetPos = loc.pos,
		targetName = loc.name,
		passengerName = passengerName,
		shirtColor = shirtColor,
		combo = state.combo,
		quote = passengerName .. " está acenando em " .. loc.name .. "!",
		timeLeft = 0,
		timeLimit = 0,
	})
end

local function startDropoff(player)
	local state = playerStates[player]
	if not state then
		return
	end

	local destIdx = pickLocation(state.pickupIdx, state.targetPos)
	local dest = LOCATIONS[destIdx]
	local dist = (dest.pos - state.targetPos).Magnitude
	local timeLimit = math.clamp(math.floor(dist / 26) + 22, 30, 75)
	local quote = PICKUP_QUOTES[math.random(1, #PICKUP_QUOTES)]

	state.mode = "dropoff"
	state.lastIdx = destIdx
	state.targetPos = dest.pos
	state.targetName = dest.name
	state.tripDistance = dist
	state.timeLimit = timeLimit
	state.timeLeft = timeLimit

	taxiEvent:FireClient(player, {
		kind = "State",
		mode = "dropoff",
		targetPos = dest.pos,
		targetName = dest.name,
		passengerName = state.passengerName,
		combo = state.combo,
		quote = state.passengerName .. ': "' .. quote .. '"',
		timeLeft = timeLimit,
		timeLimit = timeLimit,
	})
end

local function completeTrip(player)
	local state = playerStates[player]
	if not state then
		return
	end

	state.combo = math.min((state.combo or 0) + 1, 5)
	updateComboStat(player, state.combo)

	local ratio = state.timeLimit > 0 and (state.timeLeft / state.timeLimit) or 0
	local basePay = 18 + math.floor((state.tripDistance or 400) / 26)
	local tip, stars, comment

	if ratio >= 0.42 then
		stars = 5
		tip = 25
		comment = GREAT_QUOTES[math.random(1, #GREAT_QUOTES)]
	elseif ratio >= 0.22 then
		stars = 4
		tip = 12
		comment = GOOD_QUOTES[math.random(1, #GOOD_QUOTES)]
	else
		stars = 3
		tip = 5
		comment = GOOD_QUOTES[math.random(1, #GOOD_QUOTES)]
	end

	-- Bônus de Combo (+15% por combo acima de 1, até +60% no Combo x5!)
	local comboBonus = math.floor((basePay + tip) * ((state.combo - 1) * 0.15))
	local totalPay = basePay + tip + comboBonus

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		local money = ls:FindFirstChild("Dinheiro")
		local rides = ls:FindFirstChild("Corridas")
		if money then
			money.Value += totalPay
		end
		if rides then
			rides.Value += 1
		end
	end

	taxiEvent:FireClient(player, {
		kind = "Summary",
		success = true,
		basePay = basePay,
		tip = tip,
		comboBonus = comboBonus,
		combo = state.combo,
		totalPay = totalPay,
		stars = stars,
		comment = comment,
		destName = state.targetName,
	})

	startPickup(player, false)
end

local function failTrip(player)
	local state = playerStates[player]
	if not state then
		return
	end

	state.combo = 0
	updateComboStat(player, 0)

	taxiEvent:FireClient(player, {
		kind = "Summary",
		success = false,
		basePay = 0,
		tip = 0,
		comboBonus = 0,
		combo = 0,
		totalPay = 0,
		stars = 1,
		comment = "Tempo esgotado! Combo zerado, mas já tem outro passageiro!",
		destName = state.targetName,
	})

	startPickup(player, false)
end

local function setupPlayer(player)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
	end
	local money = ls:FindFirstChild("Dinheiro") or Instance.new("IntValue")
	money.Name = "Dinheiro"
	money.Parent = ls
	local rides = ls:FindFirstChild("Corridas") or Instance.new("IntValue")
	rides.Name = "Corridas"
	rides.Parent = ls
	local combo = ls:FindFirstChild("Combo") or Instance.new("IntValue")
	combo.Name = "Combo"
	combo.Parent = ls

	playerStates[player] = {
		mode = "idle",
		lastIdx = 0,
		combo = 0,
	}

	task.delay(1.2, function()
		if player.Parent and playerStates[player] then
			startPickup(player, true)
		end
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	playerStates[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, plr)
end

task.spawn(function()
	while taxiFolder.Parent do
		local dt = task.wait(0.15)
		for player, state in pairs(playerStates) do
			if player.Parent and state.targetPos then
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root then
					local flatDist = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(state.targetPos.X, 0, state.targetPos.Z)).Magnitude
					if state.mode == "pickup" then
						if flatDist <= PICKUP_RADIUS then
							startDropoff(player)
						end
					elseif state.mode == "dropoff" then
						state.timeLeft -= dt
						if flatDist <= DROPOFF_RADIUS then
							completeTrip(player)
						elseif state.timeLeft <= 0 then
							failTrip(player)
						end
					end
				end
			end
		end
	end
end)

print("Corre Maluco: taxi multiplayer com combos pronto")
