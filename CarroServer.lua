-- Corre Maluco Osasco V4 — 5 Veículos Dirigíveis Multiplayer + Upgrades + Segurança (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: CarroServer)
-- Veículos: Táxi Clássico, Moto Dogão Express, Esportivo Autonomistas, 4x4 Ponte Metálica e Ônibus de Osasco.

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local FOLDER_NAME = "CarrosOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local carsFolder = Instance.new("Folder")
carsFolder.Name = FOLDER_NAME
carsFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoCarroEvent")
if oldEvent then
	oldEvent:Destroy()
end
local carEvent = Instance.new("RemoteEvent")
carEvent.Name = "CorreMalucoCarroEvent"
carEvent.Parent = ReplicatedStorage

for _, bName in ipairs({ "CorreMalucoSpawnVehicle", "CorreMalucoUpdateVehicleSpecs", "CorreMalucoParkAtJail" }) do
	local old = ServerStorage:FindFirstChild(bName)
	if old then
		old:Destroy()
	end
end

local spawnBind = Instance.new("BindableFunction")
spawnBind.Name = "CorreMalucoSpawnVehicle"
spawnBind.Parent = ServerStorage

local updateSpecsBind = Instance.new("BindableFunction")
updateSpecsBind.Name = "CorreMalucoUpdateVehicleSpecs"
updateSpecsBind.Parent = ServerStorage

local parkAtJailBind = Instance.new("BindableFunction")
parkAtJailBind.Name = "CorreMalucoParkAtJail"
parkAtJailBind.Parent = ServerStorage

local HORN_PITCH_MULT = {
	moto = 1.28,
	esportivo = 1.04,
	taxi = 1.0,
	camionete = 0.88,
	onibus = 0.72,
}

local function fireGameHook(player, eventType, data)
	local hook = ServerStorage:FindFirstChild("CorreMalucoGameHook")
	if hook and hook:IsA("BindableEvent") then
		hook:Fire(player, eventType, data)
	end
end

local assetsFolder = ServerStorage:FindFirstChild("OsascoAssets")
local vehicleAssetsFolder = assetsFolder and assetsFolder:FindFirstChild("Vehicles")

local function getSpawnCFForSlot(slot)
	-- Alinhado exatamente ao eixo da Av. dos Autonomistas no Km 18 (-320, -240) -> (105, -195)
	local ux, uz = 0.9944, 0.1053
	local nx, nz = -uz, ux
	local laneOff = (slot % 2 == 1) and 11 or -11
	local along = (math.floor((slot - 1) / 2) - 1) * 20
	local px = -320 + ux * along + nx * laneOff
	local pz = -240 + uz * along + nz * laneOff
	local pos = Vector3.new(px, 2.9, pz)
	return CFrame.lookAt(pos, pos + Vector3.new(ux, 0, uz))
end

local function getSpawnPosForSlot(slot)
	return getSpawnCFForSlot(slot).Position
end

local function applySpecsToModel(model, vehicleId, upgradeLevels)
	local spec = OsascoConfig.ComputeVehicleSpecs(vehicleId, upgradeLevels)
	model:SetAttribute("MaxSpeed", spec.maxSpeed)
	model:SetAttribute("ReverseSpeed", spec.reverse)
	model:SetAttribute("Accel", spec.accel)
	model:SetAttribute("TurnRate", spec.turn)
	model:SetAttribute("DriftTurnRate", spec.driftTurn)
	model:SetAttribute("BoostBonus", spec.boost)
	model:SetAttribute("JumpMult", spec.jumpMult)
	model:SetAttribute("DriftChargeMult", spec.driftChargeMult)
	model:SetAttribute("GripMult", spec.gripMult)

	local seat = model:FindFirstChild("DriverSeat")
	if seat and seat:IsA("VehicleSeat") then
		seat.MaxSpeed = spec.maxSpeed + 20
	end
	return spec
end

local function weldPart(model, root, name, size, relCF, color, material, shape, canCollide, massless)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Shape = shape or Enum.PartType.Block
	p.CFrame = root.CFrame * relCF
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = canCollide == true
	p.CanQuery = (canCollide == true)
	p.CanTouch = (canCollide == true)
	p.Massless = massless ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = p
	weld.Parent = p
	return p
end

