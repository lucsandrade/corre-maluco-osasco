-- Corre Maluco Osasco V3 — Garagem & Concessionária (5 Veículos + 6 Skins + DataStore)
-- Colar em: ServerScriptService > Script (nome sugerido: GaragemServer)

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoGaragemEvent")
if oldEvent then
	oldEvent:Destroy()
end
local garagemEvent = Instance.new("RemoteEvent")
garagemEvent.Name = "CorreMalucoGaragemEvent"
garagemEvent.Parent = ReplicatedStorage

local dataStore = nil
pcall(function()
	dataStore = DataStoreService:GetDataStore("CorreMalucoOsasco_v1")
end)

local VEHICLES = {
	{ id = "taxi", name = "🚕 Táxi Clássico", desc = "Equilibrado e confiável", price = 0, color = Color3.fromRGB(248, 198, 28) },
	{ id = "moto", name = "🛵 Moto Dogão Express", desc = "Super ágil no trânsito!", price = 150, color = Color3.fromRGB(220, 48, 42) },
	{ id = "esportivo", name = "🏎️ Esportivo Autonomistas", desc = "Mais rápido + drift turbo!", price = 320, color = Color3.fromRGB(38, 125, 230) },
	{ id = "camionete", name = "🚙 4x4 Ponte Metálica", desc = "Alta, forte e salta longe!", price = 480, color = Color3.fromRGB(58, 165, 88) },
	{ id = "onibus", name = "🚌 Ônibus de Osasco", desc = "Gigante e hilário!", price = 650, color = Color3.fromRGB(235, 240, 248) },
}

local SKINS = {
	{ id = "classico", name = "Táxi Clássico Osasco", price = 0, primary = Color3.fromRGB(248, 198, 28), accent = Color3.fromRGB(25, 27, 32), material = Enum.Material.SmoothPlastic, signText = "CORRE MALUCO", signColor = Color3.fromRGB(255, 232, 95), plate = "OSA-18", underglow = nil },
	{ id = "dogao", name = "Dogão Turbo", price = 80, primary = Color3.fromRGB(215, 48, 42), accent = Color3.fromRGB(252, 210, 45), material = Enum.Material.SmoothPlastic, signText = "DOGÃO TURBO", signColor = Color3.fromRGB(255, 215, 50), plate = "DOG-01", underglow = nil },
	{ id = "ponte", name = "Ponte Metálica Gold", price = 160, primary = Color3.fromRGB(240, 185, 35), accent = Color3.fromRGB(58, 64, 74), material = Enum.Material.Metal, signText = "PONTE GOLD", signColor = Color3.fromRGB(255, 225, 80), plate = "PNT-90", underglow = Color3.fromRGB(255, 200, 40) },
	{ id = "autonomistas", name = "Expresso Autonomistas", price = 260, primary = Color3.fromRGB(38, 118, 225), accent = Color3.fromRGB(240, 244, 250), material = Enum.Material.Metal, signText = "EXPRESSO OSA", signColor = Color3.fromRGB(115, 215, 255), plate = "AUT-60", underglow = Color3.fromRGB(60, 175, 255) },
	{ id = "acai", name = "Açaí do Km 18", price = 400, primary = Color3.fromRGB(118, 42, 168), accent = Color3.fromRGB(215, 115, 255), material = Enum.Material.Metal, signText = "AÇAÍ KM 18", signColor = Color3.fromRGB(220, 130, 255), plate = "KM-018", underglow = Color3.fromRGB(185, 75, 255) },
	{ id = "lenda", name = "Lenda de Osasco VIP", price = 650, primary = Color3.fromRGB(24, 26, 32), accent = Color3.fromRGB(255, 205, 45), material = Enum.Material.Metal, signText = "LENDA OSASCO", signColor = Color3.fromRGB(255, 215, 55), plate = "LENDA", underglow = Color3.fromRGB(255, 205, 45) },
}

