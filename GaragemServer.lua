-- Corre Maluco Osasco V4 — Garagem, Concessionária, Upgrades e DataStore Blindado (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: GaragemServer)
-- Retrocompatível com DataStore "CorreMalucoOsasco_v1" (chave "p_<userId>"), 5 veículos e 6 skins originais.

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoGaragemEvent")
if oldEvent then
	oldEvent:Destroy()
end
local garagemEvent = Instance.new("RemoteEvent")
garagemEvent.Name = "CorreMalucoGaragemEvent"
garagemEvent.Parent = ReplicatedStorage

-- BindableFunctions para integração limpa entre servidores
for _, bName in ipairs({ "CorreMalucoGetProfile", "CorreMalucoUpdateProgress" }) do
	local old = ServerStorage:FindFirstChild(bName)
	if old then
		old:Destroy()
	end
end

local getProfileBind = Instance.new("BindableFunction")
getProfileBind.Name = "CorreMalucoGetProfile"
getProfileBind.Parent = ServerStorage

local updateProgressBind = Instance.new("BindableFunction")
updateProgressBind.Name = "CorreMalucoUpdateProgress"
updateProgressBind.Parent = ServerStorage

local dataStore = nil
pcall(function()
	dataStore = DataStoreService:GetDataStore("CorreMalucoOsasco_v1")
end)

local VEHICLES = OsascoConfig.VEHICLES
local SKINS = OsascoConfig.SKINS
local UPGRADES = OsascoConfig.UPGRADES
local skinById = OsascoConfig.SKIN_BY_ID
local vehById = OsascoConfig.VEHICLE_BY_ID
local upgradeById = OsascoConfig.UPGRADE_BY_ID
local challengeById = OsascoConfig.CHALLENGE_BY_ID

local playerProfiles = {}
local profileLoaded = {}
local profileDirty = {}
local savingInFlight = {}
local savedOnLeave = {}
local remoteCooldowns = {}

local function newDefaultRecords()
	return {
		bestCombo = 0,
		totalDogoes = 0,
		totalJumps = 0,
		totalEscapes = 0,
		bestEscapeStars = 0,
		totalVipRides = 0,
		totalRushWins = 0,
		totalRings = 0,
		totalDrifts = 0,
	}
end

local function newDefaultProfile()
	return {
		owned = { classico = true },
		equipped = "classico",
		ownedVehicles = { taxi = true },
		equippedVehicle = "taxi",
		challengesDone = {},
		challengeCounts = {},
		upgrades = {},
		records = newDefaultRecords(),
	}
end

local function getVehicleUpgrades(prof, vehicleId)
	if type(prof.upgrades[vehicleId]) ~= "table" then
		prof.upgrades[vehicleId] = { motor = 0, turbo = 0, grip = 0 }
	end
	local u = prof.upgrades[vehicleId]
	u.motor = math.clamp(math.floor(tonumber(u.motor) or 0), 0, 3)
	u.turbo = math.clamp(math.floor(tonumber(u.turbo) or 0), 0, 3)
	u.grip = math.clamp(math.floor(tonumber(u.grip) or 0), 0, 3)
	return u
end

local function ensureLeaderstats(player)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
	end
	local money = ls:FindFirstChild("Dinheiro")
	if not money then
		money = Instance.new("IntValue")
		money.Name = "Dinheiro"
		money.Parent = ls
	end
	local rides = ls:FindFirstChild("Corridas")
	if not rides then
		rides = Instance.new("IntValue")
		rides.Name = "Corridas"
		rides.Parent = ls
	end
	local combo = ls:FindFirstChild("Combo")
	if not combo then
		combo = Instance.new("IntValue")
		combo.Name = "Combo"
		combo.Parent = ls
	end
	return money, rides, combo
end