local function addLabel(part, face, text, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Label_" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.Parent = part

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Texto"
	lbl.Size = UDim2.fromScale(0.95, 0.85)
	lbl.Position = UDim2.fromScale(0.025, 0.075)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor or Color3.fromRGB(20, 20, 20)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local function addHeadlightsAndTaillights(model, chassis, halfX, yOff, frontZ, backZ)
	for _, sx in ipairs({ -halfX, halfX }) do
		local farol = weldPart(model, chassis, "Farol", Vector3.new(1.4, 0.7, 0.3), CFrame.new(sx, yOff, frontZ), Color3.fromRGB(255, 248, 200), Enum.Material.Neon, nil, false, true)
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Front
		spot.Range = 55
		spot.Angle = 55
		spot.Brightness = 2.4
		spot.Color = Color3.fromRGB(255, 245, 205)
		spot.Parent = farol
		farol:SetAttribute("VisualLightHost", true)
		weldPart(model, chassis, "Lanterna", Vector3.new(1.5, 0.7, 0.3), CFrame.new(sx, yOff, backZ), Color3.fromRGB(165, 25, 25), Enum.Material.Neon, nil, false, true)
	end
end

local function addWheelsAndTrails(model, chassis, wheelX, wheelY, wheelZ, wheelDiam, trailY)
	local wheelOffsets = {
		{ name = "FL", x = -wheelX, z = -wheelZ },
		{ name = "FR", x = wheelX, z = -wheelZ },
		{ name = "RL", x = -wheelX, z = wheelZ },
		{ name = "RR", x = wheelX, z = wheelZ },
	}
	for _, w in ipairs(wheelOffsets) do
		local skid = weldPart(model, chassis, "Skid_" .. w.name, Vector3.new(wheelDiam, wheelDiam, wheelDiam), CFrame.new(w.x, wheelY, w.z), Color3.fromRGB(30, 30, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball, true, false)
		skid.Transparency = 1
		skid.CustomPhysicalProperties = PhysicalProperties.new(0.9, 0.01, 0.0, 100, 100)

		weldPart(model, chassis, "Roda_" .. w.name, Vector3.new(1.25, wheelDiam, wheelDiam), CFrame.new(w.x * 1.05, wheelY, w.z), Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, false, true)
		weldPart(model, chassis, "Calota_" .. w.name, Vector3.new(1.35, wheelDiam * 0.56, wheelDiam * 0.56), CFrame.new(w.x * 1.06, wheelY, w.z), Color3.fromRGB(220, 224, 232), Enum.Material.Metal, Enum.PartType.Cylinder, false, true)
	end

	for _, sideName in ipairs({ "RL", "RR" }) do
		local sx = sideName == "RL" and -wheelX or wheelX
		local a0 = Instance.new("Attachment")
		a0.Name = "DriftA0_" .. sideName
		a0.Position = Vector3.new(sx - 0.35, trailY, wheelZ)
		a0.Parent = chassis

		local a1 = Instance.new("Attachment")
		a1.Name = "DriftA1_" .. sideName
		a1.Position = Vector3.new(sx + 0.35, trailY, wheelZ)
		a1.Parent = chassis

		local trail = Instance.new("Trail")
		trail.Name = "DriftTrail_" .. sideName
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Lifetime = 0.45
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 195, 55), Color3.fromRGB(220, 220, 220))
		trail.Transparency = NumberSequence.new(0.25, 1)
		trail.LightEmission = 0.4
		trail.Enabled = false
		trail.Parent = chassis

		local smoke = Instance.new("ParticleEmitter")
		smoke.Name = "DriftSmoke_" .. sideName
		smoke.Rate = 28
		smoke.Lifetime = NumberRange.new(0.25, 0.5)
		smoke.Speed = NumberRange.new(4, 10)
		smoke.SpreadAngle = Vector2.new(35, 35)
		smoke.Size = NumberSequence.new(0.6, 2.2)
		smoke.Color = ColorSequence.new(Color3.fromRGB(255, 200, 75), Color3.fromRGB(235, 235, 235))
		smoke.Transparency = NumberSequence.new(0.2, 1)
		smoke.LightEmission = 0.3
		smoke.Enabled = false
		smoke.Parent = a0
	end
end