local skinById, vehById = {}, {}
for _, sk in ipairs(SKINS) do skinById[sk.id] = sk end
for _, v in ipairs(VEHICLES) do vehById[v.id] = v end

local playerProfiles = {}

local function applySkinToCar(player, skinId)
	local sk = skinById[skinId] or SKINS[1]
	local carsFolder = Workspace:FindFirstChild("CarrosOsasco")
	if not carsFolder then return end
	local car = carsFolder:FindFirstChild("Carro_" .. tostring(player.UserId))
	if not car then return end

	for _, part in ipairs(car:GetChildren()) do
		if part:IsA("BasePart") then
			local role = part:GetAttribute("SkinRole")
			if role == "Primary" then
				part.Color = sk.primary
				part.Material = sk.material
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
						if lbl and lbl:IsA("TextLabel") then lbl.Text = sk.signText end
					end
				end
			elseif part.Name == "PlacaCarro" then
				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("SurfaceGui") then
						local lbl = child:FindFirstChild("Texto")
						if lbl and lbl:IsA("TextLabel") then lbl.Text = sk.plate end
					end
				end
			end
		end
	end
end

local function spawnEquippedVehicle(player)
	local prof = playerProfiles[player]
	if not prof then return end
	local bind = ServerStorage:WaitForChild("CorreMalucoSpawnVehicle", 10)
	if bind and bind:IsA("BindableFunction") then
		bind:Invoke(player, prof.equippedVehicle)
		applySkinToCar(player, prof.equipped)
	end
end

local function buildPayload(prof, toast)
	local skinList, vehList = {}, {}
	for _, sk in ipairs(SKINS) do
		table.insert(skinList, { id = sk.id, name = sk.name, price = sk.price, color = sk.primary, accent = sk.accent, hasGlow = sk.underglow ~= nil })
	end
	for _, v in ipairs(VEHICLES) do
		table.insert(vehList, { id = v.id, name = v.name, desc = v.desc, price = v.price, color = v.color })
	end
	return {
		kind = "Sync",
		catalog = skinList,
		owned = prof.owned,
		equipped = prof.equipped,
		vehicles = vehList,
		ownedVehicles = prof.ownedVehicles,
		equippedVehicle = prof.equippedVehicle,
		toast = toast,
	}
end

local function syncClient(player, toast)
	local prof = playerProfiles[player]
	if not prof then return end
	garagemEvent:FireClient(player, buildPayload(prof, toast))
end

local function ensureLeaderstats(player)
	local ls = player:FindFirstChild("leaderstats") or Instance.new("Folder")
	ls.Name = "leaderstats"; ls.Parent = player
	local money = ls:FindFirstChild("Dinheiro") or Instance.new("IntValue")
	money.Name = "Dinheiro"; money.Parent = ls
	local rides = ls:FindFirstChild("Corridas") or Instance.new("IntValue")
	rides.Name = "Corridas"; rides.Parent = ls
	local combo = ls:FindFirstChild("Combo") or Instance.new("IntValue")
	combo.Name = "Combo"; combo.Parent = ls
	return money, rides, combo
end