local function applySkinToCar(player, skinId)
	local sk = skinById[skinId] or SKINS[1]
	local carsFolder = Workspace:FindFirstChild("CarrosOsasco")
	if not carsFolder then
		return
	end
	local car = carsFolder:FindFirstChild("Carro_" .. tostring(player.UserId))
	if not car then
		return
	end

	for _, part in ipairs(car:GetDescendants()) do
		if part:IsA("BasePart") then
			local role = part:GetAttribute("SkinRole")
			if role == "Primary" then
				part.Color = sk.primary
				local sa = part:IsA("MeshPart") and part:FindFirstChildOfClass("SurfaceAppearance") or nil
				if sa then
					sa.Color = sk.primary
				else
					part.Material = sk.material
					part.Reflectance = math.max(part.Reflectance, 0.25)
				end
			elseif role == "Accent" then
				part.Color = sk.accent
			elseif role == "Underglow" then
				if sk.underglow then
					part.Color = sk.underglow
					part.Transparency = 0.25
				else
					part.Transparency = 1
				end
			elseif role == "Sign" then
				part.Color = sk.signColor
				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("SurfaceGui") then
						local lbl = child:FindFirstChild("Texto")
						if lbl and lbl:IsA("TextLabel") then
							lbl.Text = sk.signText
						end
					end
				end
			elseif part.Name == "PlacaCarro" then
				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("SurfaceGui") then
						local lbl = child:FindFirstChild("Texto")
						if lbl and lbl:IsA("TextLabel") then
							lbl.Text = sk.plate
						end
					end
				end
			end
		end
	end
end

local function applyUpgradesLive(player, vehicleId, upgradeLevels)
	local bind = ServerStorage:FindFirstChild("CorreMalucoUpdateVehicleSpecs")
	if bind and bind:IsA("BindableFunction") then
		pcall(function()
			bind:Invoke(player, vehicleId, upgradeLevels)
		end)
	end
end

local function spawnEquippedVehicle(player)
	local prof = playerProfiles[player]
	if not prof then
		return
	end
	local bind = ServerStorage:WaitForChild("CorreMalucoSpawnVehicle", 10)
	if bind and bind:IsA("BindableFunction") then
		local upg = getVehicleUpgrades(prof, prof.equippedVehicle)
		bind:Invoke(player, prof.equippedVehicle, upg)
		applySkinToCar(player, prof.equipped)
	end
end

local function copyTableShallow(tbl)
	local out = {}
	if type(tbl) == "table" then
		for k, v in pairs(tbl) do
			out[k] = v
		end
	end
	return out
end

local function buildPayload(prof, toast)
	local skinList, vehList = {}, {}
	for _, sk in ipairs(SKINS) do
		table.insert(skinList, {
			id = sk.id,
			name = sk.name,
			price = sk.price,
			color = sk.primary,
			accent = sk.accent,
			hasGlow = sk.underglow ~= nil,
			unlockChallenge = sk.unlockChallenge,
		})
	end
	for _, v in ipairs(VEHICLES) do
		table.insert(vehList, {
			id = v.id,
			name = v.name,
			desc = v.desc,
			price = v.price,
			color = v.color,
		})
	end
	local eqUpgrades = getVehicleUpgrades(prof, prof.equippedVehicle)
	return {
		kind = "Sync",
		catalog = skinList,
		owned = copyTableShallow(prof.owned),
		equipped = prof.equipped,
		vehicles = vehList,
		ownedVehicles = copyTableShallow(prof.ownedVehicles),
		equippedVehicle = prof.equippedVehicle,
		upgrades = copyTableShallow(eqUpgrades),
		upgradeDefs = UPGRADES,
		records = copyTableShallow(prof.records),
		toast = toast,
	}
end

local function syncClient(player, toast)
	local prof = playerProfiles[player]
	if not prof or not player.Parent then
		return
	end
	garagemEvent:FireClient(player, buildPayload(prof, toast))
end

local function unlockChallengeSkins(prof)
	local unlockedNames = {}
	for _, sk in ipairs(SKINS) do
		if sk.unlockChallenge and prof.challengesDone[sk.unlockChallenge] and not prof.owned[sk.id] then
			prof.owned[sk.id] = true
			table.insert(unlockedNames, sk.name)
		end
	end
	return unlockedNames
end