local function createVehicle(player, vehicleId, spawnCF, slot, upgradeLevels)
	local def = OsascoConfig.VEHICLE_BY_ID[vehicleId] or OsascoConfig.VEHICLES[1]
	local vId = def.id
	local defaultCF = getSpawnCFForSlot(slot)
	local defaultPos = defaultCF.Position
	local baseCF = spawnCF or defaultCF

	local model = Instance.new("Model")
	model.Name = "Carro_" .. tostring(player.UserId)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute("VehicleId", vId)
	model:SetAttribute("VehicleOwnerReady", true)
	model:SetAttribute("LastSwapAt", os.clock())
	model:SetAttribute("SpawnX", defaultPos.X)
	model:SetAttribute("SpawnY", defaultPos.Y)
	model:SetAttribute("SpawnZ", defaultPos.Z)

	local chSize = Vector3.new(7.4, 1.8, 14.2)
	local seatY, seatZ = 1.25, 0.4
	if vId == "moto" then
		chSize = Vector3.new(3.2, 1.4, 8.8)
		seatY, seatZ = 1.2, 0.2
	elseif vId == "esportivo" then
		chSize = Vector3.new(7.8, 1.5, 14.8)
		seatY, seatZ = 1.0, 0.6
	elseif vId == "camionete" then
		chSize = Vector3.new(8.2, 2.2, 15.8)
		seatY, seatZ = 1.65, -0.4
	elseif vId == "onibus" then
		chSize = Vector3.new(8.4, 2.2, 23.5)
		seatY, seatZ = 1.65, -8.5
	end

	local chassis = Instance.new("Part")
	chassis.Name = "Chassi"
	chassis.Size = chSize
	chassis.CFrame = baseCF
	chassis.Color = Color3.fromRGB(248, 198, 28)
	chassis.Material = Enum.Material.SmoothPlastic
	chassis.Reflectance = 0.22
	chassis.CanCollide = true
	chassis.CustomPhysicalProperties = PhysicalProperties.new(1.0, 0.01, 0.0, 100, 100)
	chassis.TopSurface = Enum.SurfaceType.Smooth
	chassis.BottomSurface = Enum.SurfaceType.Smooth
	chassis:SetAttribute("SkinRole", "Primary")
	chassis.Parent = model
	model.PrimaryPart = chassis

	local underglow = weldPart(model, chassis, "NeonBaixo", Vector3.new(chSize.X * 0.82, 0.25, chSize.Z * 0.78), CFrame.new(0, -chSize.Y * 0.55, 0), Color3.fromRGB(255, 215, 50), Enum.Material.Neon, nil, false, true)
	underglow.Transparency = 1
	underglow:SetAttribute("SkinRole", "Underglow")

	local tpl3D = vehicleAssetsFolder and vehicleAssetsFolder:FindFirstChild(vId)
	local used3D = false

	if tpl3D and tpl3D:IsA("Model") and tpl3D.PrimaryPart then
		used3D = true
		chassis.Transparency = 1
		underglow.Size = Vector3.new(chSize.X * 0.72, 0.2, chSize.Z * 0.74)

		local wheelX, wheelY, wheelZ, wheelDiam, trailY = 3.2, -1.1, 4.5, 2.6, -2.1
		if vId == "moto" then
			wheelX, wheelY, wheelZ, wheelDiam, trailY = 1.4, -1.0, 3.0, 2.3, -1.8
			seatY, seatZ = 0.45, 0.2
		elseif vId == "esportivo" then
			wheelX, wheelY, wheelZ, wheelDiam, trailY = 3.2, -0.95, 4.6, 2.5, -1.9
			seatY, seatZ = -0.75, 0.5
		elseif vId == "camionete" then
			wheelX, wheelY, wheelZ, wheelDiam, trailY = 3.4, -1.4, 4.9, 3.1, -2.6
			seatY, seatZ = -0.15, -0.2
		elseif vId == "onibus" then
			wheelX, wheelY, wheelZ, wheelDiam, trailY = 2.8, -1.5, 7.6, 3.0, -2.7
			seatY, seatZ = 0.10, -8.2
		else
			seatY, seatZ = -0.55, 0.2
		end

		-- Apenas esferas físicas invisíveis + drift trails (sem rodas cilíndricas blocadas!)
		for _, w in ipairs({
			{ name = "FL", x = -wheelX, z = -wheelZ },
			{ name = "FR", x = wheelX, z = -wheelZ },
			{ name = "RL", x = -wheelX, z = wheelZ },
			{ name = "RR", x = wheelX, z = wheelZ },
		}) do
			local skid = weldPart(model, chassis, "Skid_" .. w.name, Vector3.new(wheelDiam, wheelDiam, wheelDiam), CFrame.new(w.x, wheelY, w.z), Color3.fromRGB(30, 30, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball, true, false)
			skid.Transparency = 1
			skid.CustomPhysicalProperties = PhysicalProperties.new(0.9, 0.01, 0.0, 100, 100)
		end
		for _, sideName in ipairs({ "RL", "RR" }) do
			local sx = sideName == "RL" and -wheelX or wheelX
			local a0 = Instance.new("Attachment")
			a0.Name = "DriftA0_" .. sideName
			a0.Position = Vector3.new(sx - 0.35, trailY, wheelZ)
			a0.Parent = chassis
			local a1 = Instance.new("Attachment")
			a1.Name = "DriftA1_" .. sideName
			a1.Position = Vector3.new(sx + 0.35, trailY, wheelZ)
			a1.Parent = chassis
			local trail = Instance.new("Trail")
			trail.Name = "DriftTrail_" .. sideName
			trail.Attachment0 = a0
			trail.Attachment1 = a1
			trail.Lifetime = 0.45
			trail.Color = ColorSequence.new(Color3.fromRGB(255, 195, 55), Color3.fromRGB(220, 220, 220))
			trail.Transparency = NumberSequence.new(0.25, 1)
			trail.LightEmission = 0.4
			trail.Enabled = false
			trail.Parent = chassis
			local smoke = Instance.new("ParticleEmitter")
			smoke.Name = "DriftSmoke_" .. sideName
			smoke.Rate = 28
			smoke.Lifetime = NumberRange.new(0.25, 0.5)
			smoke.Speed = NumberRange.new(4, 10)
			smoke.SpreadAngle = Vector2.new(35, 35)
			smoke.Size = NumberSequence.new(0.6, 2.2)
			smoke.Color = ColorSequence.new(Color3.fromRGB(255, 200, 75), Color3.fromRGB(235, 235, 235))
			smoke.Transparency = NumberSequence.new(0.2, 1)
			smoke.LightEmission = 0.3
			smoke.Enabled = false
			smoke.Parent = a0
		end

		local shell = tpl3D:Clone()
		shell.Name = "Carroceria3D"
		local halfH = shell:GetAttribute("HalfHeight") or 2.3
		local skidBottomY = wheelY - wheelDiam * 0.5
		local yOffset = skidBottomY + halfH
		shell.Parent = model
		shell:PivotTo(chassis.CFrame * CFrame.new(0, yOffset, 0))
		local bodyWeld = Instance.new("WeldConstraint")
		bodyWeld.Part0 = chassis
		bodyWeld.Part1 = shell.PrimaryPart
		bodyWeld.Parent = shell.PrimaryPart

		local halfW = shell:GetAttribute("HalfWidth") or (chSize.X * 0.45)
		local halfL = shell:GetAttribute("HalfLength") or (chSize.Z * 0.5)
		-- Faróis invisíveis embutidos + lanternas finas rente ao para-choque (só acendem forte ao frear!)
		for _, sx in ipairs({ -math.max(halfW * 0.62, 0.4), math.max(halfW * 0.62, 0.4) }) do
			local farol = weldPart(model, chassis, "Farol", Vector3.new(0.4, 0.3, 0.2), CFrame.new(sx, yOffset - halfH * 0.18, -halfL + 0.25), Color3.fromRGB(255, 248, 215), Enum.Material.SmoothPlastic, nil, false, true)
			farol.Transparency = 1
			local spot = Instance.new("SpotLight")
			spot.Face = Enum.NormalId.Front
			spot.Range = 46
			spot.Angle = 50
			spot.Brightness = 1.6
			spot.Color = Color3.fromRGB(255, 244, 212)
			spot.Parent = farol
			farol:SetAttribute("VisualLightHost", true)
			weldPart(model, chassis, "Lanterna", Vector3.new(0.75, 0.24, 0.10), CFrame.new(sx * 0.96, yOffset - halfH * 0.10, halfL - 0.12), Color3.fromRGB(130, 22, 22), Enum.Material.SmoothPlastic, nil, false, true)
		end

		if vId == "taxi" then
			local signTop = weldPart(model, chassis, "LuminosoTaxi", Vector3.new(2.3, 0.55, 0.85), CFrame.new(0, yOffset + halfH + 0.15, 0.2), Color3.fromRGB(245, 205, 45), Enum.Material.SmoothPlastic, nil, false, true)
			signTop:SetAttribute("SkinRole", "Sign")
			addLabel(signTop, Enum.NormalId.Front, "CORRE MALUCO", Color3.fromRGB(25, 25, 25))
			addLabel(signTop, Enum.NormalId.Back, "CORRE MALUCO", Color3.fromRGB(25, 25, 25))
		elseif vId == "onibus" then
			local letreiro = weldPart(model, chassis, "LuminosoTaxi", Vector3.new(3.8, 0.68, 0.18), CFrame.new(0, yOffset + halfH - 0.7, -halfL + 0.06), Color3.fromRGB(245, 205, 45), Enum.Material.SmoothPlastic, nil, false, true)
			letreiro:SetAttribute("SkinRole", "Sign")
			addLabel(letreiro, Enum.NormalId.Front, "CORRE OSASCO", Color3.fromRGB(20, 20, 20))
		end

		local plate = weldPart(model, chassis, "PlacaCarro", Vector3.new(1.8, 0.48, 0.10), CFrame.new(0, yOffset - halfH * 0.22, halfL - 0.04), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false, true)
		addLabel(plate, Enum.NormalId.Back, "OSA-18", Color3.fromRGB(20, 45, 110))

	elseif vId == "moto" then
		addWheelsAndTrails(model, chassis, 1.5, -1.0, 3.2, 2.4, -1.9)
		local carenagem = weldPart(model, chassis, "Carenagem", Vector3.new(2.4, 1.6, 3.2), CFrame.new(0, 1.1, -2.5), Color3.fromRGB(220, 48, 42), Enum.Material.SmoothPlastic, nil, false, true)
		carenagem:SetAttribute("SkinRole", "Primary")
		weldPart(model, chassis, "Guidao", Vector3.new(3.6, 0.35, 0.35), CFrame.new(0, 2.1, -2.6), Color3.fromRGB(40, 44, 52), Enum.Material.Metal, nil, false, true)
		local bau = weldPart(model, chassis, "BauDogao", Vector3.new(3.0, 2.8, 3.0), CFrame.new(0, 2.1, 2.8), Color3.fromRGB(220, 45, 40), Enum.Material.SmoothPlastic, nil, false, true)
		bau:SetAttribute("SkinRole", "Accent")
		addLabel(bau, Enum.NormalId.Back, "DOGÃO EXPRESS", Color3.fromRGB(255, 225, 65))
		addLabel(bau, Enum.NormalId.Left, "DOGÃO", Color3.fromRGB(255, 225, 65))
		addLabel(bau, Enum.NormalId.Right, "DOGÃO", Color3.fromRGB(255, 225, 65))
		addHeadlightsAndTaillights(model, chassis, 0.6, 0.6, -4.45, 4.45)

	elseif vId == "esportivo" then
		addWheelsAndTrails(model, chassis, 3.6, -0.95, 4.8, 2.6, -2.0)
		local capo = weldPart(model, chassis, "Capo", Vector3.new(7.6, 0.55, 5.6), CFrame.new(0, 0.95, -4.4), Color3.fromRGB(248, 198, 28), Enum.Material.Metal, nil, false, true)
		capo:SetAttribute("SkinRole", "Primary")
		local teto = weldPart(model, chassis, "CabineTeto", Vector3.new(6.4, 0.45, 5.2), CFrame.new(0, 2.95, 0.6), Color3.fromRGB(248, 198, 28), Enum.Material.Metal, nil, false, true)
		teto:SetAttribute("SkinRole", "Primary")
		weldPart(model, chassis, "ParaBrisa", Vector3.new(6.2, 1.8, 0.3), CFrame.new(0, 1.95, -1.9) * CFrame.Angles(math.rad(-35), 0, 0), Color3.fromRGB(70, 145, 210), Enum.Material.Glass, nil, false, true)
		local asa = weldPart(model, chassis, "Aerofolio", Vector3.new(7.6, 0.35, 1.4), CFrame.new(0, 2.15, 6.6), Color3.fromRGB(25, 27, 32), Enum.Material.Metal, nil, false, true)
		asa:SetAttribute("SkinRole", "Accent")
		for _, sx in ipairs({ -2.4, 2.4 }) do
			weldPart(model, chassis, "SuporteAsa", Vector3.new(0.35, 1.4, 0.6), CFrame.new(sx, 1.45, 6.6), Color3.fromRGB(35, 38, 45), Enum.Material.Metal, nil, false, true)
		end
		local faixa = weldPart(model, chassis, "FaixaCorrida", Vector3.new(1.8, 0.12, 14.6), CFrame.new(0, 1.28, 0), Color3.fromRGB(25, 27, 32), Enum.Material.SmoothPlastic, nil, false, true)
		faixa:SetAttribute("SkinRole", "Accent")
		addHeadlightsAndTaillights(model, chassis, 2.6, 0.25, -7.45, 7.45)

	elseif vId == "camionete" then
		addWheelsAndTrails(model, chassis, 3.8, -1.55, 5.0, 3.4, -2.9)
		local capo = weldPart(model, chassis, "Capo", Vector3.new(8.0, 0.8, 5.0), CFrame.new(0, 1.45, -5.2), Color3.fromRGB(248, 198, 28), Enum.Material.SmoothPlastic, nil, false, true)
		capo:SetAttribute("SkinRole", "Primary")
		local teto = weldPart(model, chassis, "CabineTeto", Vector3.new(7.4, 0.55, 5.2), CFrame.new(0, 4.15, -0.4), Color3.fromRGB(248, 198, 28), Enum.Material.SmoothPlastic, nil, false, true)
		teto:SetAttribute("SkinRole", "Primary")
		weldPart(model, chassis, "ParaBrisa", Vector3.new(7.0, 2.4, 0.35), CFrame.new(0, 2.85, -2.9) * CFrame.Angles(math.rad(-18), 0, 0), Color3.fromRGB(80, 155, 210), Enum.Material.Glass, nil, false, true)
		local cacamba = weldPart(model, chassis, "Cacamba", Vector3.new(7.8, 1.4, 5.2), CFrame.new(0, 1.6, 5.0), Color3.fromRGB(35, 38, 44), Enum.Material.Metal, nil, false, true)
		cacamba:SetAttribute("SkinRole", "Accent")
		weldPart(model, chassis, "BarraTeto", Vector3.new(6.6, 0.45, 0.45), CFrame.new(0, 4.65, -2.1), Color3.fromRGB(255, 245, 190), Enum.Material.Neon, nil, false, true)
		addHeadlightsAndTaillights(model, chassis, 2.8, 0.45, -7.95, 7.95)

	elseif vId == "onibus" then
		addWheelsAndTrails(model, chassis, 4.0, -1.5, 7.8, 3.2, -2.8)
		local corpo = weldPart(model, chassis, "CorpoOnibus", Vector3.new(8.3, 5.6, 23.2), CFrame.new(0, 3.8, 0), Color3.fromRGB(240, 244, 248), Enum.Material.SmoothPlastic, nil, false, true)
		corpo:SetAttribute("SkinRole", "Primary")
		local faixa = weldPart(model, chassis, "FaixaOnibus", Vector3.new(8.45, 1.8, 23.3), CFrame.new(0, 1.9, 0), Color3.fromRGB(38, 108, 200), Enum.Material.SmoothPlastic, nil, false, true)
		faixa:SetAttribute("SkinRole", "Accent")
		weldPart(model, chassis, "JanelasOnibus", Vector3.new(8.45, 2.6, 19.5), CFrame.new(0, 4.4, 0.5), Color3.fromRGB(60, 100, 145), Enum.Material.Glass, nil, false, true)
		weldPart(model, chassis, "ParaBrisaOnibus", Vector3.new(7.6, 3.2, 0.3), CFrame.new(0, 4.0, -11.75), Color3.fromRGB(75, 125, 175), Enum.Material.Glass, nil, false, true)
		local letreiro = weldPart(model, chassis, "LuminosoTaxi", Vector3.new(6.8, 1.1, 0.35), CFrame.new(0, 6.0, -11.8), Color3.fromRGB(255, 225, 65), Enum.Material.Neon, nil, false, true)
		letreiro:SetAttribute("SkinRole", "Sign")
		addLabel(letreiro, Enum.NormalId.Front, "CORRE OSASCO", Color3.fromRGB(20, 20, 20))
		addHeadlightsAndTaillights(model, chassis, 2.8, 0.4, -11.8, 11.8)

	else
		addWheelsAndTrails(model, chassis, 3.4, -1.1, 4.5, 2.7, -2.2)
		for _, specPart in ipairs({
			{ "Capo", Vector3.new(7.2, 0.6, 5.2), CFrame.new(0, 1.15, -4.2) },
			{ "PortaMalas", Vector3.new(7.2, 0.7, 3.6), CFrame.new(0, 1.2, 5.0) },
			{ "CabineTeto", Vector3.new(6.4, 0.5, 5.6), CFrame.new(0, 3.6, 0.6) },
		}) do
			local bp = weldPart(model, chassis, specPart[1], specPart[2], specPart[3], Color3.fromRGB(252, 205, 35), Enum.Material.SmoothPlastic, nil, false, true)
			bp:SetAttribute("SkinRole", "Primary")
		end
		weldPart(model, chassis, "ParaBrisa", Vector3.new(6.2, 2.2, 0.35), CFrame.new(0, 2.35, -2.0) * CFrame.Angles(math.rad(-22), 0, 0), Color3.fromRGB(90, 165, 220), Enum.Material.Glass, nil, false, true)
		weldPart(model, chassis, "VidroTraseiro", Vector3.new(6.2, 2.1, 0.35), CFrame.new(0, 2.35, 3.3) * CFrame.Angles(math.rad(20), 0, 0), Color3.fromRGB(70, 130, 180), Enum.Material.Glass, nil, false, true)
		for _, sx in ipairs({ -2.95, 2.95 }) do
			weldPart(model, chassis, "ColunaF", Vector3.new(0.4, 2.4, 0.4), CFrame.new(sx, 2.35, -1.6), Color3.fromRGB(35, 38, 44), Enum.Material.SmoothPlastic, nil, false, true)
			weldPart(model, chassis, "ColunaT", Vector3.new(0.4, 2.4, 0.4), CFrame.new(sx, 2.35, 3.0), Color3.fromRGB(35, 38, 44), Enum.Material.SmoothPlastic, nil, false, true)
			local stripe = weldPart(model, chassis, "FaixaLateral", Vector3.new(0.15, 0.7, 12.6), CFrame.new(sx * 1.26, 0.15, 0), Color3.fromRGB(25, 27, 32), Enum.Material.SmoothPlastic, nil, false, true)
			stripe:SetAttribute("SkinRole", "Accent")
		end
		weldPart(model, chassis, "ParaChoqueF", Vector3.new(7.6, 0.9, 0.8), CFrame.new(0, -0.35, -7.2), Color3.fromRGB(45, 48, 55), Enum.Material.Metal, nil, false, true)
		weldPart(model, chassis, "ParaChoqueT", Vector3.new(7.6, 0.9, 0.8), CFrame.new(0, -0.35, 7.2), Color3.fromRGB(45, 48, 55), Enum.Material.Metal, nil, false, true)
		addHeadlightsAndTaillights(model, chassis, 2.4, 0.35, -7.15, 7.15)

		local signTop = weldPart(model, chassis, "LuminosoTaxi", Vector3.new(4.2, 1.15, 1.5), CFrame.new(0, 4.35, 0.5), Color3.fromRGB(255, 232, 95), Enum.Material.Neon, nil, false, true)
		signTop:SetAttribute("SkinRole", "Sign")
		addLabel(signTop, Enum.NormalId.Front, "CORRE MALUCO", Color3.fromRGB(25, 25, 25))
		addLabel(signTop, Enum.NormalId.Back, "CORRE MALUCO", Color3.fromRGB(25, 25, 25))
	end

	if not used3D then
		local plate = weldPart(model, chassis, "PlacaCarro", Vector3.new(2.4, 0.7, 0.2), CFrame.new(0, -0.1, chSize.Z / 2 + 0.15), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false, true)
		addLabel(plate, Enum.NormalId.Back, "OSA-18", Color3.fromRGB(20, 45, 110))

		-- Detalhes 3D extras (fallback procedural)
		if vId ~= "moto" then
			weldPart(model, chassis, "GradeFrontal", Vector3.new(chSize.X * 0.56, 0.65, 0.22), CFrame.new(0, -0.08, -chSize.Z / 2 - 0.12), Color3.fromRGB(30, 32, 38), Enum.Material.DiamondPlate, nil, false, true)
			for _, sx in ipairs({ -chSize.X / 2 - 0.45, chSize.X / 2 + 0.45 }) do
				weldPart(model, chassis, "Retrovisor", Vector3.new(0.85, 0.45, 0.55), CFrame.new(sx, 1.55, -chSize.Z * 0.16), Color3.fromRGB(36, 38, 44), Enum.Material.Metal, nil, false, true)
			end
			for _, ex in ipairs({ -chSize.X * 0.26, chSize.X * 0.26 }) do
				local pipe = weldPart(model, chassis, "Escapamento", Vector3.new(0.55, 0.42, 0.42), CFrame.new(ex, -0.68, chSize.Z / 2 + 0.16) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(165, 172, 182), Enum.Material.Metal, Enum.PartType.Cylinder, false, true)
				pipe.Reflectance = 0.35
			end
			weldPart(model, chassis, "PainelInterno", Vector3.new(chSize.X * 0.72, 0.65, 1.1), CFrame.new(0, 1.55, seatZ - 1.65), Color3.fromRGB(28, 30, 36), Enum.Material.SmoothPlastic, nil, false, true)
			local wheel = weldPart(model, chassis, "Volante", Vector3.new(0.25, 1.25, 1.25), CFrame.new(0, 1.85, seatZ - 1.05) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(48, 52, 60), Enum.Material.Metal, Enum.PartType.Cylinder, false, true)
			wheel.Reflectance = 0.15
		else
			weldPart(model, chassis, "Escapamento", Vector3.new(0.95, 0.42, 0.42), CFrame.new(1.05, -0.35, chSize.Z / 2 - 0.8) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(175, 180, 190), Enum.Material.Metal, Enum.PartType.Cylinder, false, true)
		end
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriverSeat"
	seat.Size = Vector3.new(2.4, 0.8, 2.4)
	seat.CFrame = chassis.CFrame * CFrame.new(0, seatY, seatZ)
	seat.Color = Color3.fromRGB(40, 42, 48)
	seat.Material = Enum.Material.SmoothPlastic
	seat.Transparency = used3D and 1 or 0
	seat.HeadsUpDisplay = false
	seat.Torque = 10
	seat.TurnSpeed = 2
	seat.CanCollide = false
	seat.Parent = model

	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = seat

	applySpecsToModel(model, vId, upgradeLevels)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Dirigir"
	prompt.ObjectText = def.name .. " (" .. player.DisplayName .. ")"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat

	prompt.Triggered:Connect(function(plr)
		if plr.UserId ~= player.UserId then
			return
		end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not seat.Occupant then
			seat:Sit(hum)
		end
	end)

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occ = seat.Occupant
		prompt.Enabled = (occ == nil)
		if occ then
			local plr = Players:GetPlayerFromCharacter(occ.Parent)
			if plr and plr.UserId ~= player.UserId then
				occ.Jump = true
				return
			end
			if plr then
				pcall(function()
					chassis:SetNetworkOwner(plr)
				end)
			end
		end
	end)

	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = carsFolder
	pcall(function()
		model:AddPersistentPlayer(player)
	end)
	return model
