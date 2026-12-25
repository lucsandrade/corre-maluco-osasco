-- Corre Maluco Osasco V4 — Dogões, Rampas com Salto Real, Desafios Persistentes, Hora do Rush & Corrida Relâmpago (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: EventosOsascoServer)

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local FOLDER_NAME = "EventosOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end
local eventsFolder = Instance.new("Folder")
eventsFolder.Name = FOLDER_NAME
eventsFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoEventosEvent")
if oldEvent then
	oldEvent:Destroy()
end
local eventosEvent = Instance.new("RemoteEvent")
eventosEvent.Name = "CorreMalucoEventosEvent"
eventosEvent.Parent = ReplicatedStorage

local oldHook = ServerStorage:FindFirstChild("CorreMalucoGameHook")
if oldHook then
	oldHook:Destroy()
end
local gameHook = Instance.new("BindableEvent")
gameHook.Name = "CorreMalucoGameHook"
gameHook.Parent = ServerStorage

Workspace:SetAttribute("OsascoRushActive", false)

local rushMultiplier = 1
local CHALLENGES = OsascoConfig.CHALLENGES
local challengeById = OsascoConfig.CHALLENGE_BY_ID
local playerProgress = {}
local lastDogaoClaim = {}

local function addMoney(player, amount)
	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	if money then
		money.Value += amount
	end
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

local function saveChallengeProgress(player, chId, count, done)
	local bind = ServerStorage:FindFirstChild("CorreMalucoUpdateProgress")
	if bind and bind:IsA("BindableFunction") then
		pcall(function()
			bind:Invoke(player, "challenge", chId, { count = count, done = done })
		end)
	end
end

local function updateRecord(player, kind, key, val)
	local bind = ServerStorage:FindFirstChild("CorreMalucoUpdateProgress")
	if bind and bind:IsA("BindableFunction") then
		pcall(function()
			bind:Invoke(player, kind, key, val)
		end)
	end
end

local function syncChallenges(player, toast)
	local prog = playerProgress[player]
	if not prog or not player.Parent then
		return
	end
	local list = {}
	for _, ch in ipairs(CHALLENGES) do
		table.insert(list, {
			id = ch.id,
			title = ch.title,
			cur = math.min(prog.counts[ch.id] or 0, ch.goal),
			goal = ch.goal,
			reward = ch.reward,
			done = prog.done[ch.id] == true,
		})
	end
	local records = prog.records or {}
	local getBind = ServerStorage:FindFirstChild("CorreMalucoGetProfile")
	if getBind and getBind:IsA("BindableFunction") then
		local ok, saved = pcall(function()
			return getBind:Invoke(player)
		end)
		if ok and saved and saved.records then
			records = saved.records
			prog.records = records
		end
	end
	eventosEvent:FireClient(player, {
		kind = "Challenges",
		list = list,
		records = records,
		toast = toast,
		rushActive = rushMultiplier > 1,
	})
end

local function incrementChallenge(player, chId, amount)
	local prog = playerProgress[player]
	if not prog or prog.done[chId] then
		return
	end
	local def = challengeById[chId]
	if not def then
		return
	end
	prog.counts[chId] = (prog.counts[chId] or 0) + (amount or 1)
	if prog.counts[chId] >= def.goal then
		prog.done[chId] = true
		addMoney(player, def.reward)
		saveChallengeProgress(player, chId, prog.counts[chId], true)
		syncChallenges(player, string.format("🏆 DESAFIO CONCLUÍDO: %s (+R$ %d!)", def.title, def.reward))
	else
		saveChallengeProgress(player, chId, prog.counts[chId], false)
		syncChallenges(player, nil)
	end
end

