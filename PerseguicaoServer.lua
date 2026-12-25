-- Corre Maluco Osasco V4 — Radares + Perseguição Justa com IA de Vias (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: PerseguicaoServer)

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local FOLDER_NAME = "PerseguicaoOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local chaseFolder = Instance.new("Folder")
chaseFolder.Name = FOLDER_NAME
chaseFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoPerseguicaoEvent")
if oldEvent then
	oldEvent:Destroy()
end
local chaseEvent = Instance.new("RemoteEvent")
chaseEvent.Name = "CorreMalucoPerseguicaoEvent"
chaseEvent.Parent = ReplicatedStorage

local function makePart(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- 1. 5 Radares (Radar da Ponte Metálica exige minY = 16 para não disparar por baixo!)
local RADAR_SPOTS = {
	{ pos = Vector3.new(-620, 1.0, 72.5), name = "Radar Km 18", minY = -2 },
	{ pos = Vector3.new(-260, 1.0, 7.5), name = "Radar Bela Vista", minY = -2 },
	{ pos = Vector3.new(180, 1.0, 72.5), name = "Radar Centro", minY = -2 },
	{ pos = Vector3.new(636, 22.2, 40), name = "Radar Ponte Metálica", minY = 16 },
	{ pos = Vector3.new(840, 1.0, 7.5), name = "Radar Vila Yara", minY = -2 },
}

for i, r in ipairs(RADAR_SPOTS) do
	local base = r.pos
	makePart(chaseFolder, "PosteRadar_" .. i, Vector3.new(1.0, 11, 1.0), CFrame.new(base + Vector3.new(0, 5.5, 0)), Color3.fromRGB(80, 86, 96), Enum.Material.Metal)
	local box = makePart(chaseFolder, "CaixaRadar_" .. i, Vector3.new(2.6, 3.0, 2.2), CFrame.new(base + Vector3.new(0, 11.2, 0)), Color3.fromRGB(230, 234, 240), Enum.Material.Metal)
	makePart(chaseFolder, "LenteRadar_" .. i, Vector3.new(1.2, 1.2, 2.4), CFrame.new(base + Vector3.new(0, 11.2, 0)), Color3.fromRGB(235, 55, 55), Enum.Material.Neon)

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(120, 28)
	bill.StudsOffset = Vector3.new(0, 3.2, 0)
	bill.MaxDistance = 240
	bill.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
	lbl.BackgroundTransparency = 0.2
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 95, 85)
	lbl.TextScaled = true
	lbl.Text = "📸 RADAR 68"
	lbl.Parent = bill
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = lbl
end

local function createPatrolCar(player, startPos)
	local model = Instance.new("Model")
	model.Name = "Patrulha_" .. tostring(player.UserId)
	model.Parent = chaseFolder

	local rootCF = CFrame.new(startPos)
	local body = makePart(model, "Corpo", Vector3.new(7.2, 2.0, 14.0), rootCF, Color3.fromRGB(24, 28, 36), Enum.Material.SmoothPlastic)
	model.PrimaryPart = body

	makePart(model, "FaixaBranca", Vector3.new(7.35, 0.9, 6.2), rootCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic)
	makePart(model, "Cabine", Vector3.new(6.2, 1.9, 6.0), rootCF * CFrame.new(0, 1.85, 0.4), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic)
	makePart(model, "Vidros", Vector3.new(6.35, 1.3, 5.2), rootCF * CFrame.new(0, 1.9, 0.4), Color3.fromRGB(55, 95, 140), Enum.Material.Glass)
	makePart(model, "Farol", Vector3.new(5.8, 0.6, 0.3), rootCF * CFrame.new(0, 0.2, -7.05), Color3.fromRGB(255, 250, 210), Enum.Material.Neon)

	local giroAzul = makePart(model, "GiroAzul", Vector3.new(2.2, 0.75, 1.1), rootCF * CFrame.new(-1.2, 3.15, 0.4), Color3.fromRGB(40, 130, 255), Enum.Material.Neon)
	local giroVerm = makePart(model, "GiroVermelho", Vector3.new(2.2, 0.75, 1.1), rootCF * CFrame.new(1.2, 3.15, 0.4), Color3.fromRGB(255, 45, 45), Enum.Material.Neon)

	return model, giroAzul, giroVerm
