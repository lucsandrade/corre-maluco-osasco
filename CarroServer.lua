-- Corre Maluco Osasco V3 — 5 Veículos Dirigíveis Multiplayer + Suporte a Skins (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: CarroServer)
-- Veículos: Táxi Clássico, Moto Dogão Express, Esportivo Autonomistas, 4x4 Ponte Metálica e Ônibus de Osasco.
-- Cada veículo tem geometria própria, física única (lida pelo CarroClient) e troca ao vivo via BindableFunction.

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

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

-- BindableFunction para a Garagem trocar o veículo do jogador ao vivo
local oldBind = ServerStorage:FindFirstChild("CorreMalucoSpawnVehicle")
if oldBind then
	oldBind:Destroy()
end
local spawnBind = Instance.new("BindableFunction")
spawnBind.Name = "CorreMalucoSpawnVehicle"
spawnBind.Parent = ServerStorage

-- Specs de física de cada veículo
local VEHICLE_SPECS = {
	taxi = { name = "Táxi Clássico", maxSpeed = 72, reverse = 32, accel = 72, turn = 2.25, driftTurn = 3.10, boost = 14 },
	moto = { name = "Moto Dogão Express", maxSpeed = 82, reverse = 26, accel = 94, turn = 2.85, driftTurn = 3.70, boost = 16 },
	esportivo = { name = "Esportivo Autonomistas", maxSpeed = 96, reverse = 38, accel = 102, turn = 2.55, driftTurn = 3.55, boost = 20 },
	camionete = { name = "4x4 Ponte Metálica", maxSpeed = 84, reverse = 35, accel = 82, turn = 2.20, driftTurn = 3.00, boost = 16 },
	onibus = { name = "Ônibus de Osasco", maxSpeed = 66, reverse = 26, accel = 56, turn = 1.80, driftTurn = 2.35, boost = 12 },
}

local function getSpawnPosForSlot(slot)
	local row = math.floor((slot - 1) / 4)
	local col = (slot - 1) % 4
	local x = -760 + (col - 1.5) * 13
	local z = 102 + row * 22
	return Vector3.new(x, 4.2, z)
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
		skid.CustomPhysicalProperties = PhysicalProperties.new(0.8, 0.01, 0.0, 100, 100)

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

local function createVehicle(player, vehicleId, spawnCF, slot)
	local spec = VEHICLE_SPECS[vehicleId] or VEHICLE_SPECS.taxi
	local vId = VEHICLE_SPECS[vehicleId] and vehicleId or "taxi"
	local defaultPos = getSpawnPosForSlot(slot)
	local baseCF = spawnCF or CFrame.new(defaultPos)

	local model = Instance.new("Model")
	model.Name = "Carro_" .. tostring(player.UserId)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute("VehicleId", vId)
	model:SetAttribute("MaxSpeed", spec.maxSpeed)
	model:SetAttribute("ReverseSpeed", spec.reverse)
	model:SetAttribute("Accel", spec.accel)
	model:SetAttribute("TurnRate", spec.turn)
	model:SetAttribute("DriftTurnRate", spec.driftTurn)
	model:SetAttribute("BoostBonus", spec.boost)
	model:SetAttribute("SpawnX", defaultPos.X)
	model:SetAttribute("SpawnY", defaultPos.Y)
	model:SetAttribute("SpawnZ", defaultPos.Z)

	-- Dimensões do chassi por tipo de veículo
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
	chassis.CanCollide = true
	chassis.CustomPhysicalProperties = PhysicalProperties.new(1.1, 0.02, 0.0, 100, 100)
	chassis.TopSurface = Enum.SurfaceType.Smooth
	chassis.BottomSurface = Enum.SurfaceType.Smooth
	chassis:SetAttribute("SkinRole", "Primary")
	chassis.Parent = model
	model.PrimaryPart = chassis

	-- Underglow (ativado por skins especiais)
	local underglow = weldPart(model, chassis, "NeonBaixo", Vector3.new(chSize.X * 0.82, 0.25, chSize.Z * 0.78), CFrame.new(0, -chSize.Y * 0.55, 0), Color3.fromRGB(255, 215, 50), Enum.Material.Neon, nil, false, true)
	underglow.Transparency = 1
	underglow:SetAttribute("SkinRole", "Underglow")

	-- Monta a carroceria específica de cada um dos 5 veículos!
	if vId == "moto" then
		addWheelsAndTrails(model, chassis, 1.5, -1.0, 3.2, 2.4, -1.9)
		local carenagem = weldPart(model, chassis, "Carenagem", Vector3.new(2.4, 1.6, 3.2), CFrame.new(0, 1.1, -2.5), Color3.fromRGB(220, 48, 42), Enum.Material.SmoothPlastic, nil, false, true)
		carenagem:SetAttribute("SkinRole", "Primary")
		weldPart(model, chassis, "Guidao", Vector3.new(3.6, 0.35, 0.35), CFrame.new(0, 2.1, -2.6), Color3.fromRGB(40, 44, 52), Enum.Material.Metal, nil, false, true)
		-- Baú de entregas "DOGÃO EXPRESS"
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
		-- Aerofólio esportivo!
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
		-- Caçamba + Santo-Antônio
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

	else -- Táxi Clássico
		addWheelsAndTrails(model, chassis, 3.4, -1.1, 4.5, 2.7, -2.2)
		for _, def in ipairs({
			{ "Capo", Vector3.new(7.2, 0.6, 5.2), CFrame.new(0, 1.15, -4.2) },
			{ "PortaMalas", Vector3.new(7.2, 0.7, 3.6), CFrame.new(0, 1.2, 5.0) },
			{ "CabineTeto", Vector3.new(6.4, 0.5, 5.6), CFrame.new(0, 3.6, 0.6) },
		}) do
			local bp = weldPart(model, chassis, def[1], def[2], def[3], Color3.fromRGB(252, 205, 35), Enum.Material.SmoothPlastic, nil, false, true)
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

	-- Placa traseira (em todos os veículos)
	local plate = weldPart(model, chassis, "PlacaCarro", Vector3.new(2.4, 0.7, 0.2), CFrame.new(0, -0.1, chSize.Z / 2 + 0.15), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false, true)
	addLabel(plate, Enum.NormalId.Back, "OSA-18", Color3.fromRGB(20, 45, 110))

	-- VehicleSeat + ProximityPrompt exclusivo do dono
	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriverSeat"
	seat.Size = Vector3.new(2.4, 0.8, 2.4)
	seat.CFrame = chassis.CFrame * CFrame.new(0, seatY, seatZ)
	seat.Color = Color3.fromRGB(40, 42, 48)
	seat.Material = Enum.Material.SmoothPlastic
	seat.HeadsUpDisplay = false
	seat.MaxSpeed = spec.maxSpeed + 20
	seat.Torque = 10
	seat.TurnSpeed = 2
	seat.CanCollide = false
	seat.Parent = model

	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = seat

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Dirigir"
	prompt.ObjectText = spec.name .. " (" .. player.DisplayName .. ")"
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

	model.Parent = carsFolder
	return model
