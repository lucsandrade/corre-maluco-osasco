-- Corre Maluco Osasco V4 — Sistema Multiplayer de Corridas (Normal, VIP & Entrega Dogão) + Anti-Teleporte (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: TaxiServer)

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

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

local LOCATIONS = OsascoConfig.LOCATIONS

local PASSENGER_NAMES = {
	"Dona Cida", "Seu Zé do Dogão", "Juninho do Km 18", "Tia Neide", "Carlão da Linha 8",
	"Bia do Calçadão", "Professor Beto", "Léo da Autonomistas", "Vó Maricota", "Paulinho do Açaí",
}
local VIP_NAMES = {
	"Executivo do Shopping", "Influencer de Osasco", "DJ da Autonomistas", "Empresária da Vila Yara",
}
local DOGAO_NAMES = {
	"Encomenda: Dogão Completo", "Combo 4 Dogões da Esquina", "Entrega Quentinha do Zé",
}

local PICKUP_QUOTES = {
	normal = {
		"Corre motorista, o Dogão vai esfriar!",
		"Tô atrasado pro trem da Linha 8, pisa fundo!",
		"Passa pela Autonomistas que lá rende!",
		"Minha sogra tá esperando, não me abandona!",
		"Pode fazer drift na curva que eu seguro o boné!",
		"O pombo quase levou meu lanche, acelera!",
	},
	vip = {
		"💎 Passageiro VIP! Se chegar rápido eu pago 1.6x + gorjeta em dobro!",
		"💎 Agenda lotada na Vila Yara! Tempo apertado, prêmio VIP garantido!",
		"💎 Sem erro, motorista! Quem entrega VIP voando enche o bolso!",
	},
	dogao = {
		"🌭 ENTREGA EXPRESSA! Dogão quente dá +R$ 15 extra!",
		"🌭 Purê, batata palha e pressa! Não deixa esse lanche esfriar!",
		"🌭 Pedido VIP do Calçadão: velocidade máxima!",
	},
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

local PICKUP_RADIUS = 24
local DROPOFF_RADIUS = 26
local playerStates = {}

local function fireGameHook(player, eventType, value)
	local hook = ServerStorage:FindFirstChild("CorreMalucoGameHook")
	if hook and hook:IsA("BindableEvent") then
		hook:Fire(player, eventType, value)
	end
end

local function updateProgress(player, kind, arg1, arg2)
	local bind = ServerStorage:FindFirstChild("CorreMalucoUpdateProgress")
	if bind and bind:IsA("BindableFunction") then
		pcall(function()
			bind:Invoke(player, kind, arg1, arg2)
		end)
	end
end

local function pickLocation(excludeIdx, minDistFromPos)
	local candidates = {}
	for i, loc in ipairs(LOCATIONS) do
		if i ~= excludeIdx and (not minDistFromPos or (loc.pos - minDistFromPos).Magnitude >= 420) then
			table.insert(candidates, i)
		end
	end
	if #candidates == 0 then
		return (excludeIdx % #LOCATIONS) + 1
	end
	return candidates[math.random(1, #candidates)]
end

local function rollMissionType(forceNormal)
	if forceNormal then
		return "normal"
	end
	local roll = math.random()
	if roll <= 0.25 then
		return "vip"
	elseif roll <= 0.45 then
		return "dogao"
	end
	return "normal"
end

local function getMissionNameAndShirt(missionType)
	if missionType == "vip" then
		return VIP_NAMES[math.random(1, #VIP_NAMES)], Color3.fromRGB(148, 62, 225)
	elseif missionType == "dogao" then
		return DOGAO_NAMES[math.random(1, #DOGAO_NAMES)], Color3.fromRGB(235, 118, 32)
	end
	return PASSENGER_NAMES[math.random(1, #PASSENGER_NAMES)], SHIRT_COLORS[math.random(1, #SHIRT_COLORS)]
end

local function isDrivingOwnVehicle(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat or not seat:IsA("VehicleSeat") then
		return false, nil
	end
	local car = seat.Parent
	if not car or car:GetAttribute("OwnerUserId") ~= player.UserId then
		return false, nil
	end
	local chassis = car:FindFirstChild("Chassi")
	return chassis ~= nil, chassis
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
	local missionType = rollMissionType(forceFirstKm18)
	local passengerName, shirtColor = getMissionNameAndShirt(missionType)

	state.mode = "pickup"
	state.missionType = missionType
	state.pickupIdx = idx
	state.lastIdx = idx
	state.targetPos = loc.pos
	state.targetName = loc.name
	state.passengerName = passengerName
	state.timeLimit = 0
	state.timeLeft = 0
	state.startedAt = 0

	local tagPrefix = missionType == "vip" and "💎 VIP: " or (missionType == "dogao" and "🌭 " or "")
	taxiEvent:FireClient(player, {
		kind = "State",
		mode = "pickup",
		missionType = missionType,
		targetPos = loc.pos,
		targetName = loc.name,
		passengerName = passengerName,
		shirtColor = shirtColor,
		combo = state.combo,
		quote = tagPrefix .. passengerName .. " está esperando em " .. loc.name .. "!",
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
	local baseTime = math.clamp(math.floor(dist / 26) + 22, 30, 95)

	local missionType = state.missionType or "normal"
	local timeLimit = baseTime
	if missionType == "vip" then
		timeLimit = math.max(24, math.floor(baseTime * 0.80))
	elseif missionType == "dogao" then
		timeLimit = math.max(26, math.floor(baseTime * 0.86))
	end

	state.mode = "dropoff"
	state.lastIdx = destIdx
	state.targetPos = dest.pos
	state.targetName = dest.name
	state.tripDistance = dist
	state.timeLimit = timeLimit
	state.timeLeft = timeLimit
	state.startedAt = os.clock()

	local quotes = PICKUP_QUOTES[missionType] or PICKUP_QUOTES.normal
	taxiEvent:FireClient(player, {
		kind = "State",
		mode = "dropoff",
		missionType = missionType,
		targetPos = dest.pos,
		targetName = dest.name,
		passengerName = state.passengerName,
		combo = state.combo,
		quote = state.passengerName .. ': "' .. quotes[math.random(1, #quotes)] .. '"',
		timeLeft = timeLimit,
		timeLimit = timeLimit,
	})
end

local function completeTrip(player)
	local state = playerStates[player]
	if not state then
		return
	end

	local missionType = state.missionType or "normal"
	state.combo = math.min((state.combo or 0) + 1, 5)
	updateComboStat(player, state.combo)

	local ratio = state.timeLimit > 0 and (state.timeLeft / state.timeLimit) or 0
	local basePay = 18 + math.floor((state.tripDistance or 400) / 26)
	local tip, stars, comment
	if ratio >= 0.42 then
		stars = 5; tip = 25; comment = GREAT_QUOTES[math.random(1, #GREAT_QUOTES)]
	elseif ratio >= 0.22 then
		stars = 4; tip = 12; comment = GOOD_QUOTES[math.random(1, #GOOD_QUOTES)]
	else
		stars = 3; tip = 5; comment = GOOD_QUOTES[math.random(1, #GOOD_QUOTES)]
	end

	local extraPay = 0
	if missionType == "vip" then
		basePay = math.floor(basePay * 1.6)
		tip = tip * 2
		comment = "💎 VIP satisfeito! " .. comment
	elseif missionType == "dogao" then
		basePay = math.floor(basePay * 1.35)
		if ratio >= 0.35 then
			extraPay += 15
			comment = "🌭 Chegou pelando de quente! +R$ 15 extra!"
		end
	end

	local comboBonus = math.floor((basePay + tip) * ((state.combo - 1) * 0.15))
	local subTotal = basePay + tip + comboBonus + extraPay
	local rushActive = Workspace:GetAttribute("OsascoRushActive") == true
	local rushBonus = rushActive and math.floor(subTotal * 0.5) or 0
	local totalPay = subTotal + rushBonus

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

	-- Atualiza recordes e dispara eventos de desafios (sem exploit de rejoin!)
	updateProgress(player, "recordMax", "bestCombo", state.combo)
	if missionType == "vip" then
		updateProgress(player, "recordAdd", "totalVipRides", 1)
	end
	fireGameHook(player, "RideCompleted", { combo = state.combo, missionType = missionType })

	taxiEvent:FireClient(player, {
		kind = "Summary",
		success = true,
		missionType = missionType,
		basePay = basePay,
		tip = tip,
		extraPay = extraPay,
		comboBonus = comboBonus,
		rushBonus = rushBonus,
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
		missionType = state.missionType or "normal",
		basePay = 0,
		tip = 0,
		extraPay = 0,
		comboBonus = 0,
		rushBonus = 0,
		combo = 0,
		totalPay = 0,
		stars = 1,
		comment = "Tempo esgotado! Combo zerado, mas já tem outro passageiro!",
		destName = state.targetName,
	})
	startPickup(player, false)
end

local function setupPlayer(player)
	task.spawn(function()
		-- Aguarda GaragemServer criar leaderstats antes de criar fallback
		local ls = player:WaitForChild("leaderstats", 3)
		if not ls and player.Parent then
			ls = Instance.new("Folder")
			ls.Name = "leaderstats"
			ls.Parent = player
			for _, statName in ipairs({ "Dinheiro", "Corridas", "Combo" }) do
				local v = Instance.new("IntValue")
				v.Name = statName
				v.Parent = ls
			end
		end
	end)

	playerStates[player] = {
		mode = "idle",
		missionType = "normal",
		lastIdx = 0,
		combo = 0,
		lastFootHintAt = 0,
	}
	task.delay(1.6, function()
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
		local now = os.clock()
		for player, state in pairs(playerStates) do
			if player.Parent and state.targetPos then
				local driving, chassis = isDrivingOwnVehicle(player)
				local char = player.Character
				local root = chassis or (char and char:FindFirstChild("HumanoidRootPart"))
				if root then
					local flatDist = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(state.targetPos.X, 0, state.targetPos.Z)).Magnitude
					if state.mode == "pickup" and flatDist <= PICKUP_RADIUS then
						if driving then
							startDropoff(player)
						elseif now - (state.lastFootHintAt or 0) >= 4.0 then
							state.lastFootHintAt = now
							taxiEvent:FireClient(player, {
								kind = "Hint",
								text = "🚕 Entre no seu carro (ou aperte T) para pegar o passageiro!",
							})
						end
					elseif state.mode == "dropoff" then
						state.timeLeft -= dt
						if flatDist <= DROPOFF_RADIUS then
							if driving then
								local elapsed = now - (state.startedAt or 0)
								local minPossible = math.max(1.5, ((state.tripDistance or 400) / 155) * 0.75)
								if elapsed >= minPossible then
									completeTrip(player)
								end
							end
						elseif state.timeLeft <= 0 then
							failTrip(player)
						end
					end
				end
			end
		end
	end
end)

print("Corre Maluco V4: taxi multiplayer (Normal/VIP/Dogao) com anti-teleporte pronto")