end

local HORIZ_Z = OsascoConfig.ROAD_GRID.horizontalZ
local VERT_X = OsascoConfig.ROAD_GRID.verticalX
local BOUNDS = OsascoConfig.ROAD_GRID.bounds

local function nearestValue(list, val)
	local best = list[1]
	local bestD = math.abs(val - best)
	for i = 2, #list do
		local d = math.abs(val - list[i])
		if d < bestD then
			bestD = d
			best = list[i]
		end
	end
	return best
end

-- Calcula próximo destino respeitando ruas (evita atravessar prédios e Rio Tietê!)
local function computeRoadSteerPos(fromPos, targetPos, rayParams)
	local flatFrom = Vector3.new(fromPos.X, fromPos.Y + 2.0, fromPos.Z)
	local flatDelta = Vector3.new(targetPos.X - fromPos.X, 0, targetPos.Z - fromPos.Z)
	local dist = flatDelta.Magnitude
	if dist < 24 then
		return targetPos
	end

	-- Linha direta livre? Vai direto!
	local hit = Workspace:Raycast(flatFrom, flatDelta.Unit * math.min(dist, 80), rayParams)
	if not hit then
		return targetPos
	end

	-- Bloqueado por prédio: navega pelo eixo da avenida mais próxima (L-path urbano)
	local roadZ = nearestValue(HORIZ_Z, fromPos.Z)
	local roadX = nearestValue(VERT_X, fromPos.X)
	local targetRoadZ = nearestValue(HORIZ_Z, targetPos.Z)
	local targetRoadX = nearestValue(VERT_X, targetPos.X)

	if math.abs(fromPos.Z - roadZ) > 18 and math.abs(fromPos.X - roadX) > 18 then
		local dToH = math.abs(fromPos.Z - roadZ)
		local dToV = math.abs(fromPos.X - roadX)
		if dToH <= dToV then
			return Vector3.new(fromPos.X, fromPos.Y, roadZ)
		else
			return Vector3.new(roadX, fromPos.Y, fromPos.Z)
		end
	end

	if math.abs(fromPos.Z - targetRoadZ) > 18 then
		return Vector3.new(targetRoadX, fromPos.Y, roadZ)
	end
	return Vector3.new(targetPos.X, fromPos.Y, targetRoadZ)
end

local function sampleRoadY(pos, fallbackY, rayParams)
	local hit = Workspace:Raycast(Vector3.new(pos.X, pos.Y + 25, pos.Z), Vector3.new(0, -60, 0), rayParams)
	if hit and hit.Position.Y >= 0 then
		return hit.Position.Y + 2.2
	end
	return math.max(fallbackY, 3.0)
end

local chaseStates = {}
local ESCAPE_DURATION = 18
local SPEED_TRIGGER = 60
local REWARD_COOLDOWN = 35

local function clearChase(player)
	local st = chaseStates[player]
	if not st then
		return
	end
	if st.patrol and st.patrol.Parent then
		st.patrol:Destroy()
	end
	st.patrol = nil
	st.giroA = nil
	st.giroV = nil
	st.stars = 0
	st.timeLeft = 0
	st.closeTimer = 0
end

local function addMoney(player, delta)
	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	if money then
		money.Value = math.max(0, money.Value + delta)
	end
end

local function notifyEscapeProgress(player, starsWon)
	local bind = ServerStorage:FindFirstChild("CorreMalucoUpdateProgress")
	if bind and bind:IsA("BindableFunction") then
		pcall(function()
			bind:Invoke(player, "recordAdd", "totalEscapes", 1)
			bind:Invoke(player, "recordMax", "bestEscapeStars", starsWon)
		end)
	end
	local hook = ServerStorage:FindFirstChild("CorreMalucoGameHook")
	if hook and hook:IsA("BindableEvent") then
		hook:Fire(player, "EscapeCompleted", { stars = starsWon })
	end