-- Recebe eventos reais de sessão (sem exploit de rejoin!)
gameHook.Event:Connect(function(player, eventType, data)
	if not player or not player.Parent or not playerProgress[player] then
		return
	end
	if eventType == "RideCompleted" then
		incrementChallenge(player, "corrida1", 1)
		incrementChallenge(player, "corrida10", 1)
		if type(data) == "table" then
			if (data.combo or 0) >= 4 then
				incrementChallenge(player, "combo4", 4)
			end
			if data.missionType == "vip" then
				incrementChallenge(player, "vip3", 1)
			end
		end
	elseif eventType == "EscapeCompleted" then
		incrementChallenge(player, "fuga3", 1)
	elseif eventType == "DriftTurbo" then
		updateRecord(player, "recordAdd", "totalDrifts", 1)
		incrementChallenge(player, "drift5", 1)
		-- Verifica se o drift foi dentro de uma das 3 Zonas de Drift Bonus
		if typeof(data) == "Vector3" then
			for _, dz in ipairs({ Vector3.new(225, 1.35, 160), Vector3.new(1015, 1.35, 360), Vector3.new(1040, 1.35, -455) }) do
				if (Vector3.new(data.X, 0, data.Z) - Vector3.new(dz.X, 0, dz.Z)).Magnitude <= 42 then
					local prize = 15 * rushMultiplier
					addMoney(player, prize)
					eventosEvent:FireClient(player, {
						kind = "Banner",
						text = string.format("🔥 ZONA DE DRIFT! +R$ %d", prize),
						color = Color3.fromRGB(255, 165, 50),
					})
					break
				end
			end
		end
	elseif eventType == "HighSpeed" then
		incrementChallenge(player, "speed1", 1)
	end
end)

-- 1. 22 Dogões Dourados espalhados pela Osasco real (V7)
local DOGAO_SPOTS = {
	Vector3.new(-760, 4.0, -315), Vector3.new(-320, 4.0, -240), Vector3.new(105, 4.0, -195),
	Vector3.new(480, 4.0, -110), Vector3.new(720, 4.0, 120), Vector3.new(980, 4.0, 380),
	Vector3.new(120, 4.0, 120), Vector3.new(140, 4.0, 480), Vector3.new(560, 4.2, -70),
	Vector3.new(560, 4.0, -152), Vector3.new(320, 4.0, -435), Vector3.new(105, 22.0, -535),
	Vector3.new(580, 22.0, -510), Vector3.new(1050, 22.0, -525), Vector3.new(-1010, 22.0, -690),
	Vector3.new(105, 4.0, -715), Vector3.new(-360, 4.0, -765), Vector3.new(580, 4.0, -665),
	Vector3.new(1050, 4.0, -645), Vector3.new(-680, 4.0, -20), Vector3.new(-720, 4.0, 120),
	Vector3.new(330, 4.0, 150),
}

local collectibles = {}
for i, pos in ipairs(DOGAO_SPOTS) do
	local p = Instance.new("Part")
	p.Name = "DogaoDourado_" .. tostring(i)
	p.Size = Vector3.new(4.2, 2.0, 2.0)
	p.CFrame = CFrame.new(pos)
	p.Color = Color3.fromRGB(255, 205, 35)
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Parent = eventsFolder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(110, 30)
	bill.StudsOffset = Vector3.new(0, 3.2, 0)
	bill.MaxDistance = 260
	bill.Parent = p
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 230, 80)
	lbl.TextStrokeTransparency = 0.2
	lbl.TextScaled = true
	lbl.Text = "🌭 +R$ 10"
	lbl.Parent = bill
	table.insert(collectibles, { part = p, basePos = pos, active = true, respawnAt = 0 })
end

-- 2. 8 Rampas de Salto Maluco (alinhadas às novas avenidas reais)
local RAMP_SPOTS = {
	{ pos = Vector3.new(-540, 1.0, -275), rotY = 82, name = "Salto Quitaúna" },
	{ pos = Vector3.new(112, 1.0, -40), rotY = 3, name = "Salto do Centro" },
	{ pos = Vector3.new(570, 1.0, 260), rotY = 2, name = "Salto Bela Vista" },
	{ pos = Vector3.new(-420, 1.0, 470), rotY = 86, name = "Salto das Flores" },
	{ pos = Vector3.new(990, 1.0, 250), rotY = -5, name = "Salto Vila Yara" },
	{ pos = Vector3.new(-1065, 1.0, 180), rotY = -6, name = "Salto Rodoanel" },
	{ pos = Vector3.new(-130, 1.0, -740), rotY = 84, name = "Salto Castello Oeste" },
	{ pos = Vector3.new(820, 1.0, -655), rotY = 88, name = "Salto Castello Leste" },
}