-- Blindagem de DataStore: só salva se o perfil foi carregado com sucesso!
local function saveProfile(player, forceOnClose)
	local prof = playerProfiles[player]
	if not prof or not dataStore then
		return
	end
	if not profileLoaded[player] then
		return
	end
	if forceOnClose and savedOnLeave[player] then
		return
	end
	if savingInFlight[player] then
		return
	end
	if not forceOnClose and not profileDirty[player] then
		return
	end

	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	local rides = ls and ls:FindFirstChild("Corridas")

	local snapshot = {
		schemaVersion = 2,
		money = money and math.max(0, math.floor(money.Value)) or 0,
		rides = rides and math.max(0, math.floor(rides.Value)) or 0,
		owned = copyTableShallow(prof.owned),
		equipped = prof.equipped,
		ownedVehicles = copyTableShallow(prof.ownedVehicles),
		equippedVehicle = prof.equippedVehicle,
		challengesDone = copyTableShallow(prof.challengesDone),
		challengeCounts = copyTableShallow(prof.challengeCounts),
		upgrades = {},
		records = copyTableShallow(prof.records),
	}
	for vId, lv in pairs(prof.upgrades) do
		if vehById[vId] and type(lv) == "table" then
			snapshot.upgrades[vId] = {
				motor = math.clamp(math.floor(tonumber(lv.motor) or 0), 0, 3),
				turbo = math.clamp(math.floor(tonumber(lv.turbo) or 0), 0, 3),
				grip = math.clamp(math.floor(tonumber(lv.grip) or 0), 0, 3),
			}
		end
	end

	savingInFlight[player] = true
	local key = "p_" .. tostring(player.UserId)
	local ok, err = pcall(function()
		dataStore:UpdateAsync(key, function(oldData)
			local merged = type(oldData) == "table" and oldData or {}
			for k, v in pairs(snapshot) do
				merged[k] = v
			end
			return merged
		end)
	end)
	savingInFlight[player] = nil

	if ok then
		profileDirty[player] = false
		if forceOnClose then
			savedOnLeave[player] = true
		end
	else
		warn("Corre Maluco DataStore: falha ao salvar " .. key .. " — " .. tostring(err))
	end
end

local function loadProfile(player)
	local money, rides = ensureLeaderstats(player)
	local prof = newDefaultProfile()
	local loadedOk = false
	local loadWarning = nil

	if dataStore then
		local key = "p_" .. tostring(player.UserId)
		local saved = nil
		for attempt = 1, 2 do
			local ok, result = pcall(function()
				return dataStore:GetAsync(key)
			end)
			if ok then
				loadedOk = true
				saved = result
				break
			end
			if attempt == 1 then
				task.wait(0.6)
			end
		end

		if loadedOk and type(saved) == "table" then
			if type(saved.money) == "number" then
				money.Value = math.max(0, math.floor(saved.money))
			end
			if type(saved.rides) == "number" then
				rides.Value = math.max(0, math.floor(saved.rides))
			end
			if type(saved.owned) == "table" then
				for id, v in pairs(saved.owned) do
					if v and skinById[id] then
						prof.owned[id] = true
					end
				end
			end
			if type(saved.equipped) == "string" and prof.owned[saved.equipped] then
				prof.equipped = saved.equipped
			end
			if type(saved.ownedVehicles) == "table" then
				for id, v in pairs(saved.ownedVehicles) do
					if v and vehById[id] then
						prof.ownedVehicles[id] = true
					end
				end
			end
			if type(saved.equippedVehicle) == "string" and prof.ownedVehicles[saved.equippedVehicle] then
				prof.equippedVehicle = saved.equippedVehicle
			end
			if type(saved.challengesDone) == "table" then
				for id, v in pairs(saved.challengesDone) do
					if v and challengeById[id] then
						prof.challengesDone[id] = true
					end
				end
			end
			if type(saved.challengeCounts) == "table" then
				for id, v in pairs(saved.challengeCounts) do
					if type(v) == "number" and challengeById[id] then
						prof.challengeCounts[id] = math.max(0, math.floor(v))
					end
				end
			end
			if type(saved.upgrades) == "table" then
				for vId, lv in pairs(saved.upgrades) do
					if vehById[vId] and type(lv) == "table" then
						prof.upgrades[vId] = {
							motor = math.clamp(math.floor(tonumber(lv.motor) or 0), 0, 3),
							turbo = math.clamp(math.floor(tonumber(lv.turbo) or 0), 0, 3),
							grip = math.clamp(math.floor(tonumber(lv.grip) or 0), 0, 3),
						}
					end
				end
			end
			if type(saved.records) == "table" then
				for k, v in pairs(saved.records) do
					if prof.records[k] ~= nil and type(v) == "number" then
						prof.records[k] = math.max(0, math.floor(v))
					end
				end
			end
			-- Migração silenciosa: se jogador legado já tem corridas salvas, não paga "corrida1" de novo no rejoin
			if rides.Value >= 1 and not prof.challengesDone.corrida1 then
				prof.challengeCounts.corrida1 = math.max(prof.challengeCounts.corrida1 or 0, 1)
				prof.challengesDone.corrida1 = true
			end
			if rides.Value > (prof.challengeCounts.corrida10 or 0) then
				prof.challengeCounts.corrida10 = math.min(rides.Value, 10)
				if rides.Value >= 10 then
					prof.challengesDone.corrida10 = true
				end
			end
			unlockChallengeSkins(prof)
		elseif not loadedOk then
			loadWarning = "⚠️ Falha ao carregar save (modo seguro: não vai sobrescrever seus dados)."
			warn("Corre Maluco DataStore: GetAsync falhou para " .. key .. "; salvamento bloqueado nesta sessão.")
		end
	else
		loadedOk = false
	end

	playerProfiles[player] = prof
	profileLoaded[player] = loadedOk
	profileDirty[player] = false
	savedOnLeave[player] = false

	-- Marca perfil como alterado quando Dinheiro ou Corridas mudam
	money.Changed:Connect(function()
		if profileLoaded[player] then
			profileDirty[player] = true
		end
	end)
	rides.Changed:Connect(function()
		if profileLoaded[player] then
			profileDirty[player] = true
		end
	end)

	task.spawn(function()
		if player.Parent and playerProfiles[player] then
			spawnEquippedVehicle(player)
			syncClient(player, loadWarning)
		end
	end)