end

local function triggerRadar(player, radarName, carPos, carLook, rayParams)
	local st = chaseStates[player]
	if not st then
		return
	end
	st.stars = math.min((st.stars or 0) + 1, 3)
	st.timeLeft = ESCAPE_DURATION
	st.closeTimer = 0

	if not st.patrol or not st.patrol.Parent then
		local rawSpawn = carPos - carLook * 95
		local clampedX = math.clamp(rawSpawn.X, BOUNDS.minX + 60, BOUNDS.maxX - 60)
		local clampedZ = math.clamp(rawSpawn.Z, -260, 460)
		local spawnPos = Vector3.new(clampedX, math.max(carPos.Y, 3.0), clampedZ)
		spawnPos = Vector3.new(spawnPos.X, sampleRoadY(spawnPos, carPos.Y, rayParams), spawnPos.Z)
		local model, gA, gV = createPatrolCar(player, spawnPos)
		st.patrol = model
		st.patrolPos = spawnPos
		st.giroA = gA
		st.giroV = gV
	end

	chaseEvent:FireClient(player, {
		kind = "Flash",
		stars = st.stars,
		timeLeft = st.timeLeft,
		text = "📸 " .. radarName .. "! Patrulha de Osasco na sua cola!",
	})
end

Players.PlayerAdded:Connect(function(player)
	chaseStates[player] = { stars = 0, timeLeft = 0, lastRadarAt = 0, lastRewardAt = -999, closeTimer = 0 }
end)
Players.PlayerRemoving:Connect(function(player)
	clearChase(player)
	chaseStates[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	chaseStates[plr] = { stars = 0, timeLeft = 0, lastRadarAt = 0, lastRewardAt = -999, closeTimer = 0 }
end

local ticketQuotes = {
	"🚔 MULTA DO DETRAN DE OSASCO! -R$ 15 (toma um café e dirige direito!)",
	"🚔 PARADO PELA PATRULHA! -R$ 15 (passou voando no radar da Autonomistas!)",
	"🚔 ENCOSTA O CARRO! -R$ 15 (o radar até saiu fumaça!)",
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

task.spawn(function()
	local blinkTimer = 0
	local blinkFlip = false
	while chaseFolder.Parent do
		local dt = task.wait(0.06)
		blinkTimer += dt
		if blinkTimer >= 0.22 then
			blinkTimer = 0
			blinkFlip = not blinkFlip
		end

		local now = os.clock()
		local carsFolder = Workspace:FindFirstChild("CarrosOsasco")
		local trafficFolder = Workspace:FindFirstChild("TransitoOsasco")
		local eventsFolder = Workspace:FindFirstChild("EventosOsasco")
		local excl = { chaseFolder }
		if carsFolder then table.insert(excl, carsFolder) end
		if trafficFolder then table.insert(excl, trafficFolder) end
		if eventsFolder then table.insert(excl, eventsFolder) end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr.Character then
				table.insert(excl, plr.Character)
			end
		end
		rayParams.FilterDescendantsInstances = excl

		for player, st in pairs(chaseStates) do
			if player.Parent and carsFolder then
				local car = carsFolder:FindFirstChild("Carro_" .. tostring(player.UserId))
				local ch = car and car:FindFirstChild("Chassi")
				local seat = car and car:FindFirstChild("DriverSeat")
				local recentlySwapped = car and (now - (car:GetAttribute("LastSwapAt") or 0) < 2.0)

				-- 1. Radares (respeitam minY e limite justo)
				if ch and seat and seat.Occupant and not recentlySwapped and (now - (st.lastRadarAt or 0) >= 6.5) then
					local vId = car:GetAttribute("VehicleId") or "taxi"
					local triggerSpeed = vId == "onibus" and 56 or SPEED_TRIGGER
					local speed = ch.AssemblyLinearVelocity.Magnitude
					if speed >= triggerSpeed then
						local p = ch.Position
						for _, r in ipairs(RADAR_SPOTS) do
							if p.Y >= r.minY then
								local flatD = (Vector3.new(p.X, 0, p.Z) - Vector3.new(r.pos.X, 0, r.pos.Z)).Magnitude
								if flatD <= 38 then
									st.lastRadarAt = now
									triggerRadar(player, r.name, p, ch.CFrame.LookVector, rayParams)
									break
								end
							end
						end
					end
				end

				-- 2. Atualização da perseguição
				if st.stars > 0 and st.patrol and st.patrol.Parent then
					if st.giroA and st.giroV then
						st.giroA.Color = blinkFlip and Color3.fromRGB(35, 130, 255) or Color3.fromRGB(20, 35, 70)
						st.giroV.Color = (not blinkFlip) and Color3.fromRGB(255, 45, 45) or Color3.fromRGB(75, 20, 20)
					end

					local charRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					local targetRef = ch or charRoot
					if targetRef then
						local targetPos = Vector3.new(targetRef.Position.X, math.max(targetRef.Position.Y, 3.0), targetRef.Position.Z)
						local steerPos = computeRoadSteerPos(st.patrolPos, targetPos, rayParams)
						local delta = Vector3.new(steerPos.X - st.patrolPos.X, 0, steerPos.Z - st.patrolPos.Z)
						local directDist = (Vector3.new(targetPos.X, 0, targetPos.Z) - Vector3.new(st.patrolPos.X, 0, st.patrolPos.Z)).Magnitude

						local vMax = (car and car:GetAttribute("MaxSpeed")) or 72
						local patrolSpeed = math.clamp(vMax * 0.76 + st.stars * 5.5, 50, 88)

						if delta.Magnitude > 2.5 then
							local step = math.min(patrolSpeed * dt, delta.Magnitude)
							local dir = delta.Unit
							local nextXZ = st.patrolPos + dir * step
							-- Mantém patrulha longe do Rio Tietê
							nextXZ = Vector3.new(
								math.clamp(nextXZ.X, BOUNDS.minX + 40, BOUNDS.maxX - 40),
								st.patrolPos.Y,
								math.clamp(nextXZ.Z, -300, 480)
							)
							local roadY = sampleRoadY(nextXZ, st.patrolPos.Y, rayParams)
							st.patrolPos = Vector3.new(nextXZ.X, roadY, nextXZ.Z)
							local lookTarget = Vector3.new(st.patrolPos.X + dir.X * 10, st.patrolPos.Y, st.patrolPos.Z + dir.Z * 10)
							st.patrol:PivotTo(CFrame.lookAt(st.patrolPos, lookTarget))
						end

						local playerSpeed = ch and ch.AssemblyLinearVelocity.Magnitude or (charRoot and charRoot.AssemblyLinearVelocity.Magnitude or 0)
						if not recentlySwapped and directDist <= 16 and playerSpeed < 44 then
							st.closeTimer += dt
							if st.closeTimer >= 0.75 then
								addMoney(player, -15)
								clearChase(player)
								chaseEvent:FireClient(player, {
									kind = "Ended",
									escaped = false,
									text = ticketQuotes[math.random(1, #ticketQuotes)],
								})
							end
						else
							st.closeTimer = 0
							st.timeLeft -= dt
							if st.timeLeft <= 0 then
								local starsWon = st.stars
								local baseReward = starsWon == 1 and 35 or (starsWon == 2 and 60 or 95)
								local canReward = (now - (st.lastRewardAt or -999)) >= REWARD_COOLDOWN
								clearChase(player)
								if canReward then
									st.lastRewardAt = now
									addMoney(player, baseReward)
									notifyEscapeProgress(player, starsWon)
									chaseEvent:FireClient(player, {
										kind = "Ended",
										escaped = true,
										text = string.format("🏆 FUGA PERFEITA (%d⭐)! +R$ %d", starsWon, baseReward),
									})
								else
									chaseEvent:FireClient(player, {
										kind = "Ended",
										escaped = true,
										text = string.format("💨 Despistou (%d⭐)! Aguarde um pouco para novo bônus.", starsWon),
									})
								end
							end
						end
					end
				end
			end
		end
	end
end)

print("Corre Maluco V4: radares com altura Y e patrulha com IA de vias prontos")