-- 2b. 12 Anéis/Portais de Turbo espalhados pela Osasco real (+R$ 12 + boost!)
local TURBO_RINGS = {
	{ pos = Vector3.new(-540, 6.5, -278), rotY = 82, name = "Turbo Km 18" },
	{ pos = Vector3.new(-110, 6.5, -218), rotY = 84, name = "Turbo Autonomistas" },
	{ pos = Vector3.new(300, 6.5, -152), rotY = 78, name = "Turbo Centro" },
	{ pos = Vector3.new(840, 6.5, 240), rotY = 45, name = "Turbo Vila Yara" },
	{ pos = Vector3.new(105, 24.5, -535), rotY = 0, name = "Turbo Viaduto Central" },
	{ pos = Vector3.new(580, 24.5, -510), rotY = 0, name = "Turbo Viaduto Bonfim" },
	{ pos = Vector3.new(1050, 24.5, -525), rotY = 0, name = "Turbo Viaduto Altino" },
	{ pos = Vector3.new(-590, 6.5, -798), rotY = 82, name = "Turbo Castello Oeste" },
	{ pos = Vector3.new(340, 6.5, -690), rotY = 84, name = "Turbo Sem Parar" },
	{ pos = Vector3.new(-1090, 6.5, 420), rotY = 5, name = "Turbo Rodoanel" },
	{ pos = Vector3.new(-280, 6.5, 15), rotY = 83, name = "Turbo Feijó" },
	{ pos = Vector3.new(420, 6.5, 440), rotY = 75, name = "Turbo Santo Antônio" },
}
local ringParts = {}
local ringCooldowns = {}
for i, tr in ipairs(TURBO_RINGS) do
	local rot = CFrame.Angles(0, math.rad(tr.rotY), 0)
	local portal = Instance.new("Part")
	portal.Name = "AnelTurbo_" .. tostring(i)
	portal.Shape = Enum.PartType.Cylinder
	portal.Size = Vector3.new(1.4, 15, 15)
	portal.CFrame = CFrame.new(tr.pos) * rot * CFrame.Angles(0, math.rad(90), 0)
	portal.Color = Color3.fromRGB(55, 225, 255)
	portal.Material = Enum.Material.Neon
	portal.Transparency = 0.55
	portal.Anchored = true
	portal.CanCollide = false
	portal.CanQuery = false
	portal.CanTouch = false
	portal.Parent = eventsFolder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(140, 28)
	bill.StudsOffset = Vector3.new(0, 9.5, 0)
	bill.MaxDistance = 260
	bill.Parent = portal
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(95, 235, 255)
	lbl.TextStrokeTransparency = 0.25
	lbl.TextScaled = true
	lbl.Text = "💨 +R$ 12"
	lbl.Parent = bill

	table.insert(ringParts, { part = portal, pos = tr.pos, name = tr.name })
end

-- 2c. 3 Zonas Visuais de Drift Bonus (Prefeitura, Shopping União e Havan/Castello)
for i, dz in ipairs({
	{ pos = Vector3.new(225, 1.35, 160), name = "ZONA DRIFT: PREFEITURA (+R$ 15)" },
	{ pos = Vector3.new(1015, 1.35, 360), name = "ZONA DRIFT: SHOPPING UNIÃO (+R$ 15)" },
	{ pos = Vector3.new(1040, 1.35, -455), name = "ZONA DRIFT: HAVAN (+R$ 15)" },
}) do
	local zRing = Instance.new("Part")
	zRing.Name = "ZonaDrift_" .. tostring(i)
	zRing.Shape = Enum.PartType.Cylinder
	zRing.Size = Vector3.new(0.25, 68, 68)
	zRing.CFrame = CFrame.new(dz.pos) * CFrame.Angles(0, 0, math.rad(90))
	zRing.Color = Color3.fromRGB(255, 145, 45)
	zRing.Material = Enum.Material.Neon
	zRing.Transparency = 0.78
	zRing.Anchored = true
	zRing.CanCollide = false
	zRing.CanQuery = false
	zRing.CanTouch = false
	zRing.Parent = eventsFolder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(210, 30)
	bill.StudsOffset = Vector3.new(0, 12, 0)
	bill.MaxDistance = 240
	bill.Parent = zRing
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 185, 75)
	lbl.TextStrokeTransparency = 0.25
	lbl.TextScaled = true
	lbl.Text = "🔥 " .. dz.name
	lbl.Parent = bill