local function loadProfile(player)
	local money, rides = ensureLeaderstats(player)
	local prof = {
		owned = { classico = true },
		equipped = "classico",
		ownedVehicles = { taxi = true },
		equippedVehicle = "taxi",
	}

	if dataStore then
		local ok, saved = pcall(function() return dataStore:GetAsync("p_" .. tostring(player.UserId)) end)
		if ok and type(saved) == "table" then
			if type(saved.money) == "number" then money.Value = math.max(money.Value, math.floor(saved.money)) end
			if type(saved.rides) == "number" then rides.Value = math.max(rides.Value, math.floor(saved.rides)) end
			if type(saved.owned) == "table" then
				for id, v in pairs(saved.owned) do if v and skinById[id] then prof.owned[id] = true end end
			end
			if type(saved.equipped) == "string" and prof.owned[saved.equipped] then prof.equipped = saved.equipped end
			if type(saved.ownedVehicles) == "table" then
				for id, v in pairs(saved.ownedVehicles) do if v and vehById[id] then prof.ownedVehicles[id] = true end end
			end
			if type(saved.equippedVehicle) == "string" and prof.ownedVehicles[saved.equippedVehicle] then
				prof.equippedVehicle = saved.equippedVehicle
			end
		end
	end

	playerProfiles[player] = prof

	task.spawn(function()
		local carsFolder = Workspace:WaitForChild("CarrosOsasco", 10)
		if carsFolder then carsFolder:WaitForChild("Carro_" .. tostring(player.UserId), 10) end
		if player.Parent and playerProfiles[player] then
			if prof.equippedVehicle ~= "taxi" then
				spawnEquippedVehicle(player)
			else
				applySkinToCar(player, prof.equipped)
			end
			syncClient(player, nil)
		end
	end)
end

local function saveProfile(player)
	local prof = playerProfiles[player]
	if not prof or not dataStore then return end
	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	local rides = ls and ls:FindFirstChild("Corridas")
	pcall(function()
		dataStore:SetAsync("p_" .. tostring(player.UserId), {
			money = money and money.Value or 0,
			rides = rides and rides.Value or 0,
			owned = prof.owned,
			equipped = prof.equipped,
			ownedVehicles = prof.ownedVehicles,
			equippedVehicle = prof.equippedVehicle,
		})
	end)
end

garagemEvent.OnServerEvent:Connect(function(player, action, itemId)
	local prof = playerProfiles[player]
	if not prof then return end
	if action == "RequestSync" then syncClient(player, nil); return end

	if action == "SelectOrBuy" then
		local sk = skinById[itemId]
		if not sk then return end
		if prof.owned[itemId] then
			prof.equipped = itemId
			applySkinToCar(player, itemId)
			syncClient(player, "Skin equipada: " .. sk.name .. "!")
		else
			local ls = player:FindFirstChild("leaderstats")
			local money = ls and ls:FindFirstChild("Dinheiro")
			if money and money.Value >= sk.price then
				money.Value -= sk.price
				prof.owned[itemId] = true
				prof.equipped = itemId
				applySkinToCar(player, itemId)
				syncClient(player, "Comprou e equipou: " .. sk.name .. "!")
				task.spawn(saveProfile, player)
			else
				syncClient(player, "Falta dinheiro! Faça mais corridas ou fugas!")
			end
		end
	elseif action == "SelectOrBuyVehicle" then
		local v = vehById[itemId]
		if not v then return end
		if prof.ownedVehicles[itemId] then
			prof.equippedVehicle = itemId
			spawnEquippedVehicle(player)
			syncClient(player, "Veículo equipado: " .. v.name .. "!")
		else
			local ls = player:FindFirstChild("leaderstats")
			local money = ls and ls:FindFirstChild("Dinheiro")
			if money and money.Value >= v.price then
				money.Value -= v.price
				prof.ownedVehicles[itemId] = true
				prof.equippedVehicle = itemId
				spawnEquippedVehicle(player)
				syncClient(player, "Comprou: " .. v.name .. "!")
				task.spawn(saveProfile, player)
			else
				syncClient(player, "Falta dinheiro! Custa R$ " .. tostring(v.price) .. ".")
			end
		end
	end
end)

Players.PlayerAdded:Connect(loadProfile)
Players.PlayerRemoving:Connect(function(player) saveProfile(player); playerProfiles[player] = nil end)
for _, plr in ipairs(Players:GetPlayers()) do task.spawn(loadProfile, plr) end
game:BindToClose(function() for _, plr in ipairs(Players:GetPlayers()) do saveProfile(plr) end end)

print("Corre Maluco: garagem, 5 veiculos e skins prontos")