end

local honkPhrases = {
	"BIIIII! SAI DA FRENTE!",
	"FOM FOM! TÔ NO CORRE!",
	"BI-BIII! OSASCO NÃO PARA!",
	"PASSA QUE É DOGÃO!",
}

local function triggerHonkEffect(player, car)
	local chassis = car and car:FindFirstChild("Chassi")
	if not chassis then
		return
	end
	car:SetAttribute("LastHonkTime", os.clock())

	-- Som 3D da buzina no chassi (audível para todos os jogadores próximos!)
	local vId = car:GetAttribute("VehicleId") or "taxi"
	local oldSnd = chassis:FindFirstChild("Buzina3D")
	if oldSnd then
		oldSnd:Destroy()
	end
	local snd = Instance.new("Sound")
	snd.Name = "Buzina3D"
	snd.SoundId = (OsascoConfig.SOUNDS and OsascoConfig.SOUNDS.Buzina) or "rbxassetid://127513531122725"
	snd.Volume = 0.45
	snd.PlaybackSpeed = HORN_PITCH_MULT[vId] or 1.0
	snd.RollOffMaxDistance = 120
	snd.Parent = chassis
	snd:Play()
	game:GetService("Debris"):AddItem(snd, 3)

	-- Notifica PerseguicaoServer para detectar provocação em frente à Delegacia
	fireGameHook(player, "HonkNear", chassis.Position)

	local oldBill = chassis:FindFirstChild("BuzinaGui")
	if oldBill then
		oldBill:Destroy()
	end
	local bill = Instance.new("BillboardGui")
	bill.Name = "BuzinaGui"
	bill.Size = UDim2.fromOffset(220, 40)
	bill.StudsOffset = Vector3.new(0, 7.5, 0)
	bill.AlwaysOnTop = true
	bill.Parent = chassis

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(250, 200, 35)
	lbl.TextColor3 = Color3.fromRGB(20, 20, 20)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = honkPhrases[math.random(1, #honkPhrases)]
	lbl.Parent = bill
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = lbl

	local ring = Instance.new("Part")
	ring.Name = "OndaBuzina"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.4, 8, 8)
	ring.CFrame = chassis.CFrame * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromRGB(255, 225, 70)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.35
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Parent = carsFolder

	task.spawn(function()
		for step = 1, 10 do
			if not ring.Parent then
				break
			end
			local s = 8 + step * 3.4
			ring.Size = Vector3.new(0.35, s, s)
			ring.Transparency = 0.35 + step * 0.065
			task.wait(0.03)
		end
		if ring.Parent then
			ring:Destroy()
		end
		task.wait(0.75)
		if bill.Parent then
			bill:Destroy()
		end
	end)
end

local function resetCar(car)
	local chassis = car and car:FindFirstChild("Chassi")
	if not chassis then
		return
	end
	local lim = OsascoConfig.MAP_LIMITS
	local pos = chassis.Position
	local outOfBounds = pos.Y < -5 or pos.Z < lim.minZ - 5 or pos.Z > lim.maxZ + 5 or pos.X < lim.minX - 5 or pos.X > lim.maxX + 5
	local targetCF
	if outOfBounds then
		targetCF = OsascoConfig.GetNearestRoadCF(Vector3.new(car:GetAttribute("SpawnX") or -320, 3.2, car:GetAttribute("SpawnZ") or -240))
	else
		local look = chassis.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude < 0.05 then
			flatLook = Vector3.new(0, 0, -1)
		end
		local safePos = Vector3.new(pos.X, math.max(pos.Y + 3.2, 4.8), pos.Z)
		targetCF = CFrame.lookAt(safePos, safePos + flatLook.Unit)
	end
	chassis.AssemblyLinearVelocity = Vector3.zero
	chassis.AssemblyAngularVelocity = Vector3.zero
	car:PivotTo(targetCF)
end

local playerCars = {}
local playerSlots = {}
local occupiedSlots = {}
local remoteCooldowns = {}

local function allocateSlot(player)
	if playerSlots[player] then
		return playerSlots[player]
	end
	for i = 1, 16 do
		if not occupiedSlots[i] then
			occupiedSlots[i] = player
			playerSlots[player] = i
			return i
		end
	end
	local fallback = 1
	playerSlots[player] = fallback
	return fallback
end

local function freeSlot(player)
	local slot = playerSlots[player]
	if slot and occupiedSlots[slot] == player then
		occupiedSlots[slot] = nil
	end
	playerSlots[player] = nil
end

local function swapPlayerVehicle(player, vehicleId, upgradeLevels)
	local slot = allocateSlot(player)

	local oldCar = playerCars[player]
	local spawnCF = nil
	local wasSeated = false
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if oldCar and oldCar.Parent then
		local oldCh = oldCar:FindFirstChild("Chassi")
		local oldSeat = oldCar:FindFirstChild("DriverSeat")
		if oldSeat and hum and oldSeat.Occupant == hum then
			wasSeated = true
			hum.Sit = false
		end
		if oldCh then
			local look = Vector3.new(oldCh.CFrame.LookVector.X, 0, oldCh.CFrame.LookVector.Z)
			if look.Magnitude < 0.05 then
				look = Vector3.new(0, 0, -1)
			end
			local p = Vector3.new(oldCh.Position.X, math.max(oldCh.Position.Y + 1.5, 4.5), oldCh.Position.Z)
			spawnCF = CFrame.lookAt(p, p + look.Unit)
		end
		oldCar:Destroy()
	end

	local newCar = createVehicle(player, vehicleId, spawnCF, slot, upgradeLevels)
	playerCars[player] = newCar

	if wasSeated and hum and hum.Parent then
		local newSeat = newCar:FindFirstChild("DriverSeat")
		if newSeat then
			task.delay(0.15, function()
				if hum.Parent and newSeat.Parent and not newSeat.Occupant then
					newSeat:Sit(hum)
				end
			end)
		end
	end
	return newCar
end

spawnBind.OnInvoke = function(player, vehicleId, upgradeLevels)
	return swapPlayerVehicle(player, vehicleId, upgradeLevels)
end

updateSpecsBind.OnInvoke = function(player, vehicleId, upgradeLevels)
	local car = playerCars[player]
	if car and car.Parent and car:GetAttribute("VehicleId") == vehicleId then
		return applySpecsToModel(car, vehicleId, upgradeLevels)
	end
	return nil
end

local function findSafeSummonCF(player, car)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end

	local baseFwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if baseFwd.Magnitude < 0.05 then
		baseFwd = Vector3.new(0, 0, -1)
	end
	baseFwd = baseFwd.Unit
	local angles = { 0, 45, -45, 90, -90, 135, -135, 180 }

	local whitelist = {}
	local mapa = Workspace:FindFirstChild("MapaLimpo")
	local predios = Workspace:FindFirstChild("PrediosOsasco")
	if mapa then table.insert(whitelist, mapa) end
	if predios then table.insert(whitelist, predios) end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = whitelist
	rayParams.RespectCanCollide = true

	local limits = OsascoConfig.MAP_LIMITS
	for _, dist in ipairs({ 11, 7 }) do
		for _, deg in ipairs(angles) do
			local r = math.rad(deg)
			local cosR, sinR = math.cos(r), math.sin(r)
			local dir = Vector3.new(baseFwd.X * cosR - baseFwd.Z * sinR, 0, baseFwd.X * sinR + baseFwd.Z * cosR)
			local wallHit = Workspace:Raycast(root.Position + Vector3.new(0, 2.0, 0), dir * (dist + 3), rayParams)
			if not wallHit then
				local tx = math.clamp(root.Position.X + dir.X * dist, limits.minX + 12, limits.maxX - 12)
				local tz = math.clamp(root.Position.Z + dir.Z * dist, limits.minZ + 12, limits.maxZ - 12)
				local floorHit = Workspace:Raycast(Vector3.new(tx, root.Position.Y + 14, tz), Vector3.new(0, -30, 0), rayParams)
				if floorHit and floorHit.Position.Y >= 0.0 then
					local safePos = Vector3.new(tx, floorHit.Position.Y + 3.2, tz)
					return CFrame.lookAt(safePos, safePos + dir)
				end
			end
		end
	end

	-- Último recurso seguro: bem acima do jogador (NUNCA devolve pro Km 18!)
	local fx = math.clamp(root.Position.X, limits.minX + 15, limits.maxX - 15)
	local fz = math.clamp(root.Position.Z, limits.minZ + 15, limits.maxZ - 15)
	local safePos = Vector3.new(fx, math.max(root.Position.Y + 4.5, 4.5), fz)
	return CFrame.lookAt(safePos, safePos + baseFwd)
end

local function summonCarToPlayer(player)
	if player:GetAttribute("OsascoJailed") == true then
		carEvent:FireClient(player, { kind = "Toast", text = "⛓️ Você está preso! Aguarde ou pague a fiança." })
		return
	end
	local car = playerCars[player]
	if not car or not car.Parent then
		return
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = car:FindFirstChild("DriverSeat")
	local chassis = car:FindFirstChild("Chassi")
	if not hum or not seat or not chassis then
		return
	end
	if seat.Occupant and seat.Occupant ~= hum then
		seat.Occupant.Jump = true
		task.wait(0.05)
	end

	local safeCF = findSafeSummonCF(player, car)
	if not safeCF then
		return
	end
	chassis.AssemblyLinearVelocity = Vector3.zero
	chassis.AssemblyAngularVelocity = Vector3.zero
	car:PivotTo(safeCF)
	car:SetAttribute("LastSwapAt", os.clock())
	carEvent:FireClient(player, { kind = "Summoned" })

	task.delay(0.08, function()
		if hum.Parent and seat.Parent and not seat.Occupant and player:GetAttribute("OsascoJailed") ~= true then
			seat:Sit(hum)
		end
	end)
end

parkAtJailBind.OnInvoke = function(player)
	local car = playerCars[player]
	if not car or not car.Parent then
		return false
	end
	local chassis = car:FindFirstChild("Chassi")
	local seat = car:FindFirstChild("DriverSeat")
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if seat and seat.Occupant then
		seat.Occupant.Jump = true
		if hum then
			hum.Sit = false
		end
	end
	if chassis then
		local p = OsascoConfig.JAIL.carPos
		chassis.AssemblyLinearVelocity = Vector3.zero
		chassis.AssemblyAngularVelocity = Vector3.zero
		car:PivotTo(CFrame.lookAt(p, p + Vector3.new(1, 0, 0)))
		car:SetAttribute("LastSwapAt", os.clock())
	end
	return true
end

local ACTION_COOLDOWNS = {
	Honk = 0.8,
	Reset = 1.8,
	Summon = 1.6,
	DriftTurbo = 2.5,
	HighSpeed = 5.0,
}

local function checkCooldown(player, action)
	local limit = ACTION_COOLDOWNS[action] or 1.0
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

carEvent.OnServerEvent:Connect(function(player, action)
	if type(action) ~= "string" then
		return
	end
	local car = playerCars[player]
	if not car or not car.Parent then
		return
	end
	if not checkCooldown(player, action) then
		return
	end

	if action == "Summon" then
		summonCarToPlayer(player)
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat or seat.Parent ~= car then
		return
	end

	local chassis = car:FindFirstChild("Chassi")
	if action == "Honk" then
		triggerHonkEffect(player, car)
	elseif action == "Reset" then
		resetCar(car)
	elseif action == "DriftTurbo" and chassis and chassis.AssemblyLinearVelocity.Magnitude >= 32 then
		fireGameHook(player, "DriftTurbo", chassis.Position)
	elseif action == "HighSpeed" and chassis and chassis.AssemblyLinearVelocity.Magnitude >= 84 then
		fireGameHook(player, "HighSpeed", chassis.AssemblyLinearVelocity.Magnitude)
	end
end)

-- Guarda anti-queda global no servidor (usa OsascoConfig.GetNearestRoadPos nas curvas reais!)
task.spawn(function()
	local limits = OsascoConfig.MAP_LIMITS
	while carsFolder.Parent do
		task.wait(0.35)
		for _, car in pairs(playerCars) do
			if car and car.Parent then
				local ch = car:FindFirstChild("Chassi")
				if ch then
					local p = ch.Position
					if p.Y < -2 or p.X < limits.minX - 6 or p.X > limits.maxX + 6 or p.Z < limits.minZ - 6 or p.Z > limits.maxZ + 6 then
						local safeCF = OsascoConfig.GetNearestRoadCF(p)
						ch.AssemblyLinearVelocity = Vector3.zero
						ch.AssemblyAngularVelocity = Vector3.zero
						car:PivotTo(safeCF)
					end
				end
			end
		end
	end
end)

-- Aguarda GaragemServer spawnar o veículo salvo do jogador; evita double-spawn visível!
local function onPlayerAdded(player)
	task.spawn(function()
		local waited = 0
		while player.Parent and not playerCars[player] and waited < 2.5 do
			waited += task.wait(0.1)
		end
		if player.Parent and not playerCars[player] then
			swapPlayerVehicle(player, "taxi", nil)
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
	local car = playerCars[player]
	if car and car.Parent then
		car:Destroy()
	end
	playerCars[player] = nil
	remoteCooldowns[player] = nil
	freeSlot(player)
end)
for _, plr in ipairs(Players:GetPlayers()) do
	onPlayerAdded(plr)
end

print("Corre Maluco V4: 5 veiculos multiplayer, baias dinamicas e summon seguro prontos")