end
local jumpCooldowns = {}

for i, r in ipairs(RAMP_SPOTS) do
	local rot = CFrame.Angles(0, math.rad(r.rotY), 0)
	local ramp = Instance.new("WedgePart")
	ramp.Name = "RampaSalto_" .. tostring(i)
	ramp.Size = Vector3.new(16, 6.5, 22)
	ramp.CFrame = CFrame.new(r.pos + Vector3.new(0, 3.25, 0)) * rot
	ramp.Color = Color3.fromRGB(245, 130, 30)
	ramp.Material = Enum.Material.SmoothPlastic
	ramp.Anchored = true
	ramp.CanCollide = true
	ramp.Parent = eventsFolder

	local stripe = Instance.new("Part")
	stripe.Name = "FaixaSalto"
	stripe.Size = Vector3.new(16.2, 0.5, 2.2)
	stripe.CFrame = CFrame.new(r.pos + Vector3.new(0, 6.6, 0)) * rot * CFrame.new(0, 0, -9.8)
	stripe.Color = Color3.fromRGB(255, 225, 55)
	stripe.Material = Enum.Material.Neon
	stripe.Anchored = true
	stripe.CanCollide = false
	stripe.CanQuery = false
	stripe.CanTouch = false
	stripe.Parent = eventsFolder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(170, 36)
	bill.StudsOffset = Vector3.new(0, 8, 0)
	bill.MaxDistance = 300
	bill.Parent = stripe
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 215, 55)
	lbl.TextStrokeTransparency = 0.2
	lbl.TextScaled = true
	lbl.Text = "🚀 " .. r.name
	lbl.Parent = bill

	ramp.Touched:Connect(function(hit)
		local model = hit:FindFirstAncestorOfClass("Model")
		local ownerId = model and model:GetAttribute("OwnerUserId")
		if not ownerId or ownerId == 0 then
			return
		end
		local plr = Players:GetPlayerByUserId(ownerId)
		if not plr then
			return
		end
		local now = os.clock()
		if (jumpCooldowns[plr] or 0) + 4.0 > now then
			return
		end
		local chassis = model:FindFirstChild("Chassi")
		if chassis and chassis.AssemblyLinearVelocity.Magnitude >= 30 then
			jumpCooldowns[plr] = now
			local prize = 15 * rushMultiplier
			addMoney(plr, prize)
			updateRecord(plr, "recordAdd", "totalJumps", 1)
			incrementChallenge(plr, "salto2", 1)
			eventosEvent:FireClient(plr, {
				kind = "RampLaunch",
				forwardBoost = 18,
				upBoost = 34,
				text = string.format("🚀 SALTO MALUCO! +R$ %d", prize),
				color = Color3.fromRGB(255, 190, 40),
			})
		end
	end)
end

-- 3. Corrida Relâmpago Global (Ponto Dourado Multiplayer)
local activeFlashRace = nil
local function clearFlashRace()
	if activeFlashRace and activeFlashRace.model and activeFlashRace.model.Parent then
		activeFlashRace.model:Destroy()
	end
	activeFlashRace = nil
end