end

-- BindableFunctions para leitura/atualização segura de progresso por outros scripts de servidor
getProfileBind.OnInvoke = function(player)
	local prof = playerProfiles[player]
	if not prof then
		return nil
	end
	return {
		loaded = profileLoaded[player] == true,
		challengesDone = copyTableShallow(prof.challengesDone),
		challengeCounts = copyTableShallow(prof.challengeCounts),
		records = copyTableShallow(prof.records),
		equippedVehicle = prof.equippedVehicle,
		upgrades = copyTableShallow(getVehicleUpgrades(prof, prof.equippedVehicle)),
	}
end

updateProgressBind.OnInvoke = function(player, kind, arg1, arg2)
	local prof = playerProfiles[player]
	if not prof then
		return nil
	end

	if kind == "challenge" then
		local chId = arg1
		local info = arg2
		if type(chId) == "string" and challengeById[chId] and type(info) == "table" then
			if type(info.count) == "number" then
				prof.challengeCounts[chId] = math.max(prof.challengeCounts[chId] or 0, math.floor(info.count))
			end
			if info.done == true then
				prof.challengesDone[chId] = true
			end
			local newSkins = unlockChallengeSkins(prof)
			profileDirty[player] = true
			if #newSkins > 0 then
				syncClient(player, "🎉 Skin desbloqueada por conquista: " .. table.concat(newSkins, ", ") .. "!")
			end
			return newSkins
		end
	elseif kind == "recordMax" then
		local recKey = arg1
		local value = tonumber(arg2)
		if prof.records[recKey] ~= nil and value then
			local iv = math.max(0, math.floor(value))
			if iv > prof.records[recKey] then
				prof.records[recKey] = iv
				profileDirty[player] = true
			end
		end
	elseif kind == "recordAdd" then
		local recKey = arg1
		local delta = tonumber(arg2) or 1
		if prof.records[recKey] ~= nil then
			prof.records[recKey] = math.max(0, prof.records[recKey] + math.floor(delta))
			profileDirty[player] = true
		end
	end

	return copyTableShallow(prof.records)
end

-- Rate limits no RemoteEvent (anti-spam / anti-DoS)
local ACTION_COOLDOWNS = {
	RequestSync = 0.35,
	SelectOrBuy = 0.40,
	BuyUpgrade = 0.45,
	SelectOrBuyVehicle = 1.20,
}