end

local honkPhrases = {
	"BIIIII! SAI DA FRENTE!",
	"FOM FOM! TÔ NO CORRE!",
	"BI-BIII! OSASCO NÃO PARA!",
	"PASSA QUE É DOGÃO!",
}

local function triggerHonkEffect(car)
	local chassis = car and car:FindFirstChild("Chassi")
	if not chassis then
		return
	end
	car:SetAttribute("LastHonkTime", os.clock())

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
	local pos = chassis.Position
	local outOfBounds = pos.Y < -5 or pos.Z < -420 or pos.Z > 540 or pos.X < -1220 or pos.X > 1360
	local targetCF
	if outOfBounds then
		targetCF = CFrame.new(car:GetAttribute("SpawnX") or -760, (car:GetAttribute("SpawnY") or 4.2) + 1.5, car:GetAttribute("SpawnZ") or 102)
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
local nextSlot = 0

local function swapPlayerVehicle(player, vehicleId)
	local slot = playerSlots[player]
	if not slot then
		nextSlot = (nextSlot % 16) + 1
		slot = nextSlot
		playerSlots[player] = slot
	end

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

	local newCar = createVehicle(player, vehicleId, spawnCF, slot)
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

spawnBind.OnInvoke = function(player, vehicleId)
	return swapPlayerVehicle(player, vehicleId)
end

local function summonCarToPlayer(player)
	local car = playerCars[player]
	if not car or not car.Parent then
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = car:FindFirstChild("DriverSeat")
	local chassis = car:FindFirstChild("Chassi")
	if not root or not hum or not seat or not chassis or seat.Occupant then
		return
	end

	local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if fwd.Magnitude < 0.05 then
		fwd = Vector3.new(0, 0, -1)
	end
	local targetPos = root.Position + fwd.Unit * 11 + Vector3.new(0, 2.8, 0)
	chassis.AssemblyLinearVelocity = Vector3.zero
	chassis.AssemblyAngularVelocity = Vector3.zero
	car:PivotTo(CFrame.lookAt(targetPos, targetPos + fwd.Unit))
	task.defer(function()
		if hum.Parent and not seat.Occupant then
			seat:Sit(hum)
		end
	end)
end

carEvent.OnServerEvent:Connect(function(player, action)
	local car = playerCars[player]
	if not car or not car.Parent then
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
	if action == "Honk" then
		triggerHonkEffect(car)
	elseif action == "Reset" then
		resetCar(car)
	end
end)

local function onPlayerAdded(player)
	if not playerCars[player] then
		swapPlayerVehicle(player, "taxi")
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
	local car = playerCars[player]
	if car and car.Parent then
		car:Destroy()
	end
	playerCars[player] = nil
	playerSlots[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, plr)
end

print("Corre Maluco: 5 veiculos multiplayer prontos")