local function startFlashRace()
	clearFlashRace()
	local loc = OsascoConfig.LOCATIONS[math.random(1, #OsascoConfig.LOCATIONS)]
	local m = Instance.new("Model")
	m.Name = "CorridaRelampago"
	m.Parent = eventsFolder

	local ring = Instance.new("Part")
	ring.Name = "AnelOuro"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.6, 28, 28)
	ring.CFrame = CFrame.new(loc.pos.X, loc.pos.Y + 0.4, loc.pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromRGB(255, 215, 50)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.25
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Parent = m

	local beam = Instance.new("Part")
	beam.Name = "FeixeOuro"
	beam.Shape = Enum.PartType.Cylinder
	beam.Size = Vector3.new(180, 7, 7)
	beam.CFrame = CFrame.new(loc.pos.X, loc.pos.Y + 90, loc.pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	beam.Color = Color3.fromRGB(255, 220, 65)
	beam.Material = Enum.Material.Neon
	beam.Transparency = 0.7
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CanTouch = false
	beam.Parent = m

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(220, 42)
	bill.StudsOffset = Vector3.new(0, 12, 0)
	bill.AlwaysOnTop = true
	bill.MaxDistance = 1200
	bill.Parent = ring
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(28, 22, 12)
	lbl.BackgroundTransparency = 0.12
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 225, 65)
	lbl.TextScaled = true
	lbl.Text = "⚡ CORRIDA RELÂMPAGO\n" .. loc.name
	lbl.Parent = bill
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = lbl

	activeFlashRace = {
		model = m,
		pos = loc.pos,
		name = loc.name,
		winners = {},
		winnerCount = 0,
		endsAt = os.clock() + 35,
	}

	eventosEvent:FireAllClients({
		kind = "GlobalStatus",
		active = true,
		badge = "⚡ RELÂMPAGO: " .. loc.name,
		text = "⚡ CORRIDA RELÂMPAGO em " .. loc.name .. "! 3 primeiros de carro ganham até R$ 60!",
	})
end

-- Inicialização persistente por jogador (sem pagar desafio repetido no rejoin!)
local function setupPlayer(player)
	playerProgress[player] = { counts = {}, done = {}, records = {} }
	task.spawn(function()
		local getBind = ServerStorage:WaitForChild("CorreMalucoGetProfile", 6)
		local loaded = nil
		if getBind and getBind:IsA("BindableFunction") then
			for _ = 1, 20 do
				local ok, prof = pcall(function()
					return getBind:Invoke(player)
				end)
				if ok and prof then
					loaded = prof
					break
				end
				task.wait(0.25)
			end
		end
		if not player.Parent then
			return
		end
		if loaded then
			playerProgress[player] = {
				counts = loaded.challengeCounts or {},
				done = loaded.challengesDone or {},
				records = loaded.records or {},
			}
		end
		syncChallenges(player, nil)
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	playerProgress[player] = nil
	jumpCooldowns[player] = nil
	ringCooldowns[player] = nil
	lastDogaoClaim[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, plr)
end

-- Loop principal leve (Dogões, Ponte, Corrida Relâmpago)
task.spawn(function()
	local angle = 0
	local FLASH_PRIZES = { 60, 40, 25 }
	while eventsFolder.Parent do
		local dt = task.wait(0.12)
		angle += dt * 2.4
		local now = os.clock()

		for _, item in ipairs(collectibles) do
			if not item.active and now >= item.respawnAt then
				item.active = true
				item.part.Transparency = 0
			end
			if item.active then
				local bob = math.sin(angle * 1.3 + item.basePos.X * 0.01) * 0.6
				item.part.CFrame = CFrame.new(item.basePos.X, item.basePos.Y + bob, item.basePos.Z) * CFrame.Angles(0, angle, 0)
			end
		end

		if activeFlashRace and (now >= activeFlashRace.endsAt or activeFlashRace.winnerCount >= 3) then
			clearFlashRace()
			eventosEvent:FireAllClients({
				kind = "GlobalStatus",
				active = false,
				badge = "",
				text = "Corrida Relâmpago encerrada!",
			})
		end

		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local p = root.Position
				local crossedViaduct = false
				for _, vx in ipairs(OsascoConfig.VIADUCT_XS or { -1010, 105, 580, 1050 }) do
					local rz = OsascoConfig.GetRiverZ(vx)
					if math.abs(p.X - vx) < 24 and p.Y > 15 and math.abs(p.Z - rz) < 95 then
						crossedViaduct = true
						break
					end
				end
				if crossedViaduct then
					incrementChallenge(plr, "ponte", 1)
				end

				-- Coleta de Dogão Dourado com validação anti-teleporte
				for _, item in ipairs(collectibles) do
					if item.active and (p - item.basePos).Magnitude <= 12 then
						local last = lastDogaoClaim[plr]
						local plausible = true
						if last then
							local elapsed = now - last.at
							if elapsed < 0.8 then
								plausible = false
							elseif (p - last.pos).Magnitude / elapsed > 220 then
								plausible = false
							end
						end
						if plausible then
							lastDogaoClaim[plr] = { at = now, pos = p }
							item.active = false
							item.part.Transparency = 1
							item.respawnAt = now + 25
							local prize = 10 * rushMultiplier
							addMoney(plr, prize)
							updateRecord(plr, "recordAdd", "totalDogoes", 1)
							incrementChallenge(plr, "dogao5", 1)
							incrementChallenge(plr, "dogao15", 1)
							eventosEvent:FireClient(plr, {
								kind = "Banner",
								text = string.format("🌭 DOGÃO COLETADO! +R$ %d", prize),
								color = Color3.fromRGB(255, 225, 65),
							})
						end
					end
				end

				-- Passagem pelos 8 Anéis de Turbo (exige estar dirigindo!)
				for idx, rp in ipairs(ringParts) do
					if (p - rp.pos).Magnitude <= 14 then
						local key = tostring(plr.UserId) .. "_" .. tostring(idx)
						if (ringCooldowns[key] or 0) + 12 <= now and isDrivingOwnVehicle(plr) then
							ringCooldowns[key] = now
							local prize = 12 * rushMultiplier
							addMoney(plr, prize)
							updateRecord(plr, "recordAdd", "totalRings", 1)
							incrementChallenge(plr, "ring5", 1)
							eventosEvent:FireClient(plr, {
								kind = "RampLaunch",
								forwardBoost = 28,
								upBoost = 4,
								text = string.format("💨 %s! +R$ %d", rp.name, prize),
								color = Color3.fromRGB(95, 235, 255),
							})
						end
					end
				end

				-- Chegada da Corrida Relâmpago (exige estar dirigindo o próprio carro)
				if activeFlashRace and not activeFlashRace.winners[plr] then
					local flatD = (Vector3.new(p.X, 0, p.Z) - Vector3.new(activeFlashRace.pos.X, 0, activeFlashRace.pos.Z)).Magnitude
					if flatD <= 24 then
						local driving = isDrivingOwnVehicle(plr)
						if driving then
							activeFlashRace.winnerCount += 1
							activeFlashRace.winners[plr] = true
							local rank = activeFlashRace.winnerCount
							local prize = FLASH_PRIZES[rank] or 20
							addMoney(plr, prize)
							updateRecord(plr, "recordAdd", "totalRushWins", 1)
							eventosEvent:FireAllClients({
								kind = "Banner",
								text = string.format("⚡ %dº na Relâmpago: %s! (+R$ %d)", rank, plr.DisplayName, prize),
								color = Color3.fromRGB(255, 220, 65),
							})
						end
					end
				end
			end
		end
	end
end)

-- Alternância de Eventos Globais: Hora do Rush <-> Corrida Relâmpago
task.spawn(function()
	local turn = 0
	while eventsFolder.Parent do
		task.wait(75)
		if not eventsFolder.Parent then
			break
		end
		turn += 1
		if turn % 2 == 1 then
			rushMultiplier = 2
			Workspace:SetAttribute("OsascoRushActive", true)
			eventosEvent:FireAllClients({
				kind = "Rush",
				active = true,
				badge = "⚡ HORA DO RUSH (2x Dogão/Salto | +50% Táxi)",
				text = "⚡ HORA DO RUSH! 2x Dogões/Saltos e +50% nas corridas de táxi por 30s!",
			})
			task.wait(30)
			rushMultiplier = 1
			Workspace:SetAttribute("OsascoRushActive", false)
			eventosEvent:FireAllClients({
				kind = "Rush",
				active = false,
				badge = "",
				text = "Hora do Rush encerrada — continue no corre!",
			})
		else
			startFlashRace()
		end
	end
end)

print("Corre Maluco V4: eventos, saltos reais, desafios persistentes e Corrida Relampago prontos")