local function checkCooldown(player, action)
	local limit = ACTION_COOLDOWNS[action] or 0.5
	local now = os.clock()
	local tbl = remoteCooldowns[player]
	if not tbl then
		tbl = {}
		remoteCooldowns[player] = tbl
	end
	if (tbl[action] or 0) + limit > now then
		return false
	end
	tbl[action] = now
	return true
end

garagemEvent.OnServerEvent:Connect(function(player, action, itemId)
	if type(action) ~= "string" then
		return
	end
	local prof = playerProfiles[player]
	if not prof then
		return
	end
	if not checkCooldown(player, action) then
		return
	end

	if action == "RequestSync" then
		syncClient(player, nil)
		return
	end

	if type(itemId) ~= "string" then
		return
	end

	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")

	if action == "SelectOrBuy" then
		local sk = skinById[itemId]
		if not sk then
			return
		end
		if prof.owned[itemId] then
			prof.equipped = itemId
			applySkinToCar(player, itemId)
			profileDirty[player] = true
			syncClient(player, "Skin equipada: " .. sk.name .. "!")
		elseif money and money.Value >= sk.price then
			money.Value -= sk.price
			prof.owned[itemId] = true
			prof.equipped = itemId
			applySkinToCar(player, itemId)
			profileDirty[player] = true
			syncClient(player, "Comprou e equipou: " .. sk.name .. "!")
			task.spawn(saveProfile, player, false)
		else
			syncClient(player, "Falta dinheiro! Faça mais corridas ou fugas!")
		end

	elseif action == "SelectOrBuyVehicle" then
		local v = vehById[itemId]
		if not v then
			return
		end
		if prof.ownedVehicles[itemId] then
			if prof.equippedVehicle == itemId then
				syncClient(player, "Você já está usando: " .. v.name)
				return
			end
			prof.equippedVehicle = itemId
			spawnEquippedVehicle(player)
			profileDirty[player] = true
			syncClient(player, "Veículo equipado: " .. v.name .. "!")
		elseif money and money.Value >= v.price then
			money.Value -= v.price
			prof.ownedVehicles[itemId] = true
			prof.equippedVehicle = itemId
			spawnEquippedVehicle(player)
			profileDirty[player] = true
			syncClient(player, "Comprou: " .. v.name .. "!")
			task.spawn(saveProfile, player, false)
		else
			syncClient(player, "Falta dinheiro! Custa R$ " .. tostring(v.price) .. ".")
		end

	elseif action == "BuyUpgrade" then
		local upgDef = upgradeById[itemId]
		if not upgDef then
			return
		end
		local vId = prof.equippedVehicle
		local lvTbl = getVehicleUpgrades(prof, vId)
		local curLv = lvTbl[itemId] or 0
		if curLv >= 3 then
			syncClient(player, upgDef.name .. " já está no nível MÁXIMO!")
			return
		end
		local price = upgDef.prices[curLv + 1]
		if not price then
			return
		end
		if money and money.Value >= price then
			money.Value -= price
			lvTbl[itemId] = curLv + 1
			applyUpgradesLive(player, vId, lvTbl)
			profileDirty[player] = true
			syncClient(player, string.format("%s atualizado para Nível %d/3!", upgDef.name, lvTbl[itemId]))
			task.spawn(saveProfile, player, false)
		else
			syncClient(player, "Falta dinheiro! Custa R$ " .. tostring(price) .. ".")
		end
	end
end)

-- Autosave periódico leve (a cada 90s apenas para perfis modificados)
task.spawn(function()
	while garagemEvent.Parent do
		task.wait(90)
		for _, plr in ipairs(Players:GetPlayers()) do
			if profileLoaded[plr] and profileDirty[plr] then
				task.spawn(saveProfile, plr, false)
			end
		end
	end
end)

Players.PlayerAdded:Connect(loadProfile)
Players.PlayerRemoving:Connect(function(player)
	saveProfile(player, true)
	playerProfiles[player] = nil
	profileLoaded[player] = nil
	profileDirty[player] = nil
	savingInFlight[player] = nil
	remoteCooldowns[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(loadProfile, plr)
end

game:BindToClose(function()
	for _, plr in ipairs(Players:GetPlayers()) do
		if not savedOnLeave[plr] then
			saveProfile(plr, true)
		end
	end
end)

print("Corre Maluco V4: garagem, 5 veiculos, 8 skins, upgrades e DataStore blindado prontos")
