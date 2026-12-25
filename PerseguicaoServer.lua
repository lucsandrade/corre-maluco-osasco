-- Corre Maluco Osasco V4.1 — Polícia Justa (SEM radares!), Colisão Real & Cadeia (1º DP de Osasco) + Fiança
-- Colar em: ServerScriptService > Script (nome sugerido: PerseguicaoServer)
-- A polícia SÓ persegue em infrações reais:
--   1. 3 batidas fortes no trânsito em 18s (com avisos 1/3 e 2/3)
--   2. Invadir o Calçadão de carro por > 2.5s (aviso em 1.0s)
--   3. Buzinar 2x provocando na frente do 1º DP (Delegacia de Osasco)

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

local function makePart(parent, name, size, cf, color, material, canCollide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.CanQuery = (canCollide == true)
	p.CanTouch = (canCollide == true)
	if canCollide == true then
		p.CustomPhysicalProperties = PhysicalProperties.new(0.9, 0.08, 0.0, 100, 100)
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Viatura 3D com Corpo SÓLIDO invisível (NÃO atravessa o carro do jogador!)
local vehAssets = ServerStorage:FindFirstChild("OsascoAssets") and ServerStorage.OsascoAssets:FindFirstChild("Vehicles")
local policeTpl = vehAssets and vehAssets:FindFirstChild("police")

local function createPatrolCar(player, startPos)
	local model = Instance.new("Model")
	model.Name = "Patrulha_" .. tostring(player.UserId)
	model.Parent = chaseFolder

	local rootCF = CFrame.new(startPos)
	local body = makePart(model, "Corpo", Vector3.new(6.8, 2.6, 14.4), rootCF, Color3.fromRGB(24, 28, 36), Enum.Material.SmoothPlastic, true)
	model.PrimaryPart = body

	if policeTpl and policeTpl:IsA("Model") and policeTpl.PrimaryPart then
		body.Transparency = 1
		local shell = policeTpl:Clone()
		shell.Name = "Viatura3D"
		local halfH = shell:GetAttribute("HalfHeight") or 2.05
		for _, d in ipairs(shell:GetDescendants()) do
			if d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
		shell.Parent = model
		shell:PivotTo(rootCF * CFrame.new(0, -1.3 + halfH, 0))
		local roofY = -1.3 + halfH * 2 + 0.35
		local giroAzul = makePart(model, "GiroAzul", Vector3.new(1.8, 0.55, 0.9), rootCF * CFrame.new(-0.95, roofY, 0.2), Color3.fromRGB(40, 130, 255), Enum.Material.Neon, false)
		local giroVerm = makePart(model, "GiroVermelho", Vector3.new(1.8, 0.55, 0.9), rootCF * CFrame.new(0.95, roofY, 0.2), Color3.fromRGB(255, 45, 45), Enum.Material.Neon, false)
		return model, giroAzul, giroVerm
	end

	makePart(model, "FaixaBranca", Vector3.new(7.35, 0.9, 6.2), rootCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic, false)
	makePart(model, "Cabine", Vector3.new(6.2, 1.9, 6.0), rootCF * CFrame.new(0, 1.85, 0.4), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic, false)
	makePart(model, "Vidros", Vector3.new(6.35, 1.3, 5.2), rootCF * CFrame.new(0, 1.9, 0.4), Color3.fromRGB(55, 95, 140), Enum.Material.Glass, false)
	makePart(model, "Farol", Vector3.new(5.8, 0.6, 0.3), rootCF * CFrame.new(0, 0.2, -7.05), Color3.fromRGB(255, 250, 210), Enum.Material.Neon, false)

	local giroAzul = makePart(model, "GiroAzul", Vector3.new(2.2, 0.75, 1.1), rootCF * CFrame.new(-1.2, 3.15, 0.4), Color3.fromRGB(40, 130, 255), Enum.Material.Neon, false)
	local giroVerm = makePart(model, "GiroVermelho", Vector3.new(2.2, 0.75, 1.1), rootCF * CFrame.new(1.2, 3.15, 0.4), Color3.fromRGB(255, 45, 45), Enum.Material.Neon, false)

	return model, giroAzul, giroVerm
end

local HORIZ_Z = OsascoConfig.ROAD_GRID.horizontalZ
local VERT_X = OsascoConfig.ROAD_GRID.verticalX
local LIMITS = OsascoConfig.MAP_LIMITS
local JAIL = OsascoConfig.JAIL
local BRIDGE_XS = OsascoConfig.VIADUCT_XS or { -1010, 105, 580, 1050 }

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

local function computeRoadSteerPos(fromPos, targetPos, rayParams)
	-- Detecta lados opostos do Rio Tietê curvo real e direciona para o viaduto mais próximo!
	local fromRiverZ = OsascoConfig.GetRiverZ(fromPos.X)
	local targetRiverZ = OsascoConfig.GetRiverZ(targetPos.X)
	if (fromPos.Z < fromRiverZ) ~= (targetPos.Z < targetRiverZ) then
		local bestBridgeX = nearestValue(BRIDGE_XS, fromPos.X)
		local bRiverZ = OsascoConfig.GetRiverZ(bestBridgeX)
		if math.abs(fromPos.X - bestBridgeX) >= 24 then
			local approachZ = (fromPos.Z < fromRiverZ) and (bRiverZ - 145) or (bRiverZ + 145)
			return Vector3.new(bestBridgeX, fromPos.Y, approachZ)
		end
		return Vector3.new(bestBridgeX, fromPos.Y, (targetPos.Z < targetRiverZ) and (bRiverZ - 145) or (bRiverZ + 145))
	end

	local flatFrom = Vector3.new(fromPos.X, fromPos.Y + 2.0, fromPos.Z)
	local flatDelta = Vector3.new(targetPos.X - fromPos.X, 0, targetPos.Z - fromPos.Z)
	local dist = flatDelta.Magnitude
	if dist < 26 then
		return targetPos
	end

	local hit = Workspace:Raycast(flatFrom, flatDelta.Unit * math.min(dist, 80), rayParams)
	if not hit then
		return targetPos
	end

	local roadZ = nearestValue(HORIZ_Z, fromPos.Z)
	local roadX = nearestValue(VERT_X, fromPos.X)
	local targetRoadZ = nearestValue(HORIZ_Z, targetPos.Z)
	local targetRoadX = nearestValue(VERT_X, targetPos.X)

	if math.abs(fromPos.Z - roadZ) > 18 and math.abs(fromPos.X - roadX) > 18 then
		if math.abs(fromPos.Z - roadZ) <= math.abs(fromPos.X - roadX) then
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
local bailCooldown = {}
local ESCAPE_DURATION = 20
local REWARD_COOLDOWN = 40
local BAIL_COST = JAIL.bailCost or 60

local function newState()
	return {
		stars = 0,
		timeLeft = 0,
		closeTimer = 0,
		lastRewardAt = -999,
		chaosStrikes = 0,
		lastStrikeAt = 0,
		lastCrashAt = 0,
		lastSpeed = 0,
		calcadaoTime = 0,
		calcadaoWarned = false,
		dpHonks = 0,
		lastDpHonkAt = 0,
		jailed = false,
		jailTimeLeft = 0,
	}
end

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
		return money.Value
	end
	return 0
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

local function startChase(player, reasonText, carPos, carLook, rayParams)
	local st = chaseStates[player]
	if not st or st.jailed then
		return
	end
	st.stars = math.min((st.stars or 0) + 1, 3)
	st.timeLeft = ESCAPE_DURATION
	st.closeTimer = 0

	if not st.patrol or not st.patrol.Parent then
		local rawSpawn = carPos - carLook * 95
		local spawnPos = OsascoConfig.GetNearestRoadPos(rawSpawn)
		spawnPos = Vector3.new(spawnPos.X, sampleRoadY(spawnPos, carPos.Y, rayParams), spawnPos.Z)
		local model, gA, gV = createPatrolCar(player, spawnPos)
		st.patrol = model
		st.patrolPos = spawnPos
		st.giroA = gA
		st.giroV = gV
	end

	chaseEvent:FireClient(player, {
		kind = "Wanted",
		stars = st.stars,
		timeLeft = st.timeLeft,
		text = reasonText,
	})
end

local function sendToJail(player, starsAtArrest)
	local st = chaseStates[player]
	if not st then
		return
	end
	local fine = starsAtArrest == 1 and 40 or (starsAtArrest == 2 and 80 or 130)
	local duration = starsAtArrest == 1 and 12 or (starsAtArrest == 2 and 15 or 18)

	addMoney(player, -fine)
	clearChase(player)

	st.jailed = true
	st.jailTimeLeft = duration
	st.chaosStrikes = 0
	st.calcadaoTime = 0
	st.calcadaoWarned = false
	st.dpHonks = 0
	player:SetAttribute("OsascoJailed", true)

	local parkBind = ServerStorage:FindFirstChild("CorreMalucoParkAtJail")
	if parkBind and parkBind:IsA("BindableFunction") then
		pcall(function() parkBind:Invoke(player) end)
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.Sit = false end
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(JAIL.cellPos)
	end

	chaseEvent:FireClient(player, {
		kind = "Jailed",
		duration = duration,
		fine = fine,
		bailCost = BAIL_COST,
		text = string.format("⛓️ PRESO NO 1º DP! Multa: -R$ %d | Pena: %ds", fine, duration),
	})
end

local function releaseFromJail(player, paidBail)
	local st = chaseStates[player]
	if not st or not st.jailed then
		return
	end
	st.jailed = false
	st.jailTimeLeft = 0
	player:SetAttribute("OsascoJailed", false)

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(JAIL.releasePos)
	end

	chaseEvent:FireClient(player, {
		kind = "Released",
		paidBail = paidBail,
		text = paidBail
			and "💸 Fiança paga! Você está livre na porta do 1º DP!"
			or "🔓 Pena cumprida! Seu carro está esperando lá fora!",
	})
end

-- Pagamento de fiança validado no servidor!
chaseEvent.OnServerEvent:Connect(function(player, action)
	if action ~= "PayBail" then
		return
	end
	local now = os.clock()
	if (bailCooldown[player] or 0) + 1.0 > now then
		return
	end
	bailCooldown[player] = now

	local st = chaseStates[player]
	if not st or not st.jailed then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	if money and money.Value >= BAIL_COST then
		money.Value -= BAIL_COST
		releaseFromJail(player, true)
	else
		chaseEvent:FireClient(player, {
			kind = "Warn",
			text = string.format("Falta dinheiro para a fiança (R$ %d)!", BAIL_COST),
		})
	end
end)

-- Escuta buzinas na frente da Delegacia (via CorreMalucoGameHook)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

task.spawn(function()
	local hook = ServerStorage:WaitForChild("CorreMalucoGameHook", 10)
	if hook and hook:IsA("BindableEvent") then
		hook.Event:Connect(function(player, eventType, data)
			if eventType ~= "HonkNear" or not player or not player.Parent then
				return
			end
			local st = chaseStates[player]
			if not st or st.jailed or typeof(data) ~= "Vector3" then
				return
			end
			local distDP = (Vector3.new(data.X, 0, data.Z) - Vector3.new(JAIL.triggerPos.X, 0, JAIL.triggerPos.Z)).Magnitude
			if distDP <= 60 then
				local now = os.clock()
				if now - st.lastDpHonkAt > 10 then
					st.dpHonks = 0
				end
				st.lastDpHonkAt = now
				st.dpHonks += 1
				if st.dpHonks == 1 then
					chaseEvent:FireClient(player, {
						kind = "Warn",
						text = "🚔 Ei! Não buzine provocando o 1º DP! (1/2)",
					})
				elseif st.dpHonks >= 2 then
					st.dpHonks = 0
					local car = Workspace:FindFirstChild("CarrosOsasco") and Workspace.CarrosOsasco:FindFirstChild("Carro_" .. tostring(player.UserId))
					local ch = car and car:FindFirstChild("Chassi")
					startChase(player, "🚨 Você provocou o 1º DP! A viatura saiu atrás!", ch and ch.Position or data, ch and ch.CFrame.LookVector or Vector3.new(1, 0, 0), rayParams)
				end
			end
		end)
	end
end)

Players.PlayerAdded:Connect(function(player)
	chaseStates[player] = newState()
	player:SetAttribute("OsascoJailed", false)
end)
Players.PlayerRemoving:Connect(function(player)
	clearChase(player)
	chaseStates[player] = nil
	bailCooldown[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	chaseStates[plr] = newState()
	plr:SetAttribute("OsascoJailed", false)
end

local function isNearTrafficVehicle(pos, trafficFolder)
	if not trafficFolder then
		return false
	end
	for _, m in ipairs(trafficFolder:GetChildren()) do
		local pp = m.PrimaryPart
		if pp then
			local dx = pp.Position.X - pos.X
			local dz = pp.Position.Z - pos.Z
			if (dx * dx + dz * dz) <= (17 * 17) then
				return true
			end
		end
	end
	return false
end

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
			if plr.Character then table.insert(excl, plr.Character) end
		end
		rayParams.FilterDescendantsInstances = excl

		for player, st in pairs(chaseStates) do
			if player.Parent then
				-- 1. Atualiza pena na Cadeia
				if st.jailed then
					st.jailTimeLeft -= dt
					local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					if root and (root.Position - JAIL.cellPos).Magnitude > 11 then
						root.CFrame = CFrame.new(JAIL.cellPos)
					end
					if st.jailTimeLeft <= 0 then
						releaseFromJail(player, false)
					end
				elseif carsFolder then
					local car = carsFolder:FindFirstChild("Carro_" .. tostring(player.UserId))
					local ch = car and car:FindFirstChild("Chassi")
					local seat = car and car:FindFirstChild("DriverSeat")
					local recentlySwapped = car and (now - (car:GetAttribute("LastSwapAt") or 0) < 2.0)

					-- 2. Gatilhos JUSTOS de polícia (sem radares!)
					if ch and seat and seat.Occupant and not recentlySwapped then
						local p = ch.Position
						local curSpeed = ch.AssemblyLinearVelocity.Magnitude

						-- (a) Batida forte repetida no trânsito (3/3 em 18s)
						if st.chaosStrikes > 0 and now - st.lastStrikeAt > 18 then
							st.chaosStrikes = 0
						end
						local drop = st.lastSpeed - curSpeed
						st.lastSpeed = curSpeed
						if drop >= 26 and now - st.lastCrashAt >= 2.2 and isNearTrafficVehicle(p, trafficFolder) then
							st.lastCrashAt = now
							st.lastStrikeAt = now
							st.chaosStrikes += 1
							if st.chaosStrikes < 3 then
								chaseEvent:FireClient(player, {
									kind = "Warn",
									text = string.format("⚠️ Cuidado no trânsito! Batida %d/3 antes da polícia vir!", st.chaosStrikes),
								})
							else
								st.chaosStrikes = 0
								startChase(player, "🚨 Direção perigosa no trânsito! Patrulha na sua cola!", p, ch.CFrame.LookVector, rayParams)
							end
						end

						-- (b) Invadir o Calçadão de Osasco de carro (> 2.5s)
						local inCalcadao = (p.X >= 537 and p.X <= 583 and p.Z >= -145 and p.Z <= -65)
						if inCalcadao then
							st.calcadaoTime += dt
							if st.calcadaoTime >= 1.0 and not st.calcadaoWarned then
								st.calcadaoWarned = true
								chaseEvent:FireClient(player, {
									kind = "Warn",
									text = "⚠️ Área de pedestres! Saia do Calçadão agora!",
								})
							elseif st.calcadaoTime >= 2.5 and st.stars == 0 then
								st.calcadaoTime = 0
								st.calcadaoWarned = false
								startChase(player, "🚨 Carro no Calçadão! A patrulha foi acionada!", p, ch.CFrame.LookVector, rayParams)
							end
						else
							st.calcadaoTime = 0
							st.calcadaoWarned = false
						end
					elseif ch then
						st.lastSpeed = ch.AssemblyLinearVelocity.Magnitude
					end

					-- 3. Atualização da perseguição ativa (com distância mínima para NÃO atravessar seu carro!)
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
							local patrolSpeed = math.clamp(vMax * 0.78 + st.stars * 5.0, 52, 86)

							-- Só avança se estiver fora da zona de colisão (> 12.5 studs) — NÃO atravessa seu carro!
							if directDist > 12.5 and delta.Magnitude > 2.5 then
								local step = math.min(patrolSpeed * dt, delta.Magnitude, directDist - 12.0)
								if step > 0 then
									local dir = delta.Unit
									local nextXZ = st.patrolPos + dir * step
									nextXZ = Vector3.new(
										math.clamp(nextXZ.X, LIMITS.minX + 20, LIMITS.maxX - 20),
										st.patrolPos.Y,
										math.clamp(nextXZ.Z, LIMITS.minZ + 30, LIMITS.maxZ - 20)
									)
									local roadY = sampleRoadY(nextXZ, st.patrolPos.Y, rayParams)
									st.patrolPos = Vector3.new(nextXZ.X, roadY, nextXZ.Z)
									local lookTarget = Vector3.new(st.patrolPos.X + dir.X * 10, st.patrolPos.Y, st.patrolPos.Z + dir.Z * 10)
									st.patrol:PivotTo(CFrame.lookAt(st.patrolPos, lookTarget))
								end
							else
								-- Mantém a viatura encarando o jogador parada ao lado
								local lookTarget = Vector3.new(targetPos.X, st.patrolPos.Y, targetPos.Z)
								if (lookTarget - st.patrolPos).Magnitude > 1 then
									st.patrol:PivotTo(CFrame.lookAt(st.patrolPos, lookTarget))
								end
							end

							local playerSpeed = ch and ch.AssemblyLinearVelocity.Magnitude or (charRoot and charRoot.AssemblyLinearVelocity.Magnitude or 0)
							if not recentlySwapped and directDist <= 17 and playerSpeed < 40 then
								st.closeTimer += dt
								if st.closeTimer >= 1.1 then
									sendToJail(player, st.stars)
								end
							else
								st.closeTimer = 0
								st.timeLeft -= dt
								if st.timeLeft <= 0 then
									local starsWon = st.stars
									local baseReward = starsWon == 1 and 50 or (starsWon == 2 and 90 or 140)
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
											text = string.format("💨 Despistou (%d⭐)!", starsWon),
										})
									end
								end
							end
						end
					end
				end
			end
		end
	end
end)

print("Corre Maluco V4.1: policia justa (sem radares), colisao real e Cadeia 1o DP prontos")
